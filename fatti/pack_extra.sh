#!/usr/bin/env bash
# pack_extra.sh — l'ultimo anello: UN pack con il modello migliore di ogni provider
# rimasto fuori dalla catena. Non è un pack "veloce": è un pack di qualità, ordinato
# dal modello più forte al più debole (criterio del capo: token/contesto, non secondi).
#
# Cosa fa, e cosa NON fa:
#   · aggiunge il gruppo `extra` in portiere_gruppi.txt (copia datata prima)
#   · aggiunge il modello `cervello/extra` in opencode.jsonc (copia datata prima)
#   · NON tocca la catena del plugin  ·  NON tocca il modello predefinito
#   · NON tocca il roster: i provider si chiamano come già sono
#   · se è cambiato qualcosa, il cervello lo prende da solo (hot-reload dei gruppi)
#
# I 9 provider sono quelli usciti vivi dalla misura del 2/12 (cerca_migliore5):
# per ognuno il modello che ha RISPOSTO davvero, non quello che sembrava migliore.
set -u
echo "## Pack \`extra\` — il meglio di ogni provider fuori catena · $(date '+%d/%m/%Y %H:%M')"
echo

cd "$HOME/posta" || { echo "❌ non trovo ~/posta"; exit 1; }
TS=$(date +%Y%m%d_%H%M)

GRUPPO="openrouter/qwen/qwen3.8-max-0902, kilo/nvidia/nemotron-3-ultra-550b-a55b:free, dreamprompting/openrouter/nvidia/nemotron-3-ultra-550b-a55b:free, electronhub/gpt-4o, unorouter/gpt-oss-120b:free, gemini/gemini-flash-lite-latest, routeway/gemma-4-26b-a4b-it-chimerax:free, freeai/qwen7b, pollinations/openai-fast"

echo "### 1. il gruppo \`extra\` nel cervello"
if [ ! -f portiere_gruppi.txt ]; then
  echo "- ❌ manca portiere_gruppi.txt: non tocco niente"
  exit 1
fi
COPIA_G="portiere_gruppi.txt.bak_extra_$TS"
cp -p portiere_gruppi.txt "$COPIA_G"
python3 - "$GRUPPO" <<'PYEOF'
import io, sys

gruppo = sys.argv[1]
p = "portiere_gruppi.txt"
righe = io.open(p, encoding="utf-8", errors="replace").read().splitlines()

# via l'eventuale riga di un giro precedente (idempotente)
tenute = [r for r in righe if not r.strip().startswith("extra =")]
nota = ("# 2/12: un modello per ciascuno dei provider rimasti fuori dalla catena."
        " Scelti MISURANDO chi risponde davvero (cerca_migliore5), non a naso.")
if nota not in tenute:
    tenute.append(nota)
tenute.append("extra = " + gruppo)
io.open(p, "w", encoding="utf-8").write("\n".join(tenute) + "\n")
print("- scritta la riga del gruppo (i gradini sono %d)" % (gruppo.count(",") + 1))
PYEOF
echo "- copia di sicurezza: \`$COPIA_G\`"
echo "- come si legge adesso:"
grep -n "^extra" portiere_gruppi.txt | cut -c1-260 | sed 's/^/    /'
echo "- gli altri gruppi (non li ho toccati):"
grep -E "^[a-z0-9_]+ = " portiere_gruppi.txt | cut -d' ' -f1 | tr '\n' ' ' | sed 's/^/    /'
echo
echo

echo "### 2. il modello \`cervello/extra\` in OpenCode"
python3 - "$TS" <<'PYEOF'
import glob, json, os, re, shutil, sys

ts = sys.argv[1]

def spoglia(t):
    fuori, i, n, in_str, esc = [], 0, len(t), False, False
    while i < n:
        ch = t[i]
        if in_str:
            fuori.append(ch)
            if esc: esc = False
            elif ch == "\\": esc = True
            elif ch == '"': in_str = False
            i += 1; continue
        if ch == '"':
            in_str = True; fuori.append(ch); i += 1; continue
        if t.startswith("//", i):
            j = t.find("\n", i); i = n if j < 0 else j; continue
        if t.startswith("/*", i):
            j = t.find("*/", i + 2); i = n if j < 0 else j + 2; continue
        fuori.append(ch); i += 1
    return re.sub(r",(\s*[}\]])", r"\1", "".join(fuori))

