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

## Langages Logiciel (PC) et Apple

| Espace | Fichier de demande | Workflow | Plateformes |
|---|---|---|---|
| Logiciel | `desktop.json` | `build-desktop.yml` | Windows, Linux, macOS (un job par plateforme) |
| Apple | `apple.json` | `build-apple.yml` | iOS/iPadOS et macOS (runner macOS, fichiers non signés) |

Logiciel : Python, C#/.NET, C/C++, Java, Kotlin, Rust, Go, Electron, Tauri, Flutter, Qt, Godot, LÖVE. Apple : Swift/SwiftUI, Objective-C, Flutter, React Native/Expo, Kotlin Multiplatform*, .NET MAUI*, Capacitor, Godot*, Python (BeeWare)*. (*expérimental). Unity n'est pas branché (licence requise).

Les scripts `desktop_build.sh` et `apple_build.sh` (dans `.github/scripts/`) contiennent la logique par langage. Les résultats sont publiés dans des releases `soft-<id>` et `apple-<id>`. Les builds Apple ne sont pas signés ; pour l'App Store ou un appareil, il faudra ajouter un certificat et un profil de provisionnement en secrets GitHub.

### Interface Logiciel / Apple

Les espaces **Logiciel** et **Apple** utilisent le même formulaire, la même zone ZIP, le même écran de progression et la même console de compilation que **Android**. Le langage du projet est détecté automatiquement à partir du contenu du ZIP (liste « Langage » modifiable à la main), puis il suffit de choisir les plateformes cibles. Détection : `Cargo.toml` (Rust), `go.mod` (Go), `pubspec.yaml` (Flutter), `*.csproj` (C#), `CMakeLists.txt` (C++ ou Qt), `package.json` (Electron, React Native, Capacitor), `*.xcodeproj` (Swift / Objective-C), `project.godot`, `main.lua`, `main.py`, etc.

## Onglet Actions

L'onglet **Actions** de l'application reprend les exécutions GitHub Actions du dépôt configuré dans Réglages : liste filtrable (en cours, échecs, réussis), détail d'une exécution avec ses jobs et ses étapes, journal de chaque job (copiable, avec filtre « erreurs seulement »), et boutons **Relancer**, **Relancer les jobs échoués** et **Annuler**. La liste se met à jour toute seule tant qu'une exécution est en cours. Le jeton doit avoir le droit « Actions : lecture » (et « Actions : écriture » pour relancer ou annuler).

## Obfuscation du code (Android)

Dans le panneau « Autorisations » du formulaire Android, la case **Obfuscation du code** (cochée par défaut) active R8/ProGuard : le code est réduit et renommé, et les ressources inutilisées sont retirées, ce qui complique la rétro-ingénierie et diminue la taille de l'APK. L'application reste installée avec la même clé de signature que d'habitude (les mises à jour continuent de s'installer par-dessus l'ancienne version).

Décoche cette case si une compilation échoue à cause d'elle (bibliothèque tierce incompatible, par exemple) : l'application sera alors compilée normalement, sans obfuscation.
