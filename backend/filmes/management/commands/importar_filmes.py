import json
from pathlib import Path
from urllib.request import urlopen

from django.core.management.base import BaseCommand

from filmes.models import Filme

URL_FILMES = 'https://raw.githubusercontent.com/danielvieira95/DESM-2/master/filmes.json'
ARQUIVO_LOCAL = Path(__file__).resolve().parents[2] / 'filmes.json'


class Command(BaseCommand):
    help = 'Importa os filmes do JSON de referência para o banco SQLite.'

    def add_arguments(self, parser):
        parser.add_argument(
            '--online', action='store_true',
            help='Baixa o JSON direto do GitHub em vez de usar a cópia local.',
        )

    def handle(self, *args, **options):
        if options['online']:
            with urlopen(URL_FILMES, timeout=15) as resposta:
                dados = json.loads(resposta.read().decode('utf-8'))
        else:
            dados = json.loads(ARQUIVO_LOCAL.read_text(encoding='utf-8'))

        criados = 0
        for item in dados:
            _, criado = Filme.objects.update_or_create(
                nome=item['nome'].strip(),
                defaults={
                    'imagem': item['imagem'],
                    'duracao': item['duração'],
                    'ano_lancamento': item['ano de lançamento'],
                    'nota': item['nota'],
                },
            )
            criados += int(criado)

        self.stdout.write(self.style.SUCCESS(
            f'{len(dados)} filmes processados ({criados} novos). Total no banco: {Filme.objects.count()}'
        ))
