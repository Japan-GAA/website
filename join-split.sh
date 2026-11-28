#!/usr/bin/env bash
# Home page: "Join us" becomes two columns, with "Outside Tokyo?" on the right.
# Removes the one-line version (join-line.sh) and the team page section
# (outside-tokyo.sh) if either was applied. Safe to run whether or not they were.
set -euo pipefail
[ -f astro.config.mjs ] || { echo "Run this from ~/website"; exit 1; }

python3 - <<'PY'
import pathlib, re, sys
fails = []

OUTSIDE = {
    "en": [
        "<h2>Outside Tokyo?</h2>",
        "<p>We're based in Tokyo, but we'd love to see people from all over Japan. Come along to a training session, join us at the Japan GAA Sports Day in spring, or travel with us to one of our international tournaments. If you'd like to get something started where you live, we're happy to help with advice and coaching ideas.</p>",
        '<p>Visiting Tokyo? Tourists and short-term visitors are always welcome at training and events too. Get in touch at <a href="mailto:japangaa@gmail.com">japangaa@gmail.com</a>.</p>',
    ],
    "ja": [
        "<h2>東京以外にお住まいの方へ</h2>",
        "<p>Japan GAAは東京を拠点にしていますが、日本各地からの参加を歓迎しています。練習への参加はもちろん、毎年春に開催するJapan GAAスポーツデーや、海外大会への参加もお待ちしています。お住まいの地域で活動を始めてみたい方には、アドバイスや練習内容の提案などでサポートします。</p>",
        '<p>旅行や短期滞在で東京にいらっしゃる方も、練習やイベントにぜひお気軽にご参加ください。お問い合わせは <a href="mailto:japangaa@gmail.com">japangaa@gmail.com</a> までどうぞ。</p>',
    ],
}
ONE_LINERS = [
    "<p>Not in Tokyo, or just visiting? You're welcome to join us too.</p>",
    "<p>東京以外にお住まいの方や、旅行中の方も大歓迎です。</p>",
]

def drop_lines(s, lines):
    for l in lines:
        s = re.sub(r'^[ \t]*' + re.escape(l) + r'\n', "", s, flags=re.M)
    return s

# ---- 1. take the section off the team pages, if it's there -----------------
for path, lang in [("src/pages/team.astro", "en"), ("src/pages/ja/team.astro", "ja")]:
    p = pathlib.Path(path)
    if not p.exists(): continue
    s = p.read_text()
    if OUTSIDE[lang][0] in s:
        s = drop_lines(s, OUTSIDE[lang])
        s = re.sub(r'\n[ \t]*\n([ \t]*\n)+', "\n\n", s)   # tidy doubled blank lines
        p.write_text(s); print(f"  ok   {path} (section removed)")

# ---- 2. home pages: two-column Join us ----------------------------------
for path, lang in [("src/pages/index.astro", "en"), ("src/pages/ja/index.astro", "ja")]:
    p = pathlib.Path(path); s = drop_lines(p.read_text(), ONE_LINERS)
    if OUTSIDE[lang][0] in s:
        p.write_text(s); print(f"  skip {path}: already two columns"); continue
    sec = re.search(r'<section class="panel panel--join">.*?</section>', s, re.S)
    if not sec:
        fails.append(f"{path}: Join us section not found"); continue
    block = sec.group(0)
    m = re.search(r'^([ \t]*)<div class="wrap">\n(.*)\n([ \t]*)</div>\n([ \t]*)</section>$', block, re.S | re.M)
    if not m:
        fails.append(f"{path}: Join us layout not as expected"); continue
    ind, inner = m.group(1), m.group(2)
    inner = "\n".join(("  " + l if l.strip() else l) for l in inner.split("\n"))
    col = ind + "  "
    right = "\n".join(col + "  " + l for l in OUTSIDE[lang])
    new = (block[:m.start()] +
           f'{ind}<div class="wrap split">\n'
           f'{col}<div>\n{inner}\n{col}</div>\n'
           f'{col}<div>\n{right}\n{col}</div>\n'
           f'{ind}</div>\n{m.group(4)}</section>')
    s = s[:sec.start()] + new + s[sec.end():]
    p.write_text(s); print(f"  ok   {path}")

# ---- 3. readable email link on the dark panel ---------------------------
css = pathlib.Path("src/styles/global.css"); c = css.read_text()
rule = ".panel--join a:not(.cta) { color: var(--chalk); text-decoration: underline; }"
if rule not in c:
    css.write_text(c.rstrip("\n") + "\n\n/* links inside the dark Join us panel */\n" + rule + "\n")
    print("  ok   global.css")

print()
if fails:
    print("NOT APPLIED:")
    for f in fails: print("  !!", f)
    sys.exit(1)
print("All edits applied.")
PY

echo
npm run build 2>&1 | tail -3
