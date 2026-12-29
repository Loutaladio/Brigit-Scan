# Brigi+ Scan

Application Flutter Android de simulation de vol de drone agricole et de détection d’anomalies, réalisée pour le cahier des charges v2.0.

## Démarrage rapide sur Windows

Dans le dossier du projet :

```powershell
flutter create . --platforms=web,android
flutter pub get
flutter analyze
flutter run -d chrome --dart-define=FORCE_BIRTHDAY=true
```

Le paramètre `FORCE_BIRTHDAY=true` affiche l’annonce anniversaire pour la démonstration, quelle que soit la date. Sans ce paramètre, l’annonce est prévue le 30 décembre.

## Générer l’APK Android

Un téléphone n’est pas nécessaire pour construire l’APK :

```powershell
flutter build apk --release
```

Le fichier est généré dans :

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Supabase gratuit

1. Créer un projet Supabase.
2. Dans SQL Editor, exécuter `supabase/migrations/001_brigi_scan.sql`.
3. Exécuter ensuite `supabase/seed.sql`.
4. L’URL du projet est `https://kxumghzokxmliuqasvtx.supabase.co`.
5. Récupérer la clé publique `anon` dans Supabase > Project Settings > API. Ne jamais publier la clé `service_role`.
6. Lancer l’application avec les variables ci-dessous :

```powershell
flutter run -d chrome --dart-define=SUPABASE_URL=https://kxumghzokxmliuqasvtx.supabase.co --dart-define=SUPABASE_ANON_KEY=TA_CLE_ANON --dart-define=FORCE_BIRTHDAY=true
```

Les fichiers JSON de `assets/data/` servent de données de repli hors ligne pour la démonstration.

## Parcours démontrable

Le dépôt contient le parcours local : Splash, annonce anniversaire, authentification d’interface, accueil, sélection des trois drones, contrôle Battery/Propellers/GPS, décollage, exploration, vue Camera, vue Map, télémétrie, scan de North Wheat, compteurs d’anomalies, atterrissage, rapport et historique.

## Structure

```text
lib/main.dart                         Interface et simulation Flutter
assets/data/drones.json                Catalogue local des drones
assets/data/farm.json                  Configuration locale de la ferme
assets/data/birthday_default.json      Repli local de l’annonce
supabase/migrations/001_brigi_scan.sql Schéma PostgreSQL et RLS
supabase/seed.sql                      Données initiales Supabase
RAPPORT_TEST_ET_REMISE.md              Tests T-01 à T-28 et checklist
LIVRABLES.md                           Instructions de remise
```

## Dépôt

Le code source est disponible sur : https://github.com/Loutaladio/Brigit-Scan
