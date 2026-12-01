#!/usr/bin/env bash
# Compile un projet logiciel pour une plateforme PC.
# Usage : desktop_build.sh LANG OS(windows|linux|macos) NOM ZIP SORTIE
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"; . "$HERE/soft_common.sh"
LANG_ID="$1"; OS="$2"; NAME="$3"; ZIP="$4"; OUT="$5"
mkdir -p "$OUT"; OUT="$(cd "$OUT" && pwd)"
W="$(pwd)/work-src"; rm -rf "$W"; mkdir -p "$W"; unzip_py "$ZIP" "$W"
EXE=""; [ "$OS" = windows ] && EXE=".exe"
case "$OS" in windows) RID=win-x64;; linux) RID=linux-x64;; macos) RID=osx-arm64;; esac
SK() { echo "$*" > "$OUT/IGNORE-$OS.txt"; echo "Ignoré : $*"; exit 0; }
cd_root() { R=$(find_root "$W" "$@") || die "Fichier du projet introuvable ($*) dans le ZIP."; cd "$R"; echo "Racine du projet : $R"; }
gr() { if [ -x ./gradlew ]; then chmod +x ./gradlew; ./gradlew "$@"; else gradle "$@"; fi; }

case "$LANG_ID" in
python|qt-python)
  cd_root main.py
  [ -f requirements.txt ] && pip install -r requirements.txt
  pip install pyinstaller
  pyinstaller --noconfirm --onefile --name "$NAME" main.py
  cp -R dist/. "$OUT/" ;;
csharp)
  cd_root '*.csproj' '*.sln'
  P=$(grep -l -E '<OutputType>(Win)?Exe' $(find . -name '*.csproj') 2>/dev/null | head -n1 || true)
  [ -n "$P" ] || P=$(find . -name '*.csproj' | head -n1)
  if [ "$OS" != windows ] && grep -q -E 'UseWPF|UseWindowsForms|net[0-9.]+-windows' "$P"; then SK "WPF/WinForms ne se compile que pour Windows."; fi
  dotnet publish "$P" -c Release -r "$RID" --self-contained true -o "$OUT" ;;
cpp)
  cd_root CMakeLists.txt Makefile
  if [ -f CMakeLists.txt ]; then
    cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
    cmake --build build --config Release
  else make; fi
  mkdir -p "$OUT/bin"
  find . \( -path ./build/CMakeFiles -o -path '*/CMakeFiles' \) -prune -o -type f \( -name '*.exe' -o -name '*.dll' -o -name '*.so' -o -name '*.dylib' -o \( -perm -111 -a ! -name '*.sh' -a ! -name '*.py' -a ! -name '*.cmake' \) \) -print 2>/dev/null \
    | grep -v -E '/(\.git|CMakeFiles|_deps)/' | head -n 60 | while read -r f; do cp "$f" "$OUT/bin/" || true; done
  [ -n "$(ls -A "$OUT/bin")" ] || die "Aucun exécutable produit." ;;
