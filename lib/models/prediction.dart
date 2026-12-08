/// Le pronostic de l'utilisateur pour un match donné.
class Prediction {
  final int matchId;
  final int homeGoals;
  final int awayGoals;

  const Prediction({
    required this.matchId,
    required this.homeGoals,
    required this.awayGoals,
  });

  /// Résultat pronostiqué : 1 = domicile, 0 = nul, 2 = extérieur.
  int get outcome {
    if (homeGoals > awayGoals) return 1;
    if (homeGoals < awayGoals) return 2;
    return 0;
  }

  Map<String, dynamic> toJson() => {
        'matchId': matchId,
        'homeGoals': homeGoals,
        'awayGoals': awayGoals,
      };

  factory Prediction.fromJson(Map<String, dynamic> json) => Prediction(
        matchId: json['matchId'] as int,
        homeGoals: json['homeGoals'] as int,
        awayGoals: json['awayGoals'] as int,
      );
}
