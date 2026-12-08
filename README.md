# ⚽ KickProno

Application Android de **pronostics de football**. Tu prédis le score des matchs à venir,
tu gagnes des points quand tu tombes juste, et tu suis ta progression.

C'est un projet **100 % original** (ton app à toi), dans le même esprit que les apps de pronos classiques.

## Fonctionnalités

- 📅 **Matchs à venir** récupérés en direct depuis l'API [football-data.org](https://www.football-data.org)
- 🎯 **Pronostics de score** sur chaque match (fermés au coup d'envoi)
- 🏆 **Points automatiques** quand les résultats tombent :
  - **3 pts** : score exact
  - **1 pt** : bon résultat (victoire / nul / défaite) mais mauvais score
  - **0 pt** : prédiction ratée
- 📊 **Profil & statistiques** : total de points, scores exacts, précision
- 🌍 **Choix du championnat** : Premier League, Liga, Serie A, Bundesliga, Ligue 1, Ligue des Champions…
- 🌓 Thème clair / sombre automatique

## Avant de lancer l'app : la clé API (gratuite)

L'app a besoin d'une clé pour récupérer les matchs :

1. Va sur **https://www.football-data.org/client/register**
2. Crée un compte gratuit
3. Récupère ton **API token**
4. Dans l'app : **Réglages → Clé API**, colle-la, enregistre

> La clé est stockée **uniquement sur ton téléphone**, elle n'est jamais mise dans le code.
> Palier gratuit : grands championnats, ~10 requêtes/minute.

## Obtenir l'APK (compilation dans le cloud, sans rien installer)

Le dossier `android/` n'est pas inclus : il est **regénéré automatiquement** lors de la compilation.

1. Crée un dépôt sur **https://github.com** (compte gratuit).
2. Pousse ce dossier `kickprono/` dedans (voir les commandes plus bas).
3. GitHub lance tout seul la compilation (onglet **Actions**).
4. Quand c'est fini (~5 min), ouvre le run → section **Artifacts** → télécharge **`kickprono-apk`**.
5. Dézippe : tu obtiens **`app-release.apk`**. Transfère-le sur ton téléphone et installe-le
   (il faudra autoriser « sources inconnues »).

### Méthode A — sans rien installer (glisser-déposer dans le navigateur)

1. Sur GitHub, clique **New repository**, nomme-le `kickprono`, crée-le.
2. Sur la page du dépôt vide : **uploading an existing file**.
3. Fais glisser **tout le contenu du dossier `kickprono/`** (y compris le dossier
   caché `.github`). Si `.github` n'apparaît pas dans l'explorateur Windows,
   active « Éléments masqués » dans l'onglet Affichage.
4. Clique **Commit changes**. La compilation démarre toute seule (onglet **Actions**).

> ⚠️ Le dossier `.github/workflows/build-apk.yml` est **indispensable** : c'est lui qui
> déclenche la compilation. Vérifie bien qu'il a été envoyé.

### Méthode B — avec git (si tu l'installes un jour)

```bash
cd kickprono
git init
git add .
git commit -m "KickProno : app de pronostics foot"
git branch -M main
git remote add origin https://github.com/TON-COMPTE/kickprono.git
git push -u origin main
```

Tu peux relancer la compilation à la main depuis **Actions → Build Android APK → Run workflow**.

## Développement local (optionnel)

Si un jour tu installes Flutter :

```bash
flutter pub get
flutter run        # sur un téléphone/émulateur branché
flutter build apk --release
```

## Idées pour la suite

- Classement multijoueur (nécessite un petit serveur / Firebase)
- Notifications avant les matchs
- Pronostics par journée complète
- Historique exportable

---

Construit avec Flutter 💙
