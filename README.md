# Brigi+ Scan

Application Flutter Android de simulation de vol de drone agricole, conforme au cahier des charges v2.0.

## Lancer

```bash
flutter pub get
flutter run --dart-define=FORCE_BIRTHDAY=true
```

Sans `FORCE_BIRTHDAY`, l’annonce s’affiche automatiquement chaque 30 décembre. Le mode de démonstration permet de tester la séquence à tout moment.

## Supabase

1. Créer un projet gratuit Supabase.
2. Exécuter `supabase/migrations/001_brigi_scan.sql` dans l’éditeur SQL.
3. Ajouter les URL Supabase dans la configuration d’initialisation `Supabase.initialize` avant la remise finale.
4. Les fichiers JSON dans `assets/data` servent de repli hors ligne.

Le prototype fourni inclut déjà le parcours de démonstration local : authentification d’interface, choix du drone, contrôle pré-vol séquencé, décollage, exploration, scan avec anomalies, caméra, télémétrie, atterrissage, rapport et historique.
