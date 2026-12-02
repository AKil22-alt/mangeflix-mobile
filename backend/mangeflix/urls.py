from django.contrib import admin
from django.urls import path
from rest_framework_simplejwt.views import TokenObtainPairView, TokenRefreshView

from filmes.views import CadastroUsuarioView, FilmeListView, home

urlpatterns = [
    path('', home),
    path('admin/', admin.site.urls),
    # Cadastro de usuário
    path('api/usuarios/cadastro/', CadastroUsuarioView.as_view(), name='cadastro_usuario'),
    # Login: retorna access token e refresh token (JWT)
    path('api/token/', TokenObtainPairView.as_view(), name='token_obtain_pair'),
    path('api/token/refresh/', TokenRefreshView.as_view(), name='token_refresh'),
    # Catálogo de filmes
    path('api/filmes/', FilmeListView.as_view(), name='filmes'),
]
