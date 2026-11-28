#!/usr/bin/env bash
# Footer: add the Asian County Board logo next to the GGDF logo, linked to the ACB site.
# Needs the logo saved first as public/photos/acb.png (or .jpg, .webp, .svg).
set -euo pipefail
[ -f astro.config.mjs ] || { echo "Run this from ~/website"; exit 1; }

LOGO=""
for ext in svg png webp jpg jpeg; do
  [ -f "public/photos/acb.$ext" ] && { LOGO="acb.$ext"; break; }
done
[ -n "$LOGO" ] || { echo "!! No logo found. Save it as public/photos/acb.png (or .jpg/.webp/.svg) first."; exit 1; }
echo "  using public/photos/$LOGO"

LOGO="$LOGO" python3 - <<'PY'
import os, pathlib, re, sys
logo = os.environ["LOGO"]
fails = []

p = pathlib.Path("src/layouts/Base.astro"); s = p.read_text()
if "foot__acb" in s:
    s = re.sub(r'src="/photos/acb\.\w+"', f'src="/photos/{logo}"', s)
    p.write_text(s); print("  skip Base.astro: logo already there (file name refreshed)")
else:
    m = re.search(r'^([ \t]*)<img src="/photos/ggdf\.webp"[^\n]*$', s, re.M)
    if not m:
        fails.append("Base.astro: GGDF logo line not found")
    else:
        ind = m.group(1)
        add = (f'\n{ind}<a class="foot__acb" href="https://asiancountyboard.com" target="_blank" rel="noopener">\n'
               f'{ind}  <img src="/photos/{logo}" alt="Asian County Board" loading="lazy" />\n'
               f'{ind}</a>')
        s = s[:m.end()] + add + s[m.end():]
        p.write_text(s); print("  ok   Base.astro")

css = pathlib.Path("src/styles/global.css"); c = css.read_text()
marker = "/* partner logos side by side */"
if marker not in c:
    c = c.rstrip("\n") + "\n\n" + marker + """
.foot__partner {
  display: flex; justify-content: center; align-items: center;
  gap: 2.5rem; flex-wrap: wrap;
}
.foot__partner img { margin-inline: 0; }
.foot__acb img { width: auto; height: 4.5rem; }
@media (max-width: 40rem) {
  .foot__partner { gap: 1.5rem; }
  .foot__acb img { height: 3.5rem; }
}
"""
    css.write_text(c); print("  ok   global.css")

print()
if fails:
    print("NOT APPLIED:")
    for f in fails: print("  !!", f)
    sys.exit(1)
print("All edits applied.")
PY

echo
npm run build 2>&1 | tail -3
