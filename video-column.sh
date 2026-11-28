#!/usr/bin/env bash
# Puts the AGG Bangkok 2025 video in the right-hand column of both home pages,
# under the sport-page link (plays 0:45 to 3:45). Safe to run whether or not
# home-video.sh was run or undone.
# and teaches the Video component to accept start/end times.
set -euo pipefail
[ -f astro.config.mjs ] || { echo "Run this from ~/website"; exit 1; }

python3 - <<'PY'
import pathlib, re, sys
fails = []
VID = "3TIFTrn7vYs"

# ---- 1. Video component: optional start/end (in seconds) -------------------
p = pathlib.Path("src/components/Video.astro"); s = p.read_text()
if "data-start" in s:
    print("  skip Video.astro (start/end already supported)")
else:
    steps = [
        ('const { id, title = "Video", caption } = Astro.props;',
         'const { id, title = "Video", caption, start, end } = Astro.props;'),
        ('data-yt={id}',
         'data-yt={id} data-start={start} data-end={end}'),
        ('f.src = `https://www.youtube-nocookie.com/embed/${id}?autoplay=1&rel=0`;',
         'const params = new URLSearchParams({ autoplay: "1", rel: "0" });\n'
         '      const start = btn.getAttribute("data-start");\n'
         '      const end = btn.getAttribute("data-end");\n'
         '      if (start) params.set("start", start);\n'
         '      if (end) params.set("end", end);\n'
         '      f.src = `https://www.youtube-nocookie.com/embed/${id}?${params}`;'),
    ]
    ok = True
    for old, new in steps:
        if old not in s:
            fails.append(f"Video.astro: could not find  {old[:60]}")
            ok = False
        else:
            s = s.replace(old, new, 1)
    if ok:
        p.write_text(s); print("  ok   Video.astro")

# ---- 2. Home pages ---------------------------------------------------------
pages = [
    ("src/pages/index.astro", "../components/Video.astro",
     f'<Video id="{VID}" title="Japan GAA at the Asian Gaelic Games, Bangkok 2025" '
     f'caption="Japan GAA at the Asian Gaelic Games, Bangkok 2025." start={{45}} end={{225}} />'),
    ("src/pages/ja/index.astro", "../../components/Video.astro",
     f'<Video id="{VID}" title="2025年アジア・ゲーリックゲームズ（バンコク）でのJapan GAA" '
     f'caption="2025年アジア・ゲーリックゲームズ（バンコク）でのJapan GAA。" start={{45}} end={{225}} />'),
]

for path, imp, tag in pages:
    p = pathlib.Path(path); s = p.read_text()

    # remove the earlier full-width placement, if it's there
    s = re.sub(r'^[ \t]*<Video id="%s"[^\n]*\n' % VID, "", s, flags=re.M)

    # the panel holding Next sessions + New to the sport
    m = re.search(r'<section class="panel">(?:(?!</section>).)*?<Sessions.*?</section>', s, re.S)
    if not m:
        fails.append(f"{path}: panel with Sessions not found"); continue
    block = m.group(0)
    lines = [l for l in block.split("\n") if "gaelic-football" in l]
    if len(lines) != 1:
        fails.append(f"{path}: expected 1 sport-page link in that panel, found {len(lines)}"); continue
    link = lines[0]
    indent = link[:len(link) - len(link.lstrip())]
    block2 = block.replace(link, link + "\n" + indent + tag, 1)
    s = s[:m.start()] + block2 + s[m.end():]

    if f'import Video from' not in s:
        anchor = re.search(r'^import Sessions from .*$', s, re.M)
        if not anchor:
            fails.append(f"{path}: Sessions import line not found"); continue
        s = s[:anchor.end()] + f'\nimport Video from "{imp}";' + s[anchor.end():]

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
echo
echo "Video on EN home page: $(grep -c '3TIFTrn7vYs' dist/index.html) (should be 1 or more)"
echo "Video on JA home page: $(grep -c '3TIFTrn7vYs' dist/ja/index.html) (should be 1 or more)"
