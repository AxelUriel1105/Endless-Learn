import 'package:flutter/material.dart';

import '../state/quiz_controller.dart';
import '../theme/app_theme.dart';

/// Una opción de respuesta. Cambia de color/ícono según el estado de la
/// evaluación una vez que el usuario responde.
class OptionTile extends StatelessWidget {
  const OptionTile({
    super.key,
    required this.text,
    required this.isCorrectAnswer,
    required this.isSelected,
    required this.answerState,
    required this.onTap,
  });

  final String text;
  final bool isCorrectAnswer;
  final bool isSelected;
  final AnswerState answerState;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final answered = answerState == AnswerState.correct || answerState == AnswerState.incorrect;

    Color borderColor = context.borderColor;
    Color bgColor = context.surfaceColor;
    Color textColor = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.white;
    Widget? trailingIcon;

    if (answered) {
      if (isCorrectAnswer) {
        borderColor = AppColors.success;
        bgColor = AppColors.success.withValues(alpha: 0.12);
        trailingIcon = const Icon(Icons.check_circle_rounded, color: AppColors.success);
      } else if (isSelected) {
        borderColor = AppColors.error;
        bgColor = AppColors.error.withValues(alpha: 0.12);
        trailingIcon = const Icon(Icons.cancel_rounded, color: AppColors.error);
      } else {
        textColor = context.mutedTextColor;
      }
    } else if (isSelected) {
      borderColor = AppColors.accent;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: isSelected || (answered && isCorrectAnswer) ? 1.6 : 1),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: answered ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(fontSize: 15.5, height: 1.35, color: textColor, fontWeight: FontWeight.w500),
                  ),
                ),
                if (trailingIcon != null) ...[
                  const SizedBox(width: 10),
                  trailingIcon,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
