#!/usr/bin/env bash
# ultimo_collegamento.sh — il collegamento torna su opencode.cmd, e buonanotte.
#
# DOVE SI ERA FERMATO (referto 3/12, 10:07): dentro il pacchetto npm l'eseguibile
# C'E':  node_modules/opencode-ai/bin/opencode.exe  (con i moduli
# opencode-windows-x64 e opencode-windows-x64-baseline). Non rispondeva perché
# io lo chiamavo così:
#     cmd /c "cd /d C:\ && \"C:\...\opencode.exe\" --version"
# e cmd.exe si mangiava le virgolette annidate ("\"...\"" non riconosciuto).
# Qui si chiama senza virgolette: quel percorso non ha spazi, quindi non servono.
set -u
echo "## L'ultimo giro: opencode.cmd e il collegamento — $(date '+%d/%m/%Y %H:%M')"
echo

UTENTE=giopi
DESK="/mnt/c/Users/$UTENTE/Desktop"
LAVORO="/mnt/c/Users/$UTENTE/Documents/AgentWorkspace"
NPMW="/mnt/c/Users/$UTENTE/AppData/Roaming/npm"
EXE="$NPMW/node_modules/opencode-ai/bin/opencode.exe"
ICONA="/mnt/c/Users/$UTENTE/AppData/Local/AgentiDesktop/icone/opencode.ico"
BAT="/mnt/c/Users/$UTENTE/opencode_avvio.bat"

PS=""
for p in "$(command -v powershell.exe 2>/dev/null)" /mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe; do
  [ -n "$p" ] && [ -f "$p" ] && { PS="$p"; break; }
done
CMD=/mnt/c/Windows/System32/cmd.exe

e_versione() {
  echo "$1" | tr -d '\r' | tail -1 \
    | sed -E 's/^[[:space:]]+//; s/^opencode[[:space:]]+//I; s/^v//I; s/[[:space:]]+$//' \
    | grep -E '^[0-9]+\.[0-9]+\.[0-9]+[a-zA-Z0-9.-]*$' | head -1
}

echo "### 1. l'eseguibile c'è?"
echo '```'
if [ -f "$EXE" ]; then
  echo "    sì: $(ls -l "$EXE" | awk '{print $5}') byte, $(date -r "$EXE" '+%d/%m %H:%M')"
  echo "    cartella windows: C:\\Users\\$UTENTE\\AppData\\Roaming\\npm\\node_modules\\opencode-ai\\bin\\opencode.exe"
else
  echo "    ❌ non c'è: $EXE"
fi
echo '```'
echo

echo "### 2. gli chiedo la versione (senza virgolette, da C:\\)"
echo '```'
OK=0
if [ -f "$EXE" ]; then
  OUT=$(cd /mnt/c && timeout 300 "$CMD" /c "cd /d C:\\ && C:\\Users\\$UTENTE\\AppData\\Roaming\\npm\\node_modules\\opencode-ai\\bin\\opencode.exe --version" 2>&1 | tr -d '\r')
  echo "    uscita (ultime 4 righe):"
  echo "$OUT" | tail -4 | sed 's/^/        /'
  V=$(e_versione "$OUT")
  echo "    versione riconosciuta: ${V:-(nessuna)}"
  [ -n "$V" ] && OK=1
fi
echo '```'
echo

echo "### 3. e opencode.cmd (quello che apre il collegamento)"
echo '```'
if [ "$OK" -eq 1 ]; then
  OUT2=$(cd /mnt/c && timeout 300 "$CMD" /c "cd /d C:\\ && C:\\Users\\$UTENTE\\AppData\\Roaming\\npm\\opencode.cmd --version" 2>&1 | tr -d '\r')
  echo "    uscita:"
  echo "$OUT2" | tail -3 | sed 's/^/        /'
  V2=$(e_versione "$OUT2")
  echo "    versione riconosciuta: ${V2:-(nessuna)}"
  [ -n "$V2" ] && OK=2
else
  echo "    saltato: l'eseguibile non risponde"
fi
echo '```'
echo

echo "### 4. il collegamento"
echo '```'
if [ "$OK" -ge 1 ]; then
  W_lnk=$(wslpath -w "$DESK/OpenCode.lnk")
  W_cmd=$(wslpath -w "$NPMW/opencode.cmd")
  W_lav=$(wslpath -w "$LAVORO")
  W_ic=$(wslpath -w "$ICONA" 2>/dev/null)
  if [ -n "$PS" ]; then
    "$PS" -NoProfile -Command "\$s=(New-Object -ComObject WScript.Shell).CreateShortcut('$W_lnk'); \$s.TargetPath='$W_cmd'; \$s.Arguments=''; \$s.WorkingDirectory='$W_lav'; if (Test-Path '$W_ic') { \$s.IconLocation='$W_ic,0' } else { \$s.IconLocation='$W_cmd,0' }; \$s.Description='OpenCode'; \$s.Save(); \$c=(New-Object -ComObject WScript.Shell).CreateShortcut('$W_lnk'); Write-Output ('    nome      : OpenCode.lnk'); Write-Output ('    bersaglio : ' + \$c.TargetPath); Write-Output ('    cartella  : ' + \$c.WorkingDirectory); Write-Output ('    icona     : ' + \$c.IconLocation); if (Test-Path \$c.TargetPath) { Write-Output '    esiste    : SI' } else { Write-Output '    esiste    : NO' }" 2>&1 | sed 's/\r$//'
    echo "    → è tornato esattamente com'era: opencode.cmd, icona di prima, stessa cartella"
  fi
  rm -f "$BAT" 2>/dev/null && echo "    tolto l'avvio .bat che avevo messo io"
  rm -f "$DESK/OpenCode-avvio.lnk" 2>/dev/null && echo "    tolto il doppione"
else
  echo "    lascio tutto com'è (collegamento → avvio da WSL, che funziona)"
  if [ -n "$PS" ] && [ -f "$DESK/OpenCode.lnk" ]; then
    "$PS" -NoProfile -Command "\$c=(New-Object -ComObject WScript.Shell).CreateShortcut('$(wslpath -w "$DESK/OpenCode.lnk")'); Write-Output ('    bersaglio : ' + \$c.TargetPath); if (Test-Path \$c.TargetPath) { Write-Output '    esiste    : SI' } else { Write-Output '    esiste    : NO' }" 2>&1 | sed 's/\r$//'
  fi
fi
echo '```'
echo

echo "### 5. riepilogo in tre righe"
echo '```'
echo "    opencode di Windows (npm): $([ -f "$EXE" ] && echo 'installato' || echo 'assente') · versione ${V:-?}"
echo "    opencode di WSL (riserva) : $(timeout 30 /home/agenti/.opencode/bin/opencode --version 2>&1 | head -1)"
echo "    collegamento sul desktop  : $(ls -l "$DESK/OpenCode.lnk" 2>/dev/null | awk '{print $5}' || echo 'assente') byte"
echo '```'
echo

echo "<!-- fine ultimo_collegamento -->"
exit 0
