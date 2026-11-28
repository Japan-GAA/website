#!/usr/bin/env bash
# Sport page: a sentence each on handball and rounders, after the hurling video.
# Rewords the English if the earlier handball-rounders.sh was already run.
set -euo pipefail
[ -f astro.config.mjs ] || { echo "Run this from ~/website"; exit 1; }

python3 - <<'PY'
import pathlib, re, sys
fails = []
OLD_EN = '<p>The GAA also looks after <strong>handball</strong>, where players hit a small ball against a wall with their hand, a bit like squash without a racket. <strong>Rounders</strong> is a bat-and-ball game similar to baseball.</p>'
paras = {
    "src/pages/gaelic-football.astro":
        "<p><strong>Handball</strong> and <strong>rounders</strong> are Gaelic games too. In handball, players hit a small ball against a wall with their hand, a bit like squash without a racket. Rounders is a bat-and-ball game similar to baseball.</p>",
    "src/pages/ja/gaelic-football.astro":
        "<p>また、GAAは<strong>ゲーリック・ハンドボール</strong>と<strong>ラウンダーズ</strong>も統括しています。ゲーリック・ハンドボールは小さなボールを手で壁に打ち合う、ラケットを使わないスカッシュのような競技です。ラウンダーズは野球に似たバットとボールの競技です。</p>",
}
for path, para in paras.items():
    p = pathlib.Path(path); s = p.read_text()
    if para in s:
        print(f"  skip {path}: already there"); continue
    if OLD_EN in s:
        p.write_text(s.replace(OLD_EN, para)); print(f"  ok   {path} (reworded)"); continue
    m = re.search(r'^([ \t]*)<Video id="I1Vw66Zs0dQ"[^\n]*$', s, re.M)
    if not m:
        fails.append(f"{path}: hurling video line not found"); continue
    s = s[:m.end()] + "\n" + m.group(1) + para + s[m.end():]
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
