import 'package:flutter/material.dart';

import '../state/quiz_controller.dart';
import '../theme/app_theme.dart';

/// Bottom sheet para filtrar el pool de preguntas por categoría (tags).
class TagFilterSheet extends StatelessWidget {
  const TagFilterSheet({super.key, required this.controller});

  final QuizController controller;

  static Future<void> show(BuildContext context, QuizController controller) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => TagFilterSheet(controller: controller),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final tags = controller.availableTags;
        final selected = controller.selectedTags;
        return SafeArea(
          child: Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            decoration: BoxDecoration(
              color: context.surfaceColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: context.borderColor),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Categorías', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    TextButton(
                      onPressed: controller.clearTagFilter,
                      child: const Text('Mostrar todas'),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                if (tags.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'Tu banco de preguntas no tiene etiquetas ("tags") todavía.',
                      style: TextStyle(color: context.mutedTextColor),
                    ),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: tags.map((tag) {
                      final isSelected = selected.contains(tag);
                      return FilterChip(
                        label: Text(tag),
                        selected: isSelected,
                        onSelected: (_) => controller.toggleTag(tag),
                        selectedColor: AppColors.accent.withValues(alpha: 0.22),
                        checkmarkColor: AppColors.accent,
                        backgroundColor: context.surfaceAltColor,
                        side: BorderSide(color: isSelected ? AppColors.accent : context.borderColor),
                      );
                    }).toList(),
                  ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }
}
