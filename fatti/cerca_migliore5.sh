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
timeout 600 python3 cerca_migliore.py --quanti 3 --out cerca_migliore_A.json \
  --solo ghmodels,pollinations,openrouter,dreamprompting,routeway,freeai,electronhub 2>&1 | tail -30
echo '```'
echo

echo "### i 7 aggregatori (gruppo C)"
echo '```'
timeout 900 python3 cerca_migliore.py --quanti 3 --out cerca_migliore_C.json \
  --solo gemini,requesty,zhipu,llm7,kilo,tokenharbor,unorouter 2>&1 | tail -30
echo '```'
echo

echo "### il conto finale: chi entra e con quale modello"
python3 - <<'PYEOF'
import json, os

casa = os.path.join(os.environ.get("HOME", ""), "posta")
dentro, fuori = [], []
for nome in ("cerca_migliore_A.json", "cerca_migliore_C.json"):
    p = os.path.join(casa, nome)
    if not os.path.isfile(p):
        print("- manca %s" % nome)
        continue
    d = json.load(open(p, encoding="utf-8"))
    for v in d.get("voci") or []:
        if not v:
            continue
        m = v.get("migliore")
        if m:
            dentro.append((v["id"], m["modello"], m["ms"], m["testo"], nome))
        else:
            ultimo = (v.get("provati") or [{}])[-1]
            fuori.append((v["id"], ultimo.get("errore") or v.get("nota") or "nessun tentativo"))

print("")
print("DENTRO (%d) — pronti da impacchettare:" % len(dentro))
for i, mo, ms, te, origine in sorted(dentro, key=lambda x: x[0]):
    print("  - %-14s %-34s %6s ms" % (i, mo, ms))
print("")
print("FUORI (%d) — con il motivo:" % len(fuori))
for i, er in sorted(fuori):
    print("  - %-14s %s" % (i, er[:120]))
PYEOF
echo
echo "<!-- fine cerca_migliore -->"
