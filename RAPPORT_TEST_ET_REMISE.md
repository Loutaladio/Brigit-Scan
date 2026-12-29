# Brigi+ Scan — Rapport de test et checklist de remise

## 1. État actuel

Le dépôt contient la base Flutter, les écrans de simulation, les données hors ligne, la migration Supabase et le README. La connexion Supabase réelle, le build APK et les preuves d’exécution doivent être réalisés sur une machine équipée de Flutter.

## 2. Procédure de test

Pour chaque scénario, noter `RÉUSSI`, `ÉCHEC` ou `NON TESTÉ`, la version testée, l’appareil et joindre une capture d’écran.

| ID | Scénario | Résultat | Preuve |
|---|---|---|---|
| T-01 | Lancement : Splash puis écran de connexion | À tester | Capture |
| T-02 | `forceShow=true` affiche l’annonce anniversaire | À tester | Capture |
| T-03 | L’annonce affiche le nom exact « Monsieur Gaëtan MVIBUNDULU » | À tester | Capture |
| T-04 | Skip disponible après 1 seconde | À tester | Capture |
| T-05 | Continue rejoint connexion ou accueil | À tester | Capture |
| T-06 | Inscription avec e-mail invalide refusée | À tester | Capture |
| T-07 | Mot de passe de moins de 8 caractères refusé | À tester | Capture |
| T-08 | Connexion Supabase réussie | À tester | Capture |
| T-09 | Session conservée après redémarrage | À tester | Capture |
| T-10 | Accueil et salutation affichés | À tester | Capture |
| T-11 | Choix du drone : Kestrel présélectionné | À tester | Capture |
| T-12 | Cartes Sparrow, Kestrel et Condor affichées | À tester | Capture |
| T-13 | Statistiques du drone changent à la sélection | À tester | Capture |
| T-14 | Contrôle Battery / Propellers / GPS séquencé | À tester | Capture |
| T-15 | Batterie sous 20 % bloque le décollage | À tester | Capture |
| T-16 | Décollage progresse de 0 à 100 % | À tester | Capture |
| T-17 | Exploration automatique de la ferme | À tester | Capture |
| T-18 | Télémétrie hauteur, vitesse, batterie et GPS | À tester | Capture |
| T-19 | Gestes de zoom et d’orientation | À tester | Capture |
| T-20 | Vue Camera et viseur affichés | À tester | Capture |
| T-21 | Vue Map avec drone et parcelles | À tester | Capture |
| T-22 | Passage manuel puis retour auto-pilot | À tester | Capture |
| T-23 | Scan North Wheat et faisceau cyan | À tester | Capture |
| T-24 | Détection des alertes rouge, orange et violet | À tester | Capture |
| T-25 | Atterrissage et arrêt du vol | À tester | Capture |
| T-26 | Rapport avec durée, distance, batterie et alertes | À tester | Capture |
| T-27 | Historique avec le vol enregistré | À tester | Capture |
| T-28 | Vol hors ligne placé en attente puis synchronisé | À tester | Capture |

## 3. Checklist avant envoi

- [ ] Le projet compile avec `flutter analyze` sans erreur.
- [ ] `flutter test` passe.
- [ ] L’APK Android est construit avec `flutter build apk --release`.
- [ ] L’APK est installé sur un téléphone ou émulateur Android.
- [ ] Le parcours complet a été filmé ou capturé.
- [ ] Le projet Supabase gratuit est créé.
- [ ] La migration SQL est exécutée.
- [ ] Les RLS sont activées et vérifiées.
- [ ] Aucun secret `service_role` ne figure dans le code ou Git.
- [ ] Les clés publiques sont fournies uniquement par variables d’environnement ou fichier local ignoré par Git.
- [ ] Le dépôt Git partagé contient l’historique des contributions de l’équipe.
- [ ] Les membres, rôles et contributions sont documentés.
- [ ] Les captures T-01 à T-28 sont ajoutées au rapport.
- [ ] Le cahier des charges est joint ou référencé dans le dossier de rendu.

## 4. Livrables à envoyer au professeur

1. Lien du dépôt Git partagé contenant le code source et le README.
2. Fichier APK Android installable.
3. Dossier `supabase/` contenant la migration SQL, les RLS et les données initiales.
4. Dossier `assets/data/` contenant la ferme, les drones et l’annonce par défaut.
5. Liste des ressources 3D et de leurs licences. Pour cette base, la scène est dessinée par Flutter CustomPainter et n’utilise pas de modèle 3D externe.
6. Ce rapport de test complété avec résultats et captures.
7. Cahier des charges tenu à jour avec les exigences couvertes et les éventuelles limites.
8. Courte démonstration avec `--dart-define=FORCE_BIRTHDAY=true`.

## 5. Commandes de build

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

L’APK est normalement généré dans `build/app/outputs/flutter-apk/app-release.apk`.
