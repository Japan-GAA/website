#!/usr/bin/env bash
set -euo pipefail
[ -f astro.config.mjs ] || { echo "Run this from ~/website"; exit 1; }

python3 - <<'PY'
import pathlib, re
fails = []

def sub(path, pattern, new, label, flags=re.S):
    p = pathlib.Path(path)
    if not p.exists(): fails.append(f"{path} missing"); return
    s = p.read_text()
    s2, n = re.subn(pattern, lambda m: new, s, count=1, flags=flags)
    if n == 0: fails.append(f"{path}: {label}")
    else: p.write_text(s2); print(f"  ok   {path}: {label}")

# 1 — sporting backgrounds
sub("src/pages/gaelic-football.astro",
    r"our members\s+have come from a wide range of sporting backgrounds, including none at all\.",
    "our members have come from a wide range of sporting backgrounds, including\n      plenty with no sporting background at all.", "backgrounds")

# 2 — a mix of
sub("src/pages/index.astro", r"a mix between soccer, rugby and basketball",
    "a mix of soccer, rugby and basketball", "mix of")

# 3 — join panel
sub("src/pages/index.astro",
    r'<h2>Join us</h2>\s*<p>.*?</p>',
'''<h2>Join us</h2>
      <p>
        Whether you're passing through for a month or staying for years, you're
        welcome. We're a passionate, determined and supportive bunch, and we'd be
        glad to see you at a session.
      </p>''', "join panel")

# 4 — Discounts heading
sub("src/pages/jerseys.astro", r"<h2>Prices</h2>", "<h2>Discounts</h2>", "Discounts (en)")
sub("src/pages/ja/jerseys.astro", r"<h2>価格</h2>", "<h2>割引</h2>", "割引 (ja)")

# 5 — scoreline notation
sub("src/pages/gaelic-football.astro",
    r"<p>Scores are written as two numbers.*?</p>",
'''<p>Scores are written as two numbers: goals first, then points. So <strong>1-08</strong> means one goal and eight points, which is eleven in total. A team on 0-15 beats a team on 2-08, because that's 15 points against 14. Two-pointers count as two in the points column.</p>''',
    "scoreline (en)")

sub("src/pages/ja/gaelic-football.astro",
    r"<p>スコアは「ゴール数－ポイント数」.*?</p>",
'''<p>スコアは「ゴール数-ポイント数」で表記します。たとえば <strong>1-08</strong> は1ゴールと8ポイントで、合計11点です。0-15 のチームは 2-08 のチームに勝ちます（15点対14点のため）。2点シュートはポイント欄に2として数えます。</p>''',
    "scoreline (ja)")

if fails:
    print("\nNOT APPLIED:")
    for f in fails: print("  !!", f)
PY

echo
echo "Any en dashes left in scorelines:"
grep -rn "[0-9]–[0-9]" src/pages || echo "  none"
echo
npm run build 2>&1 | tail -4
