import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/match_model.dart';
import '../models/prediction.dart';
import '../services/scoring.dart';

/// Carte affichant un match, le pronostic de l'utilisateur, et (si terminé)
/// le score réel et les points gagnés.
class MatchCard extends StatelessWidget {
  final MatchModel match;
  final Prediction? prediction;
  final VoidCallback? onTap;

  const MatchCard({
    super.key,
    required this.match,
    this.prediction,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateFmt = DateFormat('EEE d MMM • HH:mm', 'fr_FR');
    final points = (prediction != null) ? Scoring.pointsFor(match, prediction!) : null;

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      dateFmt.format(match.utcDate),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  _statusChip(context),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _teamLine(context, match.homeTeam, match.homeCrest)),
                  _scoreBox(context),
                  Expanded(
                    child: _teamLine(context, match.awayTeam, match.awayCrest,
                        alignEnd: true),
                  ),
                ],
              ),
              if (prediction != null) ...[
                const SizedBox(height: 12),
                _predictionRow(context, points),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _teamLine(BuildContext context, String name, String? crest,
      {bool alignEnd = false}) {
    final logo = _crest(crest);
    final label = Flexible(
      child: Text(
        name,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        textAlign: alignEnd ? TextAlign.right : TextAlign.left,
        style: Theme.of(context).textTheme.titleSmall,
      ),
    );
    final children = alignEnd ? [label, const SizedBox(width: 8), logo]
                              : [logo, const SizedBox(width: 8), label];
    return Row(
      mainAxisAlignment:
          alignEnd ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: children,
    );
  }

  Widget _crest(String? url) {
    if (url == null || url.isEmpty) {
      return const Icon(Icons.shield_outlined, size: 26);
    }
    // Les emblèmes football-data.org sont parfois en SVG : on tombe sur une
    // icône de secours si l'image ne se charge pas.
    return SizedBox(
      width: 26,
      height: 26,
      child: Image.network(
        url,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const Icon(Icons.shield_outlined, size: 26),
      ),
    );
  }

  Widget _scoreBox(BuildContext context) {
    final theme = Theme.of(context);
    String text;
    if (match.isFinished && match.homeGoals != null) {
      text = '${match.homeGoals} - ${match.awayGoals}';
    } else if (match.status == 'IN_PLAY' || match.status == 'PAUSED') {
      text = '${match.homeGoals ?? 0} - ${match.awayGoals ?? 0}';
    } else {
      text = 'vs';
    }
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: theme.textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _predictionRow(BuildContext context, int? points) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.sports_soccer, size: 16, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Text(
            'Ton prono : ${prediction!.homeGoals} - ${prediction!.awayGoals}',
            style: theme.textTheme.labelLarge,
          ),
          const Spacer(),
          if (points != null) _pointsBadge(context, points),
        ],
      ),
    );
  }

  Widget _pointsBadge(BuildContext context, int points) {
    final theme = Theme.of(context);
    final Color color;
    final String label;
    if (points == Scoring.exactScore) {
      color = Colors.green;
      label = '+$points · score exact';
    } else if (points == Scoring.correctOutcome) {
      color = Colors.orange;
      label = '+$points · bon résultat';
    } else {
      color = theme.colorScheme.error;
      label = '0 pt';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelMedium
            ?.copyWith(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _statusChip(BuildContext context) {
    final theme = Theme.of(context);
    String label;
    Color color = theme.colorScheme.onSurfaceVariant;
    switch (match.status) {
      case 'FINISHED':
        label = 'Terminé';
        break;
      case 'IN_PLAY':
      case 'PAUSED':
        label = 'En direct';
        color = Colors.red;
        break;
      case 'POSTPONED':
        label = 'Reporté';
        break;
      default:
        label = 'À venir';
        color = theme.colorScheme.primary;
    }
    return Text(
      label,
      style: theme.textTheme.labelSmall
          ?.copyWith(color: color, fontWeight: FontWeight.bold),
    );
  }
}
