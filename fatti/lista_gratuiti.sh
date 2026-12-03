#!/usr/bin/env bash
# lista_gratuiti.sh — i modelli GRATUITI dei provider che sono in OpenCode.
#
# Legge dal PC (non da una copia vecchia):
#   - ~/posta/portiere_catalogo.json   i modelli che ogni provider dichiara
#   - ~/posta/portiere_lista.txt       la classe del provider (keyless / free-ricorrente)
#   - ~/posta/portiere_gruppi.txt      quali provider sono DENTRO il pack `extra`
#
# "Gratuito" qui vuol dire una di queste tre cose, e per ogni modello lo dico:
#   [nome]   il nome dichiara di essere gratis (:free, -free, free/…)
#   [classe] il provider intero è gratis (keyless o free-ricorrente) e il nome
#            non marca il prezzo: può essere gratis lo stesso
#   [usato]  è il modello che il pack sta usando adesso per quel provider
#
# Non tocca niente: solo lettura.
set -u
echo "## I modelli gratuiti dei provider in OpenCode — $(date '+%d/%m/%Y %H:%M')"
echo
cd "$HOME/posta" || { echo "❌ non trovo ~/posta"; echo; echo "<!-- fine lista_gratuiti -->"; exit 0; }

echo "### 1. i provider del pack \`extra\` (quelli che ho messo io in OpenCode)"
echo '```'
grep '^extra ' portiere_gruppi.txt 2>/dev/null | cut -d= -f2 | tr ',' '\n' | sed 's/^ *//' | cut -d/ -f1 | sort -u | sed 's/^/    /'
echo '```'
echo

echo "### 2. la lista"
echo '```'
python3 - <<'PY'
import json, os, re

QUI = os.path.expanduser("~/posta")

def leggi_gruppo(nome):
    try:
        for r in open(os.path.join(QUI, "portiere_gruppi.txt"), encoding="utf-8"):
            if r.startswith(nome + " ") or r.startswith(nome + "="):
                return [m.strip() for m in r.split("=", 1)[1].split(",") if m.strip()]
    except Exception:
        pass
    return []

def classi():
    out = {}
    try:
        for r in open(os.path.join(QUI, "portiere_lista.txt"), encoding="utf-8"):
            if r.lstrip().startswith("#") or "|" not in r:
                continue
            c = [x.strip() for x in r.split("|")]
            out[c[0]] = c[7] if len(c) > 7 and c[7] else "(non dichiarata)"
    except Exception:
        pass
    return out

def catalogo():
    try:
        return json.load(open(os.path.join(QUI, "portiere_catalogo.json"), encoding="utf-8"))
    except Exception:
        return {}

membri = leggi_gruppo("extra")
provider = []
for m in membri:
    p = m.split("/")[0]
    if p and p not in [x["id"] for x in provider]:
        provider.append({"id": p, "usato": m})

cat = catalogo()
cls = classi()

def gratis_nome(n):
    s = n.lower()
    return s.endswith(":free") or "-free" in s or s.startswith("free/") or ":free" in s

for p in provider:
    pid = p["id"]
    voce = cat.get(pid) or {}
    mods = voce.get("modelli") or []
    classe = cls.get(pid, "(non nel roster)")
    liberi = [x for x in mods if gratis_nome(x)]
    print("=== %s | classe: %s | modelli dichiarati: %d | gratis per nome: %d | usato nel pack: %s"
          % (pid, classe, len(mods), len(liberi), p["usato"]))
    if not mods:
        print("    (il catalogo non ha una lista per questo provider)")
        continue
    if liberi:
        for x in sorted(liberi):
            print("    [nome] %s" % x)
    else:
        # nessun nome marca il gratis: elenco quelli che possono esserlo per classe
        mostra = sorted(mods)[:40]
        for x in mostra:
            print("    [classe] %s" % x)
        if len(mods) > len(mostra):
            print("    ... e altri %d modelli (ne mostro 40)" % (len(mods) - len(mostra)))
    if p["usato"].split("/", 1)[-1] not in liberi:
        print("    [usato] %s" % p["usato"])
    print()
PY
echo '```'
echo

echo "### 3. quante cose ci sono, in due righe"
echo '```'
python3 - <<'PY'
import json, os
QUI = os.path.expanduser("~/posta")
try:
    cat = json.load(open(os.path.join(QUI, "portiere_catalogo.json"), encoding="utf-8"))
except Exception:
    cat = {}
try:
    riga = [r for r in open(os.path.join(QUI, "portiere_gruppi.txt"), encoding="utf-8")
            if r.startswith("extra ")][0]
    membri = [m.strip() for m in riga.split("=", 1)[1].split(",") if m.strip()]
except Exception:
    membri = []
pid = []
for m in membri:
    p = m.split("/")[0]
    if p not in pid:
        pid.append(p)
def gratis_nome(n):
    s = n.lower()
    return s.endswith(":free") or "-free" in s or s.startswith("free/") or ":free" in s
tot = gr = 0
for p in pid:
    mods = (cat.get(p) or {}).get("modelli") or []
    tot += len(mods)
    gr += len([x for x in mods if gratis_nome(x)])
print("provider nel pack: %d" % len(pid))
print("modelli dichiarati in tutto: %d" % tot)
print("modelli che si dichiarano gratis nel nome: %d" % gr)
PY
echo '```'
echo

echo "<!-- fine lista_gratuiti -->"
exit 0
