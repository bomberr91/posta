#!/usr/bin/env bash
# opencode_pack_finale.sh — mette in OpenCode SOLO i due pack fatti insieme:
# `deepseek` (scala dal base gratis al 4.1 flash) e `code` (specialisti → generali 1M
# → rinforzi). Toglie gli altri modelli del provider `cervello`.
#
# Lezioni dei due script precedenti, messe dentro come regole:
#   · il provider si scrive in UN SOLO file per cartella (prima finiva in due e
#     l'app non partiva più)
#   · i modelli si SOSTITUISCONO solo qui perché è chiesto esplicitamente; tutto
#     il resto della configurazione resta com'è
#   · non si toccano service.json, cli.json, plugins/, node_modules/ (è lì che
#     si era rotto l'avvio, non nella configurazione)
#   · copia di sicurezza di ogni file, e se dopo la scrittura il JSON non è valido
#     il file torna indietro da solo
set -u

TS=$(date +%Y%m%d_%H%M)
echo "## Pack finali in OpenCode (solo deepseek + code) — $(date '+%d/%m/%Y %H:%M')"
echo

python3 - "$TS" <<'PYEOF'
import glob, json, os, re, shutil, sys

ts = sys.argv[1]

CARTELLE = []
for pat in ("/mnt/c/Users/*/.config/opencode", os.path.expanduser("~/.config/opencode")):
    CARTELLE += [d for d in glob.glob(pat) if os.path.isdir(d)]

MODELLI = {
    "deepseek": {"name": "DeepSeek (scala: opencode free → blazeapi → inferbase → septorlabs)"},
    "code": {"name": "Code (scala: codestral → generali 1M → rinforzi veloci)"},
}
# Il modello predefinito lo decide il capo: qui NON si forza niente.
# Se però puntasse a un modello `cervello/...` che stiamo togliendo, la chiave
# si toglie: OpenCode torna al suo modello base invece di puntare al vuoto.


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


def leggi(p):
    with open(p, encoding="utf-8", errors="replace") as fh:
        t = fh.read()
    if t.startswith("\ufeff"):
        t = t[1:]
    d = json.loads(spoglia(t))
    return d if isinstance(d, dict) else None


def ha_cervello(d):
    return isinstance(d, dict) and "cervello" in ((d.get("provider") or {}))


if not CARTELLE:
    print("- nessuna cartella di configurazione trovata: non faccio niente")
    raise SystemExit

