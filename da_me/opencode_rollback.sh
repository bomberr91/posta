#!/usr/bin/env bash
# opencode_rollback.sh — riporta OpenCode a com'era PRIMA dei miei due script
# (opencode_deepseek.sh del 2/12 e opencode_code.sh), e cattura l'errore vero.
#
# Perché: i miei script hanno aggiunto il provider `cervello` anche dentro
# `opencode.json` (il file dei SOLI permessi). Due file nella stessa cartella che
# definiscono lo stesso provider: OpenCode può piantarsi all'avvio. Inoltre il
# primo script aveva ridotto i modelli da 8 a 1.
#
# Cosa fa:
#   1. elenca le config e i backup con data e ora (per scegliere quelli GIUSTI)
#   2. rimette i file com'erano: usa il PRIMO backup di ogni file (il più vecchio).
#      I backup successivi contengono già il danno: il secondo script ha salvato
#      lo stato lasciato dal primo.
#   3. tiene una copia di com'è adesso: <file>.dopo_i_miei_script_<data>
#   4. dice quante definizioni di provider ci sono in ogni cartella (deve essere UNA)
#   5. cattura l'errore vero: prova a lanciare opencode e riporta cosa dice
#   6. cerca i registri VERI (Windows AppData, Linux .local/share) e mostra la coda
set -u

TS=$(date +%Y%m%d_%H%M)
OGGI_TAGLIO=$(date -d 'today 14:50' +%s 2>/dev/null || echo 0)

echo "## Ritorno allo stato di prima — $(date '+%d/%m/%Y %H:%M')"
echo

# ── 1-4 · elenco, ripristino, controllo ─────────────────────────────────────
python3 - "$TS" "$OGGI_TAGLIO" <<'PYEOF'
import glob, json, os, re, shutil, sys, time

ts = sys.argv[1]
T_OGGI = float(sys.argv[2] or 0)

CARTELLE = []
for pat in ("/mnt/c/Users/*/.config/opencode", os.path.expanduser("~/.config/opencode")):
    CARTELLE += [d for d in glob.glob(pat) if os.path.isdir(d)]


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
            in_str = True; fuori.append(ch); i += 1; continue
        if t.startswith("//", i):
            j = t.find("\n", i); i = n if j < 0 else j; continue
        if t.startswith("/*", i):
            j = t.find("*/", i + 2); i = n if j < 0 else j + 2; continue
        fuori.append(ch); i += 1
    return re.sub(r",(\s*[}\]])", r"\1", "".join(fuori))


def leggibile(p):
    try:
        d = json.loads(spoglia(open(p, encoding="utf-8", errors="replace").read()))
        return d if isinstance(d, dict) else None
    except Exception:
        return None


def eta(p):
    return time.strftime("%d/%m %H:%M", time.localtime(os.path.getmtime(p)))


print("### 1. config e backup, con la data")
for cart in CARTELLE:
    print("")
    print("- `%s`" % cart)
    for f in sorted(glob.glob(cart + "/opencode.json*")):
        print("    %-52s %7d B  %s" % (os.path.basename(f), os.path.getsize(f), eta(f)))

print("")
print("### 2-4. ripristino")
for cart in CARTELLE:
    print("")
    print("- `%s`" % cart)
    for nome in ("opencode.json", "opencode.jsonc"):
        attuale = os.path.join(cart, nome)
        copie = [c for c in glob.glob(attuale + ".bak_*")
                 if os.path.getmtime(c) < T_OGGI]
        if not os.path.isfile(attuale):
            continue
        copia_ora = "%s.dopo_i_miei_script_%s" % (attuale, ts)
        if not copie:
            print("    `%s`: nessun backup ANTERIORE ai miei script — non lo tocco" % nome)
            continue
        # il PRIMO backup in ordine di tempo = la copia fatta prima che toccassi
        # qualcosa. I successivi contengono già il danno (il secondo script ha
        # salvato lo stato lasciato dal primo).
        copie.sort(key=os.path.getmtime)
        buono = copie[0]
        shutil.copy2(attuale, copia_ora)
        shutil.copy2(buono, attuale)
        print("    `%s`: ✅ riportato a com'era il **%s** (da `%s`)"
              % (nome, eta(buono), os.path.basename(buono)))
        print("        la versione dei miei script resta in `%s`" % os.path.basename(copia_ora))

    # quante volte, in QUESTA cartella, è definito il provider?
    conta, modelli, predef = {}, 0, None
    for nome in ("opencode.json", "opencode.jsonc"):
        f = os.path.join(cart, nome)
        d = leggibile(f) if os.path.isfile(f) else None
        if not d:
            continue
        for pid, corpo in (d.get("provider") or {}).items():
            conta[pid] = conta.get(pid, 0) + 1
            modelli += len((corpo or {}).get("models") or {})
        if d.get("model"):
            predef = d["model"]
    print("    provider definiti: %s" % (", ".join("%s×%d" % (k, v) for k, v in conta.items()) or "nessuno"))
    print("    modelli totali: %d · predefinito: %s" % (modelli, predef or "—"))
    if any(v > 1 for v in conta.values()):
        print("    ⚠ lo stesso provider è definito in PIÙ file: è la cosa da togliere")
PYEOF
echo

# ── 5 · l'errore vero ───────────────────────────────────────────────────────
echo "### 5. cosa dice OpenCode quando parte"
TROVATO=0
for BIN in opencode opencode.exe /mnt/c/Users/*/AppData/Local/Programs/opencode/opencode.exe \
           /mnt/c/Users/*/.opencode/bin/opencode.exe; do
  PERC=$(command -v "$BIN" 2>/dev/null || ls $BIN 2>/dev/null | head -1)
  [ -n "${PERC:-}" ] && [ -x "$PERC" ] || continue
  TROVATO=1
  echo "- trovato: \`$PERC\`"
  echo "  versione:"
  "$PERC" --version 2>&1 | head -3 | sed 's/^/    /'
  echo "  avvio con registro (10 secondi):"
  ( timeout 10 "$PERC" --help 2>&1 || true ) | tail -20 | sed 's/^/    /'
done
[ "$TROVATO" = "0" ] && echo "- non trovo l'eseguibile dal mio lato (né \`opencode\` né \`opencode.exe\`)"

# ── 6 · i registri veri ─────────────────────────────────────────────────────
echo
echo "### 6. registri di OpenCode (i più recenti)"
TROVATI=0
for p in /mnt/c/Users/*/AppData/Local/opencode /mnt/c/Users/*/AppData/Roaming/opencode \
         /mnt/c/Users/*/AppData/Local/opencode/log /mnt/c/Users/*/AppData/Roaming/opencode/log \
         "$HOME/.local/share/opencode/log" "$HOME/.local/share/opencode"; do
  [ -d "$p" ] || continue
  ULTIMO=$(ls -1t "$p"/*.log "$p"/log/*.log 2>/dev/null | head -1)
  if [ -n "$ULTIMO" ]; then
    TROVATI=1
    echo "- \`$ULTIMO\` ($(date -r "$ULTIMO" '+%d/%m %H:%M'))"
    grep -i "error\|fatal\|panic\|invalid\|failed" "$ULTIMO" 2>/dev/null | tail -8 | sed 's/^/    /'
    echo "    — coda:"
    tail -8 "$ULTIMO" 2>/dev/null | sed 's/^/    /'
  else
    echo "- \`$p\`: cartella presente, senza file .log"
    ls -1t "$p" 2>/dev/null | head -6 | sed 's/^/    /'
  fi
done
[ "$TROVATI" = "0" ] && echo "- nessun registro trovato"

echo
echo "<!-- fine opencode_rollback -->"
