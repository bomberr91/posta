#!/usr/bin/env bash
# ripara_postinstall.sh — l'opencode di npm è installato ma INCOMPLETO.
#
# COSA È SUCCESSO (referto 3/12, 10:04):
# npm ha installato opencode-ai@1.19.6 ma ha bloccato il suo script di
# installazione:
#     npm warn install-scripts  opencode-ai@1.19.6 (postinstall: node ./postinstall.mjs)
# Quello script è quello che scarica il binario giusto per il sistema. Senza,
# `node opencode.js --version` va in errore. E il mio controllo l'ha preso per
# buono perché cercava tre numeri con i punti dentro l'uscita e ha trovato
# "Node.js v24.22.1" nella coda dell'errore. Errore mio, di nuovo lo stesso:
# un'uscita che CONTIENE una versione non è una versione.
#
# Qui:
#   1. si autorizza lo script e si rifà l'installazione
#   2. si prova opencode CHIEDENDOGLI LA VERSIONE, e si accetta solo una riga
#      che È una versione (^X.Y.Z$) — non una che la contiene
#   3. se risponde: il collegamento resta su opencode.cmd, com'era
#      se NON risponde: si rimette l'avvio da WSL e il collegamento punta lì,
#                       così il desktop non resta morto
set -u
echo "## opencode di npm: autorizzo lo script e verifico come si deve — $(date '+%d/%m/%Y %H:%M')"
echo

UTENTE=giopi
DESK="/mnt/c/Users/$UTENTE/Desktop"
LAVORO="/mnt/c/Users/$UTENTE/Documents/AgentWorkspace"
NPMW="/mnt/c/Users/$UTENTE/AppData/Roaming/npm"
ICONA="/mnt/c/Users/$UTENTE/AppData/Local/AgentiDesktop/icone/opencode.ico"
BAT="/mnt/c/Users/$UTENTE/opencode_avvio.bat"

PS=""
for p in "$(command -v powershell.exe 2>/dev/null)" /mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe; do
  [ -n "$p" ] && [ -f "$p" ] && { PS="$p"; break; }
done
CMD=/mnt/c/Windows/System32/cmd.exe

# una riga che È una versione, e basta
e_versione() {
  # accetta "1.19.6", "v1.19.6", "opencode 1.19.6" — e RIFIUTA qualunque riga che
  # parli d'altro (tipo "... Node.js v24.22.1" in coda a un errore)
  echo "$1" | tr -d '\r' | tail -1 \
    | sed -E 's/^[[:space:]]+//; s/^opencode[[:space:]]+//I; s/^v//I; s/[[:space:]]+$//' \
    | grep -E '^[0-9]+\.[0-9]+\.[0-9]+[a-zA-Z0-9.-]*$' | head -1
}

echo "### 1. autorizzo lo script e rifaccio l'installazione"
echo '```'
(cd /mnt/c && timeout 900 "$CMD" /c "cd /d C:\\ && npm install -g --allow-scripts=opencode-ai opencode-ai" 2>&1 | tr -d '\r' | tail -10 | sed 's/^/    /')
echo
echo "    pacchetto installato: $(cd /mnt/c && timeout 180 "$CMD" /c "cd /d C:\\ && npm ls -g --depth=0 opencode-ai" 2>&1 | tr -d '\r' | grep -i opencode | tail -1)"
echo '```'
echo

echo "### 2. la prova vera: gli chiedo la versione"
echo '```'
OUT=""
if [ -f "$NPMW/node_modules/opencode-ai/bin/opencode.js" ]; then
  OUT=$(cd /mnt/c && timeout 300 "$CMD" /c "cd /d C:\\ && node \"C:\\Users\\$UTENTE\\AppData\\Roaming\\npm\\node_modules\\opencode-ai\\bin\\opencode.js\" --version" 2>&1 | tr -d '\r')
  echo "    uscita grezza (ultime 4 righe):"
  echo "$OUT" | tail -4 | sed 's/^/        /'
else
  echo "    manca node_modules/opencode-ai/bin/opencode.js"
fi
V=$(e_versione "$(echo "$OUT" | tail -3)")
echo
echo "    riga che È una versione: ${V:-(nessuna)}"
if [ -n "$V" ]; then
  echo "    ✓ opencode di npm funziona: versione $V"
  OK=1
else
  echo "    ✗ opencode di npm NON funziona: non restituisce una versione"
  OK=0
fi
echo '```'
echo

