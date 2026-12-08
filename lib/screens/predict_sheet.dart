import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/match_model.dart';
import '../state/app_state.dart';

/// Feuille modale pour saisir / modifier un pronostic de score.
class PredictSheet extends StatefulWidget {
  final MatchModel match;
  const PredictSheet({super.key, required this.match});

  static Future<void> show(BuildContext context, MatchModel match) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => PredictSheet(match: match),
    );
  }

  @override
  State<PredictSheet> createState() => _PredictSheetState();
}

class _PredictSheetState extends State<PredictSheet> {
  late int _home;
  late int _away;

  @override
  void initState() {
    super.initState();
    final existing = context.read<AppState>().predictionFor(widget.match.id);
    _home = existing?.homeGoals ?? 0;
    _away = existing?.awayGoals ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = context.read<AppState>();
    final hasExisting = state.predictionFor(widget.match.id) != null;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 8,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Ton pronostic', style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            '${widget.match.homeTeam}  –  ${widget.match.awayTeam}',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _counter(
                context,
                label: widget.match.homeTeam,
                value: _home,
                onChanged: (v) => setState(() => _home = v),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('-',
                    style: theme.textTheme.displaySmall
                        ?.copyWith(fontWeight: FontWeight.bold)),
              ),
              _counter(
                context,
                label: widget.match.awayTeam,
                value: _away,
                onChanged: (v) => setState(() => _away = v),
              ),
            ],
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              icon: const Icon(Icons.check),
              label: const Text('Valider le pronostic'),
              onPressed: () async {
                await state.savePrediction(widget.match.id, _home, _away);
                if (context.mounted) Navigator.of(context).pop();
              },
            ),
          ),
          if (hasExisting)
            TextButton.icon(
              icon: const Icon(Icons.delete_outline),
              label: const Text('Supprimer ce pronostic'),
              onPressed: () async {
                await state.removePrediction(widget.match.id);
                if (context.mounted) Navigator.of(context).pop();
              },
            ),
        ],
      ),
    );
  }

  Widget _counter(
    BuildContext context, {
    required String label,
    required int value,
    required ValueChanged<int> onChanged,
  }) {
    final theme = Theme.of(context);
    return Column(
      children: [
        SizedBox(
          width: 90,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelMedium,
          ),
        ),
        const SizedBox(height: 8),
        IconButton.filledTonal(
          icon: const Icon(Icons.keyboard_arrow_up),
          onPressed: () => onChanged((value + 1).clamp(0, 20)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text('$value',
              style: theme.textTheme.displaySmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
        ),
        IconButton.filledTonal(
          icon: const Icon(Icons.keyboard_arrow_down),
          onPressed: () => onChanged((value - 1).clamp(0, 20)),
        ),
      ],
    );
  }
}
