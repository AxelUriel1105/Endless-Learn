import 'dart:math';

import '../models/question.dart';

/// Mantiene el banco de preguntas en memoria, el filtro de categorías
/// activo y la lógica de selección aleatoria sin repetir hasta agotar
/// el pool disponible.
class QuestionRepository {
  QuestionRepository({List<Question> initial = const []}) : _all = List.of(initial);

  final List<Question> _all;
  final Random _random = Random();
  final List<String> _recentIds = [];

  List<String> selectedTags = [];

  List<Question> get all => List.unmodifiable(_all);

  /// Todas las etiquetas únicas presentes en el banco, ordenadas.
  List<String> get availableTags {
    final set = <String>{};
    for (final q in _all) {
      set.addAll(q.tags);
    }
    final list = set.toList()..sort();
    return list;
  }

  void replaceAll(List<Question> questions) {
    _all
      ..clear()
      ..addAll(questions);
    _recentIds.clear();
  }

  void addAll(List<Question> questions) {
    final existingIds = _all.map((q) => q.id).toSet();
    for (final q in questions) {
      if (!existingIds.contains(q.id)) {
        _all.add(q);
        existingIds.add(q.id);
      }
    }
  }

  bool get isEmpty => _all.isEmpty;

  List<Question> get _pool {
    if (selectedTags.isEmpty) return _all;
    return _all.where((q) => q.tags.any(selectedTags.contains)).toList();
  }

  int get poolSize => _pool.length;

  /// Devuelve una pregunta aleatoria del pool filtrado, evitando repetir
  /// las últimas vistas mientras el tamaño del pool lo permita.
  Question? nextQuestion() {
    final pool = _pool;
    if (pool.isEmpty) return null;
    if (pool.length == 1) return pool.first;

    final candidates = pool.where((q) => !_recentIds.contains(q.id)).toList();
    final chooseFrom = candidates.isNotEmpty ? candidates : pool;
    final picked = chooseFrom[_random.nextInt(chooseFrom.length)];

    _recentIds.add(picked.id);
    // No recordamos más de la mitad del pool para no bloquear la
    // selección cuando hay pocas preguntas.
    final maxMemory = max(1, (pool.length / 2).floor());
    while (_recentIds.length > maxMemory) {
      _recentIds.removeAt(0);
    }
    return picked;
  }
}
