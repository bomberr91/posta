#!/usr/bin/env bash
# collaudo_pack.sh — chiede al cervello di rispondere USANDO i pack, uno per uno.
# Serve a sapere due cose, senza toccare niente:
#   · il pack risponde davvero? (e in quanto tempo)
#   · chi ha risposto per primo (il gradino che funziona) e chi e' stato scartato
# Richieste minuscole ("rispondi solo OK"), cosi' non si consuma nulla di utile.
set -u
echo "## Collaudo dei pack — $(date '+%d/%m/%Y %H:%M')"
echo

echo "### 0. il cervello è su?"
curl -fsS -m 15 http://127.0.0.1:20129/salute 2>/dev/null | head -c 300
echo
echo

for G in deepseek code catena; do
  echo "### pack \`$G\`"
  echo "- gradini dichiarati: $(grep -c "^$G =" "$HOME/posta/portiere_gruppi.txt" 2>/dev/null)"
  INIZIO=$(date +%s)
  RISPOSTA=$(curl -sS -m 180 http://127.0.0.1:20129/v1/chat/completions \
    -H "Content-Type: application/json" \
    -d "{\"model\":\"$G\",\"messages\":[{\"role\":\"user\",\"content\":\"Rispondi solo con la parola OK\"}],\"max_tokens\":16}" 2>&1)
  FINE=$(date +%s)
  echo "- tempo: $((FINE - INIZIO)) s"
  echo "- risposta grezza (primi 500 caratteri):"
  echo '```json'
  printf '%s\n' "$RISPOSTA" | head -c 500
  echo
  echo '```'
  echo
done

echo "### chi ha risposto (dal registro del portiere)"
LOG="$HOME/posta/portiere_log.jsonl"
if [ -f "$LOG" ]; then
  echo '```'
  tail -12 "$LOG" | python3 -c '
import json, sys
for riga in sys.stdin:
    riga = riga.strip()
    if not riga:
        continue
    try:
        d = json.loads(riga)
    except Exception:
        continue
    print("- %s · %s · %s · %sms" % (
        d.get("quando", d.get("ts", "?")),
        d.get("tipo", "?"),
        d.get("provider", "?"),
        d.get("ms", "?")))
' 2>/dev/null
  echo '```'
else
  echo "- non trovo il registro"
fi
echo
echo "### la catena di OpenCode nel registro del plugin (ultime 5 righe)"
for L in /mnt/c/Users/*/.config/opencode/cervello-fallback.log; do
  [ -f "$L" ] || continue
  echo '```'
  tail -5 "$L"
  echo '```'
done
echo
echo "<!-- fine collaudo_pack -->"
