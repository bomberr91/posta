#!/usr/bin/env bash
# clona_e_guarda.sh — SOLO LETTURA.
# Le copie sul PC sono ferme al 27/11 e non contengono il lettore di testo:
# il codice di §38-§41 esiste solo su GitHub. Quindi clono il main vero in /tmp
# (usando il remote già configurato, la chiave NON si stampa) e guardo lì.
set -u
echo "## Il main vero, clonato adesso — $(date '+%d/%m/%Y %H:%M')"
echo

SORGENTE=/home/agenti/Instagram-Studio
CLONE=/tmp/ig_main

echo "### 1. clone"
echo '```'
URL=$(cd "$SORGENTE" 2>/dev/null && git remote get-url origin 2>/dev/null)
if [ -z "$URL" ]; then echo "    ❌ non trovo il remote in $SORGENTE"; echo '```'; exit 0; fi
rm -rf "$CLONE"
if git clone -q --depth 1 "$URL" "$CLONE" 2>/dev/null; then
  echo "    clonato in $CLONE"
  echo "    ultimo commit : $(cd "$CLONE" && git log -1 --format='%h  %cd  %s' --date=format:'%d/%m/%Y %H:%M')"
  echo "    firma         : $(cd "$CLONE" && git log -1 --format='%an <%ae>')"
  echo "    versione /api : $(grep -o '2026-11-01\.[0-9]*' "$CLONE/api/handler.py" 2>/dev/null | sort -V | tail -1)"
  echo "    righe handler : $(wc -l < "$CLONE/api/handler.py")"
  echo "    file          : $(ls "$CLONE" | tr '\n' ' ')"
else
  echo "    ❌ clone non riuscito (la chiave non si stampa)"
  echo '```'
  exit 0
fi
echo '```'
echo

echo "### 2. dove si legge il testo dell'immagine (parole spia)"
echo '```'
grep -rn -iE "ocr|tesseract|vision|testo_da|leggi_testo|frase" "$CLONE/api" 2>/dev/null | head -40 | sed 's/^/    /'
echo
echo "    --- e nel front-end ---"
grep -n -iE "ocr|fraseOriginale|testoImmagine|igFrase" "$CLONE/app.js" "$CLONE/index.html" 2>/dev/null | head -25 | sed 's/^/    /'
echo '```'
echo

echo "### 3. tutte le funzioni di api/handler.py (nomi e righe)"
echo '```'
cd "$CLONE" && python3 - <<'PY' 2>&1 | head -220
import ast
src = open("api/handler.py", encoding="utf-8").read()
tree = ast.parse(src)
nomi = []
for n in tree.body:
    if isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef)):
        nomi.append((n.lineno, n.name, (n.end_lineno or n.lineno) - n.lineno + 1))
for i in range(0, len(nomi), 4):
    print("    " + "   ".join("%s:%d" % (nm, ln) for ln, nm, _ in nomi[i:i+4]))
print()
print("    totale funzioni:", len(nomi))
PY
echo '```'
echo

echo "### 4. le funzioni del testo, per intero"
echo '```'
cd "$CLONE" && python3 - <<'PY' 2>&1 | head -600
import ast
src = open("api/handler.py", encoding="utf-8").read()
tree = ast.parse(src)
CHIAVI = ("ocr", "frase", "testo", "leggi", "split_photo", "caption")
for n in tree.body:
    if not isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef)):
        continue
    if not any(k in n.name.lower() for k in CHIAVI):
        continue
    print("    # ======== %s (riga %d) ========" % (n.name, n.lineno))
    corpo = ast.get_source_segment(src, n) or ""
    righe = corpo.splitlines()
    if len(righe) > 90:
        righe = righe[:90] + ["    ... (%d righe, tagliata)" % len(corpo.splitlines())]
    for r in righe:
        print("    " + r)
    print()
PY
echo '```'
echo

echo "### 5. le rotte dell'API (elenco)"
echo '```'
grep -n -E "^def |path *=|\"/api/" "$CLONE/api/handler.py" 2>/dev/null | grep -E "\"/api/" | head -40 | sed 's/^/    /'
echo '```'
echo

echo "<!-- fine clona_e_guarda -->"
exit 0
