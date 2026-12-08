import '../models/match_model.dart';
import '../models/prediction.dart';

/// Barème de points (style « Mon Petit Prono »).
class Scoring {
  static const int exactScore = 3; // score exact trouvé
  static const int correctOutcome = 1; // bon résultat (1/N/2) mais score faux
  static const int wrong = 0;

  /// Points gagnés pour un pronostic sur un match terminé.
  /// Retourne null si le match n'est pas encore jouable (pas de score).
  static int? pointsFor(MatchModel match, Prediction prediction) {
    if (!match.isFinished || match.homeGoals == null || match.awayGoals == null) {
      return null;
    }
    final exact = prediction.homeGoals == match.homeGoals &&
        prediction.awayGoals == match.awayGoals;
    if (exact) return exactScore;
    if (prediction.outcome == match.outcome) return correctOutcome;
    return wrong;
  }
}
