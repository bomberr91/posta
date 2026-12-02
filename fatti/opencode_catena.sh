#!/usr/bin/env bash
# opencode_catena.sh — il cambio automatico come lo faceva il cervello prima.
#
# Come funzionava prima: nella configurazione c'erano i modelli `auto`, `forte`,
# `gratis`, `migliore`, `rinforzi`, `veloce` — erano le POLITICHE del portiere.
# Il passaggio da un provider all'altro lo faceva il cervello, non OpenCode.
#
# Qui si rifà uguale, coi nostri pack: nel cervello nasce la catena `catena`
#   base gratis di OpenCode → tutti i gradini del pack deepseek → tutti quelli del code
# e in OpenCode compare il terzo modello `cervello/catena`.
#
# Non tocca il modello predefinito: lo scegli tu una volta e OpenCode se lo ricorda.
set -u

POSTA="${POSTA_DIR:-$HOME/posta}"
TS=$(date +%Y%m%d_%H%M)

DEEPSEEK='opencode/deepseek-v4.1-flash-free, septorlabs/deepseek-v4.1-flash-free, inferbase/deepseek-v4-1-flash, inferbase/deepseek-v4-1-flash-1017, blazeapi/free/deepseek-v4.1-flash, blazeapi/free/deepseek-v4.1-flash-1017, blazeapi/free/deepseek-v4.1-flash-free, orcarouter/deepseek/deepseek-v4.1-flash-free, inferbase/deepseek-v3'
CODE='mistral/codestral-latest, nscale/Qwen/Qwen3.8-27B, nscale/zai-org/GLM-5.3, xkiro/qwen/qwen3-coder-plus:free, sail/zai-org/GLM-5.3, sail/moonshotai/Kimi-K3.1-Pro, groq/qwen/qwen3.8-27b, cloudflare/@cf/meta/llama-3.3-70b-instruct-fp8-fast, cohere/command-r-plus-08-2024, sealion/aisingapore/Qwen-SEA-LION-v4-32B-IT, nvidia/nvidia/nemotron-3-ultra-550b-a55b, llmtr/nvidia/nemotron-3-ultra-550b-a55b'
SCALA="$DEEPSEEK, $CODE"

echo "## Catena automatica (base OpenCode → deepseek → code) — $(date '+%d/%m/%Y %H:%M')"
echo

# ── 1 · il gruppo `catena` nel cervello ─────────────────────────────────────
GRUPPI="$POSTA/portiere_gruppi.txt"
if [ -f "$GRUPPI" ]; then
  cp -p "$GRUPPI" "$GRUPPI.bak_$TS"
  echo "### 1. gruppo \`catena\` nel cervello"
  echo "- copia di sicurezza: \`$GRUPPI.bak_$TS\`"
  python3 - "$GRUPPI" "$SCALA" <<'PYEOF'
import sys
percorso, scala = sys.argv[1], sys.argv[2]
righe = open(percorso, encoding="utf-8").read().splitlines()
commento = [
 "# ── `catena` (2/12): i due pack uno dietro l'altro, col base gratis di OpenCode",
 "# in testa. Serve a riavere il cambio automatico che faceva il cervello quando",
 "# in configurazione c'erano `auto`, `forte`, `gratis`, `migliore`, `veloce`:",
 "# il passaggio da un provider all'altro lo decide il cervello, non OpenCode.",
 "#   1-9   pack deepseek (il primo gradino È il base gratis di OpenCode)",
 "#   10-21 pack code (codestral → generali 1M → rinforzi veloci)",
]
riga = "catena = " + scala
fuori, fatto = [], False
for r in righe:
    if r.strip().startswith("catena ="):
        fuori.extend(commento); fuori.append(riga); fatto = True
    else:
        fuori.append(r)
if not fatto:
    fuori.append(""); fuori.extend(commento); fuori.append(riga)
open(percorso, "w", encoding="utf-8").write("\n".join(fuori) + "\n")
print("- riga scritta (%s gradini, da %s)" % (len([m for m in scala.split(",") if m.strip()]),
                                              "sostituita" if fatto else "aggiunta"))
