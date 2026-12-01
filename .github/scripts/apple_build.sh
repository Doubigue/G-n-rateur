#!/usr/bin/env bash
# Compile un projet Apple (sans signature : IPA/app non signés).
# Usage : apple_build.sh LANG CIBLE(ios|macos) NOM ZIP SORTIE BUNDLE_ID
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"; . "$HERE/soft_common.sh"
LANG_ID="$1"; T="$2"; NAME="$3"; ZIP="$4"; OUT="$5"; BID="$6"
mkdir -p "$OUT"; OUT="$(cd "$OUT" && pwd)"
W="$(pwd)/work-src-$T"; rm -rf "$W"; mkdir -p "$W"; unzip_py "$ZIP" "$W"
cd_root() { R=$(find_root "$W" "$@") || die "Fichier du projet introuvable ($*) dans le ZIP."; cd "$R"; echo "Racine : $R"; }
# Empaquette une .app : IPA non signé pour iOS, ZIP pour macOS
pack_app() {
  local app="$1"; [ -d "$app" ] || die "Application introuvable : $app"
  if [ "$T" = ios ]; then
    rm -rf Payload; mkdir Payload; cp -R "$app" Payload/; zip -qry "$OUT/$NAME-$T-unsigned.ipa" Payload
  else (cd "$(dirname "$app")" && zip -qry "$OUT/$NAME-$T.zip" "$(basename "$app")"); fi
}
xcb() { # xcb [workspace|project] CHEMIN [SCHEME]
  local KIND="$1" P="$2" S="$3" DEST
  [ -n "$S" ] || S=$(xcodebuild -"$KIND" "$P" -list -json | python3 -c 'import sys,json;d=json.load(sys.stdin);d=d.get("workspace") or d.get("project");print(d["schemes"][0])')
  if [ "$T" = ios ]; then DEST='generic/platform=iOS'; SDK=iphoneos; else DEST='generic/platform=macOS'; SDK=macosx; fi
  xcodebuild -"$KIND" "$P" -scheme "$S" -configuration Release -sdk $SDK -destination "$DEST" -derivedDataPath build/dd \
    CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" PRODUCT_BUNDLE_IDENTIFIER="$BID" build
  APP=$(find build/dd/Build/Products -maxdepth 2 -name '*.app' | head -n1)
  pack_app "$APP"
}
xcode_any() {
  WS=$(find . -maxdepth 3 -name '*.xcworkspace' -not -path '*/xcodeproj/*' -not -path '*/Pods/*' | head -n1)
  if [ -n "$WS" ]; then xcb workspace "$WS"; return; fi
  PJ=$(find . -maxdepth 3 -name '*.xcodeproj' -not -path '*/Pods/*' | head -n1)
  [ -n "$PJ" ] || return 1
  xcb project "$PJ"
}
case "$LANG_ID" in
swift|objc)
  cd_root '*.xcodeproj' '*.xcworkspace' Package.swift
  if ! xcode_any; then
    [ "$T" = macos ] || die "Package.swift seul : une app iOS exige un projet .xcodeproj."
    swift build -c release; find .build/release -maxdepth 1 -type f -perm -111 | while read -r f; do cp "$f" "$OUT/"; done
  fi ;;
flutter)
  cd_root pubspec.yaml
  [ -d "$T" ] || flutter create --platforms=$T .
  flutter pub get
  if [ "$T" = ios ]; then flutter build ios --release --no-codesign; pack_app build/ios/iphoneos/Runner.app
  else flutter build macos --release; pack_app "$(find build/macos/Build/Products/Release -maxdepth 1 -name '*.app' | head -n1)"; fi ;;
reactnative)
  [ "$T" = ios ] || die "React Native : seule la cible iOS est prise en charge."
  cd_root package.json
  npm install --no-audit --no-fund
  if grep -q '"expo"' package.json; then npx expo prebuild --platform ios --no-install; fi
  [ -d ios ] || die "Dossier ios/ introuvable (projet React Native nu requis ou Expo)."
  (cd ios && { [ -f Podfile ] && pod install; true; })
  cd ios; xcode_any ;;
kmp)
  cd_root settings.gradle.kts settings.gradle
  X=$(find . -maxdepth 3 -name '*.xcodeproj' | head -n1); [ -n "$X" ] || die "Aucun .xcodeproj (iosApp) dans le projet Kotlin Multiplatform."
  cd "$(dirname "$X")"; xcode_any ;;
maui)
  cd_root '*.csproj'
  dotnet workload install maui
  P=$(find . -name '*.csproj' | head -n1)
  if [ "$T" = ios ]; then
    dotnet build "$P" -f net8.0-ios -c Release -p:RuntimeIdentifier=ios-arm64 -p:EnableCodeSigning=false -p:CodesignRequireProvisioningProfile=false
    pack_app "$(find . -path '*net8.0-ios*' -name '*.app' | head -n1)"
  else
    dotnet build "$P" -f net8.0-maccatalyst -c Release
    pack_app "$(find . -path '*maccatalyst*' -name '*.app' | head -n1)"
  fi ;;
capacitor)
  [ "$T" = ios ] || die "Capacitor : seule la cible iOS est prise en charge."
  if R=$(find_root "$W" package.json 2>/dev/null); then cd "$R"; else cd_root index.html; fi
  [ -f package.json ] || echo '{"name":"app","version":"1.0.0","private":true}' > package.json
  npm install --no-audit --no-fund
  npm i @capacitor/core @capacitor/cli @capacitor/ios --no-audit --no-fund
  if grep -q '"build"' package.json; then npm run build; WEB=$( [ -d dist ] && echo dist || echo build ); else mkdir -p www; find . -maxdepth 1 -type f \( -name '*.html' -o -name '*.js' -o -name '*.css' \) -exec cp {} www/ \; ; for d in assets img images css js; do [ -d $d ] && cp -R $d www/ || true; done; WEB=www; fi
  [ -f capacitor.config.json ] || [ -f capacitor.config.ts ] || npx cap init "$NAME" "$BID" --web-dir "$WEB"
  npx cap add ios
  npx cap sync ios
  cd ios/App; xcb project App.xcodeproj App ;;
godot)
  cd_root project.godot
  [ -n "$(command -v godot)" ] || die "Godot non installé sur le runner."
  [ "$T" = ios ] && PR=iOS EXT=.ipa || { PR=macOS; EXT=.zip; }
  [ -f export_presets.cfg ] || printf '[preset.0]\n\nname="%s"\nplatform="%s"\nrunnable=true\nexport_filter="all_resources"\ninclude_filter=""\nexclude_filter=""\nexport_path=""\n\n[preset.0.options]\napplication/bundle_identifier="%s"\n' "$PR" "$PR" "$BID" > export_presets.cfg
  godot --headless --path . --import || true
  godot --headless --path . --export-release "$PR" "$OUT/$NAME-$T$EXT" ;;
python)
  cd_root pyproject.toml
  pip install briefcase
  if [ "$T" = macos ]; then briefcase create macOS && briefcase build macOS && briefcase package macOS --adhoc-sign; cp -R dist/. "$OUT/"
  else briefcase create iOS && briefcase build iOS; pack_app "$(find . -path '*iOS*' -name '*.app' | head -n1)"; fi ;;
*) die "Langage Apple non pris en charge : $LANG_ID" ;;
esac
echo "Build $LANG_ID/$T terminé."
