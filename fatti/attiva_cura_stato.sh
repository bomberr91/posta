#!/usr/bin/env bash
# attiva_cura_stato.sh — riavvio il cervello per far entrare la cura dello stato.
#
# La cura è GIÀ dentro cervello.py (verificata il 2/12 alle 22:26:
# `_stato_sostituisci` alla riga 572, zero righe col vecchio
# `STATO_FILE + ".tmp"`, il file compila). Ma il processo in memoria ha ancora
# il codice vecchio: un long-running non si aggiorna da solo.
#
# Qui: si uccide il cervello UNA volta, si aspetta che torni (il guardiano lo
# risuscita col codice nuovo), e se non torna entro 2 minuti lo avvio io.
# Poi si verifica: /salute, una domanda vera, e il conteggio degli
# `errore-stato` PRIMA e DOPO.
set -u
echo "## Attivo la cura dello stato (riavvio del cervello) — $(date '+%d/%m/%Y %H:%M')"
echo
cd "$HOME/posta" || { echo "❌ non trovo ~/posta"; echo; echo "<!-- fine attiva_cura_stato -->"; exit 0; }

echo "### 1. la cura è nel file?"
echo '```'
if grep -q "_stato_sostituisci" cervello.py 2>/dev/null; then
  echo "sì — temporaneo unico presente (riga $(grep -n 'def _stato_sostituisci' cervello.py | cut -d: -f1))"
else
  echo "❌ NO: la cura non è nel file. NON riavvio niente (non servirebbe a nulla)."
  echo '```'
  echo
  echo "<!-- fine attiva_cura_stato -->"
  exit 0
fi
echo "righe col vecchio difetto (deve essere 0): $(grep -c 'STATO_FILE + \".tmp\"' cervello.py)"
echo "errori di salvataggio nel registro PRIMA: $(grep -c 'errore-stato' portiere_log.jsonl 2>/dev/null)"
echo "sintassi: $(python3 -m py_compile cervello.py 2>&1 >/dev/null && echo ok || echo ROTTA)"
echo '```'
echo

echo "### 2. chi sta girando adesso"
echo '```'
ps -eo pid,etime,args 2>/dev/null | grep -E "cervello\.py" | grep -v grep | cut -c1-120 | sed 's/^/    /'
echo "    cervello risponde: $( (exec 3<>/dev/tcp/127.0.0.1/20129) 2>/dev/null && echo sì || echo no)"
echo '```'
echo

echo "### 3. riavvio (una volta sola)"
echo '```'
pkill -f '^python3 cervello\.py$' 2>/dev/null && echo "    chiesto di uscire al processo col nome esatto" || echo "    nessun processo con il nome esatto"
sleep 4
for i in $(seq 1 24); do
  if (exec 3<>/dev/tcp/127.0.0.1/20129) 2>/dev/null; then
    echo "    ✓ tornato dopo ~$((4 + i*5))s (l'ha risuscitato il guardiano)"
    break
  fi
  sleep 5
done
if ! (exec 3<>/dev/tcp/127.0.0.1/20129) 2>/dev/null; then
  echo "    il guardiano non l'ha tirato su: lo avvio io"
  nohup python3 cervello.py > /tmp/cervello.log 2>&1 &
  for i in $(seq 1 24); do
    sleep 5
    if (exec 3<>/dev/tcp/127.0.0.1/20129) 2>/dev/null; then
      echo "    ✓ tornato dopo ~$((i*5))s (avviato da me)"; break
    fi
  done
fi
echo '```'
echo

echo "### 4. è vivo e sano?"
echo '```'
if (exec 3<>/dev/tcp/127.0.0.1/20129) 2>/dev/null; then
  echo -n "    /salute: "
  timeout 30 curl -sS -m 30 http://127.0.0.1:20129/salute 2>/dev/null | head -c 260
  echo
  echo -n "    una domanda vera (al gruppo code, che stanotte regge): "
  timeout 240 curl -sS -m 240 -X POST 'http://127.0.0.1:20129/v1/chat/completions' \
    -H 'Content-Type: application/json' \
    -d '{"model":"code","messages":[{"role":"user","content":"Rispondi solo: pronto"}],"max_tokens":900}' \
    2>&1 | head -c 300
  echo
else
  echo "    ❌ la porta 20129 non risponde: guarda /tmp/cervello.log"
  tail -8 /tmp/cervello.log 2>/dev/null | sed 's/^/        /'
fi
echo '```'
echo

echo "### 5. dopo il riavvio"
echo '```'
echo "    errori di salvataggio nel registro DOPO: $(grep -c 'errore-stato' portiere_log.jsonl 2>/dev/null)"
echo "    processo in vita:"
ps -eo pid,etime,args 2>/dev/null | grep -E "^ *[0-9]+ +[0-9:]+ python3 cervello\.py" | cut -c1-100 | sed 's/^/        /'
echo "    ultima riga del registro:"
tail -1 portiere_log.jsonl 2>/dev/null | cut -c1-200 | sed 's/^/        /'
echo '```'
echo

echo "<!-- fine attiva_cura_stato -->"
exit 0
