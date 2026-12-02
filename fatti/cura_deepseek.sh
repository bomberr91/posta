#!/usr/bin/env bash
# cura_deepseek.sh — il gruppo `deepseek` rifatto sui FATTI, dal migliore in giù.
#
# Perché: la sera del 2/12 OpenCode si è fermato con
#   «Nessun membro del gruppo 'deepseek' ha risposto.»
# Il registro del portiere dice perché:
#   20:51:17  opencode/deepseek-v4.1-flash-free     429 breve
#   20:51:24  septorlabs/deepseek-v4.1-flash-free   429 breve
#   20:53:52  blazeapi/free/deepseek-v4.1-flash-1017 402 quota
# Cioè: la richiesta era enorme (compaction di 179.3K token), i tre gradini
# erano tutti lo STESSO modello flash su tre provider gratis, e quelli hanno
# detto tutti e tre di no nello stesso minuto. Non è un guasto del cervello:
# è un gruppo troppo stretto.
#
# Cosa fa questo script:
#   1. legge il gruppo `deepseek` com'è adesso (non lo butta: ne tiene i nomi)
#   2. misura, con una chat vera, ogni provider che ha un DeepSeek nel roster
#   3. se il migliore di quel provider è un DeepSeek che risponde, lo prende
#      (se il migliore è un altro modello, cerca un DeepSeek fra quelli provati)
#   4. ordina DAL MIGLIORE AL PIÙ DEBOLE: versione più alta prima, i mini/lite/
#      nano/flash in fondo, e a parità di versione il provider più veloce
#   5. riscrive la riga `deepseek` del gruppo (copia datata), poi chiede davvero
#      al cervello col modello `deepseek` e mostra chi ha risposto
#
# Non tocca `code`, `forte`, `rinforzi`, `catena`, `extra` né il modello
# predefinito. I pack restano SEPARATI, come da regola.
set -u
echo "## Il gruppo \`deepseek\`, rifatto dal migliore in giù — $(date '+%d/%m/%Y %H:%M')"
echo
cd "$HOME/posta" || { echo "❌ non trovo ~/posta"; exit 1; }

GRUPPI=portiere_gruppi.txt
echo "### 1. com'è adesso"
echo '```'
grep -n '^deepseek ' "$GRUPPI" 2>/dev/null | cut -c1-300 || echo "(la riga deepseek non c'è)"
echo
echo "gradini: $(grep '^deepseek ' "$GRUPPI" 2>/dev/null | cut -d= -f2 | tr ',' '\n' | grep -c .)"
echo
echo "gli altri gruppi (non li tocco):"
grep -E '^[a-z]+ = ' "$GRUPPI" | cut -d= -f1 | tr '\n' ' '
echo '```'
echo

# --- i provider da misurare: quelli del gruppo + quelli col deepseek nel roster
PIDS=$(python3 - <<'PY'
import os, re
gruppi = os.path.expanduser("~/posta/portiere_gruppi.txt")
lista = os.path.expanduser("~/posta/portiere_lista.txt")
pids = []
try:
    for r in open(gruppi, encoding="utf-8"):
        if r.startswith("deepseek"):
            for m in r.split("=", 1)[1].split(","):
                m = m.strip()
                if m:
                    pids.append(m.split("/")[0])
except Exception:
    pass
try:
    for r in open(lista, encoding="utf-8"):
        if r.lstrip().startswith("#") or "|" not in r:
            continue
        campi = r.split("|")
        if "deepseek" in r.lower():
            pids.append(campi[0].strip())
except Exception:
    pass
visti, fuori = set(), []
for p in pids:
    if p and p not in visti:
        visti.add(p)
        fuori.append(p)
print(",".join(fuori))
PY
)
echo "### 2. chi ha un DeepSeek nel roster (da misurare uno per uno)"
echo '```'
echo "provider: ${PIDS:-nessuno}"
echo '```'
echo

if [ -z "$PIDS" ]; then
  echo "❌ non ho trovato provider con DeepSeek: non tocco niente"
  echo
  echo "<!-- fine cura_deepseek -->"
  exit 1
fi

echo "### 3. la misura vera (una domanda a ciascuno, campione di modelli)"
echo '```'
timeout 900 python3 cerca_migliore.py --solo "$PIDS" --quanti 3 --out deepseek_misure.json 2>&1 | head -40
echo '```'
echo

echo "### 4. cosa ho messo nel gruppo"
echo '```'
python3 - <<'PY'
import json, os, re, shutil, time

QUI = os.path.expanduser("~/posta")
gruppi = os.path.join(QUI, "portiere_gruppi.txt")
misure = os.path.join(QUI, "deepseek_misure.json")

try:
    dati = json.load(open(misure, encoding="utf-8"))
except Exception as e:
    print("❌ non leggo deepseek_misure.json (%s): il gruppo resta com'era" % e)
    raise SystemExit(0)

def versione(nome):
    """Il peso della versione: v4.1 vale (4,1), v3 vale (3,0)."""
    pezzi = re.findall(r'(\d+)(?:\.(\d+))?', nome)
    m = 0.0
    for a, b in pezzi:
        a = int(a)
        if 1 <= a <= 9:                      # solo i numeri di versione, non i 550b
            v = a + (int(b) / 10.0 if b else 0)
            m = max(m, v)
    return m

DEBOLI = ("flash", "mini", "lite", "small", "nano", "fast", "turbo")
FORTI = ("pro", "reasoner", "max", "plus", "ultra")

