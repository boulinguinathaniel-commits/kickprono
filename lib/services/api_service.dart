import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/match_model.dart';

/// Erreur lisible renvoyée vers l'UI.
class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

/// Client pour l'API football-data.org (v4).
/// Doc : https://www.football-data.org/documentation/quickstart
class ApiService {
  static const _base = 'https://api.football-data.org/v4';
  final String apiKey;

  ApiService(this.apiKey);

  Map<String, String> get _headers => {'X-Auth-Token': apiKey};

  /// Récupère les matchs d'une compétition.
  /// [competitionCode] ex : PL, PD, SA, BL1, FL1, CL...
  Future<List<MatchModel>> fetchMatches(String competitionCode) async {
    if (apiKey.isEmpty) {
      throw ApiException(
          'Aucune clé API. Ajoute ta clé football-data.org dans les réglages.');
    }

    final uri = Uri.parse('$_base/competitions/$competitionCode/matches');
    late http.Response res;
    try {
      res = await http
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 20));
    } catch (_) {
      throw ApiException('Pas de connexion internet ou délai dépassé.');
    }

    switch (res.statusCode) {
      case 200:
        break;
      case 400:
        throw ApiException('Compétition indisponible sur ton abonnement.');
      case 403:
        throw ApiException(
            'Clé API refusée, ou compétition non incluse dans le palier gratuit.');
      case 429:
        throw ApiException(
            'Trop de requêtes (limite gratuite : ~10/min). Réessaie dans une minute.');
      default:
        throw ApiException('Erreur serveur (${res.statusCode}).');
    }

    final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final matches = (data['matches'] as List<dynamic>? ?? [])
        .map((m) => MatchModel.fromJson(m as Map<String, dynamic>))
        .toList();

    // Tri chronologique.
    matches.sort((a, b) => a.utcDate.compareTo(b.utcDate));
    return matches;
  }
}
