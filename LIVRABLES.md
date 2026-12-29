# Dossier de remise — Brigi+ Scan

## À remettre

1. **Dépôt GitHub** : https://github.com/Loutaladio/Brigit-Scan
2. **APK Android** : généré localement avec `flutter build apk --release`.
3. **Backend Supabase** : `supabase/migrations/001_brigi_scan.sql` puis `supabase/seed.sql`.
4. **Configurations locales** : `assets/data/drones.json`, `farm.json`, `birthday_default.json`.
5. **Rapport de tests** : `RAPPORT_TEST_ET_REMISE.md`, complété avec résultats et captures.
6. **Démonstration** : lancer avec `--dart-define=FORCE_BIRTHDAY=true`.

## Commandes de validation

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --dart-define=FORCE_BIRTHDAY=true
flutter build apk --release
```

## Parcours de soutenance

Afficher dans cet ordre : Splash, annonce anniversaire, connexion, Home, New flight, Kestrel H6, Pre-flight check, Takeoff, Farm exploration, Camera, Crop scanning, alertes, Land now, rapport et My flights.

## Vérifications obligatoires avant envoi

- [ ] `flutter analyze` sans erreur.
- [ ] `flutter test` exécuté.
- [ ] L’application démarre dans Chrome.
- [ ] L’annonce anniversaire est montrée avec `FORCE_BIRTHDAY=true`.
- [ ] L’APK existe et s’installe sur Android.
- [ ] La migration et le seed Supabase ont été exécutés.
- [ ] Aucune clé `service_role`, aucun mot de passe et aucun `.env` secret dans GitHub.
- [ ] Les captures de tests sont ajoutées au rapport.
- [ ] Les contributions des membres sont visibles dans Git.

## Transparence technique

Le dépôt est prêt pour la démonstration locale du parcours et pour la construction Flutter. La connexion Supabase réelle, la synchronisation hors ligne complète et l’export PDF doivent être validés et complétés sur l’environnement Flutter de l’équipe avant de présenter ces fonctions comme opérationnelles.
