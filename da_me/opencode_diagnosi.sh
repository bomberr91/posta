#!/usr/bin/env bash
# opencode_diagnosi.sh — SOLO LETTURA. Serve a sapere perché OpenCode si chiude.
#
# Non cambia niente: legge e riferisce.
#   1. trova l'eseguibile di Windows e chiede la versione
#   2. lo lancia in modo da farsi dire l'errore: normale, --pure (senza plugin),
#      e con --log-level DEBUG
#   3. trova i registri veri (Windows compreso) e mostra le ultime righe
#   4. elenca lo stato dell'app su Windows: .local/share, .local/state, AppData
#   5. mostra i file piccoli della cartella di configurazione (cli.json, service.json,
#      package.json) e la coda di cervello-fallback.log
set -u

echo "## Diagnosi OpenCode — $(date '+%d/%m/%Y %H:%M')"
echo

# ── 1-2 · l'eseguibile ──────────────────────────────────────────────────────
echo "### 1-2. l'eseguibile di Windows e cosa dice partendo"
# OpenCode su Windows e' installato via npm (`npm install -g opencode-ai`),
# quindi il comando e' opencode.cmd dentro %APPDATA%\npm — NON opencode.exe.
CANDIDATI=$(ls -1 \
  /mnt/c/Users/*/AppData/Roaming/npm/opencode \
  /mnt/c/Users/*/AppData/Roaming/npm/opencode.cmd \
  /mnt/c/Users/*/AppData/Roaming/npm/opencode.ps1 \
  /mnt/c/Users/*/AppData/Local/Programs/opencode*/opencode.exe \
  /mnt/c/Users/*/AppData/Local/opencode*/opencode.exe \
  /mnt/c/Users/*/AppData/Local/Programs/*/opencode.exe \
  /mnt/c/Users/*/.opencode/bin/opencode.exe \
  /mnt/c/Program\ Files/opencode*/opencode.exe 2>/dev/null | sort -u)
if [ -z "$CANDIDATI" ]; then
  echo "- non trovo opencode.exe nei posti soliti. Cerco per nome in tutto il profilo (può volerci un minuto):"
  timeout 150 find /mnt/c/Users/*/AppData /mnt/c/Users/*/.opencode -maxdepth 7 \
    \( -iname "opencode.exe" -o -iname "opencode.cmd" -o -iname "opencode" \) 2>/dev/null | head -5 | sed 's/^/    /'
  CANDIDATI=$(timeout 150 find /mnt/c/Users/*/AppData /mnt/c/Users/*/.opencode -maxdepth 7 \
    \( -iname "opencode.exe" -o -iname "opencode.cmd" \) 2>/dev/null | head -1)
fi
echo "  trovati: ${CANDIDATI:-nessuno}"
# i .cmd e i .ps1 NON si eseguono da qui: servono cmd.exe / powershell.exe
lanciar() {   # $1 = percorso, restanti = argomenti
  local P="$1"; shift
  case "$P" in
    *.cmd|*.bat) cmd.exe /c "$(wslpath -w "$P" 2>/dev/null || echo "$P")" "$@" 2>&1 ;;
    *.ps1)       powershell.exe -NoProfile -ExecutionPolicy Bypass -File \
                   "$(wslpath -w "$P" 2>/dev/null || echo "$P")" "$@" 2>&1 ;;
    *)           timeout 30 "$P" "$@" 2>&1 ;;
  esac
}
for E in $CANDIDATI; do
  echo ""
  echo "- \`$E\` ($(date -r "$E" '+%d/%m/%Y %H:%M'))"
  echo "  versione:"
  lanciar "$E" --version | head -6 | sed 's/^/    /'
  echo "  avvio NORMALE (il comando che usi tu, in una riga sola):"
  lanciar "$E" run --help | tail -12 | sed 's/^/    /'
  echo "  avvio SENZA PLUGIN (--pure):"
  lanciar "$E" --pure run --help | tail -12 | sed 's/^/    /'
done
echo

# ── 3 · i registri veri ─────────────────────────────────────────────────────
echo "### 3. registri di OpenCode trovati (con la data)"
NUOVI=$(ls -1t /mnt/c/Users/*/.local/share/opencode/log/*.log \
               /mnt/c/Users/*/.local/state/opencode/log/*.log \
               /mnt/c/Users/*/AppData/Local/opencode/log/*.log \
               /mnt/c/Users/*/AppData/Roaming/opencode/log/*.log \
               "/mnt/c/Users/*/.local/share/opencode/log/"*.log 2>/dev/null | head -5)
NUOVI="$NUOVI
$(timeout 90 find /mnt/c/Users/*/.local /mnt/c/Users/*/AppData -maxdepth 5 -iname "opencode*.log" -newermt "today" 2>/dev/null | head -5)"
echo "$NUOVI" | grep -v '^$' | sort -u | while read -r LOG; do
  [ -f "$LOG" ] || continue
  echo ""
  echo "- \`$LOG\` ($(date -r "$LOG" '+%d/%m %H:%M'))"
  echo "  righe di errore:"
  grep -i "error\|fatal\|panic\|cannot\|invalid\|failed\|denied" "$LOG" 2>/dev/null | tail -10 | cut -c1-320 | sed 's/^/    /'
  echo "  coda:"
  tail -10 "$LOG" 2>/dev/null | cut -c1-320 | sed 's/^/    /'
done
echo

# ── 4 · lo stato dell'app ───────────────────────────────────────────────────
echo "### 4. stato dell'app su Windows"
for d in /mnt/c/Users/*/.local/share/opencode /mnt/c/Users/*/.local/state/opencode \
         /mnt/c/Users/*/AppData/Local/opencode /mnt/c/Users/*/AppData/Roaming/opencode \
         /mnt/c/Users/*/AppData/Local/Programs/opencode; do
  [ -d "$d" ] || continue
  echo "- \`$d\`"
  ls -la "$d" 2>/dev/null | head -12 | sed 's/^/    /'
done
echo

# ── 5 · file piccoli della cartella di configurazione ───────────────────────
echo "### 5. file di servizio della cartella di configurazione"
for d in /mnt/c/Users/*/.config/opencode; do
  [ -d "$d" ] || continue
  for f in cli.json service.json package.json .gitignore; do
    [ -f "$d/$f" ] || continue
    echo "- \`$d/$f\`:"
    head -20 "$d/$f" | sed 's/^/    /'
  done
  if [ -f "$d/cervello-fallback.log" ]; then
    echo "- coda di \`cervello-fallback.log\` ($(date -r "$d/cervello-fallback.log" '+%d/%m %H:%M')):"
    tail -15 "$d/cervello-fallback.log" | cut -c1-300 | sed 's/^/    /'
  fi
  if [ -d "$d/plugins" ]; then
    echo "- plugin installati:"
    ls -la "$d/plugins" | head -10 | sed 's/^/    /'
  fi
done

echo
echo "<!-- fine opencode_diagnosi -->"
