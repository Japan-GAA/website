#!/usr/bin/env bash
set -euo pipefail
[ -f astro.config.mjs ] || { echo "Run this from ~/website"; exit 1; }

cat >> src/styles/global.css <<'EOF'

/* Feature photos: wide, whole, no height cap. Nothing gets cropped and
   nothing is shrunk to fit the window — scrolling is fine. */
.prose .photo--wide { width: min(60rem, calc(100vw - 2 * var(--gutter))); }
.prose .photo--wide img {
  aspect-ratio: auto;
  object-fit: contain;
  width: 100%;
  height: auto;
  max-height: none;
}
EOF

echo "  ok   60rem wide, uncropped, no height limit"
echo
npm run build 2>&1 | tail -4
