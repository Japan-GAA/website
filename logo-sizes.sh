#!/usr/bin/env bash
# Footer: give the GGDF and ACB logos the same height.
set -euo pipefail
[ -f astro.config.mjs ] || { echo "Run this from ~/website"; exit 1; }

python3 - <<'PY'
import pathlib, re, sys
css = pathlib.Path("src/styles/global.css"); c = css.read_text()
marker = "/* partner logos side by side */"
block = marker + """
.foot__partner {
  display: flex; justify-content: center; align-items: center;
  gap: 3rem; flex-wrap: wrap;
}
.foot__partner img { margin-inline: 0; width: auto; height: 5.5rem; max-width: none; }
.foot__acb { display: block; line-height: 0; }
@media (max-width: 40rem) {
  .foot__partner { gap: 2rem; }
  .foot__partner img { width: auto; height: 4rem; }
}
"""
if marker in c:
    c = c[:c.index(marker)].rstrip("\n") + "\n\n" + block   # replace the earlier block (it was last in the file)
else:
    c = c.rstrip("\n") + "\n\n" + block
css.write_text(c); print("  ok   global.css")
PY

echo
npm run build 2>&1 | tail -3
