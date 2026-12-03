#!/usr/bin/env bash
# rimetti_opencode_windows.sh — rimetto opencode dove stava, e il vecchio
# collegamento torna a puntare a quello.
#
# I FATTI (referto del 3/12, 10:00):
#   - in WSL c'è UN solo opencode: /home/agenti/.opencode/bin/opencode = 1.19.3
#     (186 MB, 16/10) — è vecchio, ed è per questo che chiede l'aggiornamento
#   - il vecchio collegamento puntava a
#       C:\Users\giopi\AppData\Roaming\npm\opencode.cmd
#     e quel pacchetto (node_modules/opencode-ai) NON c'è più: è stato rimosso
#   - in quella stessa cartella npm ci sono ancora ccusage.cmd, agenttrace.cmd,
#     dashclaw.cmd… quindi npm su Windows C'È e funziona
#
# Qui: si guarda cosa c'è, si reinstallà `opencode-ai` con npm per Windows
# (la stessa via di prima), si verifica che risponda, e SOLO se risponde si
# riporta il collegamento originale a puntare a opencode.cmd — cioè com'era.
# Se non riesce, resta in piedi l'avvio da WSL e lo dice.
set -u
echo "## Rimetto opencode su Windows e il vecchio collegamento — $(date '+%d/%m/%Y %H:%M')"
echo

UTENTE=giopi
DESK="/mnt/c/Users/$UTENTE/Desktop"
LAVORO="/mnt/c/Users/$UTENTE/Documents/AgentWorkspace"
NPMW="/mnt/c/Users/$UTENTE/AppData/Roaming/npm"
ICONA="/mnt/c/Users/$UTENTE/AppData/Local/AgentiDesktop/icone/opencode.ico"

PS=""
for p in "$(command -v powershell.exe 2>/dev/null)" /mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe; do
  [ -n "$p" ] && [ -f "$p" ] && { PS="$p"; break; }
done
CMD=""
for c in /mnt/c/Windows/System32/cmd.exe; do [ -f "$c" ] && { CMD="$c"; break; }; done

echo "### 1. node e npm su Windows ci sono?"
echo '```'
if [ -n "$CMD" ]; then
  echo "    node: $(timeout 60 "$CMD" /c "node --version" 2>&1 | tr -d '\r' | head -1)"
  echo "    npm : $(timeout 90 "$CMD" /c "npm --version" 2>&1 | tr -d '\r' | head -1)"
  echo "    quale opencode-ai c'è da npm: $(timeout 180 "$CMD" /c "npm view opencode-ai version" 2>&1 | tr -d '\r' | head -3 | tr '\n' ' ')"
else
  echo "    cmd.exe non raggiungibile da WSL: non posso usare npm di Windows"
fi
echo '```'
echo

echo "### 2. installo opencode-ai per Windows (come prima)"
echo '```'
if [ -z "$CMD" ]; then
  echo "    saltato: niente cmd.exe"
  OK=0
else
  timeout 900 "$CMD" /c "npm install -g opencode-ai" 2>&1 | tr -d '\r' | tail -12 | sed 's/^/    /'
  echo
  if [ -f "$NPMW/opencode.cmd" ]; then
    echo "    opencode.cmd è tornato al suo posto"
    V=$(timeout 180 "$CMD" /c "$(wslpath -w "$NPMW/opencode.cmd")" --version 2>&1 | tr -d '\r' | head -2 | tr '\n' ' ')
    echo "    opencode.cmd --version → $V"
    echo "$V" | grep -qE '[0-9]+\.[0-9]+\.[0-9]+' && OK=1 || OK=0
  else
    echo "    ❌ opencode.cmd non è stato creato"
    OK=0
  fi
fi
echo '```'
echo

echo "### 3. com'era il collegamento, e come lo rimetto"
echo '```'
if [ "$OK" -eq 1 ] && [ -n "$PS" ] && [ -d "$DESK" ]; then
  W_lnk=$(wslpath -w "$DESK/OpenCode.lnk")
  W_cmd=$(wslpath -w "$NPMW/opencode.cmd")
  W_lav=$(wslpath -w "$LAVORO")
  W_ic=$(wslpath -w "$ICONA" 2>/dev/null)
  "$PS" -NoProfile -Command "\$s=(New-Object -ComObject WScript.Shell).CreateShortcut('$W_lnk'); \$s.TargetPath='$W_cmd'; \$s.Arguments=''; \$s.WorkingDirectory='$W_lav'; if (Test-Path '$W_ic') { \$s.IconLocation='$W_ic,0' } else { \$s.IconLocation='$W_cmd,0' }; \$s.Description='OpenCode'; \$s.Save(); \$c=(New-Object -ComObject WScript.Shell).CreateShortcut('$W_lnk'); Write-Output ('    bersaglio : ' + \$c.TargetPath); Write-Output ('    cartella  : ' + \$c.WorkingDirectory); Write-Output ('    icona     : ' + \$c.IconLocation); if (Test-Path \$c.TargetPath) { Write-Output '    esiste    : SI' } else { Write-Output '    esiste    : NO' }" 2>&1 | sed 's/\r$//'
  echo "    il collegamento adesso punta a opencode.cmd: è esattamente com'era prima"
  rm -f "/mnt/c/Users/$UTENTE/opencode_avvio.bat" 2>/dev/null && echo "    tolto l'avvio .bat che avevo messo io (non serve più)"
else
  echo "    reinstallazione non riuscita: lascio il collegamento com'è adesso"
  echo "    (punta a C:\\Users\\$UTENTE\\opencode_avvio.bat, che usa il binario WSL 1.19.3)"
  grep -n "exec" "/mnt/c/Users/$UTENTE/opencode_avvio.bat" 2>/dev/null | head -3 | sed 's/^/        /'
fi
echo '```'
echo

echo "### 4. riepilogo"
echo '```'
echo "    opencode su Windows (npm): $([ -f "$NPMW/opencode.cmd" ] && echo 'presente' || echo 'assente')"
echo "    opencode in WSL: $(timeout 30 /home/agenti/.opencode/bin/opencode --version 2>&1 | head -1) (vecchio, resta come riserva)"
echo "    collegamento: $(ls -l "$DESK/OpenCode.lnk" 2>/dev/null | awk '{print $5" byte"}')"
echo '```'
echo

echo "### 5. se npm non ha potuto installare"
echo '```'
echo "    serve una di queste due cose, a mano, in PowerShell:"
echo "        npm install -g opencode-ai"
echo "    oppure, se manca node:"
echo "        https://nodejs.org  → installa la LTS, poi rifai il comando sopra"
echo "    dopo, il collegamento sul desktop funziona senza altre modifiche."
echo '```'
echo

echo "<!-- fine rimetti_opencode_windows -->"
exit 0
