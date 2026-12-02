# Relatório: MangeFlix Mobile (Flutter + Django REST Framework)

Este relatório descreve o passo a passo de configuração e execução do backend Django e a integração com o aplicativo Flutter.

## 1. Criação do ambiente virtual Python

```bash
mkdir backend && cd backend
python -m venv venv
venv\Scripts\activate          # Windows
source venv/bin/activate       # Linux/Mac
```

## 2. Instalação do Django e do Django REST Framework

```bash
pip install django djangorestframework djangorestframework-simplejwt django-cors-headers
pip freeze > requirements.txt
django-admin startproject mangeflix .
python manage.py startapp filmes
```

- `djangorestframework`: cria a API REST.
- `djangorestframework-simplejwt`: autenticação com token JWT.
- `django-cors-headers`: libera o acesso da API pelo Flutter Web durante o desenvolvimento.

## 3. Configuração do banco de dados

O projeto usa o **SQLite**, que já vem configurado no `settings.py`:

```python
DATABASES = {
    "default": {
        "ENGINE": "django.db.backends.sqlite3",
        "NAME": BASE_DIR / "db.sqlite3",
    }
}
```

Em `INSTALLED_APPS` foram adicionados `rest_framework`, `rest_framework_simplejwt`, `corsheaders` e o app `filmes`.
Também foi liberado `ALLOWED_HOSTS = ['*']` para o emulador Android (que acessa o computador pelo IP `10.0.2.2`) e o celular na rede local.

## 4. Criação dos modelos, serializers, views e rotas

### Modelo (`filmes/models.py`)

```python
class Filme(models.Model):
    nome = models.CharField(max_length=200, unique=True)
    imagem = models.URLField(max_length=500)
    duracao = models.CharField(max_length=50)
    ano_lancamento = models.CharField(max_length=4)
    nota = models.CharField(max_length=10)
```

Os usuários usam o modelo `User` que já existe no Django.

```bash
python manage.py makemigrations
python manage.py migrate
```

### Importação dos filmes

Os filmes vêm do JSON de referência
`https://raw.githubusercontent.com/danielvieira95/DESM-2/master/filmes.json`.
Foi criado o comando `filmes/management/commands/importar_filmes.py`, que lê o JSON e grava cada filme no banco
(convertendo as chaves `duração` e `ano de lançamento` para os campos do modelo):

```bash
python manage.py importar_filmes            # usa a cópia local filmes/filmes.json
python manage.py importar_filmes --online   # baixa o JSON direto do GitHub
```

O comando usa `update_or_create`, então pode ser executado mais de uma vez sem duplicar filmes.

### Serializers (`filmes/serializers.py`)

- `FilmeSerializer`: converte o `Filme` em JSON (`id, nome, imagem, duracao, ano_lancamento, nota`).
- `CadastroUsuarioSerializer`: recebe `username`, `email` e `password`, valida usuário duplicado e senha mínima de 6 caracteres, e cria o usuário com `create_user` (senha criptografada). A senha nunca é devolvida na resposta.

### Views (`filmes/views.py`)

- `CadastroUsuarioView` (`CreateAPIView`, `AllowAny`): cadastro.
- `FilmeListView` (`ListAPIView`, `IsAuthenticated`): lista de filmes, só com token.

### Rotas (`mangeflix/urls.py`)

| Método | Rota | View |
|---|---|---|
| POST | `/api/usuarios/cadastro/` | `CadastroUsuarioView` |
| POST | `/api/token/` | `TokenObtainPairView` (SimpleJWT) |
| POST | `/api/token/refresh/` | `TokenRefreshView` (SimpleJWT) |
| GET | `/api/filmes/` | `FilmeListView` |

## 5. Configuração da autenticação

No `settings.py`:

```python
REST_FRAMEWORK = {
    'DEFAULT_AUTHENTICATION_CLASSES': (
        'rest_framework_simplejwt.authentication.JWTAuthentication',
    ),
    'DEFAULT_PERMISSION_CLASSES': (
        'rest_framework.permissions.IsAuthenticated',
    ),
}

SIMPLE_JWT = {
    'ACCESS_TOKEN_LIFETIME': timedelta(hours=1),
    'REFRESH_TOKEN_LIFETIME': timedelta(days=1),
}

CORS_ALLOW_ALL_ORIGINS = True   # apenas para desenvolvimento
```

O `/api/token/` usa o sistema de autenticação do Django para validar usuário e senha e devolve `access` e `refresh`.
O app envia o `access` no cabeçalho `Authorization: Bearer <token>` para acessar `/api/filmes/`.

## 6. Execução e testes da API

```bash
python manage.py runserver 0.0.0.0:8000
```

### Testes manuais (curl / Postman / Insomnia)

