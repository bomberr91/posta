#!/usr/bin/env bash
# opencode_plugin_sistema.sh — rimette i nomi GIUSTI nella catena del plugin
# `cervello-fallback.js` e la applica (con copia di sicurezza), verificando tutto.
#
# Perche' serve: il referto precedente diceva "cambiati 2 nomi morti", ma erano
# soltanto i COMMENTI (righe 7 e 9). La catena vera e' un elenco di oggetti
#   { providerID: "cervello", id: "deepseek-v4-flash" }
# dove il nome non e' mai scritto come "cervello/deepseek-v4-flash": il mio
# cerca-e-sostituisci precedente non poteva vederlo. Da qui il cambio riga per riga.
#
# Regole di sicurezza:
#   · tocca SOLO le righe che descrivono una voce della catena (providerID / id: / cervello/)
#   · prima di scrivere fa una copia datata (`.bak_catena_AAAAMMGG_HHMM`)
#   · se `node` c'e', la proposta deve passare `node --check`, altrimenti NON la applica
#   · tutto cio' che somiglia a una chiave viene mascherato: nessun segreto nel referto
set -u
echo "## La catena del plugin, sistemata — $(date '+%d/%m/%Y %H:%M')"
echo

echo "### 1. i file del plugin"
for P in /mnt/c/Users/*/.config/opencode/plugins/*.js \
         /mnt/c/Users/*/.config/opencode/plugins/*.mjs \
         "$HOME/.config/opencode/plugins"/*.js; do
  [ -f "$P" ] || continue
  echo "- \`$P\` — $(wc -l < "$P") righe, ultima modifica $(date -r "$P" '+%d/%m %H:%M')"
done
echo

echo "### 2. la catena: com'e' adesso e come diventerebbe"
python3 - <<'PYEOF'
import difflib, glob, os, re, shutil, subprocess, time

MASCHERA = [
    (re.compile(r'(?i)((?:api[_-]?key|apikey|key|token|secret|password|authorization)"?\s*[:=]\s*)("[^"]*"|\'[^\']*\'|[^\s,}]+)'), r'\1"***"'),
    (re.compile(r'\b(sk-[A-Za-z0-9_\-]{8,}|ghp_[A-Za-z0-9]{20,}|oc_sk_[A-Za-z0-9_\-]{8,}|AIza[A-Za-z0-9_\-]{20,}|gsk_[A-Za-z0-9]{20,}|xai-[A-Za-z0-9]{20,})'), '***'),
]

def maschera(t):
    for rx, sost in MASCHERA:
        t = rx.sub(sost, t)
    return t

# i due nomi che non esistono piu' → i due pack veri
RINOMINE = [("deepseek-v4-flash", "deepseek"), ("gratis", "code")]

visti = []
for pat in ("/mnt/c/Users/*/.config/opencode/plugins/*.js",
            "/mnt/c/Users/*/.config/opencode/plugins/*.mjs"):
    visti += sorted(glob.glob(pat))

if not visti:
    print("- nessun file di plugin trovato nei percorsi noti")

for P in visti:
    originale = open(P, encoding="utf-8", errors="replace").read()
    righe = originale.splitlines()
    print("")
    print("#### `%s` — %d righe" % (P, len(righe)))
    print("")
    print("righe della catena (com'e' adesso):")
    print("```js")
    for i, riga in enumerate(righe, 1):
        if re.search(r"providerID|providerId|\bid\s*:|cervello/|CATENA", riga):
            print("%3d| %s" % (i, maschera(riga)[:200]))
    print("```")

    # proposta: cambio SOLO le righe che descrivono una voce della catena
    nuove, cambi = [], []
    for i, riga in enumerate(righe, 1):
        r = riga
        if re.search(r"providerID|providerId|\bid\s*:|cervello/", r):
            for vecchio, nuovo in RINOMINE:
                if '"%s"' % vecchio in r:
                    r = r.replace('"%s"' % vecchio, '"%s"' % nuovo)
                    cambi.append((i, vecchio, nuovo))
                if "cervello/%s" % vecchio in r:
                    r = r.replace("cervello/%s" % vecchio, "cervello/%s" % nuovo)
                    cambi.append((i, "cervello/" + vecchio, "cervello/" + nuovo))
        nuove.append(r)

    # dopo la rinomina due gradini possono diventare IDENTICI (code + gratis→code):
    # sarebbe un gradino bruciato, tanto vale toglierlo dalla catena
    def senza_doppioni(elenco):
        fuori, prec = [], None
        for r in elenco:
            sp = r.strip().rstrip(",")          # le voci finiscono con la virgola
            if sp.startswith("{") and sp.endswith("}"):
                if sp == prec:
                    continue
                prec = sp
            fuori.append(r)
        return fuori

    nuove_prima = list(nuove)
    nuove = senza_doppioni(nuove)
    tolti = len(nuove_prima) - len(nuove)

    print("")
    if tolti:
        print("- tolgo %d gradino doppione (dopo la rinomina sarebbe identico al precedente: un gradino bruciato)" % tolti)
    if not cambi:
        print("**niente da cambiare**: la catena non nomina i due modelli morti.")
        print("(se la catena e' ancora rotta, i nomi sono scritti in un modo che non ho previsto: guarda le righe qui sopra)")
        continue

    for linea, vecchio, nuovo in cambi:
        print("- riga %d: `%s` → `%s`" % (linea, vecchio, nuovo))
    print("")
    print("```diff")
    for r in difflib.unified_diff(righe, nuove, "com'e' adesso", "come diventa", lineterm="", n=2):
        print(maschera(r)[:200])
    print("```")

    # 1) il controllo di sintassi (se c'e' node) 2) la copia 3) la scrittura
    testo_nuovo = "\n".join(nuove) + "\n"
    sicuro = True
    if shutil.which("node"):
        prova = "/tmp/proposta_plugin.mjs"
        open(prova, "w", encoding="utf-8").write(testo_nuovo)
        esito = subprocess.run(["node", "--check", prova], capture_output=True, text=True)
        if esito.returncode == 0:
            print("")
            print("- controllo di sintassi: **OK** (node --check)")
        else:
            sicuro = False
            print("")
            print("- controllo di sintassi: **NO** — non applico niente")
            coda = (esito.stderr or "").strip().splitlines()
            if coda:
                print("  `%s`" % coda[0][:200])
    else:
        print("")
        print("- `node` non c'e' in WSL: il controllo di sintassi lo fara' OpenCode all'avvio")

    if not sicuro:
        continue

    copia = P + ".bak_catena_" + time.strftime("%Y%m%d_%H%M")
    shutil.copy2(P, copia)
    open(P, "w", encoding="utf-8").write(testo_nuovo)
    print("")
    print("- **applicato**: copia di sicurezza in `%s`" % copia)
    print("- la catena adesso:")
    print("```js")
    for i, riga in enumerate(open(P, encoding="utf-8").read().splitlines(), 1):
        if re.search(r"providerID|providerId|\bid\s*:|cervello/|CATENA", riga):
            print("%3d| %s" % (i, maschera(riga)[:200]))
    print("```")
PYEOF
echo

echo "### 3. le configurazioni (mascherate)"
python3 - <<'PYEOF'
import glob, json, os, re, time

def maschera(t):
    t = re.sub(r'(?i)((?:api[_-]?key|apikey|key|token|secret|password|authorization)"?\s*[:=]\s*)("[^"]*"|\'[^\']*\'|[^\s,}]+)', r'\1"***"', t)
    return re.sub(r'\b(sk-[A-Za-z0-9_\-]{8,}|ghp_[A-Za-z0-9]{20,}|oc_sk_[A-Za-z0-9_\-]{8,})', '***', t)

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
            print("- `%s` (%s)" % (f, time.strftime("%d/%m %H:%M", time.localtime(os.path.getmtime(f)))))
            try:
                d = json.loads(spoglia(grezzo))
            except Exception as e:
                print("    non lo leggo come JSON (%s)" % str(e)[:60])
                continue
            print("    chiavi: %s" % ", ".join(sorted(d.keys())))
            voci = d.get("plugins") or d.get("plugin")
            print("    voce plugin: %s" % (json.dumps(voci, ensure_ascii=False)[:300] if voci else "ASSENTE (il plugin si carica lo stesso: lo dimostra il registro)"))
            print("    modello predefinito: %s" % (json.dumps(d.get("model"), ensure_ascii=False)[:120] if d.get("model") else "non dichiarato"))
            for pid in sorted(d.get("provider") or {}):
                mods = (d["provider"][pid] or {}).get("models") or {}
                print("    provider `%s` · %d modelli: %s" % (pid, len(mods), ", ".join(sorted(mods))[:200]))
PYEOF
echo

echo "### 4. il registro del plugin (coda)"
for L in /mnt/c/Users/*/.config/opencode/cervello-fallback.log "$HOME/.config/opencode/cervello-fallback.log"; do
  [ -f "$L" ] || continue
  echo "- \`$L\`:"
  echo '```'
  tail -6 "$L" 2>/dev/null | sed 's/^/    /'
  echo '```'
done
echo
echo "**Adesso riavvia OpenCode** e guarda il registro: deve comparire «plugin V2 caricato»"
echo "con la catena \`opencode/deepseek-v4.1-flash-free -> cervello/deepseek -> cervello/code\`."
echo
echo "<!-- fine opencode_plugin_sistema -->"
