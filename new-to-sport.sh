#!/usr/bin/env bash
set -euo pipefail
[ -f astro.config.mjs ] || { echo "Run this from ~/website"; exit 1; }

python3 - <<'PY'
import pathlib, re
fails = []

def swap(path, pattern, new, label):
    p = pathlib.Path(path)
    if not p.exists(): fails.append(f"{path} missing"); return
    s = p.read_text()
    s2, n = re.subn(pattern, lambda m: new.strip(), s, count=1, flags=re.S)
    if n == 0: fails.append(f"{path}: {label}")
    else: p.write_text(s2); print(f"  ok   {path}")

swap("src/pages/index.astro",
     r"<h2>New to the sport\?</h2>.*?</div>",
'''<h2>New to the sport?</h2>
        <p>
          Gaelic football has been played in Ireland for centuries and organised
          by the GAA since 1884. It is amateur at every level, right up to an
          All-Ireland final in front of 82,000 people, and plays like a fast mix
          of soccer, rugby and basketball.
        </p>
        <p><a href="/gaelic-football">How the game works →</a></p>
      </div>''', "new to the sport")

swap("src/pages/ja/index.astro",
     r"<h2>はじめての方へ</h2>.*?</div>",
'''<h2>はじめての方へ</h2>
        <p>ゲーリックフットボールはアイルランドで何世紀にもわたって親しまれてきた競技で、1884年からGAA（ゲーリック体育協会）が統括しています。8万人の観客が入る決勝戦でも選手は全員アマチュアです。サッカーとラグビー、バスケットボールを合わせたような、テンポの速い競技です。</p>
        <p><a href="/ja/gaelic-football">競技の内容を見る →</a></p>
      </div>''', "はじめての方へ")

if fails:
    print("\nNOT APPLIED:")
    for f in fails: print("  !!", f)
PY

echo
npm run build 2>&1 | tail -4
