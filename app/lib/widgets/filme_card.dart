import 'package:flutter/material.dart';

import '../models/filme.dart';
import '../theme/app_theme.dart';

/// Card com pôster, título, duração, ano e nota de um filme.
class FilmeCard extends StatelessWidget {
  const FilmeCard({super.key, required this.filme});
  final Filme filme;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Pôster
          SizedBox(
            width: 110,
            height: 160,
            child: Image.network(
              filme.imagem,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) => progress == null
                  ? child
                  : const Center(child: CircularProgressIndicator(strokeWidth: 2)),
              errorBuilder: (context, error, stack) => Container(
                color: Colors.black26,
                child: const Icon(Icons.broken_image_outlined,
                    size: 40, color: AppColors.textSecondary),
              ),
            ),
          ),
          // Informações
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    filme.nome,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  _Info(icon: Icons.schedule, texto: filme.duracao),
                  const SizedBox(height: 6),
                  _Info(icon: Icons.calendar_today, texto: filme.anoLancamento),
                  const SizedBox(height: 12),
                  _Nota(filme: filme),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.icon, required this.texto});
  final IconData icon;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Flexible(
          child: Text(texto, style: const TextStyle(color: AppColors.textSecondary)),
        ),
      ],
    );
  }
}

class _Nota extends StatelessWidget {
  const _Nota({required this.filme});
  final Filme filme;

  @override
  Widget build(BuildContext context) {
    final nota = filme.notaNumerica;
    return Row(
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            nota >= i
                ? Icons.star_rounded
                : nota >= i - 0.5
                    ? Icons.star_half_rounded
                    : Icons.star_outline_rounded,
            size: 20,
            color: AppColors.accent,
          ),
        const SizedBox(width: 6),
        Text(
          filme.nota,
          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.accent),
        ),
      ],
    );
  }
}
