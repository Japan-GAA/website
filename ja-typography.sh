#!/usr/bin/env bash
set -euo pipefail
[ -f astro.config.mjs ] || { echo "Run this from ~/website"; exit 1; }

cat >> src/styles/global.css <<'EOF'

/* ---- Japanese typography ----
   Breaking inside a katakana word (ゲーリックフッ|トボール) is poor practice.
   keep-all holds words together; overflow-wrap allows a break only when a word
   genuinely cannot fit, so nothing ever overflows the screen.
   Headings are also set smaller, since Japanese needs more width per character
   than English at the same point size. */
html[lang="ja"] h1,
html[lang="ja"] h2,
html[lang="ja"] h3 {
  word-break: keep-all;
  overflow-wrap: anywhere;
  line-height: 1.25;
}
html[lang="ja"] h1 { font-size: clamp(1.875rem, 6vw, 3.5rem); }
html[lang="ja"] h2 { font-size: clamp(1.375rem, 3.4vw, 2rem); }
html[lang="ja"] p { word-break: normal; overflow-wrap: anywhere; }
EOF

echo "  ok   Japanese heading rules added"
echo
npm run build 2>&1 | tail -4
