#!/bin/bash
# MP3 Gator installer for Mac.
# Usage: curl -fsSL <site>/install.sh | bash -s <site>
set -e
SITE="${1:-${MP3GATOR_SITE:-}}"
[ -n "$SITE" ] || { echo "Usage: curl -fsSL <site>/install.sh | bash -s <site>"; exit 1; }
SITE="${SITE%/}"
green() { printf "\n  \033[32m%s\033[0m\n" "$1"; }

green "MP3 Gator setup"

DEST=/Applications
[ -w "$DEST" ] || { DEST="$HOME/Applications"; mkdir -p "$DEST"; }

TMP=$(mktemp -d)
trap 'hdiutil detach "$TMP/mnt" -quiet >/dev/null 2>&1 || true; rm -rf "$TMP"' EXIT

green "Downloading MP3 Gator (about 50 MB)..."
curl -fL --progress-bar "$SITE/downloads/MP3%20Gator%20for%20Mac.dmg" -o "$TMP/gator.dmg"

# Close a running copy so it can be replaced
CODE=$(curl -s -m 3 -o /dev/null -w '%{http_code}' -X POST http://127.0.0.1:8420/api/quit 2>/dev/null || true)
if [ "$CODE" = 409 ]; then echo "  MP3 Gator is burning a CD. Run this again when it's done."; exit 1; fi
for _ in $(seq 20); do curl -s -m 1 http://127.0.0.1:8420/api/hello >/dev/null 2>&1 || break; sleep 0.5; done   # it saves your lists first
pkill -f "MP3 Gator.app/Contents/MacOS/MP3 Gator" 2>/dev/null || true

green "Installing into $DEST..."
mkdir "$TMP/mnt"
hdiutil attach "$TMP/gator.dmg" -nobrowse -readonly -mountpoint "$TMP/mnt" -quiet
rm -rf "$DEST/MP3 Gator.app"
ditto "$TMP/mnt/MP3 Gator.app" "$DEST/MP3 Gator.app"
hdiutil detach "$TMP/mnt" -quiet
xattr -dr com.apple.quarantine "$DEST/MP3 Gator.app" 2>/dev/null || true

green "Done! Opening MP3 Gator..."
open "$DEST/MP3 Gator.app"
echo "  Your songs and settings were kept. You can close this window."
echo
