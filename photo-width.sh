#!/usr/bin/env bash
set -euo pipefail
[ -f astro.config.mjs ] || { echo "Run this from ~/website"; exit 1; }

cat >> src/styles/global.css <<'EOF'

/* Feature photos break out past the text, but not to the full container.
   56rem against a 42rem measure: clearly a break, not a takeover. */
.prose .photo--wide { width: min(56rem, calc(100vw - 2 * var(--gutter))); }
.prose .photo--wide img { aspect-ratio: 3 / 2; }
EOF

echo "  ok   feature photos now 56rem at 3:2"
echo
npm run build 2>&1 | tail -4
