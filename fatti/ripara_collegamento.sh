#!/usr/bin/env bash
# ripara_collegamento.sh — perché il collegamento di OpenCode sul desktop non va.
#
# Il messaggio di Windows
#     "L'elemento opencode.cmd a cui il collegamento fa riferimento è stato
#      modificato o spostato"
# vuol dire UNA cosa: il file su cui punta il collegamento non è più lì (o è
# stato sostituito da un altro). Le cause possibili sono tre, e si distinguono
# guardando il bersaglio:
#   A. il collegamento punta dentro WSL (\wsl$\... o \wsl.localhost\...):
#      quando la distribuzione è spenta quel percorso non esiste, e Windows
#      dice "spostato" anche se è tutto a posto
#   B. opencode è stato aggiornato (v2.4.2 e passate): il .cmd è stato
#      riscritto, e Windows lo segnala come "modificato"
#   C. il .cmd è stato davvero cancellato o spostato
#
# Questo lavoro GUARDA e poi costruisce un avvio che non può rompersi:
# un .bat in C:\Users\<nome>\ che chiama wsl, e un collegamento nuovo accanto
# a quello vecchio (il vecchio non lo cancella nessuno).
set -u
echo "## Il collegamento di OpenCode sul desktop — $(date '+%d/%m/%Y %H:%M')"
echo

UTENTE=giopi
DESK1="/mnt/c/Users/$UTENTE/Desktop"
DESK2="/mnt/c/Users/$UTENTE/OneDrive/Desktop"
DESK3="/mnt/c/Users/$UTENTE/OneDrive/Scrivania"
DESK4="/mnt/c/Users/$UTENTE/Scrivania"

# powershell.exe: serve per leggere e riscrivere i collegamenti .lnk
PS=""
for p in "$(command -v powershell.exe 2>/dev/null)" /mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe; do
  [ -n "$p" ] && [ -f "$p" ] && { PS="$p"; break; }
done

