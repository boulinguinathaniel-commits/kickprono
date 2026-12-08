/// Les compétitions couvertes par le palier gratuit de football-data.org.
class Competition {
  final String code;
  final String name;
  final String emoji;

  const Competition(this.code, this.name, this.emoji);

  static const List<Competition> free = [
    Competition('PL', 'Premier League', '🏴'),
    Competition('PD', 'La Liga', '🇪🇸'),
    Competition('SA', 'Serie A', '🇮🇹'),
    Competition('BL1', 'Bundesliga', '🇩🇪'),
    Competition('FL1', 'Ligue 1', '🇫🇷'),
    Competition('DED', 'Eredivisie', '🇳🇱'),
    Competition('PPL', 'Primeira Liga', '🇵🇹'),
    Competition('CL', 'Ligue des Champions', '⭐'),
    Competition('EC', 'Championnat d\'Europe', '🏆'),
    Competition('WC', 'Coupe du Monde', '🌍'),
    Competition('BSA', 'Brasileirão', '🇧🇷'),
  ];

  static Competition byCode(String code) =>
      free.firstWhere((c) => c.code == code, orElse: () => free.first);
}
