import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/match_model.dart';
import '../state/app_state.dart';
import '../widgets/match_card.dart';
import 'predict_sheet.dart';
import 'settings_screen.dart';

/// Onglet « Matchs » : matchs à venir, ouverts aux pronostics.
class MatchesScreen extends StatelessWidget {
  const MatchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    if (!state.hasApiKey) {
      return _NoKeyView();
    }
    if (state.loading && state.matches.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.error != null && state.matches.isEmpty) {
      return _ErrorView(message: state.error!, onRetry: state.loadMatches);
    }

    final upcoming = state.upcomingMatches;

    return RefreshIndicator(
      onRefresh: state.loadMatches,
      child: upcoming.isEmpty
          ? ListView(
              children: const [
                SizedBox(height: 120),
                Center(child: Text('Aucun match à venir pour le moment.')),
              ],
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
              itemCount: upcoming.length,
              itemBuilder: (context, i) {
                final MatchModel m = upcoming[i];
                return MatchCard(
                  match: m,
                  prediction: state.predictionFor(m.id),
                  onTap: () => PredictSheet.show(context, m),
                );
              },
            ),
    );
  }
}

class _NoKeyView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.key_off, size: 64),
            const SizedBox(height: 16),
            Text('Clé API manquante',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text(
              'Pour afficher les vrais matchs, ajoute ta clé gratuite '
              'football-data.org dans les réglages.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              icon: const Icon(Icons.settings),
              label: const Text('Ouvrir les réglages'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline,
                size: 56, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton.icon(
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
