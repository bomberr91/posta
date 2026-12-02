#!/usr/bin/env bash
# opencode_plugin_dentro.sh — mostra DAVVERO com'e' fatto il plugin di fallback
# e come e' registrato nella configurazione. Non modifica NULLA.
#
# (2a versione: nella prima i due blocchi python morivano con
#  "SyntaxError: '[' was never closed" — mancava la chiusura della lista
#  MASCHERA. Ora ogni blocco e' collaudato a parte: se un blocco fallisce,
#  gli altri si fanno lo stesso.)
#
# Perche': il referto precedente dice "cambiati 2 nomi morti", ma quei due erano
# soltanto i COMMENTI (righe 7 e 9). La catena vera sta nell'array CATENA, dove i
# modelli sono oggetti { providerID, id }: li' un cerca-e-sostituisci su
# "cervello/deepseek-v4-flash" non poteva trovarli.
#
# Tutto cio' che puo' somigliare a una chiave viene mascherato: qui non si
# stampano segreti.
set -u
echo "## Dentro il plugin — $(date '+%d/%m/%Y %H:%M')"
echo

echo "### 1. i file che ci sono"
for P in /mnt/c/Users/*/.config/opencode/plugins/*.js \
         /mnt/c/Users/*/.config/opencode/plugins/*.mjs \
         /mnt/c/Users/*/.config/opencode/plugins/*.ts \
         "$HOME/.config/opencode/plugins"/*.js "$HOME/.config/opencode/plugins"/*.mjs; do
  [ -f "$P" ] || continue
  echo "- \`$P\` — $(wc -l < "$P") righe, ultima modifica $(date -r "$P" '+%d/%m %H:%M')"
done
echo

echo "### 2. le configurazioni"
python3 - <<'PYEOF'
import glob, json, os, re, time

MASCHERA = [
    (re.compile(r'(?i)((?:api[_-]?key|apikey|key|token|secret|password|authorization)"?\s*[:=]\s*)("[^"]*"|\'[^\']*\'|[^\s,}]+)'), r'\1"***"'),
    (re.compile(r'\b(sk-[A-Za-z0-9_\-]{8,}|ghp_[A-Za-z0-9]{20,}|oc_sk_[A-Za-z0-9_\-]{8,}|AIza[A-Za-z0-9_\-]{20,}|gsk_[A-Za-z0-9]{20,}|xai-[A-Za-z0-9]{20,})'), '***'),
]

def maschera(t):
    for rx, sost in MASCHERA:
        t = rx.sub(sost, t)
    return t

def spoglia(t):
    fuori, i, n, in_str, esc = [], 0, len(t), False, False
    while i < n:
        ch = t[i]
        if in_str:
            fuori.append(ch)
            if esc:
                esc = False
            elif ch == "\\":
                esc = True
            elif ch == '"':
                in_str = False
            i += 1
            continue
        if ch == '"':
            in_str = True
            fuori.append(ch)
            i += 1
            continue
        if t.startswith("//", i):
            j = t.find("\n", i)
            i = n if j < 0 else j
            continue
        if t.startswith("/*", i):
            j = t.find("*/", i + 2)
            i = n if j < 0 else j + 2
            continue
        fuori.append(ch)
        i += 1
    return re.sub(r",(\s*[}\]])", r"\1", "".join(fuori))

