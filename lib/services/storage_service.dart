import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/prediction.dart';

/// Persistance locale (clé API, compétition choisie, pseudo et pronostics).
class StorageService {
  static const _kApiKey = 'api_key';
  static const _kCompetition = 'competition';
  static const _kNickname = 'nickname';
  static const _kPredictions = 'predictions';

  final SharedPreferences _prefs;
  StorageService(this._prefs);

  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  String get apiKey => _prefs.getString(_kApiKey) ?? '';
  Future<void> setApiKey(String v) => _prefs.setString(_kApiKey, v.trim());

  String get competition => _prefs.getString(_kCompetition) ?? 'PL';
  Future<void> setCompetition(String v) => _prefs.setString(_kCompetition, v);

  String get nickname => _prefs.getString(_kNickname) ?? 'Joueur';
  Future<void> setNickname(String v) =>
      _prefs.setString(_kNickname, v.trim().isEmpty ? 'Joueur' : v.trim());

  Map<int, Prediction> loadPredictions() {
    final raw = _prefs.getString(_kPredictions);
    if (raw == null || raw.isEmpty) return {};
    final list = jsonDecode(raw) as List<dynamic>;
    final result = <int, Prediction>{};
    for (final item in list) {
      final p = Prediction.fromJson(item as Map<String, dynamic>);
      result[p.matchId] = p;
    }
    return result;
  }

  Future<void> savePredictions(Map<int, Prediction> predictions) {
    final list = predictions.values.map((p) => p.toJson()).toList();
    return _prefs.setString(_kPredictions, jsonEncode(list));
  }
}