echo "### 1. i collegamenti sul desktop"
echo '```'
TROVATI=""
for D in "$DESK1" "$DESK2" "$DESK3" "$DESK4"; do
  [ -d "$D" ] || continue
  for L in "$D"/*.lnk; do
    [ -f "$L" ] || continue
    echo "    $(basename "$L")   ←   $D"
    TROVATI="$TROVATI$L
"
  done
done
[ -z "$TROVATI" ] && echo "    (nessun .lnk trovato nelle cartelle del desktop)"
echo '```'
echo

echo "### 2. cosa dice ogni collegamento (bersaglio, argomenti, dove parte)"
echo '```'
if [ -z "$PS" ]; then
  echo "    powershell.exe non raggiungibile da WSL: non posso leggere i .lnk"
else
  for L in $TROVATI; do
    [ -f "$L" ] || continue
    W=$(wslpath -w "$L" 2>/dev/null || echo "$L")
    "$PS" -NoProfile -Command "\$s=(New-Object -ComObject WScript.Shell).CreateShortcut('$W'); Write-Output ('    nome      : ' + (Split-Path '$W' -Leaf)); Write-Output ('    bersaglio : ' + \$s.TargetPath); Write-Output ('    argomenti : ' + \$s.Arguments); Write-Output ('    cartella  : ' + \$s.WorkingDirectory); Write-Output ('    icona     : ' + \$s.IconLocation); if (\$s.TargetPath) { if (Test-Path \$s.TargetPath) { Write-Output '    esiste    : SI' } else { Write-Output '    esiste    : NO  <<< ecco perché Windows si lamenta' } }" 2>&1 | sed 's/\r$//'
    echo
  done
fi
echo '```'
echo

echo "### 3. dove sta opencode, davvero"
echo '```'
echo "    in WSL:"
for p in "$HOME/.opencode/bin/opencode" "$(command -v opencode 2>/dev/null)"; do
  [ -n "$p" ] && [ -e "$p" ] && echo "        $p   ($(ls -l "$p" 2>/dev/null | awk '{print $5}') byte, $(date -r "$p" '+%d/%m %H:%M'))"
done
echo "    la versione: $(timeout 60 "$HOME/.opencode/bin/opencode" --version 2>&1 | head -1)"
echo
echo "    file opencode.cmd / .bat / .exe sul lato Windows:"
for D in "/mnt/c/Users/$UTENTE/AppData/Local" "/mnt/c/Users/$UTENTE/AppData/Roaming" "/mnt/c/Users/$UTENTE" "/mnt/c/Program Files"; do
  [ -d "$D" ] || continue
  timeout 40 find "$D" -maxdepth 4 -iname "opencode*.cmd" -o -maxdepth 4 -iname "opencode*.bat" -o -maxdepth 4 -iname "opencode*.exe" 2>/dev/null | head -8 | sed 's/^/        /'
done
echo '```'
echo

echo "### 4. il desktop è su OneDrive?"
echo '```'
for D in "$DESK1" "$DESK2" "$DESK3" "$DESK4"; do
  [ -d "$D" ] && echo "    esiste: $D"
done
echo '```'
echo

echo "### 5. costruisco un avvio che non si rompe"
echo '```'
BAT="/mnt/c/Users/$UTENTE/opencode_avvio.bat"
cat > "$BAT" <<'BATFINE'
@echo off
rem Avvio di OpenCode dentro WSL.
rem Creato dal ponte: non dipende da opencode.cmd, che si sposta a ogni aggiornamento.
rem 1. prova la distribuzione predefinita
wsl.exe -e bash -lc "cd ~ && exec /home/agenti/.opencode/bin/opencode"
if not errorlevel 1 goto fine
rem 2. se non c'e', prova per nome
wsl.exe -d Ubuntu -e bash -lc "cd ~ && exec /home/agenti/.opencode/bin/opencode"
if not errorlevel 1 goto fine
echo.
echo Non sono riuscito ad aprire OpenCode. Prova a scrivere  wsl  nel menu Start,
echo poi dentro WSL:  ~/.opencode/bin/opencode
pause
:fine
BATFINE
echo "    scritto: C:\\Users\\$UTENTE\\opencode_avvio.bat"
sed 's/^/        /' "$BAT"

if [ -n "$PS" ] && [ -d "$DESK1" ]; then
  W_lnk=$(wslpath -w "$DESK1/OpenCode-avvio.lnk")
  W_bat=$(wslpath -w "$BAT")
  icons="/mnt/c/Users/$UTENTE/AppData/Local/opencode"
  rm -f "$DESK1/OpenCode-avvio.lnk"
  "$PS" -NoProfile -Command "\$s=(New-Object -ComObject WScript.Shell).CreateShortcut('$W_lnk'); \$s.TargetPath='$W_bat'; \$s.WorkingDirectory='C:\\Users\\$UTENTE'; \$s.IconLocation='$W_bat,0'; \$s.Description='OpenCode dentro WSL'; \$s.Save(); Write-Output ('    collegamento nuovo: ' + '$W_lnk'); Write-Output ('    bersaglio        : ' + \$s.TargetPath)" 2>&1 | sed 's/\r$//'
  # non mi fido della dichiarazione: guardo se il file .lnk esiste davvero
  if [ -f "$DESK1/OpenCode-avvio.lnk" ]; then NUOVO=1; echo "    il file .lnk c'è: $(ls -l "$DESK1/OpenCode-avvio.lnk" | awk '{print $5}') byte"
  else NUOVO=0; echo "    ❌ il file .lnk NON è stato creato"; fi
else
  echo "    (non ho potuto creare il collegamento: powershell o desktop non raggiungibili)"
  NUOVO=0
fi
echo '```'
echo

echo "### 6. che fare adesso"
echo '```'
if [ "${NUOVO:-1}" = "1" ]; then
  echo "    1. sul desktop adesso c'è OpenCode-avvio.lnk, che parte dal .bat: doppio clic e"
  echo "       funziona anche a WSL spento."
else
  echo "    1. il collegamento nuovo NON è stato creato (vedi sopra): il .bat però c'è,"
  echo "       e si può lanciare con doppio clic su C:\\Users\\$UTENTE\\opencode_avvio.bat"
fi
echo "    2. il collegamento vecchio (quello rotto) NON l'ho toccato: se il nuovo funziona,"
echo "       puoi cancellarlo tu con tasto destro, Elimina."
echo "    3. se Windows chiede ancora qualcosa sul vecchio, rispondi di no: è quello che va via."
echo '```'
echo

echo "<!-- fine ripara_collegamento -->"
exit 0
