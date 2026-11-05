#!/bin/zsh
# Installe NoteDroppy V5 dans /Applications.
# Ne touche jamais NoteDroppy V3, NoteDroppy V4, NoteDroppy.app ou Note Droopy.app.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
APP="$ROOT_DIR/outputs/NoteDroppy V5.app"
TARGET="/Applications/NoteDroppy V5.app"
SIGN_IDENTITY="${NOTEDROPPY_CODESIGN_IDENTITY:-NoteDroppy Local Code Signing}"

if ! security find-identity -v -p codesigning | grep -Fq "\"$SIGN_IDENTITY\""; then
  SIGN_IDENTITY="-"
fi

if [ ! -d "$APP" ]; then
  echo "Erreur : $APP absent. Lance d'abord ./scripts/build-notedroppy-v5.sh" >&2
  exit 1
fi

codesign --verify --deep --strict "$APP" || { echo "Erreur : signature invalide, installation refusee." >&2; exit 1; }

if [ -d "$TARGET" ]; then
  echo "$TARGET existe deja."
  printf "Remplacer ? [o/N] "
  read -r answer
  case "$answer" in
    o|O|oui|y|Y) ;;
    *) echo "Installation annulee." ; exit 0 ;;
  esac
  rm -rf "$TARGET"
fi

ditto --norsrc --noextattr "$APP" "$TARGET"
xattr -cr "$TARGET" 2>/dev/null || true
codesign --force --deep -s "$SIGN_IDENTITY" "$TARGET"
codesign --verify --deep --strict --verbose=2 "$TARGET"
echo "Installe : $TARGET"
echo "V3, V4 et les anciens bundles n'ont pas ete modifies."
