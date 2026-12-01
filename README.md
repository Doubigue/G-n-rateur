# APK Studio — Générateur Android

Ce dépôt contient l'interface web `index.html` et les workflows GitHub Actions qui compilent les projets déposés par l'interface.

## Types de projets pris en charge

| Type sélectionné dans l'interface | Fichier de demande | Workflow |
|---|---|---|
| Site web / jeu HTML5 / jeu Three.js | `config.json` | `build-apk.yml` |
| Flutter | `flutter.json` | `build-flutter.yml` |
| Kotlin / Java (Android natif, libGDX) | `native.json` | `build-native.yml` |
| React Native / Expo | `reactnative.json` | `build-reactnative.yml` |
| Python / Kivy | `python.json` | `build-python.yml` |
| Godot 4 | `godot.json` | `build-godot.yml` |
| LÖVE | `love.json` | `build-love.yml` |
| Defold | `defold.json` | `build-defold.yml` |
| Pygame | `pygame.json` | `build-pygame.yml` |

## Dossiers importants

- `.github/workflows/` : workflows de compilation utilisés par `index.html`.
- `.github/scripts/` : scripts appelés par les workflows actifs.
- `.github/fonction/` : module de fonction intégré au générateur.
- `Modele-fonction/` : modèle et ressources de la fonction intégrée.
- `exemples/threejs-ville/` : exemple Three.js prêt à adapter.
- `signing/` : clé de signature partagée utilisée pour les mises à jour APK.

## Publication

Publier le dépôt sur GitHub puis configurer les informations du dépôt et les secrets nécessaires dans les paramètres GitHub Actions. Les compilations sont déclenchées par les fichiers de demande créés par `index.html` dans `builds/<id>/`.

Les workflows de compilation doivent rester synchronisés avec les types et les noms de fichiers définis dans `index.html`.
