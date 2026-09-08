#!/usr/bin/env bash
# /committee -> /team, with "Meet the Team" as the page title.
set -euo pipefail
[ -f astro.config.mjs ] || { echo "Run this from ~/website"; exit 1; }

git mv src/pages/committee.astro src/pages/team.astro 2>/dev/null || mv src/pages/committee.astro src/pages/team.astro
git mv src/pages/ja/committee.astro src/pages/ja/team.astro 2>/dev/null || mv src/pages/ja/committee.astro src/pages/ja/team.astro
echo "  ok   pages renamed"

python3 - <<'PY'
import pathlib, re

# ---- routes and nav labels ----------------------------------------------
p = pathlib.Path("src/consts.js"); s = p.read_text()
s = s.replace('en: "/committee",       ja: "/ja/committee",       labelEn: "The club",  labelJa: "クラブ"',
              'en: "/team",            ja: "/ja/team",            labelEn: "Meet the team", labelJa: "メンバー紹介"')
# fall back to a looser match if the spacing differs
if "/team" not in s:
    s = re.sub(r'en: "/committee",\s*ja: "/ja/committee",\s*labelEn: "[^"]*",\s*labelJa: "[^"]*"',
               'en: "/team", ja: "/ja/team", labelEn: "Meet the team", labelJa: "メンバー紹介"', s)
p.write_text(s)
print("  ok   consts.js" if "/team" in s else "  !!   consts.js not updated")

# ---- page titles ---------------------------------------------------------
p = pathlib.Path("src/pages/team.astro"); s = p.read_text()
s = s.replace('title="The Club — Japan GAA | Committee and Squads"',
              'title="Meet the Team — Japan GAA"')
s = s.replace("<h1>The club</h1>", "<h1>Meet the team</h1>")
s = s.replace('description="Meet the people behind Japan GAA',
              'description="The committee and players of Japan GAA')
p.write_text(s); print("  ok   team.astro")

p = pathlib.Path("src/pages/ja/team.astro"); s = p.read_text()
s = s.replace('title="クラブについて — Japan GAA 日本ゲーリック協会"',
              'title="メンバー紹介 — Japan GAA 日本ゲーリック協会"')
s = s.replace("<h1>クラブについて</h1>", "<h1>メンバー紹介</h1>")
p.write_text(s); print("  ok   ja/team.astro")

# ---- redirects: send /profiles straight to /team, no chained hop ---------
p = pathlib.Path("public/_redirects"); s = p.read_text()
s = s.replace("/profiles          /committee    301", "/profiles          /team         301")
if "/committee" not in s.split("\n")[-3:][0]:
    s = s.rstrip() + "\n/committee         /team         301\n/ja/committee      /ja/team      301\n"
p.write_text(s); print("  ok   _redirects")
print(s)
PY

echo
grep -rn "/committee" src/ || echo "  no stray /committee links in src/"
echo
npm run build 2>&1 | tail -4
