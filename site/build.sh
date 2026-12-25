#!/bin/bash
# Assembles the website (site/ + icon + screenshots as WebP) in the given folder, for GitHub Pages or to look at it
# before publishing:   bash site/build.sh build/site && open build/site/index.html
# Needs cwebp (brew install webp).
set -euo pipefail
out="${1:?usage: build.sh OUTPUT_FOLDER}"
repo="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$out/media"
cp "$repo/site/index.html" "$repo/site/style.css" "$out/"
cp "$repo/docs/icon.png" "$out/media/"
for look in light dark; do
    cwebp -quiet -q 86 -alpha_q 100 "$repo/screenshots/$look/screenshot.png" -o "$out/media/app-$look.webp"
done
touch "$out/.nojekyll"   # plain files: no Jekyll processing
