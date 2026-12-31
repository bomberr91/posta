#!/bin/bash
# scorta_motore.sh — guardiano del MOTORE (OmniRoute, porta 20128).
#
# 3/11 sera: era un guardiano MUTO. Avviava OmniRoute in loop e non scriveva
# NULLA: se il processo restava vivo ma la porta 20128 non saliva, nessuno se
# ne accorgeva e il portiere cadeva sul fallback (rotta motore-mappato morta).
# Il cervello invece ha un guardiano che parla (/tmp/scorta_cervello.log).
#
# 31/12: riscrittura dopo il caso del motore APPESO (porta aperta, HTTP muto).
#   - il vecchio script teneva `omniroute` in PRIMO PIANO dentro flock: il
#     controllo porta era DOPO, quindi finche' il processo restava vivo (anche
#     bloccato) il guardiano non controllava mai nulla;
#   - il controllo era solo TCP (/dev/tcp): un server appeso risulta "vivo";
#   - `pkill -f 'node.*omniroute'` non prendeva il figlio "omniroute (v)";
# Ora: avvio staccato, controllo HTTP vero, riavvio dopo SOGLIA controlli muti,
# attesa lunga in avvio (il cold start lento puo' durare 15+ minuti su I/O carico),
# e spegnimento dei PID espliciti (pidfile + pgrep verificato su /proc).
#
# Il pkill sta in un file di script e non in linea: in linea uccide la shell
# che lo esegue (è successo il 1/11).
LOG=/tmp/scorta_motore.log
HEALTH="http://127.0.0.1:20128/api/monitoring/health"
say(){ echo "[$(date '+%d/%m %H:%M')] $*" >> "$LOG"; }

# un solo guardiano alla volta (il lock resta nel fd 9 del guardiano, NON dei figli)
exec 9>/tmp/scorta_motore.lk
if ! flock -n 9; then
  exit 0
fi

salute(){ curl -fsS -m 8 -o /dev/null "$HEALTH" >/dev/null 2>&1; }

# pattern che prende wrapper node, bash -c e il figlio "omniroute (v...)"
# ma NON questo script (scorta_motore.sh non contiene "omniroute")
PATTERN='(^|[ /])omniroute([ (]|$)'

processo_vivo(){ pgrep -f "$PATTERN" >/dev/null 2>&1; }

e_omniroute(){
  [ -r "/proc/$1/cmdline" ] || return 1
  tr '\0' ' ' < "/proc/$1/cmdline" 2>/dev/null | grep -q 'omniroute'
}

elenca_pid(){
  {
    for f in "$HOME/.omniroute/server/.pid" "$HOME/.omniroute/supervisor/.pid"; do
      if [ -r "$f" ]; then
        p=$(tr -dc '0-9' < "$f")
        [ -n "$p" ] && e_omniroute "$p" && echo "$p"
      fi
    done
    pgrep -f "$PATTERN" 2>/dev/null
  } | grep -E '^[0-9]+$' | sort -u
}

ferma_motore(){
  local pids pid i
  pids=$(elenca_pid)
  for pid in $pids; do
    [ "$pid" = "$$" ] && continue
    kill -TERM "$pid" >/dev/null 2>&1 || true
  done
  for i in $(seq 1 10); do
    sleep 1
    [ -z "$(elenca_pid)" ] && break
  done
  pids=$(elenca_pid)
  for pid in $pids; do
    [ "$pid" = "$$" ] && continue
    kill -KILL "$pid" >/dev/null 2>&1 || true
  done
}

avvia_motore(){
  say "avvio OmniRoute (log in $LOG)"
  nohup setsid bash -c '. ~/.nvm/nvm.sh; OMNIROUTE_SERVER_HOST=127.0.0.1 OMNIROUTE_READY_TIMEOUT_MS=180000 omniroute' >> "$LOG" 2>&1 < /dev/null 9>&- &
  IN_AVVIO=1
  INIZIO_AVVIO=$(date +%s)
  MORTI=0
}

say "guardiano avviato (pid $$)"
MORTI=0
IN_AVVIO=0
INIZIO_AVVIO=0
SOGLIA=4
ATTESA_AVVIO=1200

if salute; then
  say "motore già sano (HTTP 200)"
else
  if processo_vivo; then
    say "motore presente ma HTTP non risponde: lo controllo"
  else
    avvia_motore
  fi
fi

while true; do
  sleep 30
  if salute; then
    if [ "$IN_AVVIO" = "1" ]; then
      say "motore risorto e risponde via HTTP"
    elif [ "$MORTI" -gt 0 ]; then
      say "motore di nuovo sano dopo $MORTI controlli muti"
    fi
    IN_AVVIO=0
    MORTI=0
    continue
  fi

  # non risponde via HTTP
  if [ "$IN_AVVIO" = "1" ]; then
    if ! processo_vivo; then
      say "motore uscito durante l'avvio: lo riavvio"
      ferma_motore
      avvia_motore
      continue
    fi
    ORA=$(date +%s)
    if [ $((ORA - INIZIO_AVVIO)) -lt "$ATTESA_AVVIO" ]; then
      continue
    fi
    say "motore non risponde dopo $((ATTESA_AVVIO/60)) min di avvio: lo riavvio"
    ferma_motore
    avvia_motore
    continue
  fi

  if ! processo_vivo; then
    say "motore assente: lo riavvio"
    ferma_motore
    avvia_motore
    continue
  fi

  MORTI=$((MORTI+1))
  if [ "$MORTI" = "1" ]; then
    say "porta 20128 aperta ma HTTP non risponde (controllo 1/$SOGLIA)"
  fi
  if [ "$MORTI" -ge "$SOGLIA" ]; then
    say "motore bloccato (HTTP muto per $SOGLIA controlli): lo riavvio"
    ferma_motore
    avvia_motore
  fi
done
