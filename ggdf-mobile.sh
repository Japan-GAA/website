#!/usr/bin/env bash
set -euo pipefail
[ -f astro.config.mjs ] || { echo "Run this from ~/website"; exit 1; }

cat >> src/styles/global.css <<'EOF'

/* Partner logo, smaller again on phones. */
@media (max-width: 40rem) {
  .foot__partner img { width: 8rem; }
  .foot__partner { margin-top: 2rem; padding-top: 1.5rem; }
}
EOF

echo "  ok   8rem on screens under 40rem wide"
echo
npm run build 2>&1 | tail -4
