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
import glob, json, os, re, shutil, subprocess, time

marca = time.strftime('%Y%m%d_%H%M')
NUOVO = 'cervello/extra'

# --- dove puo' stare la catena: WSL e Windows, entrambi ----------------------
radici = []
casa = os.path.expanduser('~')
radici.append(os.path.join(casa, '.config', 'opencode'))
for pat in ('/mnt/c/Users/*/.config/opencode',
            '/mnt/c/Users/*/AppData/Roaming/opencode',
            '/mnt/c/Users/*/.opencode'):
    radici += sorted(glob.glob(pat))
radici = [r for r in radici if os.path.isdir(r)]
vista = []
for r in radici:
    if r not in vista:
        vista.append(r)

print('### 2. dove sta scritta la catena')
print('```')
print('posti guardati:')
for r in vista:
    print('    %s' % r)
if not vista:
    print('    (nessuno: non trovo cartelle opencode)')
print()

candidati, solo_menzioni = [], []
for base in vista:
    for radice, cartelle, files in os.walk(base):
        cartelle[:] = [c for c in cartelle if c not in
                       ('node_modules', 'cache', '.cache', 'bin', 'log', 'logs',
                        'blob_storage', 'Cache', 'GPUCache')]
        for n in files:
            if not n.endswith(('.js', '.mjs', '.cjs', '.json', '.jsonc', '.txt')):
                continue
            if '.bak' in n:
                continue
            fp = os.path.join(radice, n)
            try:
                t = open(fp, encoding='utf-8', errors='replace').read()
            except Exception:
                continue
            if 'cervello/' not in t and 'cervello/code' not in t:
                continue
            # c'e' una lista che FINISCE con un modello del cervello?
            if re.search(r'["\']cervello/[^"\']+["\']\s*\]', t):
                candidati.append((fp, t))
            else:
                solo_menzioni.append((fp, t))

if not candidati and not solo_menzioni:
    print('nessun file nomina un modello `cervello/...`:')
    print('la catena di OpenCode forse e\' nel plugin con un altro nome,')
    print('oppure i modelli si chiamano diversamente. Non ho toccato niente.')
    print('```')
    raise SystemExit(0)

for fp, t in candidati:
    print('- %s  (%d righe) → lista che finisce con un modello del cervello'
          % (fp.replace(casa, '~'), len(t.splitlines())))
for fp, t in solo_menzioni:
    print('- %s  (%d righe) → nomina il cervello ma nessuna lista che finisce con lui'
          % (fp.replace(casa, '~'), len(t.splitlines())))
print('```')
print()

def estratto(testo, chiave, prima=5, dopo=8):
    righe = testo.splitlines()
    for i, r in enumerate(righe):
        if chiave in r:
            a, b = max(0, i - prima), min(len(righe), i + dopo)
            return '\n'.join('%4d| %s' % (k + 1, righe[k]) for k in range(a, b))
    return '(non trovo la riga con `%s`)' % chiave

def chiave_di(testo):
    m = re.search(r'["\'](cervello/[^"\']+)["\']\s*\]', testo)
    return m.group(1) if m else 'cervello/'

print('### 3. la catena prima')
print('```')
for fp, t in (candidati or solo_menzioni):
    print('· %s' % fp.replace(casa, '~'))
    print(estratto(t, chiave_di(t) if fp in [c[0] for c in candidati] else 'cervello/'))
    print()
print('```')
print()

# --- la mossa: aggiungo in fondo all'ultima lista che chiude con il cervello ---
toccati, saltati = [], []

for fp, t in (candidati or solo_menzioni):
    breve = fp.replace(casa, '~')
    if NUOVO in t:
        saltati.append('%s — `%s` già c\'è' % (breve, NUOVO))
        continue

    trovate = list(re.finditer(r'(["\'])(cervello/[^"\']+)\1\s*\]', t))
    if not trovate:
        saltati.append('%s — nomina il cervello ma non chiude una lista con lui:'
                       ' non so dove mettere l\'anello, non ho scritto niente' % breve)
        continue

    m = trovate[-1]                       # l'ultima lista della catena
    fine = m.end(2) + 1                    # subito dopo la virgoletta del modello
    virgolette = m.group(1)
    riga_inizio = t.rfind('\n', 0, m.start()) + 1
    indent = re.match(r'[ \t]*', t[riga_inizio:m.start()]).group(0)
    inserzione = ',\n%s%s%s%s' % (indent, virgolette, NUOVO, virgolette)
    bak = '%s.bak_ultimo_anello_%s' % (fp, marca)
    shutil.copy2(fp, bak)
    open(fp, 'w', encoding='utf-8').write(t[:fine] + inserzione + t[fine:])

    ok, perche = True, 'nessun controllo possibile'
    if fp.endswith('.json'):
        try:
            json.load(open(fp, encoding='utf-8'))
            ok, perche = True, 'JSON valido'
        except Exception as e:
            ok, perche = False, 'JSON rotto: %s' % e
    elif fp.endswith(('.js', '.mjs', '.cjs')):
        if shutil.which('node'):
            r = subprocess.run(['node', '--check', fp], capture_output=True, text=True)
            if r.returncode == 0:
                ok, perche = True, 'node --check: sintassi ok'
            else:
                ok, perche = False, 'node --check: %s' % (r.stderr or '').strip().splitlines()[-1:]
                perche = str(perche)
        else:
            ok, perche = True, "node non c'è: sintassi non verificata"
    if not ok:
        shutil.copy2(bak, fp)
        saltati.append('%s — NON toccato: il controllo è fallito (%s), ho rimesso la copia'
                       % (breve, perche))
    else:
        toccati.append((breve, os.path.basename(bak), perche, m.group(2)))

print('### 4. cosa ho cambiato')
print('```')
if toccati:
    for breve, b, perche, dopo_quale in toccati:
        print('- %s' % breve)
        print('    aggiunto `%s` in fondo (dopo `%s`)' % (NUOVO, dopo_quale))
        print('    copia: %s' % b)
        print('    controllo: %s' % perche)
else:
    print('- nessun file toccato: la catena resta com\'era')
for s in saltati:
    print('- %s' % s)
print('```')
print()

print('### 5. la catena dopo')
print('```')
for fp, _ in (candidati or solo_menzioni):
    try:
        t2 = open(fp, encoding='utf-8').read()
    except Exception:
        continue
    print('· %s' % fp.replace(casa, '~'))
    print(estratto(t2, chiave_di(t2)))
    print()
print('```')
print()

if toccati:
    print('### 6. se un giorno va rimesso com\'era')
    print('```')
    for breve, b, _, _ in toccati:
        fp = os.path.expanduser(breve)
        print('cp %s.bak_ultimo_anello_%s %s' % (fp, marca, fp))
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
