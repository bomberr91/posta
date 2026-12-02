#!/usr/bin/env bash
# opencode_config_leggi.sh — LEGGE la configurazione di OpenCode e la pubblica
# mascherata in dal_pc/opencode_config_leggi.md
#
# Perché: le «composizioni» modello↔provider di OpenCode sono state scritte prima
# della correzione dei provider, e vanno riallineate. Prima di toccarle bisogna
# vederle. Questo script NON scrive niente: legge, maschera i segreti (il repo
# posta è pubblico) e referta.
#
# 1/12/2026 · solo lettura
set -u
export PATH="$HOME/.opencode/bin:$HOME/.local/bin:$PATH"

# gli aiutanti python, pronti prima di servire
cat > /tmp/_cfg_maschera.py <<'PYEOF'
import json, re, sys
p = sys.argv[1]
try:
    testo = open(p, encoding="utf-8", errors="replace").read()
except Exception as e:
    print("(non leggibile: %s)" % e); raise SystemExit

SEGRETI = re.compile(r"(api[_-]?key|apikey|token|secret|password|authorization|bearer|cookie)", re.I)
FORME = re.compile(r"(sk-[A-Za-z0-9_\-]{12,}|ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|"
                   r"eyJ[A-Za-z0-9_.\-]{20,}|[A-Za-z0-9_\-]{40,})")

def maschera(v):
    v = str(v)
    return "<nascosto>" if len(v) <= 6 else "%s…<%d caratteri nascosti>" % (v[:3], len(v) - 3)

try:
    d = json.loads(testo)
except Exception:
    for riga in testo.splitlines():
        riga2 = SEGRETI.sub(lambda m: m.group(1) + '": "<nascosto>"', riga)
        print(FORME.sub(lambda m: maschera(m.group(0)), riga2))
    raise SystemExit

def cammina(x, chiave=""):
    if isinstance(x, dict):
        out = {}
        for k, v in x.items():
            if SEGRETI.search(str(k)) and isinstance(v, str):
                out[k] = "<nascosto>"
            else:
                out[k] = cammina(v, k)
        return out
    if isinstance(x, list):
        return [cammina(v, chiave) for v in x]
    if isinstance(x, str):
        return FORME.sub(lambda m: maschera(m.group(0)), x) if len(x) >= 30 else x
    return x

print(json.dumps(cammina(d), ensure_ascii=False, indent=1))
PYEOF

echo "## Dove sta OpenCode"
if command -v opencode >/dev/null 2>&1; then
  echo "- opencode (Linux): $(opencode --version 2>/dev/null)"
else
  echo "- opencode (Linux): non nel PATH"
fi
ls -d /mnt/c/Users/*/.config/opencode 2>/dev/null | sed 's/^/- cartella Windows: /' || true
ls -d "$HOME/.config/opencode" 2>/dev/null | sed 's/^/- cartella Linux:   /' || true
echo

echo "## File di configurazione trovati"
CANDIDATI=""
for u in /mnt/c/Users/*/; do
  for p in ".config/opencode/opencode.json" ".config/opencode/opencode.jsonc" \
           "AppData/Roaming/opencode/opencode.json" "AppData/Local/opencode/opencode.json" \
           ".opencode.json"; do
    [ -f "$u$p" ] && CANDIDATI="$CANDIDATI
$u$p"
  done
done
for p in "$HOME/.config/opencode/opencode.json" "$HOME/.config/opencode/opencode.jsonc" \
         "$HOME/.opencode.json" "$HOME/posta/opencode.json"; do
  [ -f "$p" ] && CANDIDATI="$CANDIDATI
$p"
done
CANDIDATI=$(printf '%s\n' "$CANDIDATI" | grep -v '^$' | sort -u)

if [ -z "$CANDIDATI" ]; then
  echo "- NESSUN file opencode.json trovato (né su Windows né in Linux)"
else
  printf '%s\n' "$CANDIDATI" | while read -r f; do
    echo "- \`$f\` · $(wc -c < "$f") byte · modificato $(date -r "$f" '+%d/%m/%Y %H:%M')"
  done
fi
echo

echo "## Il contenuto, con i segreti mascherati"
printf '%s\n' "$CANDIDATI" > /tmp/_cfg_lista.txt
while read -r f; do
  [ -f "$f" ] || continue
  echo
  echo "### $f"
  echo '```json'
  python3 /tmp/_cfg_maschera.py "$f"
  echo '```'
done < /tmp/_cfg_lista.txt
echo


echo "## Altri file utili (solo i NOMI dei provider, nessun valore)"
for f in "$HOME/.local/share/opencode/auth.json" /mnt/c/Users/*/.local/share/opencode/auth.json; do
  [ -f "$f" ] || continue
  echo "- \`$f\` → $(python3 -c "
import json,sys
try:
    d=json.load(open(sys.argv[1],encoding='utf-8',errors='replace'))
    print('provider configurati: ' + ', '.join(sorted(d)) if isinstance(d,dict) else 'formato inatteso')
except Exception as e:
    print('non leggibile: %s' % e)
" "$f")"
done
echo

echo "## I modelli nominati nella configurazione: esistono ancora nel roster corretto?"
cat > /tmp/_cfg_modelli.py <<'PYEOF'
import json, re, sys
roster, lista = sys.argv[1], sys.argv[2]
try:
    testo_roster = open(roster, encoding="utf-8", errors="replace").read()
except Exception:
    print("- (non trovo il roster: %s)" % roster); raise SystemExit

modelli = set()
for percorso in [l.strip() for l in open(lista) if l.strip()]:
    try:
        d = json.load(open(percorso, encoding="utf-8", errors="replace"))
    except Exception:
        continue
    def cammina(x, dentro_models=False):
        if isinstance(x, dict):
            for k, v in x.items():
                if dentro_models:
                    modelli.add(k)
                cammina(v, k == "models")
        elif isinstance(x, list):
            for v in x:
                cammina(v, dentro_models)
        elif isinstance(x, str):
            if re.match(r"^[\w.\-]+/[\w.:\-/]+$", x):
                modelli.add(x)
    cammina(d)

for m in sorted(modelli):
    if m in testo_roster:
        print("- ✅ `%s` — è nella lista del Portiere" % m)
    elif m in ("auto", "cervello/auto", "gratis", "veloce", "migliore", "keyless"):
        print("- ✅ `%s` — è una politica del Portiere (va sempre bene)" % m)
    else:
        print("- ❌ `%s` — NON è nella lista: questa composizione è da rifare" % m)
PYEOF
ROSTER="$HOME/posta/portiere_lista.txt"
[ -f "$ROSTER" ] || ROSTER="$HOME/agenti/posta/portiere_lista.txt"
python3 /tmp/_cfg_modelli.py "$ROSTER" /tmp/_cfg_lista.txt
echo

echo "## Che cosa risponde il Portiere adesso (127.0.0.1:20129)"
if curl -s -m 3 http://127.0.0.1:20129/v1/models >/dev/null 2>&1; then
  echo "- cervello ACCESO"
  curl -s -m 5 -H 'Content-Type: application/json' \
    -d '{"model":"auto","messages":[{"role":"user","content":"Rispondi solo: OK"}],"max_tokens":16}' \
    http://127.0.0.1:20129/v1/chat/completions 2>/dev/null | head -c 300
  echo
else
  echo "- cervello non raggiungibile (spento o non ancora riavviato)"
fi
echo
echo "<!-- fine opencode_config_leggi -->"
