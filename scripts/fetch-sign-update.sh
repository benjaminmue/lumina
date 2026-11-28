#!/bin/bash
#
# Lädt Sparkles sign_update in der Version aus scripts/sparkle-tools.pin, prüft
# die Prüfsumme und gibt den Pfad des Programms auf stdout aus.
#
#   ./scripts/fetch-sign-update.sh <zielordner>
#
# Der Signier-Job hält den privaten Schlüssel und darf deshalb kein Programm aus
# dem Bau-Job übernehmen. Die Version muss zur Sparkle-Version in
# Package.resolved passen, sonst signiert ein anderes Werkzeug als das, mit dem
# die App gebaut wurde.
set -euo pipefail

cd "$(dirname "$0")/.."

DEST="${1:-}"
[[ -n "$DEST" ]] || { echo "Aufruf: $0 <zielordner>" >&2; exit 1; }

fail() {
    echo "::error::$1" >&2
    exit 1
}

pin() {
    awk -F= -v key="$1" '$1 == key { print $2 }' scripts/sparkle-tools.pin
}

VERSION="$(pin SPARKLE_VERSION)"
SHA256="$(pin SPARKLE_ZIP_SHA256)"
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "SPARKLE_VERSION in scripts/sparkle-tools.pin ungültig."
[[ "$SHA256" =~ ^[0-9a-f]{64}$ ]] || fail "SPARKLE_ZIP_SHA256 in scripts/sparkle-tools.pin ungültig."

RESOLVED="$(/usr/bin/python3 -I -c '
import json, sys
pins = json.load(open("Package.resolved"))["pins"]
print(next(p["state"]["version"] for p in pins if p["identity"] == "sparkle"))
')"
[[ "$RESOLVED" == "$VERSION" ]] \
    || fail "Package.resolved nutzt Sparkle $RESOLVED, scripts/sparkle-tools.pin $VERSION. Pin anheben (Kommentar in der Datei)."

mkdir -p "$DEST"
ZIP="$DEST/sparkle-$VERSION.zip"
curl -sSfL --retry 3 -o "$ZIP" \
    "https://github.com/sparkle-project/Sparkle/releases/download/$VERSION/Sparkle-for-Swift-Package-Manager.zip"

# Ein ersetztes Release-Asset muss hier scheitern, bevor es den Schlüssel sieht.
echo "$SHA256  $ZIP" | shasum -a 256 -c - >&2

unzip -q -o "$ZIP" bin/sign_update -d "$DEST"
rm -f "$ZIP"
chmod +x "$DEST/bin/sign_update"
echo "$DEST/bin/sign_update"