for pat in ("/mnt/c/Users/*/.config/opencode", os.path.expanduser("~/.config/opencode")):
    for cart in sorted(glob.glob(pat)):
        for nome in ("opencode.jsonc", "opencode.json"):
            f = os.path.join(cart, nome)
            if not os.path.isfile(f):
                continue
            grezzo = open(f, encoding="utf-8", errors="replace").read()
            quando = time.strftime("%d/%m %H:%M", time.localtime(os.path.getmtime(f)))
            print("- `%s` — %d righe, %s" % (f, grezzo.count("\n") + 1, quando))
            # come lo vede OpenCode: chiavi e voci che contano
            try:
                d = json.loads(spoglia(grezzo))
            except Exception as e:
                print("    ⚠️ non lo leggo come JSON (%s)" % str(e)[:70])
                print("    righe che nominano plugin o cervello (mascherate):")
                for r in maschera(grezzo).splitlines():
                    if re.search(r"(?i)plugin|cervello|deepseek|catena", r):
                        print("      " + r.strip()[:170])
                continue
            print("    chiavi di primo livello: %s" % ", ".join(sorted(d.keys())))
            voci = d.get("plugins") or d.get("plugin")
            print("    voce plugin: %s" % (json.dumps(voci, ensure_ascii=False)[:400] if voci else "ASSENTE"))
            print("    modello predefinito: %s" % (json.dumps(d.get("model"), ensure_ascii=False)[:200] if d.get("model") else "non dichiarato"))
            prov = d.get("provider") or {}
            for pid in sorted(prov):
                p = prov[pid] or {}
                mods = p.get("models") or {}
                print("    provider `%s` · %d modelli%s" % (pid, len(mods),
                      ("· " + ", ".join(sorted(mods))[:240]) if mods else ""))
PYEOF
echo

echo "### 3. il plugin, riga per riga (mascherato)"
python3 - <<'PYEOF'
import glob, re

MASCHERA = [
    (re.compile(r'(?i)((?:api[_-]?key|apikey|key|token|secret|password|authorization)"?\s*[:=]\s*)("[^"]*"|\'[^\']*\'|[^\s,}]+)'), r'\1"***"'),
    (re.compile(r'\b(sk-[A-Za-z0-9_\-]{8,}|ghp_[A-Za-z0-9]{20,}|oc_sk_[A-Za-z0-9_\-]{8,}|AIza[A-Za-z0-9_\-]{20,}|gsk_[A-Za-z0-9]{20,}|xai-[A-Za-z0-9]{20,})'), '***'),
]

visti = []
for pat in ("/mnt/c/Users/*/.config/opencode/plugins/*.js",
            "/mnt/c/Users/*/.config/opencode/plugins/*.mjs",
            "/mnt/c/Users/*/.config/opencode/plugins/*.ts"):
    visti += sorted(glob.glob(pat))
for P in visti:
    testo = open(P, encoding="utf-8", errors="replace").read()
    for rx, sost in MASCHERA:
        testo = rx.sub(sost, testo)
    print("")
    print("#### `%s`" % P)
    print("```js")
    for i, riga in enumerate(testo.splitlines(), 1):
        print("%3d| %s" % (i, riga[:200]))
    print("```")
PYEOF
echo

echo "### 4. il registro del plugin (coda)"
for L in /mnt/c/Users/*/.config/opencode/cervello-fallback.log "$HOME/.config/opencode/cervello-fallback.log"; do
  [ -f "$L" ] || continue
  echo "- \`$L\` — ultime 8 righe:"
  echo '```'
  tail -8 "$L" 2>/dev/null | sed 's/^/    /'
  echo '```'
done
echo

echo "### 5. le spie che dicono chi carica i plugin"
echo "- opencode: $(command -v opencode 2>/dev/null || echo NON_NEL_PATH_DI_WSL)"
for d in /mnt/c/Users/*/.config/opencode "$HOME/.config/opencode"; do
  [ -d "$d" ] || continue
  echo "- cartella \`$d\`:"
  ls -la "$d" 2>/dev/null | grep -iE "plugin|package.json|service.json|cli.json" | sed 's/^/    /'
  for f in package.json cli.json service.json; do
    [ -f "$d/$f" ] || continue
    echo "    · \`$f\` (mascherato):"
    python3 - "$d/$f" <<'PYEOF'
import re, sys
t = open(sys.argv[1], encoding="utf-8", errors="replace").read()
t = re.sub(r'(?i)((?:api[_-]?key|apikey|key|token|secret|password)"?\s*[:=]\s*)("[^"]*"|[^\s,}]+)', r'\1"***"', t)
t = re.sub(r'\b(sk-[A-Za-z0-9_\-]{8,}|ghp_[A-Za-z0-9]{20,}|oc_sk_[A-Za-z0-9_\-]{8,})', '***', t)
print("\n".join("      " + r[:170] for r in t.splitlines()[:25]))
PYEOF
  done
done
echo
echo "<!-- fine opencode_plugin_dentro -->"
