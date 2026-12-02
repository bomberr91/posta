#!/usr/bin/env bash
# misura_resto.sh — misura VERA dei provider rimasti fuori dai due pack.
# Solo lettura: non tocca il roster, non tocca i pack, non stampa chiavi.
#
#   gruppo A «veloce»  : ghmodels pollinations openrouter dreamprompting
#                        routeway freeai electronhub          (i 7 sotto i 3 s)
#   gruppo C «sistemati»: gemini requesty zhipu llm7 kilo
#                        tokenharbor unorouter                (gli aggregatori)
#
# Per ognuno: la chiave e' accettata? il nome del modello esiste ancora? risponde
# davvero a una domanda vera, e in quanto? Cosi' la scelta si fa sui fatti.
set -u
echo "## Misura dei provider rimasti fuori — $(date '+%d/%m/%Y %H:%M')"
echo

cd "$HOME/posta" || { echo "❌ non trovo ~/posta"; exit 1; }
[ -f sonda_vera.py ] || { echo "❌ manca sonda_vera.py in ~/posta"; exit 1; }
[ -f chiave_di.py ] || echo "⚠️ manca chiave_di.py: le chiavi risulteranno MANCANTI"

CHIAVI_A="ghmodels,pollinations,openrouter,dreamprompting,routeway,freeai,electronhub"
CHIAVI_C="gemini,requesty,zhipu,llm7,kilo,tokenharbor,unorouter"

echo "### A · velocisti (i 7 sotto i 3 s)"
echo '```'
timeout 600 python3 sonda_vera.py --solo "$CHIAVI_A" 2>&1 | tail -14
echo '```'
echo

echo "### C · gli aggregatori (i più forti, se rispondono)"
echo '```'
timeout 600 python3 sonda_vera.py --solo "$CHIAVI_C" 2>&1 | tail -14
echo '```'
echo

echo "### che modelli dichiara ciascuno (per correggere i nomi sbagliati)"
echo '```'
for id in gemini requesty zhipu llm7 kilo tokenharbor unorouter routeway electronhub; do
  riga=$(grep -i "^$id|" portiere_lista.txt | head -1)
  [ -z "$riga" ] && continue
  base=$(printf '%s' "$riga" | cut -d'|' -f4)
  nome=$(printf '%s' "$riga" | cut -d'|' -f5)
  eti=$(printf '%s' "$riga" | cut -d'|' -f3)
  k=$(python3 chiave_di.py "$eti" 2>/dev/null)
  if [ -z "$k" ]; then
    echo "- $id: (chiave non disponibile: non posso leggere il catalogo)"
    continue
  fi
  lista=$(curl -sS -m 25 -H "Authorization: Bearer $k" -A "cervello/2.1" "$base/models" 2>/dev/null \
    | python3 -c 'import json,sys
try:
    d=json.load(sys.stdin)
except Exception:
    print("(catalogo illeggibile)"); raise SystemExit
m=d.get("data") or d.get("models") or []
ids=[str(x.get("id") or x.get("name")) for x in m if isinstance(x,dict)]
print(", ".join(ids[:25]) if ids else "(nessun modello elencato)")' 2>/dev/null)
  echo "- $id (dichiarato: $nome) → $lista"
done
echo '```'
echo

echo "### il roster com'è adesso per questi (riga grezza, senza chiavi)"
echo '```'
for id in ghmodels pollinations openrouter dreamprompting routeway freeai electronhub gemini requesty zhipu llm7 kilo tokenharbor unorouter; do
  grep -i "^$id|" portiere_lista.txt | head -1 | cut -c1-190
done
echo '```'
echo
echo "<!-- fine misura_resto -->"
