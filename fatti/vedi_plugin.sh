#!/usr/bin/env bash
# vedi_plugin.sh — mostra il plugin che tiene la catena di OpenCode, numerato.
# Solo lettura. Le stringhe lunghe (chiavi) vengono accorciate prima di stamparle.
set -u
echo "## Il plugin della catena, riga per riga — $(date '+%d/%m/%Y %H:%M')"
echo

P1=/mnt/c/Users/giopi/.config/opencode/plugins/cervello-fallback.js
P2=$HOME/.config/opencode/plugins/cervello-fallback.js

for P in "$P1" "$P2"; do
  [ -f "$P" ] || continue
  echo "### $P — $(wc -l < "$P") righe, $(wc -c < "$P") byte"
  echo '```javascript'
  # numerazione + accorcio di eventuali token lunghi (niente chiavi nei referti)
  awk '{ printf "%4d| %s\n", NR, $0 }' "$P" | sed -E 's/(sk-|gsk_|key-|Bearer )[A-Za-z0-9_\-]{8,}/\1<ACCORCIATA>/g'
  echo '```'
  echo
done

echo "### le liste di modelli che ci sono dentro (solo le righe utili)"
echo '```'
for P in "$P1" "$P2"; do
  [ -f "$P" ] || continue
  grep -n -E "cervello/|fallback|models|\[|\]" "$P" | head -40 | sed 's/^/    /'
done
echo '```'
echo

echo "### controllo di sintassi"
echo '```'
for P in "$P1" "$P2"; do
  [ -f "$P" ] || continue
  if command -v node >/dev/null 2>&1; then
    if node --check "$P" 2>/tmp/errore_node.txt; then echo "    $P : sintassi OK"
    else echo "    $P : ERRORE -> $(tail -2 /tmp/errore_node.txt)"; fi
  else
    echo "    node non c'è, sintassi non verificata"
  fi
done
echo '```'
echo

echo "<!-- fine vedi_plugin -->"
