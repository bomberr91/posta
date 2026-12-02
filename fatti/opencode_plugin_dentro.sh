#!/usr/bin/env bash
# opencode_plugin_dentro.sh — mostra DAVVERO com'e' fatto il plugin di fallback
# e come e' registrato nella configurazione. Non modifica NULLA.
#
# Perche': il referto precedente dice "cambiati 2 nomi morti", ma quei due erano
# soltanto i COMMENTI (righe 7 e 9). La catena vera sta nell'array CATENA, dove i
# modelli sono scritti come oggetti { providerID, id }: li' il mio cerca-e-sostituisci
# ("cervello/deepseek-v4-flash") non poteva trovarli.
# Inoltre nessuna config dichiara piu' una voce `plugins`: va capito se OpenCode
# carica da solo la cartella `plugins/` o se la registrazione e' andata persa.
#
# Tutto cio' che puo' somigliare a una chiave viene mascherato: qui non si stampano
# segreti (regola del capo).
set -u
OROLOGIO=$(date '+%d/%m/%Y %H:%M')
echo "## Dentro il plugin — $OROLOGIO"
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

echo "### 2. le configurazioni (mascherate)"
python3 - <<'PYEOF'
import glob, json, os, re

MASCHERA = [
    (re.compile(r'(?i)((?:api[_-]?key|apikey|key|token|secret|password|authorization)"?\s*[:=]\s*)("[^"]*"|\'[^\']*\'|[^\s,}]+)'), r'\1"***"'),
    (re.compile(r'\b(sk-[A-Za-z0-9_\-]{8,}|ghp_[A-Za-z0-9]{20,}|oc_sk_[A-Za-z0-9_\-]{8,}|AIza[A-Za-z0-9_\-]{20,}|gsk_[A-Za-z0-9]{20,}|xai-[A-Za-z0-9]{20,})'), '***')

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
            if esc: esc = False
            elif ch == "\\": esc = True
            elif ch == '"': in_str = False
            i += 1; continue
        if ch == '"':
            in_str = True; fuori.append(ch); i += 1; continue
        if t.startswith("//", i):
            j = t.find("\n", i); i = n if j < 0 else j; continue
        if t.startswith("/*", i):
            j = t.find("*/", i + 2); i = n if j < 0 else j + 2; continue
        fuori.append(ch); i += 1
    return re.sub(r",(\s*[}\]])", r"\1", "".join(fuori))

for pat in ("/mnt/c/Users/*/.config/opencode", os.path.expanduser("~/.config/opencode")):
    for cart in sorted(glob.glob(pat)):
        for nome in ("opencode.jsonc", "opencode.json"):
            f = os.path.join(cart, nome)
            if not os.path.isfile(f):
                continue
            testo = open(f, encoding="utf-8", errors="replace").read()
            print("- `%s` — %d righe, %s" % (f, testo.count("\n") + 1,
                  __import__("time").strftime("%d/%m %H:%M", __import__("time").localtime(os.path.getmtime(f)))))
            try:
                d = json.loads(spoglia(testo))
            except Exception as e:
                print("    ⚠️ illeggibile come JSON (%s)" % str(e)[:70])
                print("    prime righe (mascherate):")
                for r in maschera(testo).splitlines()[:12]:
                    print("      " + r[:160])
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
                      ("· " + ", ".join(sorted(mods))[:220]) if mods else ""))
PYEOF
echo

echo "### 3. il plugin, riga per riga (mascherato)"
python3 - <<'PYEOF'
import glob, re

MASCHERA = [
    (re.compile(r'(?i)((?:api[_-]?key|apikey|key|token|secret|password|authorization)"?\s*[:=]\s*)("[^"]*"|\'[^\']*\'|[^\s,}]+)'), r'\1"***"'),
    (re.compile(r'\b(sk-[A-Za-z0-9_\-]{8,}|ghp_[A-Za-z0-9]{20,}|oc_sk_[A-Za-z0-9_\-]{8,}|AIza[A-Za-z0-9_\-]{20,}|gsk_[A-Za-z0-9]{20,}|xai-[A-Za-z0-9]{20,})'), '***')

visti = []
for pat in ("/mnt/c/Users/*/.config/opencode/plugins/*.js", "/mnt/c/Users/*/.config/opencode/plugins/*.mjs",
            "/*/none"):
    visti += sorted(p for p in glob.glob(pat) if p.endswith((".js", ".mjs", ".ts")))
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
  echo "- \`$L\` — ultime 25 righe:"
  echo '```'
  tail -25 "$L" 2>/dev/null | sed 's/^/    /'
  echo '```'
done
echo

echo "### 5. chi carica i plugin (versione e cartelle)"
echo "- opencode: $(command -v opencode 2>/dev/null || echo NON_NEL_PATH_DI_WSL)"
echo "- cartelle note:"
for d in /mnt/c/Users/*/.config/opencode "$HOME/.config/opencode"; do
  [ -d "$d" ] && echo "  · \`$d\` → $(ls -1 "$d" 2>/dev/null | tr '\n' ' ')"
done
echo
echo "<!-- fine opencode_plugin_dentro -->"
