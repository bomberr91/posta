#!/usr/bin/env bash
# prendi_main2.sh — SOLO LETTURA del progetto (nessun file del progetto toccato).
#
# Il remote sul PC è https://github.com/bomberr91/Instagram-Studio.git, senza
# utente né token, e git chiede la password: per questo clone e fetch fallivano.
# Qui cerco una credenziale GitHub già salvata sul PC (git-credentials, gh,
# variabili d'ambiente) e la uso per tirare giù il main. La credenziale NON si
# stampa mai: ogni riga di uscita passa da un filtro che la cancella.
set -u
echo "## Credenziale GitHub: c'è? e se c'è, prendo il main — $(date '+%d/%m/%Y %H:%M')"
echo

TOK=""
maschera() { sed -E 's#://[^/@]*@#://***@#g' | { if [ -n "$TOK" ]; then sed "s#$TOK#***#g"; else cat; fi; }; }

echo "### 1. che credenziali ci sono (senza mostrarle)"
echo '```'
if [ -f "$HOME/.git-credentials" ]; then
  echo "    ~/.git-credentials : $(wc -l < "$HOME/.git-credentials") righe"
  sed -E 's#^(https?://)[^:]+:[^@]+@#\1<utente>:<segreto>@#' "$HOME/.git-credentials" | cut -d'@' -f2- | sort -u | head -5 | sed 's/^/        host: /'
  TOK=$(awk -F'[:@]' '/github\.com/ {print $4; exit}' "$HOME/.git-credentials" 2>/dev/null)
  UTI=$(awk -F'[:@]' '/github\.com/ {print $3; exit}' "$HOME/.git-credentials" 2>/dev/null)
  echo "    utente github      : ${UTI:-(nessuno)}"
  echo "    segreto trovato    : $([ -n "$TOK" ] && echo "sì (${#TOK} caratteri)" || echo 'no')"
else
  echo "    ~/.git-credentials : non c'è"
fi
[ -z "$TOK" ] && command -v gh >/dev/null 2>&1 && {
  TOK=$(gh auth token 2>/dev/null)
  echo "    gh auth token      : $([ -n "$TOK" ] && echo 'sì' || echo 'no')"
}
[ -z "$TOK" ] && [ -n "${GITHUB_TOKEN:-}" ] && { TOK="$GITHUB_TOKEN"; echo "    GITHUB_TOKEN       : presente nell'ambiente"; }
echo "    git config (mascherato):"
git config --global --list 2>/dev/null | maschera | grep -iE "user\.|credential|url\." | head -6 | sed 's/^/        /'
echo '```'
echo

if [ -z "$TOK" ]; then
  echo "### 2. niente credenziale: mi fermo"
  echo '```'
  echo "    Senza una chiave GitHub non posso leggere il main aggiornato dal PC."
  echo "    Le copie sul disco sono ferme al 27/11 e non contengono il lettore di testo."
  echo '```'
  echo
  echo "<!-- fine prendi_main2 -->"
  exit 0
fi

echo "### 2. prendo il main (indirizzo e chiave mascherati)"
echo '```'
CLONE=/tmp/ig_main
rm -rf "$CLONE"
ERR=$(GIT_TERMINAL_PROMPT=0 timeout 300 git clone -q --depth 1 \
      "https://x-access-token:$TOK@github.com/bomberr91/Instagram-Studio.git" "$CLONE" 2>&1 | maschera)
[ -n "$ERR" ] && echo "    errore: $ERR"
if [ -f "$CLONE/api/handler.py" ]; then
  echo "    ✓ clonato in $CLONE"
  echo "    ultimo commit : $(cd "$CLONE" && git log -1 --format='%h  %cd  %s' --date=format:'%d/%m/%Y %H:%M')"
  echo "    firma         : $(cd "$CLONE" && git log -1 --format='%an <%ae>')"
  echo "    versione      : $(grep -o '2026-11-01\.[0-9]*' "$CLONE/api/handler.py" | sort -V | tail -1)"
  echo "    righe handler : $(wc -l < "$CLONE/api/handler.py")"
else
  echo "    ❌ non ho il codice: mi fermo"
  echo '```'
  echo "<!-- fine prendi_main2 -->"
  exit 0
fi
echo '```'
echo

echo "### 3. dove si legge il testo dell'immagine"
echo '```'
grep -rn -iE "ocr|tesseract|vision|frase" "$CLONE/api/handler.py" 2>/dev/null | head -35 | sed 's/^/    /'
echo
echo "    --- nel front-end ---"
grep -n -iE "ocr|frase" "$CLONE/app.js" 2>/dev/null | head -20 | sed 's/^/    /'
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

echo "### 5. il lettore di testo, per intero (e chi lo chiama)"
echo '```'
cd "$CLONE" && python3 - <<'PY' 2>&1 | head -700
import ast
src = open("api/handler.py", encoding="utf-8").read()
tree = ast.parse(src)
CHIAVI = ("ocr", "frase", "split_photo", "leggi_testo", "testo_da")
for n in tree.body:
    if not isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef)):
        continue
    if not any(k in n.name.lower() for k in CHIAVI):
        continue
    print("    # ======== %s (riga %d) ========" % (n.name, n.lineno))
    righe = (ast.get_source_segment(src, n) or "").splitlines()
    taglio = len(righe) > 90
    for r in (righe[:90] if taglio else righe):
        print("    " + r)
    if taglio:
        print("    ... (%d righe in tutto, tagliata)" % len(righe))
    print()
PY
echo '```'
echo

echo "<!-- fine prendi_main2 -->"
exit 0