def leggi(p):
    t = open(p, encoding="utf-8", errors="replace").read()
    if t.startswith("\ufeff"):
        t = t[1:]
    d = json.loads(spoglia(t))
    return d if isinstance(d, dict) else None

NOME = "Extra — il modello migliore di ogni provider fuori catena"
fatti = 0
for cart in sorted(glob.glob("/mnt/c/Users/*/.config/opencode")) + [os.path.expanduser("~/.config/opencode")]:
    for nome_file in ("opencode.jsonc", "opencode.json"):
        f = os.path.join(cart, nome_file)
        if not os.path.isfile(f):
            continue
        try:
            d = leggi(f)
        except Exception as e:
            print("- `%s`: non lo leggo (%s): lo lascio stare" % (f, str(e)[:60]))
            continue
        cerv = ((d or {}).get("provider") or {}).get("cervello")
        if not cerv:
            continue                      # il provider del cervello non è in questo file
        copia = "%s.bak_extra_%s" % (f, ts)
        shutil.copy2(f, copia)
        models = cerv.setdefault("models", {})
        prima = sorted(models)
        if "extra" not in models:
            models["extra"] = {"name": NOME}
        testo = json.dumps(d, ensure_ascii=False, indent=2) + "\n"
        open(f, "w", encoding="utf-8").write(testo)
        # controllo: rileggo e verifico che ci siano ancora i modelli di prima + extra
        try:
            r = json.loads(open(f, encoding="utf-8").read())
            ok = set(prima) <= set(r["provider"]["cervello"]["models"]) and "extra" in r["provider"]["cervello"]["models"]
        except Exception:
            ok = False
        if not ok:
            shutil.copy2(copia, f)
            print("- `%s`: ✗ controllo fallito, rimesso com'era" % os.path.basename(f))
            continue
        fatti += 1
        print("- `%s`: modelli del cervello = %s · copia in `%s`" % (
            f, ", ".join(sorted(r["provider"]["cervello"]["models"])), os.path.basename(copia)))
        print("  (modello predefinito lasciato com'era: %s)" % json.dumps(d.get("model"), ensure_ascii=False))
if not fatti:
    print("- nessun file con il provider `cervello`: non ho aggiunto il modello")
PYEOF
echo

echo "### 3. il cervello lo ha preso? (hot-reload dei gruppi)"
echo "- gruppi dichiarati da /salute: $(curl -fsS -m 15 http://127.0.0.1:20129/salute 2>/dev/null | python3 -c 'import json,sys
try: print(json.load(sys.stdin).get("gruppi"))
except Exception: print("?")' 2>/dev/null)"
sleep 2
echo

echo "### 4. la prova vera: una domanda al pack \`extra\`"
INIZIO=$(date +%s)
RISPOSTA=$(curl -sS -m 240 http://127.0.0.1:20129/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{"model":"extra","messages":[{"role":"user","content":"Rispondi soltanto con la parola OK"}],"max_tokens":32}' 2>&1)
FINE=$(date +%s)
echo "- tempo: $((FINE - INIZIO)) s"
echo '```json'
printf '%s\n' "$RISPOSTA" | head -c 700
echo
echo '```'
echo
echo "- chi ha risposto, secondo il registro del portiere:"
if [ -f portiere_log.jsonl ]; then
  tail -6 portiere_log.jsonl | python3 -c '
import json, sys
for riga in sys.stdin:
    try:
        d = json.loads(riga)
    except Exception:
        continue
    print("    - %s · %s · %s · %sms" % (d.get("quando", "?"), d.get("tipo", "?"),
          d.get("provider", "?"), d.get("ms", "?")))
' 2>/dev/null
else
  echo "    (registro non trovato)"
fi
echo
echo "### 5. se un giorno questo pack va rimesso"
echo '```'
echo "bash $HOME/posta/fatti/pack_extra.sh"
echo '```'
echo
echo "<!-- fine pack_extra -->"
