/// Modelo de una pregunta de opción múltiple.
///
/// Formato JSON esperado (arreglo de objetos con esta forma):
/// ```json
/// {
///   "id": 1,
///   "question": "¿Cuál es la capital de Francia?",
///   "options": ["Madrid", "París", "Roma", "Berlín", "Lisboa"],
///   "correct_answer": "París",
///   "learning_url": "https://es.wikipedia.org/wiki/Par%C3%ADs",
///   "tags": ["geografía", "capitales"]
/// }
/// ```
class Question {
  final String id;
  final String question;
  final List<String> options;
  final String correctAnswer;
  final String? learningUrl;
  final List<String> tags;

  const Question({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswer,
    this.learningUrl,
    this.tags = const [],
  });

  factory Question.fromJson(Map<String, dynamic> json, {required int fallbackIndex}) {
    final rawOptions = json['options'];
    final options = <String>[];
    if (rawOptions is List) {
      for (final o in rawOptions) {
        final text = o?.toString().trim() ?? '';
        if (text.isNotEmpty) options.add(text);
      }
    }

    final rawTags = json['tags'];
    final tags = <String>[];
    if (rawTags is List) {
      for (final t in rawTags) {
        final text = t?.toString().trim() ?? '';
        if (text.isNotEmpty) tags.add(text);
      }
    } else if (rawTags is String && rawTags.trim().isNotEmpty) {
      tags.add(rawTags.trim());
    }

    final idValue = json['id'];
    final id = (idValue == null || idValue.toString().trim().isEmpty)
        ? 'q_$fallbackIndex'
        : idValue.toString();

    final questionText = (json['question'] ?? json['text'] ?? '').toString().trim();

    final correct = (json['correct_answer'] ?? json['correctAnswer'] ?? '').toString().trim();

    final learningUrl = (json['learning_url'] ?? json['reference_url'] ?? json['learningUrl'])
        ?.toString()
        .trim();

    return Question(
      id: id,
      question: questionText,
      options: options,
      correctAnswer: correct,
      learningUrl: (learningUrl == null || learningUrl.isEmpty) ? null : learningUrl,
      tags: tags,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'question': question,
        'options': options,
        'correct_answer': correctAnswer,
        if (learningUrl != null) 'learning_url': learningUrl,
        'tags': tags,
      };

  /// Verifica que la pregunta tenga los campos mínimos indispensables
  /// para poder mostrarse y evaluarse correctamente.
  String? validate() {
    if (question.isEmpty) return 'Falta el texto de la pregunta';
    if (options.length < 2) return 'Se necesitan al menos 2 opciones';
    if (correctAnswer.isEmpty) return 'Falta "correct_answer"';
    if (!options.contains(correctAnswer)) {
      return '"correct_answer" no coincide con ninguna opción';
    }
    return null;
  }
}
