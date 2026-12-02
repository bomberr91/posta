#!/usr/bin/env bash
# opencode_deepseek.sh — categoria «DeepSeek»: la scala che subentra al modello
# base gratuito di OpenCode quando la sua quota è finita.
#
# Cosa fa (tutto con copia di sicurezza):
#   1. aggiunge al cervello il gruppo `deepseek` = la scala, dal più forte al
#      più leggero, con SOLO modelli che hanno risposto davvero (prova del 2/12)
#   2. mette nelle configurazioni di OpenCode il provider `cervello` con il
#      modello `deepseek`, e lo imposta come predefinito
#   3. non tocca nessuna chiave: le legge e le riscrive identiche
#   4. verifica con una richiesta vera al cervello e referta in dal_pc/
#
# 2/12/2026
set -u

POSTA="${POSTA_DIR:-$HOME/posta}"
CFG_WIN=$(ls -d /mnt/c/Users/*/.config/opencode 2>/dev/null | head -1)
CFG_LIN="$HOME/.config/opencode"
TS=$(date +%Y%m%d_%H%M)

echo "## Scala DeepSeek — $(date '+%d/%m/%Y %H:%M')"
echo

# ── 1 · la scala nel cervello ───────────────────────────────────────────────
GRUPPI="$POSTA/portiere_gruppi.txt"
# tutto GRATIS. Ordine deciso con MISURE FATTE (2/12, richieste con un file dentro):
# vince chi accetta davvero i messaggi lunghi e rispetta il tetto di risposta.
SCALA='opencode/deepseek-v4.1-flash-free, blazeapi/free/deepseek-v4.1-flash, blazeapi/free/deepseek-v4.1-flash-1017, inferbase/deepseek-v4-1-flash, inferbase/deepseek-v4-1-flash-1017, blazeapi/free/deepseek-v4.1-flash-free, septorlabs/deepseek-v4.1-flash-free, orcarouter/deepseek/deepseek-v4.1-flash-free, inferbase/deepseek-v3'

if [ -f "$GRUPPI" ]; then
  cp -p "$GRUPPI" "$GRUPPI.bak_$TS"
  echo "### 1. gruppo \`deepseek\` nel cervello"
  echo "- copia di sicurezza: \`$GRUPPI.bak_$TS\`"
  python3 - "$GRUPPI" "$SCALA" <<'PYEOF'
import sys
percorso, scala = sys.argv[1], sys.argv[2]
righe = open(percorso, encoding="utf-8").read().splitlines()
commento = [
 "# ── categoria «DeepSeek» (2/12): la scala che subentra al base gratuito di OpenCode ──",
 "# TUTTO GRATIS. Ogni gradino e' stato interrogato il 2/12/2026 con una domanda vera",
 "# E con un file dentro (~8.600 token di ingresso), perche' un modello che regge solo",
 "# i messaggini non serve a niente dentro un editor.",
 "#",
 "#   1  opencode            base dell'abbonamento, 1.048.576 token di contesto",
 "#                         (oggi risponde 429 «FreeUsageLimitError»: finita la quota)",
 "#   2  blazeapi v4.1 flash 5,4 s con 8.600 token dentro, rispetta max_tokens",
 "#   3  blazeapi v4.1 1017  26,7 s, sempre con il file dentro",
 "#   4  inferbase v4.1      0,6 s, ma il piano free si ferma a ~8.000 token di ingresso",
 "#   5  inferbase v4.1 1017 idem, piu' prudente",
 "#   6  blazeapi ...-free   30,5 s oppure 429 (l'upstream si intasa)",
 "#   7  septorlabs          dichiara 1.048.576 token, ma con il file dentro va in",
 "#                         timeout (524 a 125 s) e IGNORA max_tokens: ha generato",
 "#                         6.215 e 9.729 token di risposta su un tetto di 48",
 "#   8  orcarouter          risponde 200 ma con il testo VUOTO, oppure 404 «no capacity»",
 "#   9  inferbase v3        generazione vecchia: ultima rete di sicurezza",
 "#",
 "# I PRO NON SONO GRATIS, DA NESSUNO (misurato, non ipotesi):",
 "#   blazeapi 402 «Insufficient PAYG balance» · orcarouter 402 «out of credits»",
 "#   inferbase 402 «outside the free plan's price band» · opencode 402",
 "#   septorlabs 503 «No providers available» · lucidity 402 «no credits»",
 "# quindi il piu' forte DeepSeek che le chiavi gratuite lasciano usare e' il v4.1 flash.",
 "#",
 "# lucidity/deepseek-v4.1-flash:free e' FUORI: 404 «Free model variants were retired».",
]
riga = "deepseek = " + scala
fuori, fatto = [], False
for r in righe:
    if r.strip().startswith("deepseek ="):
        fuori.extend(commento); fuori.append(riga); fatto = True
    else:
        fuori.append(r)
if not fatto:
    fuori.append(""); fuori.extend(commento); fuori.append(riga)
open(percorso, "w", encoding="utf-8").write("\n".join(fuori) + "\n")
print("- riga scritta (%s membri, da %s)" % (len(scala.split(",")), "sostituita" if fatto else "aggiunta"))
PYEOF
  echo
  echo '```'
  sed -n 's/^deepseek *= *//p' "$GRUPPI" | tr ',' '\n' | sed 's/^ *//' | nl -w2 -s'. '
  echo '```'
  echo
else
  echo "### 1. gruppo \`deepseek\` — NON FATTO: non trovo $GRUPPI"
  echo
fi

# ── 2 · le configurazioni di OpenCode ───────────────────────────────────────
echo "### 2. configurazioni di OpenCode"
CANDIDATI=""
for d in "$CFG_WIN" "$CFG_LIN"; do
  [ -n "$d" ] || continue
  for f in "$d/opencode.json" "$d/opencode.jsonc"; do
    [ -f "$f" ] && CANDIDATI="$CANDIDATI
$f"
  done
done
CANDIDATI=$(printf '%s\n' "$CANDIDATI" | grep -v '^$' | sort -u)

python3 - "$TS" <<PYEOF
import json, os, re, shutil, sys
ts = sys.argv[1]
files = """$CANDIDATI""".split()

MODELLI = {
    "deepseek": {"name": "DeepSeek (scala: opencode free → free dei provider → v4.1 flash)"},
}
MODE = "cervello/deepseek"

def spoglia(t):
    """toglie commenti e virgole finali da un JSONC, lasciando il JSON valido."""
    fuori, i, n, in_str, esc = [], 0, len(t), False, False
    while i < n:
        c = t[i]
        if in_str:
            fuori.append(c)
            if esc: esc = False
            elif c == "\\\\": esc = True
            elif c == '"': in_str = False
            i += 1
            continue
        if c == '"':
            in_str = True; fuori.append(c); i += 1; continue
        if t.startswith("//", i):
            j = t.find("\n", i); i = n if j < 0 else j; continue
        if t.startswith("/*", i):
            j = t.find("*/", i + 2); i = n if j < 0 else j + 2; continue
        fuori.append(c); i += 1
    s = "".join(fuori)
    s = re.sub(r",(\s*[}\]])", r"\1", s)
    return s

for f in files:
    try:
        grezzo = open(f, encoding="utf-8", errors="replace").read()
    except Exception as e:
        print("- \`%s\`: non leggibile (%s)" % (f, e)); continue
    try:
        d = json.loads(spoglia(grezzo))
    except Exception as e:
        print("- \`%s\`: NON è JSON valido (%s) — non lo tocco" % (f, e)); continue
    if not isinstance(d, dict):
        print("- \`%s\`: formato inatteso — non lo tocco" % f); continue

    copia = "%s.bak_%s" % (f, ts)
    shutil.copy2(f, copia)
    prima = json.dumps(d.get("model"), ensure_ascii=False)

    prov = d.setdefault("provider", {})
    cerv = prov.setdefault("cervello", {})
    cerv["npm"] = cerv.get("npm") or "@ai-sdk/openai-compatible"
    cerv["name"] = cerv.get("name") or "Cervello (locale)"
    opt = cerv.setdefault("options", {})
    opt["baseURL"] = "http://127.0.0.1:20129/v1"
    opt["apiKey"] = opt.get("apiKey") or "cervello"
    cerv["models"] = dict(MODELLI)
    d["model"] = MODE
    if d.get("\$schema") in ("https://opencode.ai", "", None):
        d["\$schema"] = "https://opencode.ai/config.json"

    open(f, "w", encoding="utf-8").write(json.dumps(d, ensure_ascii=False, indent=2) + "\n")
    print("- \`%s\`" % f)
    print("    backup: \`%s\`" % copia)
    print("    modello predefinito: %s → **%s**" % (prima, MODE))
    print("    cervello: 1 modello (\`deepseek\` = la scala)")
PYEOF
echo

# ── 3 · la prova vera attraverso il cervello ────────────────────────────────
echo "### 3. prova vera: chiedo a OpenCode la scala, e guardo chi risponde"
if curl -s -m 3 http://127.0.0.1:20129/v1/models >/dev/null 2>&1; then
  RISPOSTA=$(curl -s -m 150 -H 'Content-Type: application/json' \
    -d '{"model":"deepseek","messages":[{"role":"user","content":"Rispondi soltanto con: OK"}],"max_tokens":32}' \
    http://127.0.0.1:20129/v1/chat/completions 2>/dev/null)
  echo "$RISPOSTA" | python3 -c "
import json,sys
try:
    d=json.load(sys.stdin)
except Exception:
    print('- risposta non leggibile'); raise SystemExit
m=(d.get('choices') or [{}])[0].get('message') or {}
print('- modello servito: **%s**' % d.get('model'))
print('- testo: %r' % ((m.get('content') or '')[:60],))
u=d.get('usage') or {}
print('- token: %s' % (u.get('total_tokens'),))
"
else
  echo "- il cervello non risponde su 127.0.0.1:20129: accendilo e rilancia la prova"
fi
echo

# ── 4 · com'\`è adesso ──────────────────────────────────────────────────────
echo "### 4. come sono rimaste le configurazioni (segreti mascherati)"
for f in $CANDIDATI; do
  [ -f "$f" ] || continue
  echo
  echo "\`$f\`:"
  echo '```json'
  python3 -c "
import json,re,sys
d=json.load(open(sys.argv[1],encoding='utf-8'))
def m(x):
    if isinstance(x,dict):
        return {k:('<nascosto>' if re.search(r'key|token|secret',k,re.I) and isinstance(v,str) else m(v)) for k,v in x.items()}
    if isinstance(x,list): return [m(v) for v in x]
    return x
print(json.dumps(m(d),ensure_ascii=False,indent=1))
" "$f"
  echo '```'
done
echo
echo "<!-- fine opencode_deepseek -->"
