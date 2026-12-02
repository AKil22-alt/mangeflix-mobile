from django.db import models


class Filme(models.Model):
    """Filme do catálogo MangeFlix (dados baseados no filmes.json do professor)."""

    nome = models.CharField(max_length=200, unique=True)
    imagem = models.URLField(max_length=500)
    duracao = models.CharField(max_length=50)
    ano_lancamento = models.CharField(max_length=4)
    nota = models.CharField(max_length=10)

    class Meta:
        ordering = ['nome']

    def __str__(self):
        return f'{self.nome} ({self.ano_lancamento})'
