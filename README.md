# FitClick

FitClick est une application mobile multiplateforme développée en Flutter, destinée à accompagner les utilisateurs dans leurs programmes d'entraînement physique. Elle propose des exercices ciblés, un suivi des performances et une interface intuitive pour Android et iOS.

## Fonctionnalités

- Liste d'exercices (abdominaux, pompes, squats)
- Feedback sonore et suivi des séries et répétitions (suivi via ML Kit)
- Multilingue (généré via l10n)
- Authentification et synchronisation des données avec Supabase

## Installation

1. Clonez le dépôt :
   ```bash
   git clone https://gitlab-etu.ing.he-arc.ch/isc/2024-25/niveau-3/3259.2-d-veloppement-mobile-ii/fitclick.git
   ```
2. Installez les dépendances :
   ```bash
   flutter pub get
   flutter gen-l10n
   ```
3. Configurez Supabase :
   - Copiez le fichier `.env.example` en `.env` et remplissez les variables d'environnement avec vos informations Supabase.

## Lancement

Pour lancer l'application, utilisez un appareil physique.

### Android

```bash
flutter run -d android
```

### iOS

```bash
flutter run -d ios
```

## Architecture du projet

Le dossier `lib/` suit le modèle MVC simplifié :

- `controllers/` : logique métier et gestion des états
- `models/` : définitions des données
- `views/` et `pages/` : composants UI et écrans
- `l10n/` : fichiers de localisation générés

Les assets (images, sons) se trouvent dans `assets/` et sont référencés dans `pubspec.yaml`.

*Dernière mise à jour : 7 mai 2025*