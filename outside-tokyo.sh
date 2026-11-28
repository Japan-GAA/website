#!/usr/bin/env bash
# Meet the Team page: "Outside Tokyo?" section above the closing training button.
set -euo pipefail
[ -f astro.config.mjs ] || { echo "Run this from ~/website"; exit 1; }

python3 - <<'PY'
import pathlib, re, sys
fails = []
sections = {
    "src/pages/team.astro": [
        '<h2>Outside Tokyo?</h2>',
        '<p>We\'re based in Tokyo, but we\'d love to see people from all over Japan. Come along to a training session, join us at the Japan GAA Sports Day in spring, or travel with us to one of our international tournaments. If you\'d like to get something started where you live, we\'re happy to help with advice and coaching ideas.</p>',
        '<p>Visiting Tokyo? Tourists and short-term visitors are always welcome at training and events too. Get in touch at <a href="mailto:japangaa@gmail.com">japangaa@gmail.com</a>.</p>',
    ],
    "src/pages/ja/team.astro": [
        '<h2>東京以外にお住まいの方へ</h2>',
        '<p>Japan GAAは東京を拠点にしていますが、日本各地からの参加を歓迎しています。練習への参加はもちろん、毎年春に開催するJapan GAAスポーツデーや、海外大会への参加もお待ちしています。お住まいの地域で活動を始めてみたい方には、アドバイスや練習内容の提案などでサポートします。</p>',
        '<p>旅行や短期滞在で東京にいらっしゃる方も、練習やイベントにぜひお気軽にご参加ください。お問い合わせは <a href="mailto:japangaa@gmail.com">japangaa@gmail.com</a> までどうぞ。</p>',
    ],
}
for path, lines in sections.items():
    p = pathlib.Path(path)
    if not p.exists():
        fails.append(f"{path}: file not found"); continue
    s = p.read_text()
    if lines[0] in s:
        print(f"  skip {path}: already there"); continue
    ctas = list(re.finditer(r'^([ \t]*)<p><a class="cta"[^\n]*$', s, re.M))
    if not ctas:
        fails.append(f"{path}: closing 'Come to training' button not found"); continue
    m = ctas[-1]; indent = m.group(1)
    block = "".join(indent + l + "\n" for l in lines) + "\n"
    s = s[:m.start()] + block + s[m.start():]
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
