#!/usr/bin/env bash
set -euo pipefail
[ -f astro.config.mjs ] || { echo "Run this from ~/website"; exit 1; }

python3 - <<'PY'
import pathlib, re
p = pathlib.Path("src/lib/events.ts"); s = p.read_text()

if "iOk" in s:
    print("  --   already filtering on the checkbox"); raise SystemExit

# find the column
old = 'iL = find("location"), iX = find("note"), iP = find("photo", "image");'
new = ('iL = find("location"), iX = find("note"), iP = find("photo", "image"),\n'
       '          iOk = find("confirm", "approved", "live", "show");')
if old not in s:
    # tolerate the version without a photo column
    old = 'iL = find("location"), iX = find("note");'
    new = ('iL = find("location"), iX = find("note"),\n'
           '          iOk = find("confirm", "approved", "live", "show");')
if old not in s:
    raise SystemExit("!! couldn't find the column-index line")
s = s.replace(old, new)

# skip rows that aren't ticked, but only when the column exists
anchor = "      const start = parseDate(r[iD] ?? \"\");"
guard = '''      // Only list events the committee has ticked. If the sheet has no
      // Confirmed column at all, everything shows, as before.
      if (iOk >= 0) {
        const v = (r[iOk] ?? "").trim().toLowerCase();
        if (!["true", "yes", "y", "1", "✓", "x"].includes(v)) continue;
      }
'''
if anchor not in s:
    raise SystemExit("!! couldn't find the row loop")
s = s.replace(anchor, guard + anchor, 1)

p.write_text(s); print("  ok   events.ts")
PY

echo
npm run build 2>&1 | tail -4
