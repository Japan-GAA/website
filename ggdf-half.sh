#!/usr/bin/env bash
set -euo pipefail
[ -f astro.config.mjs ] || { echo "Run this from ~/website"; exit 1; }

cat >> src/styles/global.css <<'EOF'

/* Partner logo at half size. Overrides the earlier .foot__partner img rule. */
.foot__partner img { width: min(11rem, 45%); }
EOF

echo "  ok   ggdf logo halved"
echo
npm run build 2>&1 | tail -4
