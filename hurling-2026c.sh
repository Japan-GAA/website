#!/usr/bin/env bash
# Sport page: hurling paragraph now mentions the 2026 AGG team.
# Works on the original wording or on the hurling-2026.sh version.
set -euo pipefail
[ -f astro.config.mjs ] || { echo "Run this from ~/website"; exit 1; }

python3 - <<'PY'
import pathlib, re, sys
fails = []
edits = {
    "src/pages/gaelic-football.astro": (
        r"<p[^>]*>(?:(?!</p>).)*?(?:Hurling\s+may\s+be\s+on\s+the\s+way|hurling\s+team\s+at\s+the\s+2026)(?:(?!</p>).)*</p>",
        "<p>Japan GAA plays Gaelic football, men's and ladies', and <strong>entered a hurling team at the 2026 Asian Gaelic Games.</strong> We're keen to keep it going, so if you'd like to try hurling, let us know.</p>",
    ),
    "src/pages/ja/gaelic-football.astro": (
        r"<p>(?:(?!</p>).)*(?:ハーリングの立ち上げ|ハーリングチームを出場させました).*?</p>",
        "<p>Japan GAAはゲーリックフットボール（男子・女子）に加え、<strong>2026年のアジア・ゲーリックゲームズにハーリングチームが出場しました。</strong>今後も活動を続けていく予定ですので、ハーリングに挑戦してみたい方は、ぜひご連絡ください。</p>",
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
