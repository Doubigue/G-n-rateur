#!/usr/bin/env bash
# Fonctions communes aux builds Logiciel (PC) et Apple.
# find_root DOSSIER motif1 [motif2…] : dossier le moins profond contenant un des fichiers.
find_root() {
  local base="$1"; shift
  local args=() first=1 p
  for p in "$@"; do
    if [ $first = 1 ]; then first=0; else args+=(-o); fi
    args+=(-name "$p")
  done
  local f
  f=$(find "$base" -maxdepth 5 \( "${args[@]}" \) -not -path '*/node_modules/*' -not -path '*/.git/*' 2>/dev/null \
      | awk -F/ '{print NF" "$0}' | sort -n | head -n1 | cut -d' ' -f2-)
  [ -n "$f" ] || return 1
  dirname "$f"
}
unzip_py() { python -m zipfile -e "$1" "$2" 2>/dev/null || python3 -m zipfile -e "$1" "$2"; }
die() { echo "ERREUR : $*" >&2; exit 1; }
