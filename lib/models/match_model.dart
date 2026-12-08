/// Un match de football récupéré depuis l'API football-data.org (v4).
class MatchModel {
  final int id;
  final DateTime utcDate;
  final String status; // SCHEDULED, TIMED, IN_PLAY, PAUSED, FINISHED, POSTPONED...
  final String homeTeam;
  final String awayTeam;
  final String? homeCrest;
  final String? awayCrest;
  final String competition;
  final String? competitionEmblem;
  final int? matchday;
  final int? homeGoals; // null si le match n'est pas fini
  final int? awayGoals;

  MatchModel({
    required this.id,
    required this.utcDate,
    required this.status,
    required this.homeTeam,
    required this.awayTeam,
    required this.competition,
    this.homeCrest,
    this.awayCrest,
    this.competitionEmblem,
    this.matchday,
    this.homeGoals,
    this.awayGoals,
  });

  bool get isFinished => status == 'FINISHED';

  /// Le match est-il encore ouvert aux pronostics ?
  /// On ferme les pronostics dès le coup d'envoi.
  bool get isOpen =>
      status == 'SCHEDULED' || status == 'TIMED' || status == 'POSTPONED';

  /// Résultat réel : 1 = victoire domicile, 0 = nul, 2 = victoire extérieur.
  /// null si le match n'est pas terminé.
  int? get outcome {
    if (!isFinished || homeGoals == null || awayGoals == null) return null;
    if (homeGoals! > awayGoals!) return 1;
    if (homeGoals! < awayGoals!) return 2;
    return 0;
  }

  factory MatchModel.fromJson(Map<String, dynamic> json) {
    final score = json['score'] as Map<String, dynamic>?;
    final fullTime = score?['fullTime'] as Map<String, dynamic>?;
    final home = json['homeTeam'] as Map<String, dynamic>? ?? {};
    final away = json['awayTeam'] as Map<String, dynamic>? ?? {};
    final comp = json['competition'] as Map<String, dynamic>? ?? {};

    return MatchModel(
      id: json['id'] as int,
      utcDate: DateTime.parse(json['utcDate'] as String).toLocal(),
      status: (json['status'] as String?) ?? 'SCHEDULED',
      homeTeam: (home['shortName'] ?? home['name'] ?? 'Domicile') as String,
      awayTeam: (away['shortName'] ?? away['name'] ?? 'Extérieur') as String,
      homeCrest: home['crest'] as String?,
      awayCrest: away['crest'] as String?,
      competition: (comp['name'] ?? '') as String,
      competitionEmblem: comp['emblem'] as String?,
      matchday: json['matchday'] as int?,
      homeGoals: fullTime?['home'] as int?,
      awayGoals: fullTime?['away'] as int?,
    );
  }
}
