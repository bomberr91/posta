#!/usr/bin/env bash
# cervello_cure_45.sh — le due cure che mancavano al cervello:
#   · 4/12  il budget dei tentativi diventa LUNGO QUANTO LA CATENA
#           (prima: fermo a 5 → una catena da 21 gradini si piantava al quinto)
#   · 5/12  il 402 «paga» non si ritenta piu' (prima bruciava due tentativi per
#           ogni gradino a pagamento) · insieme alla 3/12: il 429 «rate limit»
#           e' passeggero, non una quota esaurita per un'ora
#
# Come lavora, in ordine:
#   1. trova il cervello che gira e prende da /proc la SUA riga di comando
#      (cosi' il riavvio usa lo stesso interprete, /home/agenti/venv_cervello)
#   2. copia datata di cervello.py + copia in ~/copie_git
#   3. applica le cure (idempotenti: se ci sono gia', lo dice e non tocca niente)
#   4. py_compile, poi `--autoprova`: se l'autoprova non passa, RIMETTE la copia
#      e NON riavvia niente
#   5. riavvia il cervello e aspetta che la porta 20129 torni su, poi /salute
#
# Se un domani un `git reset --hard` cancellasse le cure, si rifa' con:
#   bash ~/posta/fatti/cervello_cure_45.sh
set -u
echo "## Le due cure del cervello — $(date '+%d/%m/%Y %H:%M')"
echo

# ── 1 · dove sta il cervello e chi lo fa girare ─────────────────────────────
echo "### 1. il cervello che gira"
# attenzione: `pgrep -f cervello.py` prenderebbe anche QUESTA riga di comando
# (contiene il nome del file). Quindi tengo solo i processi il cui eseguibile e'
# un interprete python E la cui riga di comando nomina davvero cervello.py.
PID=""
for p in $(pgrep -f 'cervello\.py' 2>/dev/null); do
  [ "$p" = "$$" ] && continue
  [ -r "/proc/$p/cmdline" ] || continue
  ese=$(tr '\0' '\n' < "/proc/$p/cmdline" | head -1)
  resto=$(tr '\0' '\n' < "/proc/$p/cmdline" | tail -n +2 | tr '\n' ' ')
  case "$(basename "$ese")" in
    python*) ;;
    *) continue ;;
  esac
  case "$resto" in
    *cervello.py*) ;;
    *) continue ;;
  esac
  PID=$p
  PY=$ese
  RESTO=$resto
  CD=$(readlink "/proc/$p/cwd" 2>/dev/null)
  break
done
if [ -n "$PID" ]; then
  echo "- pid $PID · interprete \`$PY\` · comando \`$RESTO\`"
  echo "- cartella di lavoro: \`$CD\`"
else
  PID=""
  PY="python3"
  RESTO="cervello.py"
  CD="$HOME/posta"
  echo "- non gira (porta 20129: $((exec 3<>/dev/tcp/127.0.0.1/20129) 2>/dev/null && echo aperta || echo chiusa))"
  echo "- lo avviero' io in \`$CD\` con \`$PY $RESTO\`"
fi
[ -d "$CD" ] || CD="$HOME/posta"
cd "$CD" || { echo "❌ non riesco a entrare in $CD"; exit 1; }
FILE="$CD/cervello.py"
[ -f "$FILE" ] || { echo "❌ non trovo $FILE"; exit 1; }
echo "- file: \`$FILE\` — $(wc -l < "$FILE") righe, modificato $(date -r "$FILE" '+%d/%m %H:%M')"
echo

# ── 2 · copie di sicurezza ─────────────────────────────────────────────────
echo "### 2. copie di sicurezza"
TS=$(date +%Y%m%d_%H%M)
COPIA="$FILE.bak_cure45_$TS"
cp -p "$FILE" "$COPIA"
mkdir -p "$HOME/copie_git"
cp -p "$FILE" "$HOME/copie_git/cervello_prima_delle_cure_$TS.py"
echo "- \`$COPIA\`"
echo "- \`$HOME/copie_git/cervello_prima_delle_cure_$TS.py\`"
echo

# ── 3 · le cure ────────────────────────────────────────────────────────────
echo "### 3. applicazione"
python3 - "$FILE" <<'PYEOF'
import io, re, sys

P = sys.argv[1]
s = io.open(P, encoding="utf-8").read()
prima = s
fatte = []

