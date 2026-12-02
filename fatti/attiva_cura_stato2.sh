#!/usr/bin/env bash
# attiva_cura_stato2.sh — riavvio il cervello SUL PROCESSO VERO.
#
# PERCHÉ IL PRIMO TENTATIVO NON HA FATTO NIENTE (2/12, 22:29):
# avevo cercato `^python3 cervello\.py$`, ma il cervello gira col python del
# venv:
#     257708  03:24:46  /home/agenti/venv_cervello/bin/python cervello.py
# Quindi il pkill non ha trovato nessuno, la porta era già aperta e lo script
# ha scritto "tornato dopo ~9s": falso. Il processo vecchio (col codice vecchio)
# è ancora lì. Qui si cerca per NOME DEL FILE nel comando, si stampa il PID
# PRIMA e DOPO (se il PID non cambia, il riavvio non è avvenuto), e se il
# guardiano non lo tira su si rilancia con la STESSA riga di comando.
set -u
echo "## Attivo la cura dello stato, al secondo giro — $(date '+%d/%m/%Y %H:%M')"
echo
cd "$HOME/posta" || { echo "❌ non trovo ~/posta"; echo; echo "<!-- fine attiva_cura_stato2 -->"; exit 0; }

trovapids() {
  # Un processo è "il cervello" solo se DUE cose sono vere insieme:
  #   1. il suo ESEGUIBILE è un python (letto da /proc/PID/exe, non dal testo
  #      della riga di comando: altrimenti basta che un comando NOMINI
  #      cervello.py per essere preso e ucciso — è successo nel collaudo,
  #      dove la shell dello script conteneva quella parola);
  #   2. la sua riga di comando nomina cervello.py.
  # Si escludono se stesso e il padre.
  for d in /proc/[0-9]*; do
    pid=${d#/proc/}
    [ "$pid" = "$$" ] && continue
    [ "$pid" = "$PPID" ] && continue
    exe=$(readlink "$d/exe" 2>/dev/null) || continue
    case "$exe" in
      *python*) ;;
      *) continue ;;
    esac
    cmd=$(tr '\0' ' ' < "$d/cmdline" 2>/dev/null) || continue
    case "$cmd" in
      *cervello.py*) echo "$pid $cmd" ;;
    esac
  done
}

echo "### 1. la cura è nel file?"
echo '```'
if ! grep -q "_stato_sostituisci" cervello.py 2>/dev/null; then
  echo "❌ la cura NON è nel file: non riavvio niente"
  echo '```'
  echo
  echo "<!-- fine attiva_cura_stato2 -->"
  exit 0
fi
echo "sì: temporaneo unico alla riga $(grep -n 'def _stato_sostituisci' cervello.py | cut -d: -f1)"
echo "vecchio difetto (deve essere 0): $(grep -c 'STATO_FILE + \".tmp\"' cervello.py)"
echo "errore-stato nel registro, PRIMA: $(grep -c 'errore-stato' portiere_log.jsonl 2>/dev/null)"
echo '```'
echo

echo "### 2. il processo vero, PRIMA"
echo '```'
PRIMA=$(trovapids)
if [ -z "$PRIMA" ]; then
  echo "nessun processo trovato per nome"
else
  echo "$PRIMA" | cut -c1-140 | sed 's/^/    /'
fi
PIDPRIMA=$(echo "$PRIMA" | head -1 | cut -d' ' -f1)
CMDLINE=$(echo "$PRIMA" | head -1 | cut -d' ' -f2-)
echo "    PID prima: ${PIDPRIMA:-nessuno}"
echo "    riga di comando: ${CMDLINE:-nessuna}"
echo '```'
echo
if [ -z "$PIDPRIMA" ]; then
  echo "Niente da riavviare: non c'è nessun cervello in piedi."
  echo '```'
  echo
  echo "<!-- fine attiva_cura_stato2 -->"
  exit 0
fi

# la cartella in cui gira, per rilanciarlo uguale
CWDPRIMA=$(readlink "/proc/$PIDPRIMA/cwd" 2>/dev/null)

