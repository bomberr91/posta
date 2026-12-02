#!/usr/bin/env bash
# ripristina_deepseek.sh — rimetto il gruppo `deepseek` com'era prima della cura.
#
# COSA È ANDATO STORTO (2/12, 22:01):
# cura_deepseek.sh ha scelto UN SOLO gradino, `ghmodels/openai/deepseek-R1`, e
# ha buttato via gli altri otto. Ma GitHub Models è il provider che risponde
# 200 con testo vuoto (o con un altro modello): alla prova, la domanda al
# gruppo è stata servita da `openai/gpt-4.1 (riserva GitHub Models)` — non da
# un DeepSeek. Un gruppo di un gradino solo, e pure falso, è peggio del gruppo
# di prima: se quello non risponde, `cervello/deepseek` è fermo.
#
# Qui: si riprende la riga `deepseek` dalla copia di sicurezza più recente che
# ha almeno DUE gradini e la si rimette al suo posto. Nient'altro si tocca.
set -u
echo "## Ripristino del gruppo \deepseek\ — $(date '+%d/%m/%Y %H:%M')"
echo
cd "$HOME/posta" || { echo "❌ non trovo ~/posta"; exit 1; }

echo "### 1. com'è adesso"
echo '```'
grep -n '^deepseek ' portiere_gruppi.txt 2>/dev/null | cut -c1-320
echo
echo "gradini: $(grep '^deepseek ' portiere_gruppi.txt 2>/dev/null | cut -d= -f2 | tr ',' '\n' | grep -c .)"
echo '```'
echo

echo "### 2. le copie che ci sono"
echo '```'
ls -t portiere_gruppi.txt.bak_deepseek_* 2>/dev/null | head -6 | sed 's/^/    /'
[ -z "$(ls -t portiere_gruppi.txt.bak_deepseek_* 2>/dev/null)" ] && echo "    (nessuna)"
echo '```'
echo

echo "### 3. cosa ho rimesso"
echo '```'
python3 - <<'PY'
import glob, os, shutil, time

QUI = os.path.expanduser("~/posta")
gruppi = os.path.join(QUI, "portiere_gruppi.txt")

def gradini(riga):
    return [m.strip() for m in riga.split("=", 1)[1].split(",") if m.strip()]

def riga_deepseek(percorso):
    try:
        for r in open(percorso, encoding="utf-8"):
            if r.startswith("deepseek ") or r.startswith("deepseek="):
                return r.rstrip("\n")
    except Exception:
        pass
    return None

# la copia buona: la più recente che ha almeno due gradini
copie = sorted(glob.glob(os.path.join(QUI, "portiere_gruppi.txt.bak_deepseek_*")),
               key=lambda p: os.path.getmtime(p), reverse=True)
scelta, riga = None, None
for c in copie:
    r = riga_deepseek(c)
    if r and len(gradini(r)) >= 2:
        scelta, riga = c, r
        break

if not riga:
    print("❌ nessuna copia con almeno due gradini: NON tocco il gruppo")
    print("   (se serve, il gruppo va ricostruito a mano: dimmi e lo faccio)")
    raise SystemExit(0)

print("copia usata: %s" % os.path.basename(scelta))
print("gradini che rimetto: %d" % len(gradini(riga)))
print()

marca = time.strftime("%Y%m%d_%H%M")
bak = gruppi + ".bak_prima_del_ripristino_" + marca
shutil.copy2(gruppi, bak)

righe = open(gruppi, encoding="utf-8").read().splitlines()
nuove, fatto = [], False
for r in righe:
    if (r.startswith("deepseek ") or r.startswith("deepseek=")) and not fatto:
        nuove.append(riga)
        fatto = True
    else:
        nuove.append(r)
if not fatto:
    nuove.append(riga)
open(gruppi, "w", encoding="utf-8").write("\n".join(nuove) + "\n")
print("- rimessa a posto la riga `deepseek`")
print("- copia di com'era un minuto fa: `%s`" % os.path.basename(bak))
PY
echo '```'
echo

echo "### 4. come si legge adesso"
echo '```'
grep -n '^deepseek ' portiere_gruppi.txt | cut -c1-320
echo
echo "gradini: $(grep '^deepseek ' portiere_gruppi.txt | cut -d= -f2 | tr ',' '\n' | grep -c .)"
echo
echo "gli altri gruppi (non li ho toccati):"
grep -E '^[a-z]+ ' portiere_gruppi.txt | cut -d= -f1 | tr '\n' ' '
echo '```'
echo

echo "### 5. il cervello l'ha ripreso? e chi risponde davvero?"
echo '```'
echo "gruppi dichiarati da /salute: $(timeout 30 curl -sS -m 30 http://127.0.0.1:20129/salute 2>/dev/null | python3 -c 'import json,sys;print(json.load(sys.stdin).get("gruppi","?"))' 2>/dev/null || echo '?')"
echo -n "domanda al gruppo deepseek: "
timeout 240 curl -sS -m 240 -X POST 'http://127.0.0.1:20129/v1/chat/completions' \
  -H 'Content-Type: application/json' \
  -d '{"model":"deepseek","messages":[{"role":"user","content":"Rispondi solo: pronto"}],"max_tokens":900}' \
  2>&1 | head -c 420
echo
echo
echo "chi ha risposto, secondo il registro:"
timeout 20 tail -5 portiere_log.jsonl 2>/dev/null | sed 's/^/    - /'
echo '```'
echo

echo "### 6. la lezione (scritta qui perché non si ripeta)"
echo '```'
echo "- un provider che risponde 200 NON e un provider che ha risposto: ghmodels"
echo "  torna 200 con testo vuoto o servito da un altro modello (gpt-4.1)."
echo "- il gruppo si cambia SOLO se almeno due gradini rispondono davvero, con il"
echo "  loro nome: la regola vecchia (ne basta uno, lo scrivo lo stesso) è stata"
echo "  la causa di questo pasticcio."
echo "- stanotte i DeepSeek gratuiti sono TUTTI a secco per quota: opencode"
echo "  (free limit), blazeapi (550K/giorno), septorlabs (250K/giorno),"
echo "  inferbase (fuori fascia free), orcarouter (crediti finiti). Il gruppo non"
echo "  era rotto: era senza benzina. La scala code e quella che ha tenuto."
echo '```'
echo

echo "<!-- fine ripristina_deepseek -->"
