#!/usr/bin/env bash
# vecchio_collegamento.sh — rimetto in piedi il VECCHIO collegamento, con la
# versione giusta di opencode.
#
# COSA HO SBAGLIATO (3/12): il primo avvio che ho costruito usava
# /home/agenti/.opencode/bin/opencode, che è la 1.19.3 — una copia vecchia. Il
# tuo opencode era un altro (2.4.2) e chiedeva l'aggiornamento. Non si sceglie
# un binario "a naso": qui si elencano TUTTI gli opencode presenti (WSL e
# Windows), ognuno con la sua versione, e si usa il più alto.
#
# Poi si ripara `OpenCode.lnk`, quello ORIGINALE sul desktop: stesso nome,
# stessa icona, stessa cartella di partenza. Non si crea un doppione.
set -u
echo "## Il vecchio collegamento, con la versione giusta — $(date '+%d/%m/%Y %H:%M')"
echo

UTENTE=giopi
DESK="/mnt/c/Users/$UTENTE/Desktop"
LAVORO="/mnt/c/Users/$UTENTE/Documents/AgentWorkspace"
ICONA="/mnt/c/Users/$UTENTE/AppData/Local/AgentiDesktop/icone/opencode.ico"

PS=""
for p in "$(command -v powershell.exe 2>/dev/null)" /mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe; do
  [ -n "$p" ] && [ -f "$p" ] && { PS="$p"; break; }
done

echo "### 1. tutti gli opencode che ci sono (versione compresa)"
echo '```'
ELENCO=/tmp/opencode_versioni.txt
: > "$ELENCO"
# in WSL: binario di .opencode, npm globale, nvm, e i soliti posti
for c in "$HOME/.opencode/bin/opencode" "$HOME/.local/bin/opencode" \
         /usr/local/bin/opencode /usr/bin/opencode "$HOME/.bun/bin/opencode"; do
  [ -f "$c" ] || continue
  V=$(timeout 30 "$c" --version 2>&1 | head -1 | tr -d '\r')
  echo "$c|$V|$(ls -l "$c" | awk '{print $5}')|$(date -r "$c" '+%d/%m %H:%M')" >> "$ELENCO"
