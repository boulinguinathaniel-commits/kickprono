import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../widgets/match_card.dart';

/// Onglet « Résultats » : matchs terminés, avec les points gagnés.
class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    if (!state.hasApiKey) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Ajoute ta clé API dans les réglages pour voir les résultats.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final finished = state.finishedMatches;
    if (finished.isEmpty) {
      return const Center(child: Text('Aucun match terminé pour le moment.'));
    }

    return RefreshIndicator(
      onRefresh: state.loadMatches,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
        itemCount: finished.length,
        itemBuilder: (context, i) {
          final m = finished[i];
          return MatchCard(
            match: m,
            prediction: state.predictionFor(m.id),
          );
        },
      ),
    );
  }
}