echo "### 3. riavvio (TERM, poi se non muore KILL)"
echo '```'
kill -TERM $PIDPRIMA 2>/dev/null && echo "    mandato TERM a $PIDPRIMA" || echo "    TERM non riuscito"
VIVO=1
for i in $(seq 1 6); do
  sleep 2
  [ -d "/proc/$PIDPRIMA" ] || { VIVO=0; echo "    uscito dopo ~$((i*2))s"; break; }
done
if [ "$VIVO" -eq 1 ]; then
  echo "    ancora vivo: mando KILL"
  kill -9 $PIDPRIMA 2>/dev/null
  sleep 3
fi
echo '```'
echo

echo "### 4. aspetto che torni (max 150s)"
echo '```'
TORNATO=0
for i in $(seq 1 30); do
  sleep 5
  if (exec 3<>/dev/tcp/127.0.0.1/20129) 2>/dev/null; then
    TORNATO=1
    echo "    porta 20129 aperta dopo ~$((i*5))s"
    break
  fi
done
if [ "$TORNATO" -ne 1 ]; then
  echo "    il guardiano non l'ha tirato su: lo rilancio con la STESSA riga di comando"
  cd "${CWDPRIMA:-$HOME/posta}" 2>/dev/null || cd "$HOME/posta"
  setsid nohup $CMDLINE > /tmp/cervello.log 2>&1 &
  for i in $(seq 1 24); do
    sleep 5
    if (exec 3<>/dev/tcp/127.0.0.1/20129) 2>/dev/null; then
      TORNATO=1; echo "    tornato dopo ~$((i*5))s (rilanciato da me)"; break
    fi
  done
fi
echo '```'
echo

echo "### 5. la prova che è un processo NUOVO (il PID deve essere cambiato)"
echo '```'
DOPO=$(trovapids)
PIDDOPO=$(echo "$DOPO" | head -1 | cut -d' ' -f1)
echo "    PID prima:  ${PIDPRIMA:-nessuno}"
echo "    PID dopo:   ${PIDDOPO:-nessuno}"
if [ -n "$PIDDOPO" ] && [ "$PIDDOPO" != "$PIDPRIMA" ]; then
  echo "    ✓ è un processo NUOVO: adesso gira il codice con la cura"
else
  echo "    ❌ il PID non è cambiato (o non c'è): la cura NON è attiva"
fi
echo "$DOPO" | cut -c1-140 | sed 's/^/    /'
echo '```'
echo

echo "### 6. è vivo e sano?"
echo '```'
if (exec 3<>/dev/tcp/127.0.0.1/20129) 2>/dev/null; then
  echo -n "    /salute: "
  timeout 30 curl -sS -m 30 http://127.0.0.1:20129/salute 2>/dev/null | head -c 240
  echo
  echo -n "    una domanda vera al gruppo code: "
  timeout 240 curl -sS -m 240 -X POST 'http://127.0.0.1:20129/v1/chat/completions' \
    -H 'Content-Type: application/json' \
    -d '{"model":"code","messages":[{"role":"user","content":"Rispondi solo: pronto"}],"max_tokens":900}' \
    2>&1 | head -c 300
  echo
  echo -n "    e una al gruppo deepseek: "
  timeout 240 curl -sS -m 240 -X POST 'http://127.0.0.1:20129/v1/chat/completions' \
    -H 'Content-Type: application/json' \
    -d '{"model":"deepseek","messages":[{"role":"user","content":"Rispondi solo: pronto"}],"max_tokens":900}' \
    2>&1 | head -c 300
  echo
else
  echo "    ❌ la porta 20129 non risponde: guarda /tmp/cervello.log"
  tail -8 /tmp/cervello.log 2>/dev/null | sed 's/^/        /'
fi
echo '```'
echo

echo "### 7. dopo il riavvio"
echo '```'
echo "    errore-stato nel registro, DOPO: $(grep -c 'errore-stato' portiere_log.jsonl 2>/dev/null)"
echo "    ultime righe del registro:"
tail -3 portiere_log.jsonl 2>/dev/null | cut -c1-190 | sed 's/^/        /'
echo '```'
echo

echo "<!-- fine attiva_cura_stato2 -->"
exit 0
