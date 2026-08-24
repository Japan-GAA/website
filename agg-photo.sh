#!/usr/bin/env bash
# Convert a dropped-in photo and point the history pages at it.
#   bash agg-photo.sh <file>
set -euo pipefail
[ -f astro.config.mjs ] || { echo "Run this from ~/website"; exit 1; }

if [ $# -eq 0 ]; then
  echo "Usage: bash agg-photo.sh <file>"
  echo
  echo "Loose image files here:"
  ls -1 *.jpg *.jpeg *.JPG *.png *.webp 2>/dev/null | sed 's/^/  /' || echo "  (none)"
  exit 1
fi
command -v magick >/dev/null || { echo "ImageMagick missing"; exit 1; }
[ -f "$1" ] || { echo "Can't find: $1"; exit 1; }

mkdir -p public/photos archive/originals
magick "$1" -resize 1600x -quality 82 public/photos/agg-2025.webp
ls -lh public/photos/agg-2025.webp
mv "$1" "archive/originals/agg-2025.${1##*.}"

python3 - <<'PY'
import pathlib
JOBS = [
 ("src/pages/history.astro",
  '    <Photo src="/photos/agg-2025.webp" alt="The Japan squad at the Asian Gaelic Games in Bangkok, 2025" caption="Japan at the Asian Gaelic Games in Bangkok, 2025." wide />\n'),
 ("src/pages/ja/history.astro",
  '    <Photo src="/photos/agg-2025.webp" alt="2025年、バンコクで開催されたアジアン・ゲーリック・ゲームズに出場したJapan GAA" caption="2025年、バンコクのアジアン・ゲーリック・ゲームズにて。" wide />\n'),
]
for path, tag in JOBS:
    p = pathlib.Path(path)
    if not p.exists(): print("!! missing", path); continue
    s = p.read_text()
    if "agg-2025.webp" in s:
        print("  --  ", path, "already set"); continue
    # replace the hero.webp version if the earlier script ran, else append
    if "hero.webp" in s:
        lines = [l for l in s.splitlines(keepends=True) if "hero.webp" not in l]
        s = "".join(lines)
    anchor = "  </div>\n</Base>"
    if anchor not in s:
        print("!! closing tags not found in", path); continue
    p.write_text(s.replace(anchor, "\n" + tag + anchor, 1))
    print("  ok  ", path)
PY

echo
npm run build 2>&1 | tail -4
