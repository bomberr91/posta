#!/usr/bin/env bash
# guarda_ocr.sh — SOLO LETTURA: come è fatto oggi il lettore di testo dei post.
#
# Serve per il difetto segnalato il 3/12: nel post DgMxlvdBtbq il testo sta fuori
# dalla foto («il natale si avvicina* / io che non ho soldi per fare regali:») e
# dentro la foto c'è un'altra scritta («litiga con tutti»): il lettore prende
# tutte e due e le mette assieme sopra. Prima di correggere, guardo il codice.
# Questo script NON modifica niente: legge, stampa, esce.
set -u
echo "## Il lettore di testo dei post, com'è fatto oggi — $(date '+%d/%m/%Y %H:%M')"
echo

REPO=""
for base in /home/agenti /home/agenti/Documents /mnt/c/Users/giopi /mnt/c/Users/giopi/Documents /mnt/c/Users/giopi/Desktop; do
  [ -d "$base" ] || continue
  cand=$(find "$base" -maxdepth 3 -type d -name ".git" 2>/dev/null | while read -r g; do
    d=$(dirname "$g"); [ -f "$d/api/handler.py" ] && echo "$d"
  done | head -1)
  [ -n "$cand" ] && { REPO="$cand"; break; }
done
[ -z "$REPO" ] && REPO=$(find /home /mnt/c/Users/giopi -maxdepth 5 -type f -path "*/api/handler.py" 2>/dev/null | head -1 | xargs -r dirname | xargs -r dirname)

echo "### 0. dov'è il progetto"
echo '```'
if [ -n "$REPO" ] && [ -f "$REPO/api/handler.py" ]; then
  echo "    cartella : $REPO"
  echo "    remote   : $(cd "$REPO" && git remote get-url origin 2>/dev/null | sed -E 's://[^/@]*@://***@:')"
  echo "    branch   : $(cd "$REPO" && git rev-parse --abbrev-ref HEAD 2>/dev/null)"
  echo "    ultimo   : $(cd "$REPO" && git log --oneline -3 2>/dev/null | tr '\n' ' | ')"
  echo "    modifiche non salvate:"
  (cd "$REPO" && git status --short 2>/dev/null | head -10 | sed 's/^/        /')
  echo "    righe api/handler.py: $(wc -l < "$REPO/api/handler.py")"
else
  echo "    ❌ non ho trovato api/handler.py: mi fermo qui"
  echo '```'
  echo "<!-- fine guarda_ocr -->"
  exit 0
fi
echo '```'
echo

echo "### 1. dove si parla di lettura del testo (righe con ocr/frase/caption)"
echo '```'
grep -n -iE "ocr|def .*frase|def .*caption|def .*leggi|split_photo" "$REPO/api/handler.py" 2>/dev/null | head -60 | sed 's/^/    /'
echo '```'
echo

echo "### 2. il codice intero delle funzioni che leggono il testo"
echo '```'
cd "$REPO" && python3 - <<'PY' 2>&1 | head -700
import ast
src = open("api/handler.py", encoding="utf-8").read()
tree = ast.parse(src)
CHIAVI = ("ocr", "frase", "caption", "split_photo", "leggi")
viste = []
for n in ast.walk(tree):
    if isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef)):
        if any(k in n.name.lower() for k in CHIAVI):
            viste.append((n.lineno, n.name, ast.get_source_segment(src, n)))
for lineno, nome, corpo in sorted(viste):
    print("    # ---- riga %d: %s ----" % (lineno, nome))
    for riga in corpo.splitlines():
        print("    " + riga)
    print()
print("    # funzioni trovate: " + ", ".join(n for _, n, _ in sorted(viste)))
PY
echo '```'
echo

echo "### 3. le costanti e le chiavi di configurazione del lettore"
echo '```'
grep -n -iE "^[A-Z_]+ *=.*(ocr|OCR)|OCR|GOOGLE|VISION|tesseract" "$REPO/api/handler.py" 2>/dev/null | grep -v -iE "key *=" | head -25 | sed 's/^/    /'
echo "    (le chiavi non si stampano: solo i nomi delle variabili)"
echo '```'
echo

echo "### 4. chi chiama il lettore, e cosa riceve indietro"
echo '```'
grep -n -B2 -A6 -iE "ocr" "$REPO/api/handler.py" 2>/dev/null | grep -iE "def |return |= *(_?ig_)?ocr|ocr\(" | head -25 | sed 's/^/    /'
echo '```'
echo

echo "### 5. il front-end: come mostra la frase letta"
echo '```'
for f in app.js index.html; do
  [ -f "$REPO/$f" ] || continue
  echo "    --- $f ---"
  grep -n -iE "ocr|frase" "$REPO/$f" 2>/dev/null | head -12 | sed 's/^/        /'
done
echo '```'
echo

echo "### 6. cosa mi serve sapere per decidere"
echo '```'
echo "    - il lettore restituisce SOLO il testo, o anche dove sta (le posizioni)?"
echo "      Se dà solo il testo, per separare dentro/fuori dalla foto bisogna"
echo "      mandargli un'immagine già ripulita della parte foto."
echo "    - la funzione che trova la fascia della foto (ig_split_photo) è già lì:"
echo "      si può riusare per sapere dov'è la foto e non leggere dentro."
echo '```'
echo

echo "<!-- fine guarda_ocr -->"
exit 0
