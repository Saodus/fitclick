# Dépendances utilisées dans FitClick

Ce document décrit les bibliothèques et packages utilisés dans l'application **FitClick**.

Pour tester l'application, il est nécessaire de l'exécuter sur un appareil physique (Android ou iOS), car la bibliothèque ML Kit ne fonctionne pas sur un émulateur.

## Dépendances principales

### Internationalisation
- **flutter_localizations** : Support natif de la localisation Flutter.
- **intl** : Formatage des dates, heures, nombres et textes localisés.

### Caméra & Traitement d’image
- **camera** : Accès en temps réel à la caméra de l'appareil.
- **google_mlkit_pose_detection** : Détection des poses humaines (position des articulations).
- **google_mlkit_commons** : Fonctions partagées par les bibliothèques ML Kit.
- **google_mlkit_face_detection** : Détection de visages (installée mais optionnelle).

### Authentification & Backend
- **supabase_flutter** : Intégration complète avec Supabase (authentification, base de données).
- **supabase_auth_ui** : Composants UI prêts à l'emploi pour l'inscription et la connexion.
- **flutter_dotenv** : Chargement sécurisé des variables d’environnement à partir d’un fichier `.env`.

### Interface & Expérience utilisateur
- **persistent_bottom_nav_bar** : Gestion d’une barre de navigation persistante entre les pages.
- **audioplayers** : Lecture de sons pour les signaux de répétition.
- **fl_chart** : Création de graphiques interactifs (ex : nombre de répétitions par jour).
- **cupertino_icons** : Icônes iOS compatibles avec les widgets Cupertino.
- **permission_handler** : Demande d'autorisations système (caméra, micro, etc.).

---

## Dépendances de développement

- **flutter_launcher_icons** : Génération automatique des icônes pour Android et iOS.
- **flutter_lints** : Ensemble de règles de lint pour améliorer la qualité du code.

---

## Génération automatique de code

L’application utilise également :
- **flutter gen-l10n** pour générer les fichiers de traduction à partir des fichiers `.arb`.

---

## Fichier pubspec.yaml

Toutes ces dépendances sont déclarées dans le fichier [`pubspec.yaml`](./pubspec.yaml) à la racine du projet.

