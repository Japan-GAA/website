#!/usr/bin/env bash
# Training page: mention the drink machine, and footwear suitable for artificial grass.
set -euo pipefail
[ -f astro.config.mjs ] || { echo "Run this from ~/website"; exit 1; }

python3 - <<'PY'
import pathlib, sys
fails = []
edits = {
    "src/pages/training.astro": [
        ("<li>Something to drink. Water is available if you have a bottle</li>",
         "<li>Something to drink. Water is available if you have a bottle, and there is a drink machine in the park</li>"),
        ("<li>Football boots, or trainers</li>",
         "<li>Football boots or trainers suitable for artificial grass</li>"),
    ],
    "src/pages/ja/training.astro": [
        ("<li>飲み物（ボトルをお持ちいただければ、水はこちらにあります）</li>",
         "<li>飲み物（ボトルをお持ちいただければ、水はこちらにあります。公園内に自動販売機もあります）</li>"),
        ("<li>サッカーシューズ、または運動靴</li>",
         "<li>サッカーシューズまたは運動靴（人工芝に適したもの）</li>"),
    ],
}
for path, pairs in edits.items():
    p = pathlib.Path(path); s = p.read_text(); changed = 0
    for old, new in pairs:
        if new in s:
            print(f"  skip {path}: already updated"); continue
        if old not in s:
            fails.append(f"{path}: could not find  {old}"); continue
        s = s.replace(old, new, 1); changed += 1
    if changed:
        p.write_text(s); print(f"  ok   {path} ({changed} change{'s' if changed > 1 else ''})")

print()
if fails:
    print("NOT APPLIED:")
    for f in fails: print("  !!", f)
    sys.exit(1)
print("All edits applied.")
PY

echo
npm run build 2>&1 | tail -3
