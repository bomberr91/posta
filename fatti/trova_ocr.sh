#!/usr/bin/env bash
# trova_ocr.sh — SOLO LETTURA. Due domande:
#   1. quante copie del progetto ci sono sul PC, e quale è quella viva (quella
#      che ha la versione di §41: "2026-11-01.20")?
#   2. in quella copia, dov'è il pezzo che legge il testo dei post?
#
# Perché: la prima ricerca ha pescato /home/agenti/ig_check, ferma al 13/11
# (commit 9735eac), che non contiene il lettore. Non è lì che devo guardare.
set -u
echo "## Tutte le copie del progetto, e quella viva — $(date '+%d/%m/%Y %H:%M')"
echo

echo "### 1. le copie (ogni cartella con api/handler.py)"
echo '```'
COPIE=$(find /home /mnt/c/Users/giopi -maxdepth 6 -type f -path "*/api/handler.py" 2>/dev/null | sed 's#/api/handler.py##' | sort -u)
if [ -z "$COPIE" ]; then echo "    nessuna"; fi
echo "$COPIE" | while read -r d; do
  [ -n "$d" ] || continue
  echo "    ------------------------------------------------------------"
  echo "    cartella : $d"
  if [ -d "$d/.git" ]; then
    echo "    branch   : $(cd "$d" && git rev-parse --abbrev-ref HEAD 2>/dev/null)"
    echo "    ultimo   : $(cd "$d" && git log -1 --format='%h  %cd  %s' --date=format:'%d/%m/%Y %H:%M' 2>/dev/null)"
    echo "    modifiche non salvate: $(cd "$d" && git status --porcelain 2>/dev/null | wc -l) file"
  else
    echo "    (non è un repository git)"
  fi
  echo "    versione nel codice: $(grep -o '2026-11-01\.[0-9]*' "$d/api/handler.py" 2>/dev/null | sort -V | tail -1)"
  echo "    file: $(ls "$d" 2>/dev/null | tr '\n' ' ' | cut -c1-160)"
done
echo '```'
echo

echo "### 2. in quale copia c'è un lettore di testo (la parola ocr)"
echo '```'
echo "$COPIE" | while read -r d; do
  [ -n "$d" ] || continue
  n=$(grep -ril "ocr" "$d" --include="*.py" --include="*.js" --include="*.html" --include="*.json" --include="*.txt" 2>/dev/null | grep -v node_modules | wc -l)
  echo "    $d → file che nominano ocr: $n"
done
echo '```'
echo

VIVA=$(echo "$COPIE" | while read -r d; do
  [ -n "$d" ] || continue
  if grep -q "2026-11-01\.20" "$d/api/handler.py" 2>/dev/null; then echo "$d"; fi
done | head -1)
[ -z "$VIVA" ] && VIVA=$(echo "$COPIE" | while read -r d; do
  [ -n "$d" ] || continue
  [ -d "$d/.git" ] && echo "$(cd "$d" && git log -1 --format='%ct') $d"
done | sort -rn | head -1 | cut -d' ' -f2)

echo "### 3. la copia viva: $VIVA"
echo '```'
if [ -n "$VIVA" ] && [ -d "$VIVA" ]; then
  echo "    ultimi commit:"
  (cd "$VIVA" && git log --oneline -6 2>/dev/null | sed 's/^/        /')
  echo
  echo "    righe di api/handler.py: $(wc -l < "$VIVA/api/handler.py")"
  echo "    versione: $(grep -o '2026-11-01\.[0-9]*' "$VIVA/api/handler.py" 2>/dev/null | sort -V | tail -1)"
  echo
  echo "    --- ogni riga che nomina ocr (tutti i file) ---"
  grep -rn -i "ocr" "$VIVA" --include="*.py" --include="*.js" --include="*.html" --include="*.json" 2>/dev/null \
    | grep -v node_modules | head -60 | sed 's/^/        /'
fi
echo '```'
echo

echo "### 4. la funzione che legge il testo, per intero"
echo '```'
if [ -n "$VIVA" ] && [ -f "$VIVA/api/handler.py" ]; then
  cd "$VIVA" && python3 - <<'PY' 2>&1 | head -500
import ast
src = open("api/handler.py", encoding="utf-8").read()
tree = ast.parse(src)
CHIAVI = ("ocr", "frase", "leggi", "split_photo", "testo_da")
trovate = []
for n in ast.walk(tree):
    if isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef)):
        if any(k in n.name.lower() for k in CHIAVI):
            trovate.append((n.lineno, n.name))
print("    funzioni candidate:", ", ".join("%s(riga %d)" % (nm, ln) for ln, nm in sorted(trovate)) or "nessuna")
for ln, nome in sorted(trovate):
    for n in ast.walk(tree):
        if isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef)) and n.name == nome:
            print()
            print("    # ======== %s (riga %d, %d righe) ========" % (nome, n.lineno, (n.end_lineno or n.lineno) - n.lineno + 1))
            for riga in ast.get_source_segment(src, n).splitlines():
                print("    " + riga)
            break
PY
else
  echo "    non ho trovato la copia viva"
fi
echo '```'
echo

echo "### 5. se il lettore non è nel codice: dove sta"
echo '```'
if [ -n "$VIVA" ]; then
  echo "    chiamate a servizi esterni nel codice (host):"
  grep -rhoE "https://[a-zA-Z0-9.-]+" "$VIVA/api/handler.py" 2>/dev/null | sort | uniq -c | sort -rn | head -12 | sed 's/^/        /'
  echo
  echo "    nel front-end, come viene chiesta la frase:"
  grep -n -iE "frase|ocr|leggi" "$VIVA/app.js" 2>/dev/null | head -15 | sed 's/^/        /'
fi
echo '```'
echo

echo "<!-- fine trova_ocr -->"
exit 0
