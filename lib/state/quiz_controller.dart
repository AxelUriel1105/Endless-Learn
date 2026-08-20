import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/question.dart';
import '../services/question_repository.dart';
import '../services/storage_service.dart';

enum AnswerState { unanswered, correct, incorrect, skipped }

/// Controlador central del quiz: coordina el repositorio en memoria con
/// la persistencia local y expone el estado que consumen las pantallas.
class QuizController extends ChangeNotifier {
  QuizController({StorageService? storage})
      : _storage = storage ?? StorageService(),
        _repository = QuestionRepository();

  final StorageService _storage;
  final QuestionRepository _repository;
  final Random _random = Random();

  bool _ready = false;
  bool get ready => _ready;

  Question? _current;
  Question? get current => _current;

  /// Opciones de [current] en un orden aleatorio, recalculado cada vez que
  /// se muestra una pregunta (nueva o repetida), para que no se pueda
  /// memorizar la posición de la respuesta correcta.
  List<String> _currentOptions = [];
  List<String> get currentOptions => _currentOptions;

  void _setCurrent(Question? question) {
    _current = question;
    _currentOptions = question == null ? [] : (List<String>.from(question.options)..shuffle(_random));
  }

  String? _selectedOption;
  String? get selectedOption => _selectedOption;

  AnswerState _answerState = AnswerState.unanswered;
  AnswerState get answerState => _answerState;

  int _correctCount = 0;
  int _wrongCount = 0;
  int get correctCount => _correctCount;
  int get wrongCount => _wrongCount;

  List<String> get availableTags => _repository.availableTags;
  List<String> get selectedTags => _repository.selectedTags;
  bool get hasBank => !_repository.isEmpty;
  int get poolSize => _repository.poolSize;
  int get bankSize => _repository.all.length;

  Future<void> init() async {
    final bank = await _storage.loadBank();
    _repository.replaceAll(bank);
    _repository.selectedTags = await _storage.loadSelectedTags();
    final stats = await _storage.loadStats();
    _correctCount = stats.$1;
    _wrongCount = stats.$2;
    if (bank.isNotEmpty) {
      _setCurrent(_repository.nextQuestion());
    }
    _ready = true;
    notifyListeners();
  }

  /// Parsea y carga un nuevo banco de preguntas desde un string JSON.
  /// [merge] indica si se debe combinar con el banco actual o reemplazarlo.
  /// Devuelve la cantidad de preguntas válidas cargadas.
  Future<int> loadFromJson(String raw, {bool merge = false}) async {
    final parsed = StorageService.decodeQuestions(raw);
    if (parsed.isEmpty) {
      throw const FormatException(
        'No se encontraron preguntas válidas. Revisa que cada objeto tenga '
        '"question", al menos 2 "options" y "correct_answer".',
      );
    }
    if (merge) {
      _repository.addAll(parsed);
    } else {
      _repository.replaceAll(parsed);
    }
    await _storage.saveBank(_repository.all);
    _setCurrent(_repository.nextQuestion());
    _selectedOption = null;
    _answerState = AnswerState.unanswered;
    notifyListeners();
    return parsed.length;
  }

  void toggleTag(String tag) {
    final tags = List<String>.from(_repository.selectedTags);
    if (tags.contains(tag)) {
      tags.remove(tag);
    } else {
      tags.add(tag);
    }
    _repository.selectedTags = tags;
    _storage.saveSelectedTags(tags);
    _setCurrent(_repository.nextQuestion());
    _selectedOption = null;
    _answerState = AnswerState.unanswered;
    notifyListeners();
  }

  void clearTagFilter() {
    _repository.selectedTags = [];
    _storage.saveSelectedTags([]);
    _setCurrent(_repository.nextQuestion());
    _selectedOption = null;
    _answerState = AnswerState.unanswered;
    notifyListeners();
  }

  void selectAnswer(String option) {
    if (_answerState != AnswerState.unanswered || _current == null) return;
    _selectedOption = option;
    final isCorrect = option == _current!.correctAnswer;
    _answerState = isCorrect ? AnswerState.correct : AnswerState.incorrect;
    if (isCorrect) {
      _correctCount++;
    } else {
      _wrongCount++;
    }
    _storage.saveStats(correct: _correctCount, wrong: _wrongCount);
    notifyListeners();
  }

  void skip() {
    if (_current == null) return;
    _answerState = AnswerState.skipped;
    _selectedOption = null;
    notifyListeners();
  }

  void nextQuestion() {
    _setCurrent(_repository.nextQuestion());
    _selectedOption = null;
    _answerState = AnswerState.unanswered;
    notifyListeners();
  }

  Future<void> resetStats() async {
    _correctCount = 0;
    _wrongCount = 0;
    await _storage.saveStats(correct: 0, wrong: 0);
    notifyListeners();
  }

  Future<void> clearBank() async {
    _repository.replaceAll([]);
    await _storage.clearBank();
    _setCurrent(null);
    _selectedOption = null;
    _answerState = AnswerState.unanswered;
    notifyListeners();
  }
}
