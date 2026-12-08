import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/competition.dart';
import '../state/app_state.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _keyCtrl;
  late final TextEditingController _nickCtrl;
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    _keyCtrl = TextEditingController(text: state.apiKey);
    _nickCtrl = TextEditingController(text: state.nickname);
  }

  @override
  void dispose() {
    _keyCtrl.dispose();
    _nickCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Réglages')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Pseudo', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          TextField(
            controller: _nickCtrl,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(hintText: 'Ton pseudo'),
            onSubmitted: (v) => state.setNickname(v),
          ),
          const SizedBox(height: 24),

          Text('Compétition', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: state.competition,
            items: [
              for (final c in Competition.free)
                DropdownMenuItem(
                  value: c.code,
                  child: Text('${c.emoji}  ${c.name}'),
                ),
            ],
            onChanged: (v) {
              if (v != null) state.setCompetition(v);
            },
          ),
          const SizedBox(height: 24),

          Text('Clé API football-data.org', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          TextField(
            controller: _keyCtrl,
            obscureText: _obscure,
            decoration: InputDecoration(
              hintText: 'Colle ta clé ici',
              suffixIcon: IconButton(
                icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            color: theme.colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Comment obtenir une clé gratuite ?',
                      style: theme.textTheme.labelLarge),
                  const SizedBox(height: 6),
                  const Text(
                    '1. Va sur football-data.org\n'
                    '2. Crée un compte gratuit\n'
                    '3. Copie ta clé (API token) depuis ton compte\n'
                    '4. Colle-la ci-dessus\n\n'
                    'Le palier gratuit couvre les grands championnats '
                    '(Premier League, Liga, Serie A, Bundesliga, Ligue 1, '
                    'Ligue des Champions...) avec ~10 requêtes/minute.',
                    style: TextStyle(height: 1.4),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          FilledButton.icon(
            icon: const Icon(Icons.save),
            label: const Text('Enregistrer'),
            onPressed: () async {
              await state.setNickname(_nickCtrl.text);
              await state.setApiKey(_keyCtrl.text);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Réglages enregistrés')),
              );
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}