if 'chiesto = (payload.get("model")' not in s:
    print("- ANNULLO: non trovo il punto in cui il cervello legge il modello chiesto.")
    print("  Il file sul PC e' diverso da quello previsto: non tocco niente.")
    sys.exit(2)

# ── CURA 4/12 · il budget dei tentativi e' lungo quanto la catena ──────────
if "max_tent = len(GRUPPI" in s:
    print("- cura 4/12: **gia' presente**, salto")
else:
    usi = s.count('CONFIG["max_tentativi"]')
    if usi != 4:
        print("- ANNULLO la cura 4/12: mi aspettavo 4 usi di CONFIG[max_tentativi], ne trovo %d." % usi)
        print("  Meglio fermarsi che indovinare: il file e' diverso dal previsto.")
        sys.exit(2)
    s = s.replace('CONFIG["max_tentativi"]', 'max_tent')
    m = re.search(r"(?m)^([ \t]*)tentativi = 0\b.*$", s)
    if not m:
        print("- ANNULLO la cura 4/12: non trovo la riga tentativi = 0.")
        sys.exit(2)
    ind = m.group(1)
    inserisci = (
        ind + "# CURA 4/12: con un budget fisso di 5 tentativi una catena lunga (la base\n"
        + ind + "# gratis di OpenCode + il pack deepseek + il pack code = 21 gradini) si fermava\n"
        + ind + "# a meta' e rispondeva «nessuno disponibile» pur avendo altri dieci gradini.\n"
        + ind + 'max_tent = len(GRUPPI[chiesto]) if chiesto in GRUPPI else CONFIG["max_tentativi"]\n'
    )
    s = s[:m.start()] + inserisci + s[m.start():]
    fatte.append("cura 4/12: budget = lunghezza del gruppo (4 punti aggiornati)")

# ── CURA 5/12 · 402 e' «paga», 429 «rate limit» e' passeggero ─────────────
if "CURA 5/12" in s:
    print("- cura 5/12: **gia' presente**, salto")
else:
    righe = s.split("\n")
    inizio = None
    for i, r in enumerate(righe):
        if re.match(r"^[ \t]*if codice == 429 or codice == 402:", r):
            inizio = i
            break
    if inizio is None:
        print("- ANNULLO la cura 5/12: non trovo il blocco if codice == 429 or codice == 402.")
        sys.exit(2)
    fine = None
    for j in range(inizio + 1, min(inizio + 12, len(righe))):
        if righe[j].strip() == 'return "breve"':
            fine = j
            break
    if fine is None:
        print('- ANNULLO la cura 5/12: non trovo la fine del blocco (return "breve").')
        sys.exit(2)
    ind = re.match(r"^([ \t]*)", righe[inizio]).group(1)
    nuovo = [
        ind + "if codice == 402:",
        ind + "    # CURA 5/12 · 402 = «paga»: piano finito, credito assente, prezzo fuori",
        ind + "    # banda. NON e' passeggero: ritentare non serve. Prima finiva in \"breve\",",
        ind + "    # quindi ogni gradino a pagamento si prendeva DUE tentativi e una catena",
        ind + "    # lunga si fermava a meta' senza arrivare ai gradini che rispondono.",
        ind + '    return "quota"',
        ind + "if codice == 429:",
        ind + "    # CURA 3/12 · «Rate limit exceeded» non e' una quota finita: Mistral lo",
        ind + "    # risponde al secondo e torna dopo pochi istanti. Prima finiva in",
        ind + "    # «quota» (un'ora di castigo) e il miglior modello per il codice",
        ind + "    # spariva dalla scala per un limite al secondo.",
        ind + '    if any(s in t for s in ("rate limit", "rate_limit", "ratelimit",',
        ind + '                            "too many requests", "per second", "per-second",',
        ind + '                            "rpm", "tpm")):',
        ind + '        return "breve"',
        ind + '    if any(s in t for s in ("day", "daily", "quota", "exceeded", "per-day")):',
        ind + '        return "quota"                # gratis a raffica (es. Pollinations)',
        ind + '    return "breve"',
    ]
    righe[inizio:fine + 1] = nuovo
    s = "\n".join(righe)
    fatte.append("cura 5/12: 402 = paga, non si ritenta (+ cura 3/12: 429 = passeggero)")

if s == prima:
    print("- niente da fare: le cure c'erano gia'")
    sys.exit(0)

