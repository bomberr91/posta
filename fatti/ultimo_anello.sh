#!/usr/bin/env bash
# ultimo_anello.sh — mette il pack `extra` IN FONDO alla catena di OpenCode.
#
# Non tocca i gradini che ci sono gia': cerca il punto in cui la catena e' scritta
# (~/.config/opencode: plugin .js o config .json/.jsonc) e, SOLO se `cervello/code`
# e' l'ultimo elemento di una lista, aggiunge `cervello/extra` dopo di lui.
# Ogni file toccato lascia una copia datata. Se la forma non e' riconosciuta, non
# scrive niente e lo dice.
set -u
echo "## Ultimo anello — il pack \`extra\` in fondo alla catena — $(date '+%d/%m/%Y %H:%M')"
echo

cd "$HOME/posta" || { echo "❌ non trovo ~/posta"; exit 1; }

echo "### 1. il pack \`extra\` (rifaccio il giro: è idempotente)"
OUT=/tmp/pack_extra_out.txt
if [ -f fatti/pack_extra.sh ]; then PACK=fatti/pack_extra.sh
elif [ -f da_me/pack_extra.sh ]; then PACK=da_me/pack_extra.sh
else
  echo '```'
  echo "❌ manca pack_extra.sh: il pack non c'è, mi fermo"
  echo '```'
  echo
  echo "<!-- fine ultimo_anello -->"
  exit 1
fi
if timeout 400 bash "$PACK" > "$OUT" 2>&1; then ESITO="fatto senza errori"; else ESITO="ha segnalato un problema (vedi il referto)"; fi
echo '```'
echo "esito: $ESITO"
grep -m1 '^- scritta la riga' "$OUT" | sed 's/^/    /'
grep -m1 '^- copia di sicurezza' "$OUT" | sed 's/^/    /'
grep -m1 'modelli del cervello' "$OUT" | sed 's/^/    /'
echo -n "    come si legge il gruppo: "; grep -m1 '^extra = ' portiere_gruppi.txt | cut -c1-110
echo "    referto intero del pack: $OUT"
echo '```'
echo

python3 - <<'PYEOF'
import glob, io, json, os, re, shutil, subprocess, time

base = os.path.expanduser('~/.config/opencode')
marca = time.strftime('%Y%m%d_%H%M')
NUOVO = 'cervello/extra'
ANCORA = 'cervello/code'

print('### 2. dove sta scritta la catena')
print('```')
if not os.path.isdir(base):
    print('❌ non trovo %s' % base)
    print('```')
    raise SystemExit(0)

candidati = []
for radice, cartelle, files in os.walk(base):
    cartelle[:] = [c for c in cartelle if c not in
                   ('node_modules', 'cache', '.cache', 'bin', 'log', 'logs')]
    for n in files:
        if not n.endswith(('.js', '.mjs', '.cjs', '.json', '.jsonc')):
            continue
        if '.bak' in n:
            continue
        p = os.path.join(radice, n)
        try:
            t = open(p, encoding='utf-8', errors='replace').read()
        except Exception:
            continue
        if ANCORA in t or '\'cervello/code\'' in t:
            candidati.append((p, t))

if not candidati:
    print('nessun file nomina `%s`: la catena forse sta in un altro posto' % ANCORA)
    print('(ho guardato in %s)' % base)
    print('```')
    raise SystemExit(0)

for p, t in candidati:
    righe = t.splitlines()
    print('- %s  (%d righe, nomina `%s`)' % (p.replace(os.path.expanduser('~'), '~'),
                                             len(righe), ANCORA))
print('```')
print()

def estratto(testo, quanti=16):
    righe = testo.splitlines()
    for i, r in enumerate(righe):
        if ANCORA in r:
            a = max(0, i - 4)
            b = min(len(righe), i + quanti)
            out = []
            for k in range(a, b):
                out.append('%4d| %s' % (k + 1, righe[k]))
            return '\n'.join(out)
    return '(non trovo la riga con `%s`)' % ANCORA

print('### 3. la catena prima')
print('```')
for p, t in candidati:
    print('· %s' % p.replace(os.path.expanduser('~'), '~'))
    print(estratto(t))
    print()
print('```')
print()

# --- la mossa: solo se `cervello/code` chiude una lista -----------------------
toccati, saltati, note = [], [], []

