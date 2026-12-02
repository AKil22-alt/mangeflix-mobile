from django.contrib import admin

from .models import Filme


@admin.register(Filme)
class FilmeAdmin(admin.ModelAdmin):
    list_display = ['nome', 'ano_lancamento', 'duracao', 'nota']
    search_fields = ['nome']
