# MangeFlix Mobile

Aplicativo mobile em **Flutter** integrado a uma API REST em **Django REST Framework** com autenticação **JWT** e banco **SQLite**.
Atividade Somativa de Aplicações Mobile (APM), SENAI "Roberto Mange".

O usuário cria uma conta, faz login e vê o catálogo de filmes (pôster, título, duração, ano de lançamento e nota) que vem do backend.

| Login | Erro de login | Cadastro | Catálogo |
|---|---|---|---|
| ![](docs/prints/01_login.png) | ![](docs/prints/02_login_erro.png) | ![](docs/prints/03_cadastro.png) | ![](docs/prints/05_filmes.png) |

## Estrutura

```
mangeflix-mobile/
├── backend/                  API Django REST Framework
│   ├── mangeflix/            configurações (settings.py, urls.py)
│   ├── filmes/               app: models, serializers, views, testes
│   │   ├── filmes.json       dados de referência dos filmes
│   │   └── management/commands/importar_filmes.py
│   └── requirements.txt
├── app/                      aplicativo Flutter
│   └── lib/
│       ├── main.dart
│       ├── models/filme.dart
│       ├── services/         api_service, auth_service, token_service, filme_service
│       ├── screens/          login_screen, cadastro_screen, movies_screen (MoviesScreen)
│       ├── widgets/          filme_card, loading_button, logo
│       └── theme/app_theme.dart
├── docs/prints/              capturas de tela dos testes
└── RELATORIO.md              passo a passo completo (configuração, execução e testes)
```

## Endpoints

| Método | Endpoint | Funcionalidade | Autenticação |
|---|---|---|---|
| POST | `/api/usuarios/cadastro/` | Cadastrar um novo usuário | Não |
| POST | `/api/token/` | Autenticar e retornar o token JWT (`access` e `refresh`) | Não |
| POST | `/api/token/refresh/` | Gerar um novo `access` token | Não |
| GET | `/api/filmes/` | Listar os filmes | `Authorization: Bearer <token>` |

## Como rodar

### 1. Backend (Django)

```bash
cd backend
python -m venv venv
# Windows:  venv\Scripts\activate
# Linux/Mac: source venv/bin/activate
pip install -r requirements.txt
python manage.py migrate
python manage.py importar_filmes        # importa os filmes para o SQLite
python manage.py runserver 0.0.0.0:8000
```

Para baixar a versão mais recente do JSON do professor: `python manage.py importar_filmes --online`.
Testes automáticos da API: `python manage.py test filmes`.

### 2. App (Flutter)

Com o backend rodando, em outro terminal:

```bash
cd app
flutter pub get
flutter run
```

O app escolhe o endereço da API automaticamente:

| Onde o app roda | Endereço usado |
|---|---|
| Emulador Android | `http://10.0.2.2:8000/api` |
| Navegador (Chrome) / simulador iOS | `http://127.0.0.1:8000/api` |

Para celular físico, use o IP do computador na mesma rede Wi-Fi:

```bash
flutter run --dart-define=API_URL=http://192.168.0.10:8000/api
```

Testes do app: `flutter test`.

> No navegador (Flutter Web) alguns pôsteres podem não aparecer porque os sites das imagens bloqueiam CORS. No emulador ou celular as imagens carregam normalmente. Quando uma imagem falha, o card mostra um ícone no lugar.

## Funcionalidades

- Login com usuário e senha (POST `/api/token/`), com validação dos campos e mensagem para credenciais inválidas.
- Cadastro de usuário (POST `/api/usuarios/cadastro/`) com confirmação de senha; ao concluir, volta ao login com o usuário preenchido.
- `MoviesScreen` (StatefulWidget) busca GET `/api/filmes/` no `initState`, ou seja, toda vez que a tela é carregada, inclusive depois de reiniciar o app.
- Lista com `ListView` + `Card` + `Image.network` + `Text`, nota em estrelas, puxar para atualizar e botão de atualizar.
- Indicadores de carregamento nos botões e na lista; mensagens de erro de autenticação, cadastro e falha de conexão com botão "Tentar novamente".
- Token salvo com `flutter_secure_storage`: o usuário continua logado ao reabrir o app; se o token expirar, volta para o login.
- Botão de sair (logout).

## Tecnologias

Flutter 3.38 / Dart 3.10 · `http` · `flutter_secure_storage` · Python 3 · Django · Django REST Framework · SimpleJWT · django-cors-headers · SQLite
