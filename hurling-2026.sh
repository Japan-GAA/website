#!/usr/bin/env bash
# Sport page: replace "Hurling may be on the way" with the 2026 AGG hurling team.
set -euo pipefail
[ -f astro.config.mjs ] || { echo "Run this from ~/website"; exit 1; }

python3 - <<'PY'
import pathlib, re, sys
fails = []
edits = {
    "src/pages/gaelic-football.astro": (
        r"<p>(?:(?!</p>).)*Hurling may be on the way.*?</p>",
        "<p>Japan GAA plays Gaelic football, men's and ladies', and <strong>entered its first hurling team at the 2026 Asian Gaelic Games.</strong> If you'd like to try hurling, let us know.</p>",
    ),
    "src/pages/ja/gaelic-football.astro": (
        r"<p>(?:(?!</p>).)*ハーリングの立ち上げ.*?</p>",
        "<p>Japan GAAはゲーリックフットボール（男子・女子）に加え、<strong>2026年のアジア・ゲーリックゲームズで初めてハーリングチームを出場させました。</strong>ハーリングに挑戦してみたい方は、ぜひご連絡ください。</p>",
    ),
}
for path, (pattern, new) in edits.items():
    p = pathlib.Path(path); s = p.read_text()
    if new in s:
        print(f"  skip {path}: already updated"); continue
    s2, n = re.subn(pattern, new, s, count=1, flags=re.S)
    if not n:
        fails.append(f"{path}: hurling paragraph not found"); continue
    p.write_text(s2); print(f"  ok   {path}")

print()
if fails:
    print("NOT APPLIED:")
    for f in fails: print("  !!", f)
    sys.exit(1)
print("All edits applied.")
PY

echo
npm run build 2>&1 | tail -3
