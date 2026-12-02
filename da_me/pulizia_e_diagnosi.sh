#!/usr/bin/env bash
# pulizia_e_diagnosi.sh — due cose, entrambe prudenti:
#   1. toglie il gradino doppione dalla catena del plugin (code -> code).
#   2. mi dice in che stato e' il cervello: se gira, e se le due cure
#      (budget tentativi = lunghezza del gruppo · 402 = "paga") ci sono gia'.
# Non applica le cure: prima voglio sapere com'e' il file sul PC, perche' li'
# cervello.py ha modifiche locali e un `git reset --hard` le cancellerebbe.
set -u
echo "## Pulizia catena + stato del cervello — $(date '+%d/%m/%Y %H:%M')"
echo

echo "### 1. il gradino doppione nella catena"
python3 - <<'PYEOF'
import glob, re

MASCHERA = [
    (re.compile(r'(?i)((?:api[_-]?key|apikey|key|token|secret|password|authorization)"?\s*[:=]\s*)("[^"]*"|\'[^\']*\'|[^\s,}]+)'), r'\1"***"'),
    (re.compile(r'\b(sk-[A-Za-z0-9_\-]{8,}|ghp_[A-Za-z0-9]{20,}|oc_sk_[A-Za-z0-9_\-]{8,})'), '***'),
]

def maschera(t):
    for rx, sost in MASCHERA:
        t = rx.sub(sost, t)
    return t

visti = sorted(glob.glob("/mnt/c/Users/*/.config/opencode/plugins/*.js"))
if not visti:
    print("- nessun plugin trovato")

for P in visti:
    righe = open(P, encoding="utf-8", errors="replace").read().splitlines()
    nuove, prec, tolti = [], None, 0
    dentro = False
    for r in righe:
        sp = r.strip()
        if "const CATENA" in sp:
            dentro = True
        if dentro and sp.startswith("{") and sp.rstrip(",").endswith("}"):
            chiave = sp.rstrip(",")
            if chiave == prec:
                tolti += 1
                continue
            prec = chiave
        if dentro and sp.startswith("]"):
            dentro = False
        nuove.append(r)

    print("")
    print("#### `%s`" % P)
    if tolti == 0:
        print("- nessun doppione: la catena e' gia' pulita")
    else:
        copia = P + ".bak_doppione_" + __import__("time").strftime("%Y%m%d_%H%M")
        open(copia, "w", encoding="utf-8").write("\n".join(righe) + "\n")
        open(P, "w", encoding="utf-8").write("\n".join(nuove) + "\n")
        print("- tolti %d gradini doppioni · copia in `%s`" % (tolti, copia))
    print("- catena adesso:")
    print("```js")
    for i, r in enumerate(open(P, encoding="utf-8").read().splitlines(), 1):
        if "providerID" in r and "CATENA" not in r:
            print("%3d| %s" % (i, maschera(r)[:140]))
    print("```")
PYEOF
echo

echo "### 2. il cervello: gira?"
echo "- processi: $(pgrep -af 'cervello\.py' | head -3 | tr '\n' ' ')"
if (exec 3<>/dev/tcp/127.0.0.1/20129) 2>/dev/null; then
  echo "- porta 20129: **aperta** (il cervello risponde)"
else
  echo "- porta 20129: chiusa (il cervello non gira adesso)"
fi
echo

echo "### 3. le due cure: ci sono gia' o no?"
cd "$HOME/posta" 2>/dev/null || exit 0
echo "- righe con max_tentativi:"
grep -n "max_tentativi\|max_tent" cervello.py | head -8 | sed 's/^/    /'
echo "- il blocco 402/429:"
grep -n "codice == 402\|codice == 429\|CURA 5/12" cervello.py | head -6 | sed 's/^/    /'
echo

echo "### 4. com'e' modificato cervello.py rispetto al repository"
echo '```'
git status --porcelain cervello.py
git diff --stat cervello.py | tail -3
echo '```'
echo "prime righe della differenza (mascherate, per capire di cosa si tratta):"
echo '```diff'
python3 - <<'PYEOF'
import re, subprocess
t = subprocess.run(["git", "diff", "-U1", "cervello.py"], capture_output=True, text=True).stdout
t = re.sub(r'(?i)((?:api[_-]?key|apikey|token|secret|password)"?\s*[:=]\s*)("[^"]*"|[^\s,}]+)', r'\1"***"', t)
t = re.sub(r'\b(sk-[A-Za-z0-9_\-]{8,}|ghp_[A-Za-z0-9]{20,}|oc_sk_[A-Za-z0-9_\-]{8,}|AIza[0-9A-Za-z_\-]{20,})', '***', t)
righe = t.splitlines()
print("\n".join(r[:180] for r in righe[:60]))
if len(righe) > 60:
    print("... (%d righe di differenza in tutto)" % len(righe))
PYEOF
echo '```'
echo
echo "### 5. il cervello risponde?"
curl -fsS -m 15 http://127.0.0.1:20129/salute 2>/dev/null | head -c 400
echo
echo
echo "<!-- fine pulizia_e_diagnosi -->"
