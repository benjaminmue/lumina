#!/bin/bash
#
# Ermittelt die Version eines Release-Laufs und gibt sie auf stdout aus.
#
#   INPUT_VERSION=1.3.0 REF_TYPE=branch ./scripts/release-version.sh
#   REF_TYPE=tag REF_NAME=v1.3.0 ./scripts/release-version.sh
#
# Bau- und Signier-Job rufen dasselbe Skript auf; der Signier-Job vergleicht das
# Ergebnis mit der Version, die ihm der Bau-Job übergibt, statt ihr zu glauben.
# Bei workflow_dispatch ist der Ref der Branch ("main"), nicht die Version.
set -euo pipefail

cd "$(dirname "$0")/.."

INPUT_VERSION="${INPUT_VERSION:-}"
REF_TYPE="${REF_TYPE:-}"
REF_NAME="${REF_NAME:-}"

fail() {
    echo "::error::$1" >&2
    exit 1
}

if [[ "$REF_TYPE" == "tag" ]]; then
    VERSION="${REF_NAME#v}"
    if [[ -n "$INPUT_VERSION" && "$INPUT_VERSION" != "$VERSION" ]]; then
        fail "Die eingegebene Version passt nicht zum Tag $REF_NAME."
    fi
else
    VERSION="$INPUT_VERSION"
fi

[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "Keine gültige Version (erwartet 1.2.3)."

# Das DMG trägt die Version aus Info.plist im Namen; weicht sie ab, findet der
# Signierschritt seine Datei nicht oder signiert die falsche.
PLIST_VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' Resources/Info.plist)"
[[ "$VERSION" == "$PLIST_VERSION" ]] || fail "Version $VERSION, Info.plist sagt $PLIST_VERSION."

echo "$VERSION"
