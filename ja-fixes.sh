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
    else: p.write_text(s2); print(f"  ok   {label}")

T = "src/pages/ja/training.astro"

# 1 — drop the fee-revision sentence with no English counterpart
sub(T, r"今年度より会費が改定されました。\s*", "", "fee-revision line removed")

# 2 — 約40回
sub(T, r"年間40回程トレーニングを実施しました", "年間約40回のトレーニングを実施しました", "約40回")

# 3 — 正会費 -> 年会費
sub(T, r"上限を正会費額とします", "年会費の額を上限とします", "年会費の額")

# 4 — duplicate clause on the sport page
sub("src/pages/ja/gaelic-football.astro",
    r"選手は全員アマチュアで、\s*報酬を受け取る選手はいません。", "選手は全員アマチュアです。",
    "duplicate amateur clause")

# 5 — nav label
p = pathlib.Path("src/consts.js"); s = p.read_text()
if 'labelJa: "活動"' in s:
    p.write_text(s.replace('labelJa: "活動"', 'labelJa: "イベント"')); print("  ok   nav label イベント")
else:
    fails.append("consts.js: nav label")

# 6 — jersey stock: translate colour and fit, yen after the number, date wording
p = pathlib.Path("src/components/Stock.astro"); s = p.read_text()
if "COLOURS" not in s:
    s = s.replace('const label = (sleeve: string) => {',
'''const COLOURS: Record<string, string> = {
  navy: "ネイビー", green: "グリーン", white: "ホワイト", black: "ブラック", red: "レッド",
};
const FITS: Record<string, string> = {
  "regular fit": "レギュラーフィット", "player fit": "プレイヤーフィット",
  regular: "レギュラーフィット", player: "プレイヤーフィット",
};
const colour = (c: string) => (ja ? (COLOURS[c.toLowerCase()] ?? c) : c);
const fitName = (f: string) => (ja ? (FITS[f.toLowerCase()] ?? f) : f);
const money = (v: string) => (ja ? `${v}円` : `¥${v}`);

const label = (sleeve: string) => {''')
    s = s.replace('const { lang = "en" } = Astro.props;',
                  'const { lang = "en" } = Astro.props;\nconst ja = lang === "ja";')
    s = s.replace("<h2>{g.colour} — {label(g.sleeve)}</h2>",
                  "<h2>{colour(g.colour)} — {label(g.sleeve)}</h2>")
    s = s.replace('<p class="jersey__price">¥{g.price}</p>',
                  '<p class="jersey__price">{money(g.price)}</p>')
    s = s.replace('<span class="jersey__fitname">{f.fit}</span>',
                  '<span class="jersey__fitname">{fitName(f.fit)}</span>')
    s = s.replace('{ none: "在庫状況はお問い合わせください。", updated: "在庫状況" }',
                  '{ none: "在庫状況はお問い合わせください。", updated: "" }')
    s = s.replace("<p class=\"muted\">{t.updated} {updatedOn(lang)}.</p>",
                  "<p class=\"muted\">{ja ? `${updatedOn(lang)}現在の在庫状況です。` : `${t.updated} ${updatedOn(lang)}.`}</p>")
    p.write_text(s); print("  ok   Stock.astro (colour, fit, currency, date)")
else:
    print("  --   Stock.astro already updated")

# 7 — yen after the number in the Japanese jersey page prose
p = pathlib.Path("src/pages/ja/jerseys.astro"); s = p.read_text()
s2 = re.sub(r"¥([\d,]+)", r"\1円", s)
if s2 != s:
    p.write_text(s2); print("  ok   ja/jerseys currency")

if fails:
    print("\nNOT APPLIED:")
    for f in fails: print("  !!", f)
PY

# ---- unwrap Japanese paragraphs everywhere -------------------------------
python3 - <<'PY'
import pathlib, re
CJK = r"[\u3040-\u30ff\u3400-\u9fff、。！？「」（）：・]"
joined = 0
targets = list(pathlib.Path("src/pages/ja").rglob("*.astro")) + [
    pathlib.Path("src/components/Stock.astro"),
    pathlib.Path("src/components/EventList.astro"),
    pathlib.Path("src/components/Sessions.astro"),
    pathlib.Path("src/components/ScoringDiagram.astro"),
    pathlib.Path("src/components/Facts.astro"),
]
for p in targets:
    if not p.exists(): continue
    s = orig = p.read_text()
    # a line ending in Japanese followed by one starting in Japanese is a
    # wrapped sentence: join with nothing, since Japanese has no word spaces
    prev = None
    while prev != s:
        prev = s
        s = re.sub(rf"({CJK})\n\s*({CJK})", r"\1\2", s)
    if s != orig:
        p.write_text(s); joined += 1; print("  ok   unwrapped", p)
print(f"\n{joined} file(s) unwrapped")
PY

echo
npm run build 2>&1 | tail -4
