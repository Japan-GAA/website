#!/usr/bin/env bash
# Re-split every newsletter title from the original Squarespace export.
set -euo pipefail
[ -f astro.config.mjs ] || { echo "Run this from ~/website"; exit 1; }

python3 - <<'PY'
import pathlib, re, xml.etree.ElementTree as ET

NS = {"wp": "http://wordpress.org/export/1.2/"}
CJK = re.compile(r"[\u3040-\u30ff\u3400-\u9fff]")
# ASCII and full-width digits, plus the separators that belong with a date
CARRY = set("0123456789０１２３４５６７８９-–—/／. 　")

MONTHS = {m: i + 1 for i, m in enumerate(
    ["january","february","march","april","may","june","july",
     "august","september","october","november","december"])}

def split_title(t: str):
    m = CJK.search(t)
    if not m:
        return t.strip(), ""
    i = m.start()
    while i > 0 and t[i-1] in CARRY:
        i -= 1
    en = t[:i].strip(" 　:：/／–—-")
    ja = t[i:].strip(" 　/／")
    return (en or t.strip()), ja

def make_ja(en: str):
    """Build a Japanese title for posts that never had one."""
    yr = re.search(r"(20\d{2})", en)
    months = [MONTHS[w.lower()] for w in re.findall(r"[A-Za-z]+", en)
              if w.lower() in MONTHS]
    if not months:
        return ""
    span = f"{months[0]}月" if len(months) == 1 else f"{months[0]}〜{months[-1]}月"
    return (f"{yr.group(1)}年" if yr else "") + span + "のニュースレター"

xml = sorted(pathlib.Path("archive").glob("*.xml"))
if not xml:
    raise SystemExit("no XML in archive/ — can't re-derive titles")
root = ET.parse(xml[0]).getroot()

originals = {}
for it in root.findall("./channel/item"):
    if it.find("wp:post_type", NS) is None: continue
    if it.find("wp:post_type", NS).text != "post": continue
    slug = (it.find("wp:post_name", NS).text or "").strip()
    if slug: originals[slug] = (it.find("title").text or "").strip()

fixed = generated = 0
for p in sorted(pathlib.Path("src/content/news").glob("*.md")):
    orig = originals.get(p.stem)
    if not orig: 
        print(f"  ?? no original for {p.stem}"); continue
    en, ja = split_title(orig)
    en = en.replace("News letter", "Newsletter")
    en = re.sub(r"\s{2,}", " ", en).strip(" :：-")
    if not ja:
        ja = make_ja(en); generated += 1 if ja else 0

    s = p.read_text()
    esc = lambda x: x.replace("\\", "\\\\").replace('"', '\\"')
    s = re.sub(r'^title:.*$',   f'title: "{esc(en)}"',   s, count=1, flags=re.M)
    s = re.sub(r'^titleJa:.*$', f'titleJa: "{esc(ja)}"', s, count=1, flags=re.M)
    if "titleJa:" not in s:
        s = s.replace(f'title: "{esc(en)}"', f'title: "{esc(en)}"\ntitleJa: "{esc(ja)}"', 1)
    p.write_text(s); fixed += 1
    print(f'  {en}\n      {ja}')

print(f"\n{fixed} titles rewritten, {generated} Japanese titles generated")
PY

echo
npm run build 2>&1 | tail -4
