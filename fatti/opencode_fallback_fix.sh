#!/usr/bin/env bash
# opencode_fallback_fix.sh — rimette in piedi la catena automatica che faceva il plugin.
#
# Dal registro `cervello-fallback.log` sul PC:
#   plugin V2 caricato (catena: opencode/deepseek-v4.1-flash-free ->
#                                cervello/deepseek-v4-flash -> cervello/code -> cervello/gratis)
# Due di quei nomi non esistono più (li ho tolti io riordinando i pack):
#   cervello/deepseek-v4-flash  →  cervello/deepseek
#   cervello/gratis             →  cervello/code
#
# Lo script: trova il plugin, lo mostra, fa una copia, cambia SOLO quei nomi,
# e verifica che la catena risulti quella giusta. Non tocca nient'altro.
set -u

TS=$(date +%Y%m%d_%H%M)
echo "## Catena automatica del plugin — $(date '+%d/%m/%Y %H:%M')"
echo

# ── 1 · dove sta il plugin ──────────────────────────────────────────────────
echo "### 1. il plugin che faceva il cambio"
CARTELLE=$(ls -d /mnt/c/Users/*/.config/opencode "$HOME/.config/opencode" 2>/dev/null)
echo "- cartelle: $(echo $CARTELLE | tr '\n' ' ')"
for d in $CARTELLE; do
  [ -d "$d" ] || continue
  echo ""
  echo "- \`$d\`"
  echo "  file in \`plugins/\`:"
  ls -la "$d/plugins" 2>/dev/null | head -10 | sed 's/^/    /'
  echo "  file che parlano di cervello-fallback o free-limit:"
  grep -rl "cervello-fallback\|free-limit\|free_limit" "$d" \
    --include='*.js' --include='*.ts' --include='*.mjs' --include='*.cjs' --include='*.json' --include='*.jsonc' \
    2>/dev/null | grep -v "\.log$" | sed 's/^/    /'
done
echo

# ── 2 · com'è configurato (mascherato) ──────────────────────────────────────
echo "### 2. la voce del plugin nella configurazione"
python3 - "$TS" <<'PYEOF'
import glob, json, os, re, sys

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
    for cart in glob.glob(pat):
        for nome in ("opencode.jsonc", "opencode.json"):
            f = os.path.join(cart, nome)
            if not os.path.isfile(f):
                continue
            try:
                d = json.loads(spoglia(open(f, encoding="utf-8", errors="replace").read()))
            except Exception as e:
                print("- `%s`: illeggibile (%s)" % (f, str(e)[:60])); continue
            voci = d.get("plugins") or d.get("plugin")
            if voci:
                print("- `%s`: voce plugin = %s" % (f, json.dumps(voci, ensure_ascii=False)[:300]))
            altro = [k for k in d if k not in ("provider", "$schema", "model", "permission", "mcp")]
            print("  altre chiavi: %s" % (", ".join(sorted(altro)) or "nessuna"))
PYEOF
echo

# ── 3 · si guarda il plugin (senza segreti) ─────────────────────────────────
echo "### 3. dentro il plugin (righe con la catena)"
TROVATI=""
for d in $CARTELLE; do
  [ -d "$d" ] || continue
  TROVATI="$TROVATI
$(grep -rl "cervello-fallback\|free-limit\|free_limit" "$d" \
    --include='*.js' --include='*.ts' --include='*.mjs' --include='*.cjs' 2>/dev/null)"
done
TROVATI=$(printf '%s\n' "$TROVATI" | grep -v '^$' | sort -u)
if [ -z "$TROVATI" ]; then
  echo "- nessun file di plugin trovato nel percorso noto: potrebbe essere dentro node_modules"
  TROVATI=$(grep -rl "cervello-fallback" /mnt/c/Users/*/.config/opencode/node_modules 2>/dev/null | head -3)
fi
for P in $TROVATI; do
  echo ""
  echo "- \`$P\` ($(wc -l < "$P") righe, $(date -r "$P" '+%d/%m %H:%M'))"
  grep -n "cervello/\|opencode/\|catena\|chain\|fallback" "$P" | head -25 | cut -c1-260 | sed 's/^/    /'
done
echo

# ── 4 · si cambiano SOLO i due nomi morti ───────────────────────────────────
echo "### 4. aggiornamento della catena"
for P in $TROVATI; do
  [ -f "$P" ] || continue
  COPIA="$(dirname "$P")/../$(basename "$P").bak_fallback_$TS"
  cp -p "$P" "$COPIA"
  PRIMA=$(grep -c "cervello/deepseek-v4-flash\|cervello/gratis" "$P" || true)
  python3 - "$P" <<'PYEOF'
import io, sys
p = sys.argv[1]
s = io.open(p, encoding="utf-8", errors="replace").read()
for vecchio, nuovo in (("cervello/deepseek-v4-flash", "cervello/deepseek"),
                       ("cervello/gratis", "cervello/code")):
    s = s.replace(vecchio, nuovo)
io.open(p, "w", encoding="utf-8").write(s)
PYEOF
  echo "- \`$P\`: cambiati $PRIMA nomi morti · copia in \`$COPIA\`"
done

# ── 5 · la catena com'è adesso ──────────────────────────────────────────────
echo
echo "### 5. la catena adesso"
for P in $TROVATI; do
  [ -f "$P" ] || continue
  echo "- \`$P\`:"
  grep -n "opencode/deepseek-v4.1-flash-free\|cervello/deepseek\|cervello/code" "$P" | head -8 | cut -c1-260 | sed 's/^/    /'
done

echo
echo "Riavvia OpenCode per far ricaricare il plugin. Il registro da guardare è"
echo "\`~/.config/opencode/cervello-fallback.log\`: deve comparire «plugin V2 caricato»"
echo "con la catena opencode/deepseek-v4.1-flash-free -> cervello/deepseek -> cervello/code."
echo
echo "<!-- fine opencode_fallback_fix -->"
