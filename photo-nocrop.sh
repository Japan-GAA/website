#!/usr/bin/env bash
set -euo pipefail
[ -f astro.config.mjs ] || { echo "Run this from ~/website"; exit 1; }

cat >> src/styles/global.css <<'EOF'

/* Show feature photos whole. Cropping to a fixed shape cut the tops off
   backdrops and banners, which are often the point of the picture. */
.prose .photo--wide { width: auto; max-width: min(44rem, calc(100vw - 2 * var(--gutter))); }
.prose .photo--wide img {
  aspect-ratio: auto;
  object-fit: contain;
  width: auto;
  max-width: 100%;
  max-height: 60vh;
  margin-inline: auto;
}
EOF

echo "  ok   feature photos uncropped, capped at 60vh"
echo
npm run build 2>&1 | tail -4
