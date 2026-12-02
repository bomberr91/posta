#!/usr/bin/env bash
# verifica_catena.sh — dopo la riparazione del plugin: com'e' messa la catena?
# Solo lettura. Serve anche a far ripartire la push del postino (le commit
# "postino 02/12 18:17" e "18:18" erano rimaste ferme sul PC: la push era stata
# rifiutata mentre il pull era rotto).
set -u
echo "## Verifica della catena — $(date '+%d/%m/%Y %H:%M')"
echo

echo "### 1. la catena scritta nel plugin (nomi dei modelli)"
echo '```'
grep -n "providerID\|CATENA =" /mnt/c/Users/*/.config/opencode/plugins/cervello-fallback.js 2>/dev/null | cut -c1-160
echo '```'
echo

echo "### 2. copie di sicurezza del plugin (le mie)"
ls -1 /mnt/c/Users/*/.config/opencode/plugins/ 2>/dev/null | grep -i "cervello-fallback" | sed 's/^/- /'
echo

echo "### 3. il registro del plugin (ultime 8 righe)"
for L in /mnt/c/Users/*/.config/opencode/cervello-fallback.log; do
  [ -f "$L" ] || continue
  echo '```'
  tail -8 "$L" 2>/dev/null
  echo '```'
done
echo

echo "### 4. i pack del cervello (devono essere deepseek e code)"
for L in /mnt/c/Users/*/.config/opencode/opencode.jsonc /mnt/c/Users/*/.config/opencode/opencode.json; do
  [ -f "$L" ] || continue
  echo "- \`$L\`: $(grep -o '"deepseek"\|"code"' "$L" 2>/dev/null | sort -u | tr '\n' ' ')"
done
echo

echo "### 5. il repository (le commit ferme adesso devono essere salite)"
cd "$HOME/posta" 2>/dev/null || exit 0
git log --oneline -4
echo
echo "referti rimasti in locale e non ancora pubblicati:"
git log --oneline origin/main..HEAD 2>/dev/null | head -5
echo

echo "### 6. il gruppo catena nel cervello"
echo '```'
grep -n "^catena" "$HOME/posta/portiere_gruppi.txt" 2>/dev/null | cut -c1-200
echo '```'
echo
echo "<!-- fine verifica_catena -->"
