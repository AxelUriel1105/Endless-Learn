import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/quiz_controller.dart';
import '../theme/app_theme.dart';

/// Pantalla donde el usuario pega el JSON generado por una IA, ve/copia
/// el prompt sugerido y administra el banco de preguntas guardado.
class LoadScreen extends StatefulWidget {
  const LoadScreen({super.key, required this.controller});

  final QuizController controller;

  @override
  State<LoadScreen> createState() => _LoadScreenState();
}

class _LoadScreenState extends State<LoadScreen> {
  final _textController = TextEditingController();
  String? _error;
  bool _loading = false;
  bool _promptExpanded = false;
  String _promptText = '';

  @override
  void initState() {
    super.initState();
    _loadPromptAsset();
  }

  Future<void> _loadPromptAsset() async {
    final text = await DefaultAssetBundle.of(context).loadString('assets/data/ai_prompt.txt');
    if (mounted) setState(() => _promptText = text);
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _load({required bool merge}) async {
    final raw = _textController.text.trim();
    if (raw.isEmpty) {
      setState(() => _error = 'Pega primero el JSON con tus preguntas.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final count = await widget.controller.loadFromJson(raw, merge: merge);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Se cargaron $count preguntas ✅')),
      );
      Navigator.of(context).pop();
    } catch (e) {
      setState(() => _error = e is FormatException ? e.message : 'JSON inválido: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadSample() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final raw = await DefaultAssetBundle.of(context).loadString('assets/data/sample_questions.json');
      final count = await widget.controller.loadFromJson(raw, merge: false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Se cargaron $count preguntas de ejemplo ✅')),
      );
      Navigator.of(context).pop();
    } catch (e) {
      setState(() => _error = 'No se pudo cargar el ejemplo: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _copyPrompt() {
    Clipboard.setData(ClipboardData(text: _promptText));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Prompt copiado al portapapeles 📋')),
    );
  }

  Future<void> _confirmClearBank() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Borrar banco de preguntas?'),
        content: const Text('Se eliminarán todas las preguntas guardadas en este dispositivo.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Borrar')),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.controller.clearBank();
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cargar preguntas')),
      body: SafeArea(
        child: Scrollbar(
          thumbVisibility: true,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SectionCard(
                  title: 'Pega tu JSON',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Formato esperado: un arreglo [ {...}, {...} ] con question, options, '
                        'correct_answer, learning_url y tags (opcional).',
                        style: TextStyle(color: context.mutedTextColor, fontSize: 13),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _textController,
                        maxLines: 10,
                        minLines: 6,
                        style: const TextStyle(fontFamily: 'monospace', fontSize: 12.5),
                        decoration: InputDecoration(
                          hintText: '[\n  {\n    "question": "...",\n    "options": ["...","..."],\n    "correct_answer": "...",\n    "learning_url": "https://...",\n    "tags": ["..."]\n  }\n]',
                          filled: true,
                          fillColor: context.surfaceAltColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 10),
                        Text(_error!, style: const TextStyle(color: AppColors.error, fontSize: 13)),
                      ],
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _loading ? null : () => _load(merge: true),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              child: const Text('Agregar al banco'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton(
                              onPressed: _loading ? null : () => _load(merge: false),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.accent,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              child: _loading
                                  ? const SizedBox(
                                      height: 18,
                                      width: 18,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                    )
                                  : const Text('Cargar (reemplazar)'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextButton.icon(
                        onPressed: _loading ? null : _loadSample,
                        icon: const Icon(Icons.science_outlined, size: 18),
                        label: const Text('Probar con preguntas de ejemplo'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _SectionCard(
                  title: 'Prompt para pedirle preguntas a una IA',
                  trailing: IconButton(
                    tooltip: 'Copiar prompt',
                    onPressed: _copyPrompt,
                    icon: const Icon(Icons.copy_rounded, size: 20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Cópialo, pégalo en tu IA favorita (Claude, ChatGPT, etc.), ajusta el tema '
                        'y pega aquí arriba el JSON que te devuelva.',
                        style: TextStyle(color: context.mutedTextColor, fontSize: 13),
                      ),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: () => setState(() => _promptExpanded = !_promptExpanded),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: context.surfaceAltColor,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            _promptText,
                            maxLines: _promptExpanded ? null : 4,
                            overflow: _promptExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
                            style: const TextStyle(fontFamily: 'monospace', fontSize: 12, height: 1.5),
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => setState(() => _promptExpanded = !_promptExpanded),
                          child: Text(_promptExpanded ? 'Ver menos' : 'Ver todo'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _SectionCard(
                  title: 'Banco actual',
                  child: ListenableBuilder(
                    listenable: widget.controller,
                    builder: (context, _) {
                      final c = widget.controller;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            c.hasBank
                                ? '${c.bankSize} preguntas guardadas · ${c.availableTags.length} categorías'
                                : 'No hay preguntas guardadas todavía.',
                            style: TextStyle(color: context.mutedTextColor, fontSize: 13),
                          ),
                          if (c.hasBank) ...[
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: _confirmClearBank,
                              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
                              label: const Text('Borrar banco', style: TextStyle(color: AppColors.error)),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppColors.error),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child, this.trailing});

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
