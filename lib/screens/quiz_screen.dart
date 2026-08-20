import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../state/quiz_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/option_tile.dart';
import '../widgets/stats_badge.dart';
import '../widgets/tag_filter_sheet.dart';
import 'load_screen.dart';

/// Pantalla principal: pregunta activa, opciones, evaluación inmediata,
/// botón de "Pasar" y acceso al recurso de aprendizaje.
class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key, required this.controller});

  final QuizController controller;

  Future<void> _openLearn(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo abrir el enlace: $url')),
      );
    }
  }

  Future<void> _goToLoadScreen(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => LoadScreen(controller: controller)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _TopBar(
                    controller: controller,
                    onManage: () => _goToLoadScreen(context),
                  ),
                  const SizedBox(height: 8),
                  Expanded(child: _buildBody(context)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (!controller.hasBank) {
      return _EmptyState(
        icon: Icons.auto_awesome_rounded,
        title: 'Aún no tienes preguntas',
        subtitle: 'Pega un JSON generado por una IA para empezar a estudiar.',
        buttonLabel: 'Cargar preguntas',
        onPressed: () => _goToLoadScreen(context),
      );
    }

    final question = controller.current;
    if (question == null) {
      return _EmptyState(
        icon: Icons.filter_alt_off_rounded,
        title: 'Sin preguntas para ese filtro',
        subtitle: 'No hay preguntas con las categorías seleccionadas.',
        buttonLabel: 'Quitar filtro',
        onPressed: controller.clearTagFilter,
      );
    }

    final answered = controller.answerState == AnswerState.correct ||
        controller.answerState == AnswerState.incorrect;
    final skipped = controller.answerState == AnswerState.skipped;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Scrollbar(
            thumbVisibility: true,
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(right: 6, bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (question.tags.isNotEmpty) ...[
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: question.tags
                          .map((t) => Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: context.surfaceAltColor,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  t,
                                  style: TextStyle(fontSize: 11.5, color: context.mutedTextColor, fontWeight: FontWeight.w600),
                                ),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 14),
                  ],
                  Text(
                    question.question,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w700, height: 1.3, fontSize: 22),
                  ),
                  const SizedBox(height: 22),
                  if (skipped)
                    Container(
                      padding: const EdgeInsets.all(14),
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: context.surfaceAltColor,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline_rounded, size: 18, color: context.mutedTextColor),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'La respuesta correcta era: "${question.correctAnswer}"',
                              style: TextStyle(color: context.mutedTextColor, fontSize: 13.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ...controller.currentOptions.map(
                    (opt) => OptionTile(
                      text: opt,
                      isCorrectAnswer: opt == question.correctAnswer,
                      isSelected: opt == controller.selectedOption,
                      answerState: controller.answerState,
                      onTap: () => controller.selectAnswer(opt),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _BottomActions(
          controller: controller,
          answered: answered,
          skipped: skipped,
          onLearn: question.learningUrl == null
              ? null
              : () => _openLearn(context, question.learningUrl!),
        ),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.controller, required this.onManage});

  final QuizController controller;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'Endless Learn',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const Spacer(),
        if (controller.hasBank) ...[
          IconButton(
            tooltip: 'Filtrar por categoría',
            onPressed: () => TagFilterSheet.show(context, controller),
            icon: Icon(
              controller.selectedTags.isEmpty ? Icons.filter_alt_outlined : Icons.filter_alt_rounded,
              color: controller.selectedTags.isEmpty ? null : AppColors.accent,
            ),
          ),
          const SizedBox(width: 2),
          StatsBadge(correct: controller.correctCount, wrong: controller.wrongCount),
          const SizedBox(width: 6),
        ],
        IconButton(
          tooltip: 'Cargar / administrar preguntas',
          onPressed: onManage,
          icon: const Icon(Icons.library_add_outlined),
        ),
      ],
    );
  }
}

class _BottomActions extends StatelessWidget {
  const _BottomActions({
    required this.controller,
    required this.answered,
    required this.skipped,
    required this.onLearn,
  });

  final QuizController controller;
  final bool answered;
  final bool skipped;
  final VoidCallback? onLearn;

  @override
  Widget build(BuildContext context) {
    final showFeedback = answered || skipped;

    if (!showFeedback) {
      return SizedBox(
        height: 52,
        child: OutlinedButton.icon(
          onPressed: controller.skip,
          icon: const Icon(Icons.skip_next_rounded),
          label: const Text('Pasar'),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: context.borderColor),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      );
    }

    return Row(
      children: [
        if (onLearn != null)
          Expanded(
            child: SizedBox(
              height: 52,
              child: OutlinedButton.icon(
                onPressed: onLearn,
                icon: const Icon(Icons.school_outlined),
                label: const Text('Aprender'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.accent,
                  side: const BorderSide(color: AppColors.accent),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ),
        if (onLearn != null) const SizedBox(width: 12),
        Expanded(
          flex: onLearn != null ? 1 : 2,
          child: SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: controller.nextQuestion,
              icon: const Icon(Icons.arrow_forward_rounded),
              label: const Text('Siguiente'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppColors.accent),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(color: context.mutedTextColor),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: onPressed,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(buttonLabel),
            ),
          ],
        ),
      ),
    );
  }
}
