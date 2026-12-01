# Jeux Android pris en charge par APK Studio

Les types de jeux ci-dessous correspondent aux options actuellement présentes dans `index.html`. Le ZIP du projet est analysé automatiquement, puis le générateur prépare la demande de compilation.

| Moteur / format | Fichier ou structure attendue | Workflow |
|---|---|---|
| Godot 4 | `project.godot` | `build-godot.yml` |
| LÖVE 11.5 | `main.lua` (+ `conf.lua` facultatif) ou fichier `.love` | `build-love.yml` |
| Defold | `game.project` | `build-defold.yml` |
| Pygame | `main.py` utilisant `pygame` | `build-pygame.yml` |
| Three.js / WebGL | `index.html` (importmap/CDN) ou projet Vite avec `package.json` | `build-apk.yml` |
| Jeu HTML5 | `index.html` et ressources | `build-apk.yml` |
| Flutter / Flame | `pubspec.yaml` et `lib/` (ou fichier Dart) | `build-flutter.yml` |
| Kotlin / Java / libGDX | `settings.gradle(.kts)` et module Android | `build-native.yml` |

## Préparation du jeu

- Envoyer le projet complet dans un ZIP, avec ses scènes, scripts, images, sons et ressources.
- Pour Godot, utiliser Godot 4 et un projet Android exportable.
- Pour les jeux HTML5/Three.js, vérifier que les fichiers et dépendances nécessaires sont accessibles et que le projet fonctionne sur mobile.
- Le nom, l'identifiant du paquet, la version et l'icône sont réglés par APK Studio lors de la compilation.

## Exemple Three.js

Le dossier `exemples/threejs-ville/` contient un exemple de jeu Three.js avec une configuration OpenStreetMap facultative.
