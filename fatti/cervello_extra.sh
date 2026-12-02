#!/usr/bin/env bash
# cervello_extra.sh — mette il pack `extra` IN FONDO alla CATENA del plugin di OpenCode.
#
# Il plugin (~/.config/opencode/plugins/cervello-fallback.js, lato Windows) tiene:
#
#   const CATENA = [
#     { providerID: "opencode", id: "deepseek-v4.1-flash-free" },
#     { providerID: "cervello", id: "deepseek" },
#     { providerID: "cervello", id: "code" },
#   ]
#
# Questo script aggiunge in fondo { providerID: "cervello", id: "extra" }.
# Non tocca i gradini che ci sono: aggiunge solo. Copia datata, controllo di
# sintassi con `node --check`, e se il controllo fallisce rimette la copia.
set -u
echo "## L'anello \`extra\` in fondo alla catena del plugin — $(date '+%d/%m/%Y %H:%M')"
echo

cd "$HOME/posta" || { echo "❌ non trovo ~/posta"; exit 1; }

echo "### 1. il pack \`extra\` esiste ancora?"
echo '```'
GRADINI=$(grep '^extra = ' portiere_gruppi.txt 2>/dev/null | cut -d= -f2 | tr ',' '\n' | grep -c .)
echo "gradini del gruppo extra: ${GRADINI:-0}"
if [ "${GRADINI:-0}" -eq 0 ]; then
  echo "❌ il gruppo extra non c'è: prima va rifatto il pack_extra.sh, mi fermo"
  echo '```'
  echo
  echo "<!-- fine cervello_extra -->"
  exit 1
fi
for F in /mnt/c/Users/giopi/.config/opencode/opencode.jsonc "$HOME/.config/opencode/opencode.json"; do
  [ -f "$F" ] || continue
  if grep -q '"extra"' "$F"; then echo "$F : il modello extra c'è"; else echo "$F : ⚠️ manca il modello extra"; fi
done
echo '```'
echo

python3 - <<'PYEOF'
import json, os, re, shutil, subprocess, time

marca = time.strftime('%Y%m%d_%H%M')
candidati = ['/mnt/c/Users/giopi/.config/opencode/plugins/cervello-fallback.js',
             os.path.expanduser('~/.config/opencode/plugins/cervello-fallback.js')]
fatti, note = [], []

for fp in candidati:
    if not os.path.isfile(fp):
        continue
    breve = fp.replace(os.path.expanduser('~'), '~')
    t = open(fp, encoding='utf-8').read()

    if re.search(r'id:\s*["\']extra["\']', t):
        note.append('%s — `extra` è già in catena' % breve)
        continue

    m = re.search(r'(const|let|var)\s+([A-Za-z_]\w*)\s*=\s*\[', t)
    if not m:
        note.append('%s — non trovo nessuna lista assegnata a una costante' % breve)
        continue
    nome = m.group(2)
    if 'providerID' not in t[m.end():m.end() + 400]:
        note.append('%s — `%s` non è la lista dei modelli (niente providerID)' % (breve, nome))
        continue

    # trovo la chiusura della lista contando le parentesi quadre
    i, prof = m.end() - 1, 0
    while i < len(t):
        if t[i] == '[':
            prof += 1
        elif t[i] == ']':
            prof -= 1
            if prof == 0:
                break
        i += 1
    if prof != 0:
        note.append('%s — la lista `%s` non si chiude: non tocco niente' % (breve, nome))
        continue

    chiusa = i                                   # posizione della ]
    inizio_riga = t.rfind('\n', 0, chiusa) + 1
    if t[inizio_riga:chiusa].strip() != '':
        note.append('%s — la lista `%s` non finisce su una riga sua: non so dove mettere'
                    ' l\'anello, non tocco niente' % (breve, nome))
        continue

    corpo = t[m.end():chiusa]
    righe = [r for r in corpo.split('\n') if r.strip()]
    if not righe:
        note.append('%s — la lista `%s` è vuota: non tocco niente' % (breve, nome))
        continue
    modello_riga = righe[0]
    indent = re.match(r'[ \t]*', modello_riga).group(0)
    # copio lo stile della prima riga per l'elemento nuovo
    nuovo = '%s{ providerID: "cervello", id: "extra" },\n' % indent
    bak = '%s.bak_cervello_extra_%s' % (fp, marca)
    shutil.copy2(fp, bak)
    open(fp, 'w', encoding='utf-8').write(t[:inizio_riga] + nuovo + t[inizio_riga:])

    ok, perche = True, 'nessun controllo possibile'
    if shutil.which('node'):
        r = subprocess.run(['node', '--check', fp], capture_output=True, text=True)
        if r.returncode == 0:
            ok, perche = True, 'node --check: sintassi ok'
        else:
            ok, perche = False, (r.stderr or '').strip()
    else:
        perche = "node non c'è: sintassi non verificata"

    if not ok:
        shutil.copy2(bak, fp)
        note.append('%s — NON toccato: il controllo è fallito, ho rimesso la copia:\n%s'
                    % (breve, perche))
    else:
        fatti.append((breve, os.path.basename(bak), perche, nome))
    if not shutil.which('node'):
        pass

