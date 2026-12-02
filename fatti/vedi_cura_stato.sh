#!/usr/bin/env bash
# vedi_cura_stato.sh — perché `cura_stato` è uscita con 1? Solo diagnosi.
#
# Il referto del 2/12 dice: "✗ compito cura_stato FALLITO (exit 1): non
# dichiarato fatto". Ma il referto scritto dalla cura è stato poi sovrascritto
# dal tentativo successivo (cura_stato.py, che il postino ha passato a
# OpenCode come se fosse un prompt — colpa mia, non doveva stare in da_me).
# Qui si guarda dentro: la cura c'è o no? e se si rilancia, cosa dice?
#
# Esce SEMPRE 0: è una diagnosi, non un lavoro. Un lavoro che "fallisce"
# intasa la coda con tre tentativi inutili.
set -u
echo "## Cura dello stato: dentro il motore — $(date '+%d/%m/%Y %H:%M')"
echo
cd "$HOME/posta" || { echo "❌ non trovo ~/posta"; echo; echo "<!-- fine vedi_cura_stato -->"; exit 0; }

echo "### 1. la cura è dentro cervello.py?"
echo '```'
if grep -q "_stato_sostituisci" cervello.py 2>/dev/null; then
  echo "SÌ: c'è il temporaneo unico (_stato_sostituisci)"
else
  echo "NO: il file ha ancora il vecchio tmp = STATO_FILE + \".tmp\""
fi
grep -n "_STATO_LOCK_FILE\|def _stato_pulisci_tmp\|def _stato_sostituisci\|^def stato_salva\|^_stato_pulisci_tmp()" cervello.py 2>/dev/null | sed 's/^/    /'
echo
echo "riga del vecchio difetto (deve essere 0):"
echo "    $(grep -c 'STATO_FILE + ".tmp"' cervello.py 2>/dev/null)"
echo '```'
echo

echo "### 2. le copie di cervello.py"
echo '```'
ls -t cervello.py.bak_cura_stato_* 2>/dev/null | head -4 | sed 's/^/    /'
[ -z "$(ls -t cervello.py.bak_cura_stato_* 2>/dev/null)" ] && echo "    (nessuna copia: la cura non ha mai scritto)"
echo '```'
echo

echo "### 3. errori di salvataggio nel registro (se ci sono ancora, la cura non è attiva)"
echo '```'
grep -c 'errore-stato' portiere_log.jsonl 2>/dev/null | sed 's/^/    righe errore-stato in tutto: /'
grep 'errore-stato' portiere_log.jsonl 2>/dev/null | tail -3 | cut -c1-220 | sed 's/^/    /'
echo '```'
echo

echo "### 4. la sintassi del cervello"
echo '```'
if python3 -m py_compile cervello.py 2>/tmp/err_cervello.txt; then
  echo "    ✓ cervello.py compila"
else
  echo "    ❌ NON compila:"
  tail -4 /tmp/err_cervello.txt | sed 's/^/        /'
fi
echo '```'
echo

echo "### 5. rilancio la cura ADESSO, con l'uscita in chiaro"
echo '```'
PA=${HOME}/posta
PROG=/tmp/cura_stato/cura_stato.py
[ -f "$PROG" ] || PROG="$PA/cura_stato.py"
# se il programma non c'è, lo ritiro fuori dal suo stesso lanciatore
if [ ! -f "$PROG" ]; then
  for SORG in "$PA/fatti/cura_stato.sh" "$PA/da_me/cura_stato.sh"; do
    [ -f "$SORG" ] || continue
    mkdir -p /tmp/cura_stato
    awk '/^PYEOF$/{f=0} f{print} /cat > \/tmp\/cura_stato\/cura_stato.py/{f=1}' "$SORG" > "$PROG"
    [ -s "$PROG" ] && { echo "    (programma ritirato fuori da $SORG)"; break; }
  done
fi
if [ -f "$PROG" ]; then
  timeout 300 python3 "$PROG" > /tmp/out_cura_stato.txt 2>&1
  RC=$?
  tail -25 /tmp/out_cura_stato.txt
  echo "    --- uscita vera: $RC ---"
else
  echo "    il programma della cura non è su disco (/tmp/cura_stato/cura_stato.py)"
  echo "    → il job cura_stato.sh va rifatto dal ponte"
fi
echo '```'
echo

echo "### 6. riepilogo in una riga"
echo '```'
if grep -q "_stato_sostituisci" cervello.py 2>/dev/null; then
  echo "la cura È nel file; per attivarla serve il riavvio del cervello"
else
  echo "la cura NON è nel file: va riapplicata"
fi
echo '```'
echo

echo "<!-- fine vedi_cura_stato -->"
exit 0
