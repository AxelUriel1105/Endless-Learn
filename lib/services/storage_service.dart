import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/question.dart';

/// Encapsula toda la persistencia local de la app (SharedPreferences).
class StorageService {
  static const _keyBank = 'endless_learn.bank';
  static const _keyCorrect = 'endless_learn.stats.correct';
  static const _keyWrong = 'endless_learn.stats.wrong';
  static const _keySelectedTags = 'endless_learn.selected_tags';

  Future<List<Question>> loadBank() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyBank);
    if (raw == null || raw.trim().isEmpty) return [];
    return decodeQuestions(raw);
  }

  /// Decodifica un string JSON en una lista de [Question], ignorando
  /// entradas inválidas. Lanza [FormatException] si el JSON no es un
  /// arreglo válido.
  static List<Question> decodeQuestions(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw const FormatException('El JSON debe ser un arreglo: [ {...}, {...} ]');
    }
    final result = <Question>[];
    for (var i = 0; i < decoded.length; i++) {
      final item = decoded[i];
      if (item is Map<String, dynamic>) {
        final q = Question.fromJson(item, fallbackIndex: i);
        if (q.validate() == null) result.add(q);
      } else if (item is Map) {
        final q = Question.fromJson(Map<String, dynamic>.from(item), fallbackIndex: i);
        if (q.validate() == null) result.add(q);
      }
    }
    return result;
  }

  Future<void> saveBank(List<Question> questions) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(questions.map((q) => q.toJson()).toList());
    await prefs.setString(_keyBank, raw);
  }

  Future<void> clearBank() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyBank);
  }

  Future<(int correct, int wrong)> loadStats() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getInt(_keyCorrect) ?? 0, prefs.getInt(_keyWrong) ?? 0);
  }

  Future<void> saveStats({required int correct, required int wrong}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyCorrect, correct);
    await prefs.setInt(_keyWrong, wrong);
  }

  Future<List<String>> loadSelectedTags() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_keySelectedTags) ?? [];
  }

  Future<void> saveSelectedTags(List<String> tags) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keySelectedTags, tags);
  }
}
