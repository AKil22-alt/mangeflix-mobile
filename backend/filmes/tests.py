from django.contrib.auth.models import User
from django.core.management import call_command
from rest_framework import status
from rest_framework.test import APITestCase

from .models import Filme


class MangeFlixApiTests(APITestCase):
    def setUp(self):
        call_command('importar_filmes', verbosity=0)

    def test_importacao_dos_filmes(self):
        self.assertGreater(Filme.objects.count(), 0)

    def test_cadastro_login_e_listagem(self):
        resposta = self.client.post('/api/usuarios/cadastro/', {
            'username': 'aluno', 'email': 'aluno@senai.br', 'password': 'senha123',
        }, format='json')
        self.assertEqual(resposta.status_code, status.HTTP_201_CREATED)
        self.assertNotIn('password', resposta.data)

        resposta = self.client.post('/api/token/', {
            'username': 'aluno', 'password': 'senha123',
        }, format='json')
        self.assertEqual(resposta.status_code, status.HTTP_200_OK)
        token = resposta.data['access']

        self.client.credentials(HTTP_AUTHORIZATION=f'Bearer {token}')
        resposta = self.client.get('/api/filmes/')
        self.assertEqual(resposta.status_code, status.HTTP_200_OK)
        self.assertEqual(len(resposta.data), Filme.objects.count())
        self.assertEqual(
            set(resposta.data[0]),
            {'id', 'nome', 'imagem', 'duracao', 'ano_lancamento', 'nota'},
        )

    def test_cadastro_usuario_duplicado(self):
        User.objects.create_user(username='aluno', password='senha123')
        resposta = self.client.post('/api/usuarios/cadastro/', {
            'username': 'aluno', 'password': 'outra123',
        }, format='json')
        self.assertEqual(resposta.status_code, status.HTTP_400_BAD_REQUEST)

    def test_login_invalido(self):
        resposta = self.client.post('/api/token/', {
            'username': 'ninguem', 'password': 'errada',
        }, format='json')
        self.assertEqual(resposta.status_code, status.HTTP_401_UNAUTHORIZED)

    def test_filmes_exige_token(self):
        resposta = self.client.get('/api/filmes/')
        self.assertEqual(resposta.status_code, status.HTTP_401_UNAUTHORIZED)
