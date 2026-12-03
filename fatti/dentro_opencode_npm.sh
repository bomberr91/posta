#!/usr/bin/env bash
# dentro_opencode_npm.sh — cosa c'è davvero dentro l'opencode di npm.
#
# STATO (referto 3/12, 10:05): opencode-ai@1.19.6 è installato, ma
# node_modules/opencode-ai/bin/opencode.js NON esiste, e opencode.cmd (148 byte)
# non parte. Il desktop intanto funziona col .bat che parte da WSL (1.19.3):
# quello non lo tocco finché non ho una prova migliore.
#
# Qui si guarda dentro: i tre lanciatori che npm genera (opencode.cmd,
# opencode.ps1, opencode) dicono quale file chiamano; e il package.json dice
# quale binario dichiara. Se salta fuori un eseguibile che risponde alla
# domanda "--version", il collegamento torna a puntare a opencode.cmd. Se no,
# resta il .bat e lo dico con chiarezza.
set -u
echo "## Dentro l'opencode di npm — $(date '+%d/%m/%Y %H:%M')"
echo

UTENTE=giopi
DESK="/mnt/c/Users/$UTENTE/Desktop"
LAVORO="/mnt/c/Users/$UTENTE/Documents/AgentWorkspace"
NPMW="/mnt/c/Users/$UTENTE/AppData/Roaming/npm"
PKG="$NPMW/node_modules/opencode-ai"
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

echo "### 1. i tre lanciatori che ha scritto npm"
echo '```'
for f in opencode.cmd opencode.ps1 opencode; do
  [ -f "$NPMW/$f" ] || { echo "    $f : non c'è"; continue; }
  echo "    --- $f ---"
  sed 's/\r$//' "$NPMW/$f" | head -20 | sed 's/^/        /'
done
echo '```'
echo

echo "### 2. cosa dichiara il pacchetto"
echo '```'
if [ -f "$PKG/package.json" ]; then
  python3 - "$PKG/package.json" <<'PY'
import json, sys
d = json.load(open(sys.argv[1], encoding="utf-8"))
for k in ("name","version","bin","main","files","os","cpu","optionalDependencies","dependencies","scripts"):
    if k in d:
        v = d[k]
        print("    %-22s %s" % (k+":", json.dumps(v, ensure_ascii=False)[:180]))
PY
else
  echo "    package.json non c'è"
fi
echo '```'
echo

echo "### 3. cosa c'è dentro (due livelli)"
echo '```'
if [ -d "$PKG" ]; then
  ls -la "$PKG" | head -15 | sed 's/^/    /'
  echo
  for d in "$PKG"/*/; do
    [ -d "$d" ] || continue
    echo "    $d"
    ls "$d" | head -8 | sed 's/^/        /'
  done
  echo
  echo "    file eseguibili o javascript dentro il pacchetto (max 3 livelli):"
  find "$PKG" -maxdepth 3 \( -name "*.exe" -o -name "*.js" -o -name "*.mjs" -o -name "*.node" \) 2>/dev/null | head -15 | sed 's/^/        /'
  echo
  echo "    pacchetti di piattaforma accanto (win32/linux):"
  ls "$NPMW/node_modules" 2>/dev/null | grep -i -E "opencode|win32|linux" | head -10 | sed 's/^/        /'
else
  echo "    la cartella del pacchetto non c'è"
fi
echo '```'
echo

echo "### 4. la prova: chiedo la versione a quello che c'è"
echo '```'
OK=0
CAND=""
for c in "$PKG/bin/opencode.exe" "$PKG/bin/opencode.js" "$PKG/bin/opencode.mjs" \
         "$PKG/dist/opencode.js" "$PKG/dist/index.js" "$PKG/opencode.exe"; do
  [ -f "$c" ] && { CAND="$c"; break; }
done
if [ -z "$CAND" ]; then
  CAND=$(find "$PKG" -maxdepth 3 \( -name "*.exe" -o -name "opencode*" \) -type f 2>/dev/null | head -1)
fi
echo "    candidato: ${CAND:-(nessuno)}"
if [ -n "$CAND" ]; then
  W_CAND=$(wslpath -w "$CAND")
  case "$CAND" in
    *.exe) OUT=$(cd /mnt/c && timeout 300 "$CMD" /c "cd /d C:\\ && \"$W_CAND\" --version" 2>&1 | tr -d '\r') ;;
    *)     OUT=$(cd /mnt/c && timeout 300 "$CMD" /c "cd /d C:\\ && node \"$W_CAND\" --version" 2>&1 | tr -d '\r') ;;
  esac
  echo "    uscita:"
  echo "$OUT" | tail -4 | sed 's/^/        /'
  V=$(e_versione "$(echo "$OUT")")
  echo "    versione riconosciuta: ${V:-(nessuna)}"
  [ -n "$V" ] && OK=1
fi
echo '```'
echo

echo "### 5. decisione"
echo '```'
if [ "$OK" -eq 1 ]; then
  echo "    ✓ il pacchetto ha un eseguibile che risponde: riporto il collegamento su opencode.cmd"
  W_lnk=$(wslpath -w "$DESK/OpenCode.lnk")
  W_cmd=$(wslpath -w "$NPMW/opencode.cmd")
  W_lav=$(wslpath -w "$LAVORO")
  W_ic=$(wslpath -w "$ICONA" 2>/dev/null)
  if [ -n "$PS" ]; then
    "$PS" -NoProfile -Command "\$s=(New-Object -ComObject WScript.Shell).CreateShortcut('$W_lnk'); \$s.TargetPath='$W_cmd'; \$s.WorkingDirectory='$W_lav'; if (Test-Path '$W_ic') { \$s.IconLocation='$W_ic,0' }; \$s.Save(); \$c=(New-Object -ComObject WScript.Shell).CreateShortcut('$W_lnk'); Write-Output ('    bersaglio : ' + \$c.TargetPath); if (Test-Path \$c.TargetPath) { Write-Output '    esiste    : SI' } else { Write-Output '    esiste    : NO' }" 2>&1 | sed 's/\r$//'
    echo "    → il collegamento è tornato com'era (openocde.cmd)"
  fi
  rm -f "$BAT" 2>/dev/null && echo "    .bat di riserva tolto"
else
  echo "    ✗ non c'è niente, dentro il pacchetto npm, che risponda a --version."
  echo "      Il collegamento resta sul .bat che parte da WSL (1.19.3) e FUNZIONA:"
  echo "      non tocco più niente da solo."
  echo "      Le vie per avere l'opencode di Windows, se lo vuoi:"
  echo "        - installare l'ultimo Node e rifare: npm install -g opencode-ai --allow-scripts=opencode-ai"
  echo "        - oppure usare l'installer ufficiale da opencode.ai (che non passa da npm)"
fi
echo '```'
echo

echo "### 6. quello che il desktop fa adesso"
echo '```'
if [ -n "$PS" ] && [ -f "$DESK/OpenCode.lnk" ]; then
  W_lnk=$(wslpath -w "$DESK/OpenCode.lnk")
  "$PS" -NoProfile -Command "\$c=(New-Object -ComObject WScript.Shell).CreateShortcut('$W_lnk'); Write-Output ('    OpenCode.lnk → ' + \$c.TargetPath); Write-Output ('    cartella     : ' + \$c.WorkingDirectory); if (Test-Path \$c.TargetPath) { Write-Output '    esiste       : SI' } else { Write-Output '    esiste       : NO' }" 2>&1 | sed 's/\r$//'
fi
echo '```'
echo

echo "<!-- fine dentro_opencode_npm -->"
exit 0