```bash
# Cadastro
curl -X POST http://127.0.0.1:8000/api/usuarios/cadastro/ \
  -H "Content-Type: application/json" \
  -d '{"username":"demo","email":"demo@senai.br","password":"senha123"}'
# {"id":1,"username":"demo","email":"demo@senai.br"}

# Login
curl -X POST http://127.0.0.1:8000/api/token/ \
  -H "Content-Type: application/json" \
  -d '{"username":"demo","password":"senha123"}'
# {"refresh":"eyJ...","access":"eyJ..."}

# Filmes
curl http://127.0.0.1:8000/api/filmes/ -H "Authorization: Bearer <access>"
# [{"id":6,"nome":"A Forja","imagem":"https://...","duracao":"2 horas","ano_lancamento":"2024","nota":"5"}, ...]
```

### Testes automáticos

`python manage.py test filmes` executa 5 testes:

1. Importação dos filmes para o banco.
2. Fluxo completo: cadastro (201), login (200 com token) e listagem de filmes com token (200).
3. Cadastro de usuário duplicado (400).
4. Login com senha errada (401).
5. Acesso a `/api/filmes/` sem token (401).

Saída obtida:

```
Ran 5 tests in 0.956s
OK
```

Log do servidor durante o teste com o app:

```
"POST /api/token/ HTTP/1.1" 401 45            <- senha errada
"POST /api/usuarios/cadastro/ HTTP/1.1" 201 52 <- cadastro
"POST /api/token/ HTTP/1.1" 200 489           <- login
"GET /api/filmes/ HTTP/1.1" 200 1287          <- catálogo
"GET /api/filmes/ HTTP/1.1" 200 1287          <- catálogo de novo após reiniciar o app
```

## 7. Integração do aplicativo Flutter com o backend

### Criação do projeto

```bash
flutter create --org br.senai.mangeflix --project-name mangeflix_app app
cd app
flutter pub add http flutter_secure_storage
```

No `android/app/src/main/AndroidManifest.xml` foram adicionadas a permissão `INTERNET` e `android:usesCleartextTraffic="true"` (a API local usa `http`). No iOS foi liberado `NSAllowsArbitraryLoads` no `Info.plist`.

### Organização do código

| Pasta | Responsabilidade |
|---|---|
| `services/api_service.dart` | Monta a URL, envia GET/POST com JSON e trata erros (401, 400, servidor fora do ar, timeout) |
| `services/auth_service.dart` | Login (`/token/`) e cadastro (`/usuarios/cadastro/`) |
| `services/token_service.dart` | Guarda o token com `flutter_secure_storage` |
| `services/filme_service.dart` | Busca `/filmes/` com o token e converte em `List<Filme>` |
| `models/filme.dart` | Classe `Filme` com `fromJson` |
| `screens/login_screen.dart` | Tela inicial com usuário e senha |
| `screens/cadastro_screen.dart` | Cadastro de usuário |
| `screens/movies_screen.dart` | `MoviesScreen` (StatefulWidget) com o catálogo |
| `widgets/filme_card.dart` | Card com pôster, título, duração, ano e nota |

### Endereço da API

- Emulador Android: `http://10.0.2.2:8000/api` (padrão)
- Navegador / simulador iOS: `http://127.0.0.1:8000/api` (padrão)
- Celular físico: `flutter run --dart-define=API_URL=http://IP_DO_PC:8000/api`

### Fluxo

1. `main.dart` lê o token salvo. Se existir, abre `MoviesScreen`; se não, `LoginScreen`.
2. `LoginScreen` valida os campos, envia POST `/api/token/`, salva o `access` e navega para `MoviesScreen`.
3. `CadastroScreen` envia POST `/api/usuarios/cadastro/`, mostra mensagem de sucesso e volta para o login.
4. `MoviesScreen` chama GET `/api/filmes/` no `initState`, então os filmes são buscados de novo sempre que a tela carrega, inclusive depois de reiniciar o app. Mostra indicador de carregamento, mensagem de erro com "Tentar novamente", puxar para atualizar e botão de sair.
5. Se a API responder 401 (token expirado), o app apaga o token e volta para o login.

### Testes do app

`flutter analyze`: nenhum problema encontrado.

`flutter test` executa 4 testes:

1. `Filme.fromJson` converte o JSON da API.
2. Login mostra "Informe o usuário" e "Informe a senha" com campos vazios.
3. O link "Não tem conta? Cadastre-se" abre a tela de cadastro.
4. `FilmeCard` mostra título, duração, ano e nota.

```
00:08 +4: All tests passed!
```

### Capturas de tela

| Login | Erro de login | Cadastro |
|---|---|---|
| ![](docs/prints/01_login.png) | ![](docs/prints/02_login_erro.png) | ![](docs/prints/03_cadastro.png) |

| Cadastro concluído | Catálogo | Após reiniciar o app |
|---|---|---|
| ![](docs/prints/04_cadastro_ok.png) | ![](docs/prints/05_filmes.png) | ![](docs/prints/06_filmes_apos_reiniciar.png) |

> As capturas foram feitas no Flutter Web. Os pôsteres aparecem com ícone porque o ambiente de teste não tinha acesso aos sites das imagens; no emulador ou celular as imagens carregam normalmente.