java)
  if R=$(find_root "$W" pom.xml 2>/dev/null) && [ ! -f "$R/build.gradle" ]; then
    cd "$R"; mvn -B -DskipTests package; cp target/*.jar "$OUT/"
  else
    cd_root build.gradle build.gradle.kts; gr build -x test; cp build/libs/*.jar "$OUT/" 2>/dev/null || true; cp -R build/distributions/. "$OUT/" 2>/dev/null || true
  fi
  [ -n "$(ls -A "$OUT")" ] || die "Aucun jar produit." ;;
kotlin)
  cd_root build.gradle.kts build.gradle
  gr packageDistributionForCurrentOS || gr build -x test
  cp -R build/compose/binaries/main/. "$OUT/" 2>/dev/null || true
  cp build/libs/*.jar "$OUT/" 2>/dev/null || true; cp -R build/distributions/. "$OUT/" 2>/dev/null || true
  [ -n "$(ls -A "$OUT")" ] || die "Aucun fichier produit." ;;
rust)
  cd_root Cargo.toml
  cargo build --release
  find target/release -maxdepth 1 -type f \( -name '*.exe' -o -name '*.dll' -o -perm -111 \) -not -name '*.d' | while read -r f; do cp "$f" "$OUT/"; done
  [ -n "$(ls -A "$OUT")" ] || die "Aucun binaire produit." ;;
go)
  cd_root go.mod
  go build -o "$OUT/$NAME$EXE" . ;;
electron)
  cd_root package.json
  npm install --no-audit --no-fund
  grep -q '"electron"' package.json || npm i -D electron --no-audit --no-fund
  grep -q '"electron-builder"' package.json || npm i -D electron-builder --no-audit --no-fund
  npx --yes electron-builder --dir --publish never
  cp -R dist/. "$OUT/"; rm -rf "$OUT/builder-debug.yml" ;;
tauri)
  R=$(find_root "$W" tauri.conf.json) || die "tauri.conf.json introuvable."
  cd "$(dirname "$R")"
  if [ "$OS" = linux ]; then sudo apt-get update && sudo apt-get install -y libwebkit2gtk-4.1-dev libappindicator3-dev librsvg2-dev patchelf libssl-dev; fi
  npm install --no-audit --no-fund
  npx tauri build
  cp -R src-tauri/target/release/bundle/. "$OUT/" ;;
flutter)
  cd_root pubspec.yaml
  [ "$OS" = macos ] && PL=macos || PL=$OS
  if [ "$OS" = linux ]; then sudo apt-get update && sudo apt-get install -y clang cmake ninja-build pkg-config libgtk-3-dev; fi
  flutter config --enable-$PL-desktop
  [ -d "$PL" ] || flutter create --platforms=$PL .
  flutter pub get
  flutter build $PL --release
  case "$OS" in
    linux) cp -R build/linux/*/release/bundle/. "$OUT/" ;;
    windows) cp -R build/windows/x64/runner/Release/. "$OUT/" ;;
    macos) cp -R build/macos/Build/Products/Release/*.app "$OUT/" ;;
  esac ;;
qt)
  if R=$(find_root "$W" CMakeLists.txt 2>/dev/null); then
    cd "$R"
    [ "$OS" = linux ] && sudo apt-get install -y libgl1-mesa-dev libxkbcommon-dev || true
    cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH="$QT_ROOT_DIR"
    cmake --build build --config Release
    mkdir -p "$OUT/bin"
    find build -type f \( -name '*.exe' -o \( -perm -111 -a ! -name '*.so*' -a ! -name '*.cmake' -a ! -name '*.sh' \) \) -not -path '*/CMakeFiles/*' | head -n 10 | while read -r f; do cp "$f" "$OUT/bin/"; done
    if [ "$OS" = windows ]; then for e in "$OUT"/bin/*.exe; do windeployqt "$e" || true; done; fi
    [ -n "$(ls -A "$OUT/bin")" ] || die "Aucun exécutable Qt produit."
  else exec bash "$0" python "$OS" "$NAME" "$ZIP" "$OUT"; fi ;;
godot)
  cd_root project.godot
  case "$OS" in windows) PR="Windows Desktop"; OE=".exe";; linux) PR="Linux"; OE=".x86_64";; macos) PR="macOS"; OE=".zip";; esac
  if [ ! -f export_presets.cfg ]; then
    printf '[preset.0]\n\nname="%s"\nplatform="%s"\nrunnable=true\nexport_filter="all_resources"\ninclude_filter=""\nexclude_filter=""\nexport_path=""\n\n[preset.0.options]\n' "$PR" "$PR" > export_presets.cfg
  fi
  godot --headless --path . --import || true
  godot --headless --path . --export-release "$PR" "$OUT/$NAME$OE" ;;
love)
  cd_root main.lua
  zip -qr "$OUT/$NAME.love" . -x '*.git*'
  if [ "$OS" = windows ]; then
    curl -fsSL -o love.zip https://github.com/love2d/love/releases/download/11.5/love-11.5-win64.zip
    python -m zipfile -e love.zip lovewin; L=$(find lovewin -maxdepth 2 -name love.exe | head -n1); D=$(dirname "$L")
    cat "$L" "$OUT/$NAME.love" > "$OUT/$NAME.exe"; cp "$D"/*.dll "$OUT/"; cp "$D"/license.txt "$OUT/" 2>/dev/null || true
  fi ;;
*) die "Langage inconnu : $LANG_ID" ;;
esac
echo "Build $LANG_ID/$OS terminé."
