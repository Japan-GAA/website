#!/usr/bin/env bash
set -euo pipefail
[ -f astro.config.mjs ] || { echo "Run this from ~/website"; exit 1; }

python3 - <<'PY'
import pathlib, re
p = pathlib.Path("src/lib/jerseys.ts"); s = p.read_text()

if "notes:" in s and "notesJa:" in s:
    print("  --   jerseys.ts already has notes"); raise SystemExit

# type
s = re.sub(r"export type Group = \{(.*?)\};",
  lambda m: "export type Group = {" + m.group(1).rstrip() +
            "\n  notes: string[]; notesJa: string[];\n};", s, flags=re.S)

# column lookup + Japanese counterpart, same rule as the other sheets
s = s.replace('const iP = col("price"), iN = col("number"), iSold = col("sold");',
'''const iP = col("price"), iN = col("number"), iSold = col("sold");
    const iNote = head.findIndex((h) => h.startsWith("note"));
    const iNoteJa = head.findIndex(
      (h) => h.startsWith("note") && /japan|日本/.test(h)
    );''')

# collect notes per group
s = s.replace('if (!groups.has(key)) groups.set(key, {',
              'if (!groups.has(key)) groups.set(key, {\n        notes: [], notesJa: [],')
s = s.replace("      sz.count++; g.total++;",
'''      sz.count++; g.total++;

      const note = iNote >= 0 && iNote !== iNoteJa ? (r[iNote] ?? "").trim() : "";
      const noteJa = iNoteJa >= 0 ? (r[iNoteJa] ?? "").trim() : "";
      if (note && !g.notes.includes(note)) g.notes.push(note);
      if (noteJa && !g.notesJa.includes(noteJa)) g.notesJa.push(noteJa);''')

p.write_text(s); print("  ok   jerseys.ts")
PY

python3 - <<'PY'
import pathlib
p = pathlib.Path("src/components/Stock.astro"); s = p.read_text()
if "jersey__notes" in s:
    print("  --   Stock.astro already renders notes"); raise SystemExit
old = """          {g.fits.map((f) => (
            <div class="jersey__fit">
              <span class="jersey__fitname">{fitName(f.fit)}</span>
              <ul class="stock__sizes">
                {f.sizes.map((s) => <li><strong>{s.size}</strong> <span>×{s.count}</span></li>)}
              </ul>
            </div>
          ))}"""
new = old + """
          {(ja ? g.notesJa : g.notes).length > 0 && (
            <p class="jersey__notes">{(ja ? g.notesJa : g.notes).join(" · ")}</p>
          )}"""
if old not in s:
    print("!!   couldn't find the fits block in Stock.astro")
else:
    p.write_text(s.replace(old, new)); print("  ok   Stock.astro")
PY

cat >> src/styles/global.css <<'EOF'
.jersey__notes {
  font-size: 0.875rem; color: var(--stone); margin: 0.75rem 0 0;
}
EOF

echo
echo "Add a 'Notes' column (and optionally 'Notes (Japanese)') to the jersey tab."
npm run build 2>&1 | tail -4
