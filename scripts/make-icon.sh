#!/bin/bash
# Rebuilds the app icon, assets/AppIcon.icns. Run this only when the artwork changes.
# The generated .icns is checked in, and scripts/build-app.sh only copies it.
#
#   scripts/make-icon.sh
#
# scripts/make-icon.swift draws the 1024×1024 master image, sips scales it to each size, and
# iconutil packs the .icns. The Mac App Store requires an .icns with 512pt @1x and @2x images.
set -euo pipefail
cd "$(dirname "$0")/.."

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
SET="$WORK/AppIcon.iconset"
mkdir -p "$SET" assets

swift scripts/make-icon.swift "$WORK/icon-1024.png"
for size in 16 32 128 256 512; do
  sips -z "$size" "$size" "$WORK/icon-1024.png" --out "$SET/icon_${size}x${size}.png" >/dev/null
  double=$((size * 2))
  sips -z "$double" "$double" "$WORK/icon-1024.png" --out "$SET/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns "$SET" -o assets/AppIcon.icns
cp "$WORK/icon-1024.png" assets/AppIcon-1024.png
echo "Done: assets/AppIcon.icns, assets/AppIcon-1024.png"
