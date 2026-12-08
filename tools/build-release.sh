#!/usr/bin/env bash
# Build the Die Lage release assets from the committed tree.
#
#   dist/die-lage-<version>.plasmoid   Plasma package for the KDE Store
#   dist/die-lage-v<version>.zip       full installer (helper, systemd units)
#   dist/die-lage-latest.zip           byte-identical alias of the full ZIP
#
# Both ZIPs unpack into a single die-lage-latest/ folder, which is what the
# README and the widget's setup instructions tell users to "cd" into.
# The assets are built with "git archive" from HEAD, so they contain exactly
# what is committed, with reproducible timestamps. A dirty working tree is
# refused. Afterwards the release checks run from the unpacked full ZIP.

set -euo pipefail
ROOT="$(cd -- "$(dirname -- "$0")/.." && pwd)"
cd -- "$ROOT"

command -v git >/dev/null || { echo "git fehlt" >&2; exit 1; }
command -v unzip >/dev/null || { echo "unzip fehlt" >&2; exit 1; }

if [ -n "$(git status --porcelain --untracked-files=normal)" ]; then
    echo "Arbeitskopie ist nicht sauber. Erst committen, dann bauen:" >&2
    git status --short >&2
    exit 1
fi

VERSION="$(python3 -c 'import json; print(json.load(open("files/plasmoid/metadata.json", encoding="utf-8"))["KPlugin"]["Version"])')"
case "$VERSION" in
    [0-9]*.[0-9]*.[0-9]*) ;;
    *) echo "Ungültige Version in metadata.json: $VERSION" >&2; exit 1 ;;
esac

DIST="$ROOT/dist"
PLASMOID="$DIST/die-lage-${VERSION}.plasmoid"
FULL="$DIST/die-lage-v${VERSION}.zip"
LATEST="$DIST/die-lage-latest.zip"
mkdir -p "$DIST"
rm -f -- "$PLASMOID" "$FULL" "$LATEST"

git archive --format=zip --prefix=die-lage-latest/ -o "$FULL" HEAD
cp -- "$FULL" "$LATEST"
git archive --format=zip -o "$PLASMOID" HEAD:files/plasmoid

# ---- Layout checks -----------------------------------------------------------
cmp -s "$FULL" "$LATEST" || { echo "die-lage-latest.zip weicht ab" >&2; exit 1; }
if unzip -Z1 "$FULL" | grep -v '^die-lage-latest/' | grep -q .; then
    echo "Full ZIP enthält Einträge außerhalb von die-lage-latest/" >&2
    exit 1
fi
for f in install.sh uninstall.sh "release-checks-v${VERSION}.sh" files/plasmoid/metadata.json; do
    unzip -Z1 "$FULL" | grep -qx "die-lage-latest/$f" || { echo "Full ZIP: $f fehlt" >&2; exit 1; }
done
unzip -Z1 "$PLASMOID" | grep -qx 'metadata.json' || { echo "Plasmoid: metadata.json nicht im Wurzelverzeichnis" >&2; exit 1; }
unzip -Z1 "$PLASMOID" | grep -qx 'contents/ui/main.qml' || { echo "Plasmoid: contents/ui/main.qml fehlt" >&2; exit 1; }
unzip -p "$PLASMOID" metadata.json | grep -q "\"Version\": \"${VERSION}\"" || { echo "Plasmoid: falsche Version" >&2; exit 1; }

# ---- Release checks from the unpacked full ZIP ---------------------------------
CHECK_DIR="$(mktemp -d)"
trap 'rm -rf -- "$CHECK_DIR"' EXIT
unzip -q "$FULL" -d "$CHECK_DIR"
[ -x "$CHECK_DIR/die-lage-latest/install.sh" ] || { echo "install.sh im ZIP nicht ausführbar" >&2; exit 1; }
( cd -- "$CHECK_DIR/die-lage-latest" && "./release-checks-v${VERSION}.sh" )

echo
sha256sum "$PLASMOID" "$FULL" "$LATEST"
echo "Release-Dateien für v${VERSION} liegen in $DIST"