for cart in CARTELLE:
    print("- `%s`" % cart)
    files = [os.path.join(cart, n) for n in ("opencode.jsonc", "opencode.json")
             if os.path.isfile(os.path.join(cart, n))]
    letti = {}
    for f in files:
        try:
            letti[f] = leggi(f)
        except Exception as e:
            print("    `%s`: NON leggibile (%s) — lo lascio stare" % (os.path.basename(f), str(e)[:80]))

    if not letti:
        print("    nessun file leggibile: salto")
        print("")
        continue

    # 1 · dove va il provider: nel file che lo ha già (preferendo .jsonc), altrimenti .jsonc
    scelto = None
    for f in sorted(letti, key=lambda p: 0 if p.endswith(".jsonc") else 1):
        if ha_cervello(letti[f]):
            scelto = f
            break
    if scelto is None:
        scelto = os.path.join(cart, "opencode.jsonc")
        if not os.path.isfile(scelto):
            scelto = os.path.join(cart, "opencode.json")
        letti.setdefault(scelto, {})

    # 2 · negli ALTRI file il provider si toglie (era la causa del non avvio)
    for f, d in letti.items():
        if f == scelto or not ha_cervello(d):
            continue
        copia = "%s.bak_prima_dei_pack_%s" % (f, ts)
        shutil.copy2(f, copia)
        d["provider"].pop("cervello", None)
        if not d["provider"]:
            d.pop("provider", None)
        if isinstance(d.get("model"), str) and d["model"].startswith("cervello/"):
            d.pop("model", None)
        open(f, "w", encoding="utf-8").write(json.dumps(d, ensure_ascii=False, indent=2) + "\n")
        print("    `%s`: provider `cervello` TOLTO (era doppione) · copia in `%s`"
              % (os.path.basename(f), os.path.basename(copia)))

    # 3 · il file scelto: modelli = solo i due pack
    d = letti[scelto]
    copia = "%s.bak_prima_dei_pack_%s" % (scelto, ts)
    shutil.copy2(scelto, copia)
    vecchi = sorted(m for m in (((d.get("provider") or {}).get("cervello") or {})
                                .get("models") or {}) if m not in MODELLI)
    prov = d.setdefault("provider", {})
    cerv = prov.setdefault("cervello", {})
    cerv["npm"] = cerv.get("npm") or "@ai-sdk/openai-compatible"
    cerv["name"] = cerv.get("name") or "Cervello (locale)"
    opt = cerv.setdefault("options", {})
    opt["baseURL"] = "http://127.0.0.1:20129/v1"
    opt["apiKey"] = opt.get("apiKey") or "local"      # la chiave esistente NON si tocca
    cerv["models"] = dict(MODELLI)                    # SOLO i due pack
    predef = d.get("model")
    if isinstance(predef, str) and predef.startswith("cervello/") \
            and predef.split("/", 1)[1] not in MODELLI:
        d.pop("model", None)                          # puntava a un modello tolto
        predef = None
    if d.get("$schema") in (None, "", "https://opencode.ai"):
        d["$schema"] = "https://opencode.ai/config.json"

    testo = json.dumps(d, ensure_ascii=False, indent=2) + "\n"
    open(scelto, "w", encoding="utf-8").write(testo)

    # 4 · controllo: se non è valido, si torna indietro da soli
    try:
        riletto = json.loads(open(scelto, encoding="utf-8").read())
        ok = ha_cervello(riletto) and set(riletto["provider"]["cervello"]["models"]) == set(MODELLI)
    except Exception as e:
        ok = False
        print("    ✗ JSON non valido dopo la scrittura (%s): RIPRISTINO" % str(e)[:60])
    if not ok:
        shutil.copy2(copia, scelto)
        print("    ✗ controllo fallito: `%s` rimesso come prima" % os.path.basename(scelto))
    else:
        print("    ✅ modelli del provider `cervello`: %s" % ", ".join(sorted(MODELLI)))
        if vecchi:
            print("       tolti: %s" % ", ".join(vecchi))
        print("       predefinito: %s · copia in `%s`"
              % ("`%s` (il tuo, non lo tocco)" % predef if predef
                 else "nessuno forzato → resta il base di OpenCode", os.path.basename(copia)))

    # 5 · verifica finale: il provider deve stare in UN SOLO file di questa cartella
    conta = 0
    for n in ("opencode.json", "opencode.jsonc"):
        f = os.path.join(cart, n)
        if not os.path.isfile(f):
            continue
        try:
            if ha_cervello(leggi(f)):
                conta += 1
        except Exception:
            pass
    print("    definizioni di `cervello` in questa cartella: **%d** %s"
          % (conta, "✅" if conta == 1 else "⚠ deve essere 1"))
    print("")

# ── i gruppi nel cervello ───────────────────────────────────────────────────
print("### gruppi nel cervello")
for g in ("/home/agenti/posta/portiere_gruppi.txt", os.path.expanduser("~/posta/portiere_gruppi.txt")):
    if not os.path.isfile(g):
        continue
    for riga in open(g, encoding="utf-8", errors="replace").read().splitlines():
        if riga.strip().startswith(("deepseek =", "code =")):
            nome, _, corpo = riga.partition("=")
            print("- `%s`: %d gradini" % (nome.strip(), len([m for m in corpo.split(",") if m.strip()])))
    break
print("")
print("Non ho toccato: `service.json`, `cli.json`, `plugins/`, `node_modules/` — "
      "sono i pezzi che avevano impedito l'avvio.")
PYEOF

echo
echo "<!-- fine opencode_pack_finale -->"
