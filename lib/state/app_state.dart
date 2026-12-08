import 'package:flutter/foundation.dart';
import '../models/match_model.dart';
import '../models/prediction.dart';
import '../services/api_service.dart';
import '../services/scoring.dart';
import '../services/storage_service.dart';

class AppState extends ChangeNotifier {
  final StorageService storage;

  AppState(this.storage) {
    _predictions = storage.loadPredictions();
    _competition = storage.competition;
    _apiKey = storage.apiKey;
    _nickname = storage.nickname;
  }

  // --- Réglages ---
  String _apiKey = '';
  String _competition = 'PL';
  String _nickname = 'Joueur';

  String get apiKey => _apiKey;
  String get competition => _competition;
  String get nickname => _nickname;
  bool get hasApiKey => _apiKey.isNotEmpty;

  Future<void> setApiKey(String v) async {
    _apiKey = v.trim();
    await storage.setApiKey(_apiKey);
    notifyListeners();
    await loadMatches();
  }

  Future<void> setCompetition(String code) async {
    _competition = code;
    await storage.setCompetition(code);
    notifyListeners();
    await loadMatches();
  }

  Future<void> setNickname(String v) async {
    await storage.setNickname(v);
    _nickname = storage.nickname;
    notifyListeners();
  }

  // --- Matchs ---
  List<MatchModel> _matches = [];
  bool _loading = false;
  String? _error;

  List<MatchModel> get matches => _matches;
  bool get loading => _loading;
  String? get error => _error;

  List<MatchModel> get upcomingMatches =>
      _matches.where((m) => m.isOpen).toList();
  List<MatchModel> get finishedMatches =>
      _matches.where((m) => m.isFinished).toList().reversed.toList();

  Future<void> loadMatches() async {
    if (!hasApiKey) {
      _matches = [];
      _error = null;
      notifyListeners();
      return;
    }
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _matches = await ApiService(_apiKey).fetchMatches(_competition);
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'Erreur inattendue : $e';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // --- Pronostics ---
  Map<int, Prediction> _predictions = {};

  Prediction? predictionFor(int matchId) => _predictions[matchId];

  Future<void> savePrediction(int matchId, int home, int away) async {
    _predictions[matchId] = Prediction(
      matchId: matchId,
      homeGoals: home,
      awayGoals: away,
    );
    await storage.savePredictions(_predictions);
    notifyListeners();
  }

  Future<void> removePrediction(int matchId) async {
    _predictions.remove(matchId);
    await storage.savePredictions(_predictions);
    notifyListeners();
  }

  /// Nombre de pronostics enregistrés.
  int get predictionsCount => _predictions.length;

  // --- Statistiques / points ---
  /// Points gagnés pour un match (null si non calculable).
  int? pointsForMatch(MatchModel m) {
    final p = _predictions[m.id];
    if (p == null) return null;
    return Scoring.pointsFor(m, p);
  }

  int get totalPoints {
    var sum = 0;
    for (final m in _matches) {
      final pts = pointsForMatch(m);
      if (pts != null) sum += pts;
    }
    return sum;
  }

  /// Matchs terminés pour lesquels un pronostic avait été fait.
  List<MatchModel> get gradedMatches => _matches
      .where((m) => m.isFinished && _predictions.containsKey(m.id))
      .toList()
      .reversed
      .toList();

  int get exactCount => gradedMatches
      .where((m) => pointsForMatch(m) == Scoring.exactScore)
      .length;

  int get outcomeCount => gradedMatches
      .where((m) => pointsForMatch(m) == Scoring.correctOutcome)
      .length;

  int get missedCount =>
      gradedMatches.where((m) => pointsForMatch(m) == Scoring.wrong).length;

  int get gradedTotal => gradedMatches.length;
}
