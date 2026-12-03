#!/usr/bin/env bash
# prendi_main.sh — SOLO LETTURA.
# Il clone diretto è fallito (errore taciuto per non stampare la chiave). Qui non
# clono: uso il repository che c'è già, gli faccio scaricare il main e ne tiro
# fuori una copia pulita in /tmp con git archive. Nessun ramo, nessun file del
# repository viene toccato: il fetch aggiunge solo oggetti.
set -u
echo "## Prendo il main vero dal repository che c'è già — $(date '+%d/%m/%Y %H:%M')"
echo

SORGENTE=/home/agenti/Instagram-Studio
CLONE=/tmp/ig_main

maschera() { sed -E 's#://[^/@]*@#://***@#g'; }

echo "### 1. la chiave funziona? (l'indirizzo si stampa mascherato)"
echo '```'
echo "    remote      : $(cd "$SORGENTE" && git remote get-url origin 2>&1 | maschera)"
echo "    helper      : $(git config --global credential.helper 2>/dev/null || echo '(nessuno globale)')"
echo "    prova        : $(cd "$SORGENTE" && GIT_TERMINAL_PROMPT=0 timeout 120 git ls-remote --heads origin 2>&1 | maschera | head -4 | tr '\n' ' ')"
echo '```'
echo

echo "### 2. scarico il main e ne tiro fuori una copia"
echo '```'
rm -rf "$CLONE" && mkdir -p "$CLONE"
FETCH_ERR=$(cd "$SORGENTE" && GIT_TERMINAL_PROMPT=0 timeout 300 git fetch -q --depth 1 origin main 2>&1 | maschera)
if [ -n "$FETCH_ERR" ]; then echo "    errore del fetch: $FETCH_ERR"; fi
if (cd "$SORGENTE" && git rev-parse --verify -q FETCH_HEAD >/dev/null); then
  (cd "$SORGENTE" && git archive FETCH_HEAD) | tar -x -C "$CLONE" 2>/dev/null
  echo "    commit del main : $(cd "$SORGENTE" && git log -1 --format='%h  %cd  %s' --date=format:'%d/%m/%Y %H:%M' FETCH_HEAD)"
  echo "    firma           : $(cd "$SORGENTE" && git log -1 --format='%an <%ae>' FETCH_HEAD)"
  echo "    file estratti   : $(ls "$CLONE" | tr '\n' ' ')"
  echo "    righe handler   : $(wc -l < "$CLONE/api/handler.py" 2>/dev/null)"
  echo "    versione        : $(grep -o '2026-11-01\.[0-9]*' "$CLONE/api/handler.py" 2>/dev/null | sort -V | tail -1)"
else
  echo "    ❌ non ho potuto leggere FETCH_HEAD: mi fermo"
  echo '```'
  exit 0
fi
echo '```'
echo

echo "### 3. dove si legge il testo dell'immagine"
echo '```'
grep -rn -iE "ocr|tesseract|vision" "$CLONE/api" "$CLONE/app.js" "$CLONE/index.html" 2>/dev/null | head -30 | sed 's/^/    /'
echo
echo "    --- righe con «frase» (prime 25) ---"
grep -rn -iE "frase" "$CLONE/api" 2>/dev/null | head -25 | sed 's/^/    /'
echo '```'
echo

echo "### 4. tutte le funzioni di api/handler.py"
echo '```'
cd "$CLONE" && python3 - <<'PY' 2>&1 | head -200
import ast
src = open("api/handler.py", encoding="utf-8").read()
tree = ast.parse(src)
nomi = [(n.lineno, n.name) for n in tree.body if isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef))]
for i in range(0, len(nomi), 4):
    print("    " + "   ".join("%s:%d" % (nm, ln) for ln, nm in nomi[i:i+4]))
print()
print("    totale:", len(nomi), "funzioni")
PY
echo '```'
echo

echo "### 5. le funzioni del testo, per intero"
echo '```'
cd "$CLONE" && python3 - <<'PY' 2>&1 | head -700
import ast
src = open("api/handler.py", encoding="utf-8").read()
tree = ast.parse(src)
CHIAVI = ("ocr", "frase", "split_photo", "testo", "leggi")
for n in tree.body:
    if not isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef)):
        continue
    if not any(k in n.name.lower() for k in CHIAVI):
        continue
    print("    # ======== %s (riga %d) ========" % (n.name, n.lineno))
    righe = (ast.get_source_segment(src, n) or "").splitlines()
    taglio = len(righe) > 80
    for r in (righe[:80] if taglio else righe):
        print("    " + r)
    if taglio:
        print("    ... (in tutto %d righe, tagliata qui)" % len(righe))
    print()
PY
echo '```'
echo

echo "<!-- fine prendi_main -->"
exit 0
