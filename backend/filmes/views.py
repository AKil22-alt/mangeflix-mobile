from django.contrib.auth.models import User
from django.http import HttpResponse
from rest_framework import generics
from rest_framework.permissions import AllowAny, IsAuthenticated

from .models import Filme
from .serializers import CadastroUsuarioSerializer, FilmeSerializer


def home(request):
    return HttpResponse('MangeFlix API - Django REST Framework. Endpoints em /api/')


class CadastroUsuarioView(generics.CreateAPIView):
    """POST /api/usuarios/cadastro/ - cadastra um novo usuário."""

    queryset = User.objects.all()
    serializer_class = CadastroUsuarioSerializer
    permission_classes = [AllowAny]


class FilmeListView(generics.ListAPIView):
    """GET /api/filmes/ - lista os filmes (exige token JWT)."""

    queryset = Filme.objects.all()
    serializer_class = FilmeSerializer
    permission_classes = [IsAuthenticated]
