/// Representa um filme retornado pelo endpoint GET /api/filmes/.
class Filme {
  const Filme({
    required this.id,
    required this.nome,
    required this.imagem,
    required this.duracao,
    required this.anoLancamento,
    required this.nota,
  });

  final int id;
  final String nome;
  final String imagem;
  final String duracao;
  final String anoLancamento;
  final String nota;

  /// Nota convertida para número (0 a 5) para desenhar as estrelas.
  double get notaNumerica =>
      double.tryParse(nota.replaceAll(',', '.'))?.clamp(0, 5).toDouble() ?? 0;

  factory Filme.fromJson(Map<String, dynamic> json) => Filme(
        id: json['id'] as int,
        nome: json['nome']?.toString() ?? '',
        imagem: json['imagem']?.toString() ?? '',
        duracao: json['duracao']?.toString() ?? '',
        anoLancamento: json['ano_lancamento']?.toString() ?? '',
        nota: json['nota']?.toString() ?? '0',
      );
}
