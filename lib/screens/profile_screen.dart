import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/competition.dart';
import '../state/app_state.dart';
import 'settings_screen.dart';

/// Onglet « Profil » : pseudo, total de points et statistiques.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = Theme.of(context);
    final comp = Competition.byCode(state.competition);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // En-tête profil
        Center(
          child: CircleAvatar(
            radius: 42,
            backgroundColor: theme.colorScheme.primaryContainer,
            child: Text(
              state.nickname.isNotEmpty
                  ? state.nickname[0].toUpperCase()
                  : '?',
              style: theme.textTheme.displaySmall?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(state.nickname, style: theme.textTheme.headlineSmall),
        ),
        Center(
          child: Text('${comp.emoji} ${comp.name}',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ),
        const SizedBox(height: 24),

        // Carte points
        Card(
          color: theme.colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              children: [
                Text('${state.totalPoints}',
                    style: theme.textTheme.displayMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onPrimaryContainer,
                    )),
                Text('points au total',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    )),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Statistiques
        Row(
          children: [
            _stat(context, '${state.predictionsCount}', 'Pronos', Icons.sports_soccer),
            const SizedBox(width: 12),
            _stat(context, '${state.exactCount}', 'Scores exacts', Icons.gps_fixed,
                color: Colors.green),
            const SizedBox(width: 12),
            _stat(context, '${state.outcomeCount}', 'Bons résultats', Icons.thumb_up,
                color: Colors.orange),
          ],
        ),
        const SizedBox(height: 16),

        // Taux de réussite
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Précision', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                _accuracyBar(context, state),
                const SizedBox(height: 8),
                Text(
                  state.gradedTotal == 0
                      ? 'Aucun match terminé parmi tes pronostics.'
                      : '${state.exactCount + state.outcomeCount} bons sur '
                          '${state.gradedTotal} pronostics jugés.',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Barème
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Barème des points', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                _rule(context, '3 pts', 'Score exact trouvé'),
                _rule(context, '1 pt', 'Bon résultat (1 / N / 2)'),
                _rule(context, '0 pt', 'Mauvaise prédiction'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        OutlinedButton.icon(
          icon: const Icon(Icons.settings),
          label: const Text('Réglages'),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const SettingsScreen()),
          ),
        ),
      ],
    );
  }

  Widget _stat(BuildContext context, String value, String label, IconData icon,
      {Color? color}) {
    final theme = Theme.of(context);
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            children: [
              Icon(icon, color: color ?? theme.colorScheme.primary),
              const SizedBox(height: 8),
              Text(value,
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold)),
              Text(label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall),
            ],
          ),
        ),
      ),
    );
  }

  Widget _accuracyBar(BuildContext context, AppState state) {
    final total = state.gradedTotal;
    final good = total == 0 ? 0.0 : (state.exactCount + state.outcomeCount) / total;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: LinearProgressIndicator(
        value: good,
        minHeight: 12,
      ),
    );
  }

  Widget _rule(BuildContext context, String pts, String label) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 52,
            child: Text(pts,
                style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary)),
          ),
          Text(label, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}