PYEOF
  echo
  echo '```'
  sed -n 's/^catena *= *//p' "$GRUPPI" | tr ',' '\n' | sed 's/^ *//' | nl -w2 -s'. '
  echo '```'
  echo
else
  echo "### 1. gruppo \`catena\` — NON FATTO: non trovo $GRUPPI"
  echo
fi

# ── 2 · il terzo modello in OpenCode ────────────────────────────────────────
echo "### 2. modelli del provider \`cervello\` in OpenCode"
python3 - "$TS" <<'PYEOF'
import glob, json, os, re, shutil, sys

ts = sys.argv[1]
CARTELLE = []
for pat in ("/mnt/c/Users/*/.config/opencode", os.path.expanduser("~/.config/opencode")):
    CARTELLE += [d for d in glob.glob(pat) if os.path.isdir(d)]

NUOVO = {"catena": {"name": "Catena (OpenCode gratis → deepseek → code)"}}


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


for cart in CARTELLE:
    print("- `%s`" % cart)
    fatto = False
    for nome in ("opencode.jsonc", "opencode.json"):
        f = os.path.join(cart, nome)
        if not os.path.isfile(f):
            continue
        try:
            d = json.loads(spoglia(open(f, encoding="utf-8", errors="replace").read()))
        except Exception as e:
            continue
        cerv = ((d.get("provider") or {}).get("cervello") or {})
        if not cerv:
            continue                      # il provider sta in un altro file
        copia = "%s.bak_catena_%s" % (f, ts)
        shutil.copy2(f, copia)
        modelli = dict(cerv.get("models") or {})
        modelli.update(NUOVO)
        cerv["models"] = modelli
        open(f, "w", encoding="utf-8").write(json.dumps(d, ensure_ascii=False, indent=2) + "\n")
        # controllo
        riletto = json.loads(open(f, encoding="utf-8").read())
        ok = "catena" in (((riletto.get("provider") or {}).get("cervello") or {}).get("models") or {})
        print("    ✅ modelli: %s%s" % (", ".join(sorted(modelli)),
                                       "" if ok else "  ✗ controllo fallito"))
        print("       predefinito: %s (non lo tocco)" % (riletto.get("model") or "nessuno forzato"))
        print("       copia in `%s`" % os.path.basename(copia))
        fatto = True
        break
    if not fatto:
        print("    non trovo il provider `cervello` in questa cartella: salto")
    print("")
PYEOF

# ── 3 · com'è messo il cervello (le cure servono per la catena lunga) ───────
echo "### 3. stato del cervello"
CERVELLO=""
for c in "$POSTA/cervello.py" "$HOME/posta/cervello.py" /home/agenti/posta/cervello.py; do
  [ -f "$c" ] && CERVELLO="$c" && break
done
if [ -n "$CERVELLO" ]; then
  RIGHE=$(wc -l < "$CERVELLO")
  CURE=$(grep -c "CURA" "$CERVELLO" 2>/dev/null || echo 0)
  echo "- \`$CERVELLO\` · $RIGHE righe · $CURE righe di cura trovate"
  if grep -q "CURA 4/12" "$CERVELLO" 2>/dev/null; then
    echo "- ✅ il budget dei tentativi si adatta alla lunghezza della catena"
  else
    echo "- ⚠ **manca la cura 4/12**: senza di essa una richiesta prova solo 5 gradini"
    echo "  e la catena da 21 si ferma a metà. Applica il pacchetto \`PATCH_CERVELLO\`"
    echo "  (\`bash APPLICA.sh\`) e riavvia il cervello."
  fi
  if grep -q "CURA 5/12" "$CERVELLO" 2>/dev/null; then
    echo "- ✅ i «402 paga» non bruciano più due tentativi a testa"
  else
    echo "- ⚠ manca anche la cura 5/12 (402 trattati come passeggeri)"
  fi
else
  echo "- non trovo cervello.py in $POSTA"
fi

echo "<!-- fine opencode_catena -->"