def punteggio(nome):
    n = nome.lower()
    v = versione(n)
    deb = sum(1 for d in DEBOLI if d in n)
    forti = sum(1 for f in FORTI if f in n)
    return (v, forti - deb)

candidati = []
for voce in dati.get("voci") or []:
    pid = voce.get("id")
    if not pid:
        continue
    scelto = None
    migliore = voce.get("migliore")
    if migliore and "deepseek" in (migliore.get("modello") or "").lower():
        scelto = migliore
    if not scelto:
        # il migliore del provider è un altro modello: cerco un DeepSeek che
        # abbia risposto 200 fra quelli provati
        for v in voce.get("provati") or []:
            if v.get("codice") == 200 and "deepseek" in (v.get("modello") or "").lower():
                scelto = v
                break
    if not scelto:
        continue
    candidati.append({"pid": pid, "modello": scelto.get("modello"),
                      "inviato": scelto.get("inviato") or scelto.get("modello"),
                      "ms": scelto.get("ms") or 0})

if not candidati:
    print("❌ nessun provider ha risposto con un DeepSeek: il gruppo resta com'era")
    print("   (i motivi, provider per provider, sono nella sezione 3)")
    raise SystemExit(0)

# doppioni via (stesso pid+modello)
visti, unici = set(), []
for c in candidati:
    k = (c["pid"], c["modello"])
    if k not in visti:
        visti.add(k)
        unici.append(c)

unici.sort(key=lambda c: (-punteggio(c["modello"])[0], -punteggio(c["modello"])[1], c["ms"]))
riga = ", ".join("%s/%s" % (c["pid"], c["inviato"]) for c in unici)

print("trovati che rispondono: %d" % len(unici))
for i, c in enumerate(unici, 1):
    print("   %d. %-14s %-42s %5d ms" % (i, c["pid"], c["modello"][:42], c["ms"]))
print()

if len(unici) < 2:
    print("⚠️ ne risponde UNO solo: un gruppo da un gradino è fragile.")
    print("   Lo scrivo lo stesso (meglio di un gruppo che non risponde),")
    print("   ma la sezione 5 dice cosa serve per rinforzarlo.")
print()

righe = open(gruppi, encoding="utf-8").read().splitlines()
nuove, sostituita = [], False
for r in righe:
    if r.startswith("deepseek ") and not sostituita:
        nuove.append("deepseek = " + riga)
        sostituita = True
    else:
        nuove.append(r)
if not sostituita:
    nuove.append("# 2/12: gruppo rifatto dal migliore in giù (misurato con cura_deepseek)")
    nuove.append("deepseek = " + riga)

marca = time.strftime("%Y%m%d_%H%M")
bak = "%s.bak_deepseek_%s" % (gruppi, marca)
shutil.copy2(gruppi, bak)
open(gruppi, "w", encoding="utf-8").write("\n".join([n for n in nuove if n != ""]) + "\n")
print("- scritto il gruppo `deepseek` (%d gradini)" % len(unici))
print("- copia di prima: `%s`" % os.path.basename(bak))
print("- ordine: dal DeepSeek più alto al più debole (i flash in fondo)")
PY
echo '```'
echo

echo "### 5. il cervello l'ha preso? e chi risponde davvero?"
echo '```'
echo "gruppi dichiarati: $(timeout 30 curl -sS -m 30 http://127.0.0.1:20129/salute 2>/dev/null | python3 -c 'import json,sys;print(json.load(sys.stdin).get("gruppi","?"))' 2>/dev/null || echo '?')"
timeout 20 curl -sS -m 20 -X POST http://127.0.0.1:20129/salute -o /dev/null 2>/dev/null
echo -n "domanda al gruppo: "
timeout 240 curl -sS -m 240 -X POST 'http://127.0.0.1:20129/v1/chat/completions' \
  -H 'Content-Type: application/json' \
  -d '{"model":"deepseek","messages":[{"role":"user","content":"Rispondi solo: pronto"}],"max_tokens":900}' \
  2>&1 | head -c 400
echo
echo "chi ha risposto, secondo il registro:"
timeout 20 tail -4 portiere_log.jsonl 2>/dev/null | sed 's/^/    - /'
echo '```'
echo

echo "### 6. perché è caduto la sera del 2/12 (i fatti, non le ipotesi)"
echo '```'
grep -E "deepseek" portiere_log.jsonl 2>/dev/null | python3 -c "
import sys, json
n = 0
for r in sys.stdin:
    try: d = json.loads(r)
    except Exception: continue
    if d.get('tipo') != 'errore-riserva': continue
    print('    %s · %-14s · %-40s · %s' % (d.get('quando','?')[11:19], d.get('provider','?'),
          (d.get('modello') or '')[:40], d.get('codice','')))
    n += 1
    if n >= 10: break
" 
echo "    (429 = rate limit del gratis · 402 = quota/piano finito)"
echo '```'
echo

echo "### 7. cosa serve ancora (e non è in questo script)"
echo '```'
echo "- la compaction mandava 179.3K token: solo i modelli con contesto grande possono"
echo "  prendersela. Un gradino da 32K la rifiuta con 413 e fa perdere tempo."
echo "- 'Compaction summary reached the output token limit' vuol dire max_tokens corto:"
echo "  la richiesta di riassunto va mandata con un tetto di uscita più alto."
echo "- i pack restano separati: deepseek → code → extra, ognuno per conto suo."
echo '```'
echo

echo "<!-- fine cura_deepseek -->"
