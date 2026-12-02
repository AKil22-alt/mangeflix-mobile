import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Logotipo do app usado nas telas de login e cadastro.
class MangeFlixLogo extends StatelessWidget {
  const MangeFlixLogo({super.key, this.subtitulo});
  final String? subtitulo;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.movie_filter_rounded, size: 72, color: AppColors.primary),
        const SizedBox(height: 8),
        const Text(
          'MANGEFLIX',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w900,
            letterSpacing: 3,
            color: AppColors.primary,
          ),
        ),
        if (subtitulo != null) ...[
          const SizedBox(height: 8),
          Text(
            subtitulo!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 15),
          ),
        ],
      ],
    );
  }
}