io.open(P, "w", encoding="utf-8").write(s)
print("- scritto: " + " · ".join(fatte))
print("- righe: %d → %d" % (prima.count("\n") + 1, s.count("\n") + 1))
PYEOF
ESITO=$?
if [ "$ESITO" -ne 0 ]; then
  echo "- ❌ le cure NON sono state applicate (motivo sopra). Rimetto la copia."
  cp -p "$COPIA" "$FILE"
  exit 1
fi
echo "- come si vede adesso:"
grep -n "max_tent\b\|CURA 5/12" "$FILE" | head -6 | sed 's/^/    /'
echo

# ── 4 · i collaudi: prima di riavviare, il file deve essere sano ───────────
echo "### 4. collaudi del file"
python3 -m py_compile "$FILE" && echo "- ✓ compila (py_compile)" || { echo "- ❌ NON compila: rimetto la copia e non riavvio"; cp -p "$COPIA" "$FILE"; exit 1; }
if [ "${PROVA:-0}" = "1" ]; then
  echo "- (PROVA=1: salto autoprova e riavvio)"
  echo
  echo "<!-- fine cervello_cure_45 -->"
  exit 0
fi
echo "- autoprova in corso (puo' durare 20-60 s)…"
AUTOPROVA=$(mktemp)
timeout 300 python3 "$FILE" --autoprova > "$AUTOPROVA" 2>&1
ESITO=$?
tail -8 "$AUTOPROVA" | sed 's/^/    /'
if [ "$ESITO" -ne 0 ] || ! grep -q "AUTOPROVA SUPERATA" "$AUTOPROVA"; then
  echo "- ❌ AUTOPROVA FALLITA: rimetto la copia di prima e **non riavvio** il cervello."
  echo "  (il cervello che sta girando resta quello di prima: nessun rischio)"
  cp -p "$COPIA" "$FILE"
  rm -f "$AUTOPROVA"
  exit 1
fi
echo "- ✓ autoprova superata"
rm -f "$AUTOPROVA"
echo

# ── 5 · riavvio del cervello con il codice nuovo ───────────────────────────
echo "### 5. riavvio"
if [ -n "$PID" ]; then
  echo "- fermo il pid $PID (per pochi secondi OpenCode non avra' il cervello)"
  kill "$PID" 2>/dev/null
  for i in $(seq 1 15); do
    kill -0 "$PID" 2>/dev/null || break
    sleep 1
  done
  kill -9 "$PID" 2>/dev/null
  sleep 2
fi
cd "$CD" || exit 1
if command -v setsid >/dev/null 2>&1; then
  setsid nohup $PY $RESTO > /tmp/cervello.log 2>&1 &
else
  nohup $PY $RESTO > /tmp/cervello.log 2>&1 &
fi
echo "- riavviato con: \`$PY $RESTO\` (log: /tmp/cervello.log)"
TORNATO=0
for i in $(seq 1 30); do
  sleep 5
  if (exec 3<>/dev/tcp/127.0.0.1/20129) 2>/dev/null; then
    TORNATO=1
    echo "- ✓ la porta 20129 risponde dopo ~$((i * 5)) s"
    break
  fi
done
if [ "$TORNATO" -ne 1 ]; then
  echo "- ⚠️ non e' tornato su in 150 s: ci riprovo una volta"
  setsid nohup $PY $RESTO > /tmp/cervello.log 2>&1 &
  for i in $(seq 1 24); do
    sleep 5
    if (exec 3<>/dev/tcp/127.0.0.1/20129) 2>/dev/null; then
      TORNATO=1
      echo "- ✓ risorto al secondo tentativo (~$((i * 5)) s)"
      break
    fi
  done
fi
if [ "$TORNATO" -ne 1 ]; then
  echo "- ❌ il cervello NON e' tornato: guarda /tmp/cervello.log"
  echo "  per rimettere tutto com'era: cp -p '$COPIA' '$FILE' e riavvialo"
  exit 1
fi
echo

# ── 6 · la prova che conta: /salute e una richiesta vera ────────────────────
echo "### 6. il cervello risponde?"
curl -fsS -m 20 http://127.0.0.1:20129/salute 2>/dev/null | head -c 500
echo
echo
echo "### 7. se un giorno le cure sparissero"
echo "Si rifanno cosi' (lo script resta in \`fatti/\` apposta):"
echo
echo '```'
echo "bash $HOME/posta/fatti/cervello_cure_45.sh"
echo '```'
echo
echo "<!-- fine cervello_cure_45 -->"
