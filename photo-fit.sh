#!/usr/bin/env bash
set -euo pipefail
[ -f astro.config.mjs ] || { echo "Run this from ~/website"; exit 1; }

cat >> src/styles/global.css <<'EOF'

/* Feature photos sized to fit a windowed browser: narrower, and never taller
   than half the viewport, so the picture and the text are visible together. */
.prose .photo--wide { width: min(44rem, calc(100vw - 2 * var(--gutter))); }
.prose .photo--wide img {
  aspect-ratio: 3 / 2;
  max-height: 50vh;
  object-fit: cover;
}
EOF

echo "  ok   44rem wide, capped at half the viewport height"
echo
npm run build 2>&1 | tail -4
