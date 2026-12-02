#!/usr/bin/env bash
# opencode_ripara.sh — OpenCode non si apre più dopo opencode_deepseek.sh / opencode_code.sh.
#
# Cosa fa, in ordine, senza mai perdere niente:
#   1. cerca le configurazioni (Windows e Linux) e i loro backup .bak_*
#   2. dice se il JSON è valido; se non lo è, dice dove
#   3. RIPARA: rimette i modelli del provider `cervello` che c'erano nel backup
#      (aggiungendo quelli nuovi), così i nomi richiamati altrove non spariscono
#   4. se il file è illeggibile, ripristina il backup più recente che invece è valido
#   5. rimette il modello predefinito che c'era prima, se punta a qualcosa che non esiste
#   6. referto mascherato in dal_pc/, con tutte le copie fatte
#
# Ogni file toccato lascia una copia: <file>.prima_della_riparazione_<data>
set -u

TS=$(date +%Y%m%d_%H%M)
CFG_WIN=$(ls -d /mnt/c/Users/*/.config/opencode 2>/dev/null | head -1)
CFG_LIN="$HOME/.config/opencode"

echo "## Riparazione OpenCode — $(date '+%d/%m/%Y %H:%M')"
echo

# ── 0 · dove sono i file ────────────────────────────────────────────────────
echo "### 0. file trovati"
for d in "$CFG_WIN" "$CFG_LIN"; do
  [ -n "$d" ] && [ -d "$d" ] || continue
  echo "- `$d`"
  ls -la "$d" 2>/dev/null | sed 's/^/    /' | head -30
done
echo

# ── 1-5 · diagnosi e riparazione ────────────────────────────────────────────
python3 - "$TS" "$CFG_WIN" "$CFG_LIN" <<'PYEOF'
import glob, json, os, re, shutil, sys

ts, win, lin = sys.argv[1], sys.argv[2], sys.argv[3]


def spoglia(t):
    """toglie commenti e virgole finali da un JSONC."""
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
            in_str = True; fuori.append(ch); i += 1; continue
        if t.startswith("//", i):
            j = t.find("\n", i); i = n if j < 0 else j; continue
        if t.startswith("/*", i):
            j = t.find("*/", i + 2); i = n if j < 0 else j + 2; continue
        fuori.append(ch); i += 1
    return re.sub(r",(\s*[}\]])", r"\1", "".join(fuori))


def leggi(percorso):
    grezzo = open(percorso, encoding="utf-8", errors="replace").read()
    if grezzo.startswith("\ufeff"):
        grezzo = grezzo[1:]
    return grezzo, json.loads(spoglia(grezzo))


def nomi_modelli(d):
    """tutti i modelli richiamati da una config (model, small_model, agenti)."""
    visti = set()

    def cammina(x):
        if isinstance(x, dict):
            for k, v in x.items():
                if k in ("model", "small_model") and isinstance(v, str):
                    visti.add(v)
                cammina(v)
        elif isinstance(x, list):
            for v in x:
                cammina(v)
    cammina(d)

    for pid, corpo in (d.get("provider") or {}).items():
        for mk in ((corpo or {}).get("models") or {}):
            visti.add("%s/%s" % (pid, mk))
    return visti


print("### 1-5. diagnosi e riparazione")
cartelle = [c for c in (win, lin) if c and os.path.isdir(c)]
if not cartelle:
    print("- nessuna cartella di configurazione trovata: niente da riparare")
    raise SystemExit

for cartella in cartelle:
    for nome in ("opencode.json", "opencode.jsonc"):
        f = os.path.join(cartella, nome)
        if not os.path.isfile(f):
            continue
        print("")
        print("- `%s` (%d byte)" % (f, os.path.getsize(f)))

        # 1 · il file com'è adesso
        try:
            grezzo, attuale = leggi(f)
            valido = True
            print("    JSON: **valido**")
        except Exception as e:
            valido = False
            attuale = None
            print("    JSON: **ROTTO** — %s" % str(e)[:160])

        # 2 · i backup, dal più recente
        copie = sorted(glob.glob(f + ".bak_*"), reverse=True)
        print("    copie di sicurezza: %d (%s)" % (
            len(copie), ", ".join(os.path.basename(c)[-17:] for c in copie[:3]) or "nessuna"))

        buono = None
        for c in copie:
            try:
                _, d0 = leggi(c)
                buono = (c, d0)
                break
            except Exception:
                continue
        if buono:
            print("    il backup più recente leggibile: `%s`" % os.path.basename(buono[0]))

        copia_ora = "%s.prima_della_riparazione_%s" % (f, ts)
        shutil.copy2(f, copia_ora)

        # 3 · file rotto → si rimette il backup
        if not valido:
            if buono:
                shutil.copy2(buono[0], f)
                print("    ✅ **RIPRISTINATO** dal backup `%s`" % os.path.basename(buono[0]))
            else:
                os.remove(f)
                print("    ✅ file rotto **spostato via** (nessun backup valido): OpenCode "
                      "riparte con la configurazione di base")
                print("       il file rotto resta in `%s`" % os.path.basename(copia_ora))
            continue

        # 4 · file valido → si rimettono i modelli che c'erano nel backup
        cambiato = False
        if buono:
            _, vecchio = buono[1], None
        if buono:
            vecchio = buono[1]
            pv = ((vecchio.get("provider") or {}).get("cervello") or {}).get("models") or {}
            pa = ((attuale.get("provider") or {}).get("cervello") or {}).get("models") or {}
            mancanti = [m for m in pv if m not in pa]
            if mancanti:
                nuovo = dict(pv)
                nuovo.update(pa)          # quelli nuovi vincono
                attuale.setdefault("provider", {}).setdefault("cervello", {})["models"] = nuovo
                cambiato = True
                print("    ✅ rimessi %d modelli cancellati dai miei script: %s"
                      % (len(mancanti), ", ".join(sorted(mancanti))))

        # 5 · il modello predefinito punta a qualcosa che adesso esiste?
        ref = nomi_modelli(attuale)
        mod = attuale.get("model")
        disponibili = set()
        for pid, corpo in (attuale.get("provider") or {}).items():
            for mk in ((corpo or {}).get("models") or {}):
                disponibili.add("%s/%s" % (pid, mk))
        if isinstance(mod, str) and disponibili and mod not in disponibili:
            print("    ⚠ il modello predefinito `%s` NON esiste tra i modelli configurati" % mod)
            if buono and isinstance(buono[1].get("model"), str):
                attuale["model"] = buono[1]["model"]
                cambiato = True
                print("    ✅ rimesso quello di prima: `%s`" % attuale["model"])
        elif isinstance(mod, str):
            print("    modello predefinito: `%s` (esiste)" % mod if mod in disponibili
                  else "    modello predefinito: `%s`" % mod)

        pendenti = [r for r in ref if disponibili and r not in disponibili]
        if pendenti:
            print("    ⚠ richiamati e NON disponibili: %s" % ", ".join(sorted(pendenti)[:8]))

        if cambiato:
            open(f, "w", encoding="utf-8").write(json.dumps(attuale, ensure_ascii=False, indent=2) + "\n")
            print("    ✅ file riscritto (copia di prima in `%s`)" % os.path.basename(copia_ora))
        else:
            print("    niente da cambiare in questo file")
PYEOF
echo

# ── 6 · cosa c'è adesso ─────────────────────────────────────────────────────
echo "### 6. come sono rimaste le configurazioni (segreti mascherati)"
for d in "$CFG_WIN" "$CFG_LIN"; do
  [ -n "$d" ] && [ -d "$d" ] || continue
  for f in "$d/opencode.json" "$d/opencode.jsonc"; do
    [ -f "$f" ] || continue
    echo
    echo "`$f`:"
    echo '```json'
    python3 -c "
import json,re,sys
def spoglia(t):
    fuori,i,n,in_str,esc=[],0,len(t),False,False
    while i<n:
        c=t[i]
        if in_str:
            fuori.append(c)
            if esc: esc=False
            elif c=='\\\\': esc=True
            elif c=='\"': in_str=False
            i+=1; continue
        if c=='\"': in_str=True; fuori.append(c); i+=1; continue
        if t.startswith('//',i):
            j=t.find(chr(10),i); i=n if j<0 else j; continue
        if t.startswith('/*',i):
            j=t.find('*/',i+2); i=n if j<0 else j+2; continue
        fuori.append(c); i+=1
    return re.sub(r',(\s*[}\]] )'.replace(' ',''), r'\1', ''.join(fuori))
try:
    d=json.loads(spoglia(open(sys.argv[1],encoding='utf-8',errors='replace').read()))
except Exception as e:
    print('  // illeggibile: %s' % e); raise SystemExit
for p in (d.get('provider') or {}).values():
    o=p.get('options') or {}
    for k in list(o):
        if 'key' in k.lower() or 'token' in k.lower():
            v=str(o[k]); o[k]=v[:3]+'…'+str(len(v))+' caratteri'
print(json.dumps(d,ensure_ascii=False,indent=1))
" "$f"
    echo '```'
  done
done

# ── 7 · il registro di OpenCode, se c'è ─────────────────────────────────────
echo
echo "### 7. ultime righe del registro di OpenCode"
TROVATO=0
for p in "$HOME/.local/share/opencode/log" "$HOME/.cache/opencode/log" \
         /mnt/c/Users/*/AppData/Local/opencode/log /mnt/c/Users/*/AppData/Roaming/opencode/log; do
  [ -d "$p" ] || continue
  ULTIMO=$(ls -1t "$p"/*.log 2>/dev/null | head -1)
  [ -n "$ULTIMO" ] || continue
  TROVATO=1
  echo "- `$ULTIMO`"
  tail -12 "$ULTIMO" | sed 's/^/    /'
done
[ "$TROVATO" = "0" ] && echo "- nessun registro trovato in $HOME/.local/share/opencode/log"

echo
echo "<!-- fine opencode_ripara -->"