echo "### 3. e se lo chiamo come lo chiama il collegamento (opencode.cmd)"
echo '```'
OUT2=$(cd /mnt/c && timeout 300 "$CMD" /c "cd /d C:\\ && call \"C:\\Users\\$UTENTE\\AppData\\Roaming\\npm\\opencode.cmd\" --version" 2>&1 | tr -d '\r')
echo "$OUT2" | tail -4 | sed 's/^/        /'
V2=$(e_versione "$(echo "$OUT2" | tail -3)")
echo "    versione: ${V2:-(nessuna)}"
[ -n "$V2" ] && OK2=1 || OK2=0
echo '```'
echo

echo "### 4. il collegamento"
echo '```'
if [ "$OK" -eq 1 ] || [ "$OK2" -eq 1 ]; then
  echo "    opencode.cmd risponde: lo lascio com'è (bersaglio opencode.cmd, icona di prima)."
  W_lnk=$(wslpath -w "$DESK/OpenCode.lnk" 2>/dev/null)
  [ -n "$PS" ] && [ -f "$DESK/OpenCode.lnk" ] && "$PS" -NoProfile -Command "\$c=(New-Object -ComObject WScript.Shell).CreateShortcut('$W_lnk'); Write-Output ('    bersaglio : ' + \$c.TargetPath); Write-Output ('    icona     : ' + \$c.IconLocation); if (Test-Path \$c.TargetPath) { Write-Output '    esiste    : SI' } else { Write-Output '    esiste    : NO' }" 2>&1 | sed 's/\r$//'
  rm -f "$BAT" 2>/dev/null && echo "    (l'avvio .bat non serve: tolto)"
else
  echo "    opencode.cmd NON risponde: rimetto l'avvio da WSL e ci punto il collegamento,"
  echo "    così il desktop funziona lo stesso (versione 1.19.3, quella che c'è in WSL)."
  cat > "$BAT" <<BATFINE
@echo off
rem Avvio di OpenCode dentro WSL (l'opencode di npm non risponde).
wsl.exe -e bash -lc "cd /mnt/c/Users/$UTENTE/Documents/AgentWorkspace 2>/dev/null || cd ~; exec /home/agenti/.opencode/bin/opencode"
if not errorlevel 1 goto fine
wsl.exe -e bash -lc "cd ~ ; exec /home/agenti/.opencode/bin/opencode"
echo.
echo OpenCode non si e' aperto. Apri il menu Start, scrivi wsl, poi: ~/.opencode/bin/opencode
pause
:fine
BATFINE
  echo "    scritto C:\\Users\\$UTENTE\\opencode_avvio.bat"
  if [ -n "$PS" ] && [ -d "$DESK" ]; then
    W_lnk=$(wslpath -w "$DESK/OpenCode.lnk")
    W_bat=$(wslpath -w "$BAT")
    W_ic=$(wslpath -w "$ICONA" 2>/dev/null)
    "$PS" -NoProfile -Command "\$s=(New-Object -ComObject WScript.Shell).CreateShortcut('$W_lnk'); \$s.TargetPath='$W_bat'; \$s.WorkingDirectory='C:\\Users\\$UTENTE\\Documents\\AgentWorkspace'; if (Test-Path '$W_ic') { \$s.IconLocation='$W_ic,0' }; \$s.Description='OpenCode'; \$s.Save(); \$c=(New-Object -ComObject WScript.Shell).CreateShortcut('$W_lnk'); Write-Output ('    bersaglio : ' + \$c.TargetPath); if (Test-Path \$c.TargetPath) { Write-Output '    esiste    : SI' } else { Write-Output '    esiste    : NO' }" 2>&1 | sed 's/\r$//'
  fi
fi
echo '```'
echo

echo "### 5. in chiaro"
echo '```'
echo "    - l'opencode per Windows che avevi è stato rimosso dal PC; npm l'ha reinstallato"
echo "      (1.19.6), che è la versione più nuova pubblicata: non esiste una 2.4.2 da"
echo "      rimettere, su questo PC non c'è mai stata."
echo "    - in WSL resta il binario 1.19.3, come riserva."
echo "    - il collegamento sul desktop ha lo stesso nome di prima (OpenCode) e la"
echo "      stessa icona: se il bersaglio è opencode.cmd è tornato come prima, se è"
echo "      il .bat parte da WSL."
echo '```'
echo

echo "<!-- fine ripara_postinstall -->"
exit 0