done
for c in "$HOME"/.nvm/versions/node/*/bin/opencode; do
  [ -f "$c" ] || continue
  V=$(timeout 30 "$c" --version 2>&1 | head -1 | tr -d '\r')
  echo "$c|$V|$(ls -l "$c" | awk '{print $5}')|$(date -r "$c" '+%d/%m %H:%M')" >> "$ELENCO"
done
# quello che comanda la shell
for c in $(command -v -a opencode 2>/dev/null); do
  V=$(timeout 30 "$c" --version 2>&1 | head -1 | tr -d '\r')
  echo "$c|$V|$(ls -l "$c" | awk '{print $5}')|$(date -r "$c" '+%d/%m %H:%M')" >> "$ELENCO"
done

if [ -s "$ELENCO" ]; then
  while IFS='|' read -r p v s d; do
    echo "    $v  |  $p"
    echo "          $s byte, $d"
  done < "$ELENCO"
else
  echo "    (nessun binario opencode trovato in WSL)"
fi

echo
echo "    npm globale in WSL:"
if command -v npm >/dev/null 2>&1; then
  timeout 60 npm ls -g --depth=0 2>/dev/null | grep -i opencode | sed 's/^/        /' || echo "        (opencode-ai non installato con npm)"
else
  echo "        (npm non c'è in questa shell)"
fi
echo
echo "    npm globale lato Windows (era il bersaglio del vecchio collegamento):"
for D in "/mnt/c/Users/$UTENTE/AppData/Roaming/npm"; do
  [ -d "$D" ] || { echo "        $D non esiste"; continue; }
  ls "$D" 2>/dev/null | head -12 | sed 's/^/        /'
  if [ -d "$D/node_modules/opencode-ai" ]; then
    echo "        → c'è node_modules/opencode-ai:"
    head -c 400 "$D/node_modules/opencode-ai/package.json" 2>/dev/null | tr ',' '\n' | grep -i -E '"version"|"bin"' | sed 's/^/            /'
  else
    echo "        → node_modules/opencode-ai NON c'è"
  fi
done
echo '```'
echo

echo "### 2. la versione più alta che ho trovato"
echo '```'
MIGLIORE=""
MIGLIORE_V=""
if [ -s "$ELENCO" ]; then
  while IFS='|' read -r p v s d; do
    V=$(echo "$v" | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1)
    [ -z "$V" ] && continue
    if [ -z "$MIGLIORE_V" ] || [ "$(printf '%s\n%s\n' "$MIGLIORE_V" "$V" | sort -V | tail -1)" != "$MIGLIORE_V" ]; then
      MIGLIORE_V="$V"; MIGLIORE="$p"
    fi
  done < "$ELENCO"
fi
echo "    scelto: ${MIGLIORE:-(nessuno)}  (versione ${MIGLIORE_V:-(nessuna)})"
echo '```'
echo

if [ -z "$MIGLIORE" ]; then
  echo "❌ non ho trovato nessun opencode: non tocco il collegamento."
  echo
  echo "<!-- fine vecchio_collegamento -->"
  exit 0
fi

echo "### 3. l'avvio nuovo, che punta a QUELLA versione"
echo '```'
BAT="/mnt/c/Users/$UTENTE/opencode_avvio.bat"
cat > "$BAT" <<BATFINE
@echo off
rem Avvio di OpenCode ${MIGLIORE_V} dentro WSL (scelto dal ponte: la versione piu' alta trovata).
rem Non dipende da opencode.cmd, che sparisce a ogni reinstallazione.
wsl.exe -e bash -lc "cd /mnt/c/Users/$UTENTE/Documents/AgentWorkspace 2>/dev/null || cd ~; exec ${MIGLIORE}"
if not errorlevel 1 goto fine
wsl.exe -e bash -lc "cd ~ ; exec ${MIGLIORE}"
if not errorlevel 1 goto fine
echo.
echo Non sono riuscito ad aprire OpenCode.
echo Apri il menu Start, scrivi wsl, e dentro WSL digita:  ${MIGLIORE}
pause
:fine
BATFINE
echo "    scritto C:\\Users\\$UTENTE\\opencode_avvio.bat → $MIGLIORE ($MIGLIORE_V)"
sed 's/^/        /' "$BAT"
echo '```'
echo

echo "### 3b. la strada maestra: rifare opencode.cmd dov'era"
echo '```'
NPMW="/mnt/c/Users/$UTENTE/AppData/Roaming/npm"
CMDEXE=""
for c in /mnt/c/Windows/System32/cmd.exe; do [ -f "$c" ] && { CMDEXE="$c"; break; }; done
RIMESSO=0
if [ -d "$NPMW/node_modules/opencode-ai" ]; then
  echo "    il pacchetto windows c'è: node_modules/opencode-ai"
  PKG="$NPMW/node_modules/opencode-ai/package.json"
  ENTRY=$(python3 - "$PKG" <<'PY2'
import json, sys
try:
    d = json.load(open(sys.argv[1], encoding="utf-8"))
except Exception:
    print(""); raise SystemExit
b = d.get("bin")
if isinstance(b, str):
    print(b)
elif isinstance(b, dict):
    print(b.get("opencode") or list(b.values())[0])
else:
    print("")
PY2
)
  VER=$(python3 -c "import json;print(json.load(open('$PKG',encoding='utf-8')).get('version','?'))" 2>/dev/null)
  echo "    versione del pacchetto: ${VER:-?}   ·   comando: ${ENTRY:-?}"
  if [ -n "$ENTRY" ] && [ ! -f "$NPMW/$ENTRY" ]; then
    # il bin puo' essere indicato senza la cartella del pacchetto
    [ -f "$NPMW/node_modules/opencode-ai/$ENTRY" ] && ENTRY="node_modules/opencode-ai/$ENTRY"
  fi
  if [ -n "$ENTRY" ]; then
    cat > "$NPMW/opencode.cmd" <<CMDFINE
@ECHO off
SETLOCAL
SET "_p=%~dp0"
IF EXIST "%_p%node.exe" (SET "_n=%_p%node.exe") ELSE (SET "_n=node")
"%_n%" "%_p%node_modules\\opencode-ai\\${ENTRY#node_modules/opencode-ai/}" %*
CMDFINE
    sed -i 's#\\\\#\\#g' "$NPMW/opencode.cmd"
    echo "    ricreato: C:\\Users\\$UTENTE\\AppData\\Roaming\\npm\\opencode.cmd"
    sed 's/^/        /' "$NPMW/opencode.cmd"
    PROVA=""
    if [ -n "$CMDEXE" ]; then
      PROVA=$(timeout 120 "$CMDEXE" /c "$(wslpath -w "$NPMW/opencode.cmd")" --version 2>&1 | tr -d '\r' | head -2)
      echo "    prova vera (cmd.exe /c opencode.cmd --version): $PROVA"
    else
      echo "    cmd.exe non raggiungibile: non posso fare la prova vera"
    fi
    # mi fido solo se il .cmd stampa davvero una versione
    if echo "$PROVA" | grep -qE '[0-9]+\.[0-9]+\.[0-9]+'; then
      RIMESSO=1
      echo "    ✓ opencode.cmd risponde: il vecchio collegamento è tornato come prima"
    else
      RIMESSO=0
      echo "    ✗ opencode.cmd non risponde (forse manca node su Windows): ripiego sull'avvio da WSL"
    fi
  fi
else
  echo "    il pacchetto windows NON c'è (o non c'è più): quella strada non si può fare"
fi
echo '```'
echo

echo "### 4. il VECCHIO collegamento"
echo '```'
if [ "${RIMESSO:-0}" = "1" ]; then
  echo "    non serve toccarlo: punta a opencode.cmd, che ho appena ricreato."
  echo "    il tuo OpenCode.lnk resta com'era, con la sua icona e il suo nome."
  rm -f "$DESK/OpenCode-avvio.lnk" 2>/dev/null && echo "    tolto il doppione OpenCode-avvio.lnk"
elif [ -z "$PS" ] || [ ! -d "$DESK" ]; then
  echo "    powershell.exe o il desktop non sono raggiungibili: non ho toccato il collegamento"
else
  [ -f "$ICONA" ] && IC="$ICONA,0" || IC="$BAT,0"
  W_lnk=$(wslpath -w "$DESK/OpenCode.lnk")
  W_bat=$(wslpath -w "$BAT")
  W_lav=$(wslpath -w "$LAVORO")
  W_ic=$(wslpath -w "$ICONA" 2>/dev/null)
  "$PS" -NoProfile -Command "\$s=(New-Object -ComObject WScript.Shell).CreateShortcut('$W_lnk'); \$s.TargetPath='$W_bat'; \$s.Arguments=''; \$s.WorkingDirectory='$W_lav'; if (Test-Path '$W_ic') { \$s.IconLocation='$W_ic,0' } else { \$s.IconLocation='$W_bat,0' }; \$s.Description='OpenCode ($MIGLIORE_V)'; \$s.Save(); \$c=(New-Object -ComObject WScript.Shell).CreateShortcut('$W_lnk'); Write-Output ('    nome      : OpenCode.lnk'); Write-Output ('    bersaglio : ' + \$c.TargetPath); Write-Output ('    cartella  : ' + \$c.WorkingDirectory); Write-Output ('    icona     : ' + \$c.IconLocation); if (Test-Path \$c.TargetPath) { Write-Output '    esiste    : SI' } else { Write-Output '    esiste    : NO' }" 2>&1 | sed 's/\r$//'
  [ -f "$DESK/OpenCode.lnk" ] && echo "    il file .lnk c'è ($(ls -l "$DESK/OpenCode.lnk" | awk '{print $5}') byte)" || echo "    ❌ il .lnk NON è stato scritto"
  # il doppione che avevo creato ieri non serve più
  rm -f "$DESK/OpenCode-avvio.lnk" && echo "    tolto il doppione OpenCode-avvio.lnk"
fi
echo '```'
echo

echo "### 5. com'è la situazione adesso"
echo '```'
echo "    collegamento sul desktop: $(ls -l "$DESK/OpenCode.lnk" 2>/dev/null | awk '{print $5" byte"}')"
echo "    avvio: C:\\Users\\$UTENTE\\opencode_avvio.bat → $MIGLIORE"
echo "    versione che partirà: $MIGLIORE_V"
echo "    opencode.cmd di npm (il bersaglio vecchio): $([ -f "/mnt/c/Users/$UTENTE/AppData/Roaming/npm/opencode.cmd" ] && echo 'c\'è' || echo 'non c\'è, e non serve più')"
echo '```'
echo

echo "### 6. se vuoi aggiornare davvero a una versione più nuova"
echo '```'
echo "    qui non ho toccato le installazioni: nel referto c'è l'elenco completo."
echo "    per aggiornare, in WSL:"
echo "        $(dirname "$MIGLIORE")/opencode --version      (controlla prima)"
echo "        curl -fsSL https://opencode.ai/install | bash  (installa l'ultima)"
echo "    poi si rifà questo stesso lavoro e il collegamento prende la nuova."
echo '```'
echo

echo "<!-- fine vecchio_collegamento -->"
exit 0
