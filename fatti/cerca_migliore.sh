#!/usr/bin/env bash
# cerca_migliore.sh — per ogni provider rimasto fuori: qual è il SUO modello migliore
# gratuito che risponde davvero. Solo lettura: non tocca roster, pack né configurazioni.
#
# Non si fida dei nomi scritti a mano nel roster: legge il catalogo del provider,
# ordina i candidati per qualità (versione più alta vince, i mini/lite/nano perdono,
# opus/gpt-6/sol/astra esclusi perché a pagamento) e li prova uno per uno.
set -u
echo "## Il modello migliore di ogni provider — $(date '+%d/%m/%Y %H:%M')"
echo

cd "$HOME/posta" || { echo "❌ non trovo ~/posta"; exit 1; }
[ -f cerca_migliore.py ] || { echo "❌ manca cerca_migliore.py in ~/posta"; exit 1; }

echo "### i 7 velocisti (gruppo A)"
echo '```'
timeout 600 python3 cerca_migliore.py --quanti 3 \
  --solo ghmodels,pollinations,openrouter,dreamprompting,routeway,freeai,electronhub 2>&1 | tail -30
echo '```'
echo

echo "### i 7 aggregatori (gruppo C)"
echo '```'
timeout 900 python3 cerca_migliore.py --quanti 3 \
  --solo gemini,requesty,zhipu,llm7,kilo,tokenharbor,unorouter 2>&1 | tail -30
echo '```'
echo

echo "### chi resta fuori e perché (il conto finale)"
python3 - <<'PYEOF'
import json, os
p = os.path.join(os.environ.get("HOME", ""), "posta", "cerca_migliore.json")
if not os.path.isfile(p):
    print("- non trovo cerca_migliore.json")
    raise SystemExit
d = json.load(open(p, encoding="utf-8"))
dentro, fuori = [], []
for v in d.get("voci") or []:
    if not v:
        continue
    m = v.get("migliore")
    if m:
        dentro.append((v["id"], m["modello"], m["ms"], m["testo"]))
    else:
        ultimo = v["provati"][-1] if v.get("provati") else {}
        fuori.append((v["id"], ultimo.get("errore") or v.get("nota") or "nessun tentativo"))
print("DENTRO (rispondono):")
for i, mo, ms, te in dentro:
    print("  - %-14s %-32s %5s ms  «%s»" % (i, mo, ms, te))
print("FUORI (%d):" % len(fuori))
for i, er in fuori:
    print("  - %-14s %s" % (i, er[:110]))
PYEOF
echo
echo "<!-- fine cerca_migliore -->"
