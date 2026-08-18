import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Pastilla compacta que muestra aciertos y errores de la sesión actual.
class StatsBadge extends StatelessWidget {
  const StatsBadge({super.key, required this.correct, required this.wrong});

  final int correct;
  final int wrong;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: context.surfaceAltColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: context.borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_rounded, size: 15, color: AppColors.success),
          const SizedBox(width: 3),
          Text('$correct', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(width: 10),
          const Icon(Icons.close_rounded, size: 15, color: AppColors.error),
          const SizedBox(width: 3),
          Text('$wrong', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      ),
    );
  }
}
