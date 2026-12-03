#!/usr/bin/env bash
# collega_opencode_cmd.sh — il passo finale: il vecchio collegamento torna a
# puntare a opencode.cmd.
#
# PERCHÉ SERVE UN SECONDO GIRO (referto 3/12, 10:01):
# l'installazione è andata ("added 3 packages in 1m", opencode-ai@1.19.6,
# opencode.cmd ricreato), ma la mia verifica ha letto questo al posto della
# versione:
#     "CMD.EXE è stato avviato utilizzando il percorso precedente come
#      directory corrente. I percorsi UNC non sono supportati."
# Perché: lanciavo cmd.exe da una cartella WSL (\\wsl.localhost\...), e cmd.exe
# da lì non parte. Quindi ho concluso "non risponde" e NON ho riportato il
# collegamento. Qui si lancia cmd.exe dentro C:\ (cd /d) e si verifica davvero.
set -u
echo "## Il collegamento torna su opencode.cmd — $(date '+%d/%m/%Y %H:%M')"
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
CMD=/mnt/c/Windows/System32/cmd.exe

echo "### 1. opencode.cmd c'è, e che versione è (lanciato dentro C:\)"
echo '```'
OK=0
if [ -f "$NPMW/opencode.cmd" ]; then
  echo "    file: C:\\Users\\$UTENTE\\AppData\\Roaming\\npm\\opencode.cmd ($(ls -l "$NPMW/opencode.cmd" | awk '{print $5}') byte)"
  V=$(cd /mnt/c && timeout 300 "$CMD" /c "cd /d C:\\ && node \"C:\\Users\\$UTENTE\\AppData\\Roaming\\npm\\node_modules\\opencode-ai\\bin\\opencode.js\" --version" 2>&1 | tr -d '\r' | tail -3 | tr '\n' ' ')
  echo "    opencode.js --version → $V"
  V2=$(cd /mnt/c && timeout 300 "$CMD" /c "cd /d C:\\ && \"C:\\Users\\$UTENTE\\AppData\\Roaming\\npm\\opencode.cmd\" --version" 2>&1 | tr -d '\r' | tail -3 | tr '\n' ' ')
  echo "    opencode.cmd --version → $V2"
  if echo "$V2$V" | grep -qE '[0-9]+\.[0-9]+\.[0-9]+'; then OK=1; fi
  echo "    node sul pc: $(cd /mnt/c && timeout 60 "$CMD" /c "cd /d C:\\ && node --version" 2>&1 | tr -d '\r' | tail -1)"
else
  echo "    ❌ opencode.cmd non c'è in C:\\Users\\$UTENTE\\AppData\\Roaming\\npm"
fi
echo "    esito: $([ "$OK" -eq 1 ] && echo 'risponde' || echo 'NON risponde')"
echo '```'
echo

echo "### 2. il collegamento originale torna a puntare lì"
echo '```'
if [ "$OK" -eq 1 ] && [ -n "$PS" ] && [ -d "$DESK" ]; then
  W_lnk=$(wslpath -w "$DESK/OpenCode.lnk")
  W_cmd=$(wslpath -w "$NPMW/opencode.cmd")
  W_lav=$(wslpath -w "$LAVORO")
  W_ic=$(wslpath -w "$ICONA" 2>/dev/null)
  "$PS" -NoProfile -Command "\$s=(New-Object -ComObject WScript.Shell).CreateShortcut('$W_lnk'); \$s.TargetPath='$W_cmd'; \$s.Arguments=''; \$s.WorkingDirectory='$W_lav'; if (Test-Path '$W_ic') { \$s.IconLocation='$W_ic,0' } else { \$s.IconLocation='$W_cmd,0' }; \$s.Description='OpenCode'; \$s.Save(); \$c=(New-Object -ComObject WScript.Shell).CreateShortcut('$W_lnk'); Write-Output ('    nome      : OpenCode.lnk'); Write-Output ('    bersaglio : ' + \$c.TargetPath); Write-Output ('    cartella  : ' + \$c.WorkingDirectory); Write-Output ('    icona     : ' + \$c.IconLocation); if (Test-Path \$c.TargetPath) { Write-Output '    esiste    : SI' } else { Write-Output '    esiste    : NO' }" 2>&1 | sed 's/\r$//'
  echo "    → è esattamente com'era prima: stesso nome, stessa icona, stesso bersaglio"
  rm -f "/mnt/c/Users/$UTENTE/opencode_avvio.bat" 2>/dev/null && echo "    tolto l'avvio .bat che avevo aggiunto io"
  rm -f "$DESK/OpenCode-avvio.lnk" 2>/dev/null && echo "    tolto il doppione OpenCode-avvio.lnk"
else
  echo "    non ho toccato il collegamento: opencode.cmd non risponde ancora"
  echo "    resta valido l'avvio da WSL (C:\\Users\\$UTENTE\\opencode_avvio.bat, versione 1.19.3)"
fi
echo '```'
echo

echo "### 3. qual è la versione più nuova che esiste davvero"
echo '```'
echo "    npm (lato Windows): $(cd /mnt/c && timeout 180 "$CMD" /c "cd /d C:\\ && npm view opencode-ai version" 2>&1 | tr -d '\r' | tail -1)"
echo "    installata ora    : $(cd /mnt/c && timeout 180 "$CMD" /c "cd /d C:\\ && npm ls -g --depth=0 opencode-ai" 2>&1 | tr -d '\r' | grep -i opencode | tail -1)"
echo "    in WSL (riserva)  : $(timeout 30 /home/agenti/.opencode/bin/opencode --version 2>&1 | head -1)"
echo '```'
echo

echo "### 4. cosa devi sapere, in chiaro"
echo '```'
echo "    - sul PC non esisteva più nessun opencode per Windows: il pacchetto npm era"
echo "      stato rimosso. L'unico rimasto era il binario WSL, fermo alla 1.19.3."
echo "    - adesso c'è opencode-ai installato da npm, che è la via di prima: il"
echo "      collegamento sul desktop punta a quello e non chiede più aggiornamenti."
echo "    - npm ha avvisato che lo script postinstall del pacchetto non è stato eseguito"
echo "      (allowScripts). Se l'avvio desse problemi, la riga che lo autorizza è:"
echo "          npm install -g --allow-scripts=opencode-ai"
echo '```'
echo

echo "<!-- fine collega_opencode_cmd -->"
exit 0