for p, t in candidati:
    breve = p.replace(os.path.expanduser('~'), '~')
    if NUOVO in t:
        saltati.append('%s — `%s` già c\'è' % (breve, NUOVO))
        continue

    fatto = False
    # forme accettate: "cervello/code"  'cervello/code'  cervello/code (senza virgolette)
    for forma in ('"cervello/code"', "'cervello/code'", 'cervello/code'):
        for m in re.finditer(re.escape(forma), t):
            dopo = t[m.end():]
            # subito dopo: spazi/newline e poi la chiusura della lista
            if re.match(r'[ \t]*\r?\n?[ \t]*\]', dopo):
                fine = m.end()
                # indovino l'indentazione dell'elemento
                riga_inizio = t.rfind('\n', 0, m.start()) + 1
                indent = re.match(r'[ \t]*', t[riga_inizio:m.start()]).group(0)
                inserzione = ',\n%s%s' % (indent, forma[0] + NUOVO + forma[0])
                nuovo_testo = t[:fine] + inserzione + t[fine:]
                # copia di sicurezza
                bak = '%s.bak_ultimo_anello_%s' % (p, marca)
                shutil.copy2(p, bak)
                with open(p, 'w', encoding='utf-8') as f:
                    f.write(nuovo_testo)
                # controllo: si è rotto qualcosa?
                ok, perche = True, 'nessun controllo possibile'
                if p.endswith('.json'):
                    try:
                        json.load(open(p, encoding='utf-8'))
                        ok, perche = True, 'JSON valido'
                    except Exception as e:
                        ok, perche = False, 'JSON rotto: %s' % e
                elif p.endswith(('.js', '.mjs', '.cjs')):
                    r = subprocess.run(['node', '--check', p],
                                       capture_output=True, text=True)
                    if r.returncode == 0:
                        ok, perche = True, 'node --check: sintassi ok'
                    else:
                        if shutil.which('node'):
                            ok, perche = False, (r.stderr or '').strip().splitlines()[-1:]
                            perche = str(perche)
                        else:
                            ok, perche = True, 'node non c\'è: sintassi non verificata'
                if not ok:
                    shutil.copy2(bak, p)
                    saltati.append('%s — NON toccato, il controllo è fallito (%s) e ho rimesso'
                                   ' la copia' % (breve, perche))
                else:
                    toccati.append((breve, os.path.basename(bak), perche))
                fatto = True
                break
        if fatto:
            break

    if not fatto:
        saltati.append('%s — `%s` non chiude una lista: non so dove mettere il nuovo'
                       ' anello, non ho scritto niente' % (breve, ANCORA))

print('### 4. cosa ho cambiato')
print('```')
if toccati:
    for breve, bak, perche in toccati:
        print('- %s' % breve)
        print('    aggiunto `%s` in fondo (dopo `%s`)' % (NUOVO, ANCORA))
        print('    copia: %s' % bak)
        print('    controllo: %s' % perche)
else:
    print('- nessun file toccato: la catena resta com\'era')
for s in saltati:
    print('- %s' % s)
print('```')
print()

print('### 5. la catena dopo')
print('```')
for p, _ in candidati:
    try:
        t2 = open(p, encoding='utf-8').read()
    except Exception:
        continue
    print('· %s' % p.replace(os.path.expanduser('~'), '~'))
    print(estratto(t2))
    print()
print('```')
print()

if toccati:
    print('### 6. se un giorno va rimesso com\'era')
    print('```')
    for breve, bak, _ in toccati:
        percorso = os.path.expanduser(breve)
        print('cp %s %s' % (bak, percorso))
    print('```')
    print()
PYEOF

echo "### 7. la prova che il pack risponde davvero"
echo '```'
codice_e_corpo=$(timeout 240 curl -sS -m 240 -o /tmp/extra_corpo.txt -w '%{http_code}' \
  -X POST 'http://127.0.0.1:20129/v1/chat/completions' \
  -H 'Content-Type: application/json' \
  -d '{"model":"extra","messages":[{"role":"user","content":"Rispondi solo con la parola: pronto"}],"max_tokens":900}' 2>&1)
echo "codice HTTP: ${codice_e_corpo:-nessuna risposta (cervello giù?) }"
timeout 20 head -c 600 /tmp/extra_corpo.txt 2>/dev/null
echo
echo '```'
echo

echo "### 8. chi ha risposto, secondo il registro del portiere"
echo '```'
timeout 20 tail -6 portiere_log.jsonl 2>/dev/null | sed 's/^/    - /'
echo '```'
echo

echo "### 9. riepilogo"
echo '```'
echo "- gruppi dichiarati dal cervello: $(timeout 20 curl -sS -m 20 http://127.0.0.1:20129/salute 2>/dev/null | python3 -c 'import json,sys;print(json.load(sys.stdin).get("gruppi","?"))' 2>/dev/null || echo '?')"
echo "- gradini del gruppo extra: $(grep -c '^extra = ' portiere_gruppi.txt 2>/dev/null) riga, $(grep '^extra = ' portiere_gruppi.txt 2>/dev/null | cut -d= -f2 | tr ',' '\n' | grep -c . ) modelli"
echo "- il pack e' in fondo alla catena: vedi la sezione 4"
echo '```'
echo

echo "<!-- fine ultimo_anello -->"
