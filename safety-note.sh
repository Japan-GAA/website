#!/usr/bin/env bash
# Training page: contact/injury note with a health insurance recommendation,
# placed under the "What to bring" list on both languages.
set -euo pipefail
[ -f astro.config.mjs ] || { echo "Run this from ~/website"; exit 1; }

python3 - <<'PY'
import pathlib, re, sys
fails = []
notes = {
    "src/pages/training.astro":
        '<p class="muted">Gaelic football is a fast game with some physical contact, so injuries can happen, much as in soccer. Please make sure you have suitable health insurance.</p>',
    "src/pages/ja/training.astro":
        '<p class="muted">ゲーリックフットボールはスピードがあり、体の接触もあるスポーツです。サッカーと同様にけがの可能性がありますので、各自で適切な健康保険への加入をお願いします。</p>',
}
for path, note in notes.items():
    p = pathlib.Path(path); s = p.read_text()
    if note in s:
        print(f"  skip {path}: already there"); continue
    m = re.search(r'<ul class="bring">.*?</ul>', s, re.S)
    if not m:
        fails.append(f"{path}: 'What to bring' list not found"); continue
    line_start = s.rfind("\n", 0, m.start()) + 1
    indent = s[line_start:m.start()]
    s = s[:m.end()] + "\n" + indent + note + s[m.end():]
    p.write_text(s); print(f"  ok   {path}")

print()
if fails:
    print("NOT APPLIED:")
    for f in fails: print("  !!", f)
    sys.exit(1)
print("All edits applied.")
PY

echo
npm run build 2>&1 | tail -3