if not fatti and not note:
    print('❌ non trovo il plugin cervello-fallback.js né in Windows né in WSL')

print('### 2. la catena prima')
print('```')
for fp in candidati:
    if not os.path.isfile(fp):
        continue
    bak = sorted([b for b in os.listdir(os.path.dirname(fp)) if b.startswith('cervello-fallback.js.bak_cervello_extra')])
    sorgente = os.path.join(os.path.dirname(fp), bak[-1]) if bak else fp
    t = open(sorgente, encoding='utf-8').read()
    m = re.search(r'(?:const|let|var)\s+[A-Za-z_]\w*\s*=\s*\[', t)
    if not m:
        continue
    i, prof = m.end() - 1, 0
    while i < len(t):
        if t[i] == '[':
            prof += 1
        elif t[i] == ']':
            prof -= 1
            if prof == 0:
                break
        i += 1
    print('· %s  (la copia di prima, se c\'è)' % fp.replace(os.path.expanduser('~'), '~'))
    print(t[m.start():i + 1])
    print()
print('```')
print()

print('### 3. cosa ho fatto')
print('```')
if fatti:
    for breve, b, perche, nome in fatti:
        print('- %s' % breve)
        print('    aggiunto in fondo a `%s`: { providerID: "cervello", id: "extra" }' % nome)
        print('    copia: %s' % b)
        print('    controllo: %s' % perche)
else:
    print('- nessun file toccato')
for n in note:
    print('- %s' % n)
print('```')
print()

print('### 4. la catena dopo')
print('```')
for fp in candidati:
    if not os.path.isfile(fp):
        continue
    t = open(fp, encoding='utf-8').read()
    m = re.search(r'(?:const|let|var)\s+[A-Za-z_]\w*\s*=\s*\[', t)
    if not m:
        continue
    i, prof = m.end() - 1, 0
    while i < len(t):
        if t[i] == '[':
            prof += 1
        elif t[i] == ']':
            prof -= 1
            if prof == 0:
                break
        i += 1
    print('· %s' % fp.replace(os.path.expanduser('~'), '~'))
    print(t[m.start():i + 1])
    print()
print('```')
print()

if fatti:
    print('### 5. se un giorno va rimesso com\'era')
    print('```')
    for breve, b, _, _ in fatti:
        fp = os.path.expanduser(breve)
        print('cp %s/%s %s' % (os.path.dirname(fp), b, fp))
    print('```')
    print()
PYEOF

echo "### 6. il registro del plugin (qui si legge la catena caricata)"
echo '```'
for L in /mnt/c/Users/giopi/.config/opencode/cervello-fallback.log "$HOME/.config/opencode/cervello-fallback.log"; do
  [ -f "$L" ] || continue
  echo "· $L"
  grep -a "catena:" "$L" 2>/dev/null | tail -3 | sed 's/^/    /'
done
echo "    (la riga con la catena nuova comparirà alla prossima apertura di OpenCode)"
echo
echo '```'
echo

echo "### 7. il pack risponde ancora?"
echo '```'
timeout 120 curl -sS -m 120 -X POST 'http://127.0.0.1:20129/v1/chat/completions' \
  -H 'Content-Type: application/json' \
  -d '{"model":"extra","messages":[{"role":"user","content":"Rispondi solo: pronto"}],"max_tokens":900}' \
  2>&1 | head -c 500
echo
echo '```'
echo

echo "<!-- fine cervello_extra -->"
