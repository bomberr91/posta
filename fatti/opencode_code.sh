#!/usr/bin/env bash
# opencode_code.sh — categoria «code»: la scala dei modelli migliori per il codice,
# SOLO GRATIS, che subentra quando i DeepSeek non bastano o non sono adatti.
#
# Cosa fa (tutto con copia di sicurezza):
#   1. scrive nel cervello il gruppo `code` = la scala, in tre corsie:
#      specialisti del codice → generali forti da 1M → rinforzi veloci
#   2. aggiunge al provider `cervello` di OpenCode il modello `code`, SENZA
#      togliere `deepseek` e SENZA cambiare il modello predefinito
#   3. non tocca nessuna chiave: le legge e le riscrive identiche
#   4. verifica con una richiesta vera al cervello e referta in dal_pc/
#
# 2/12/2026
set -u

POSTA="${POSTA_DIR:-$HOME/posta}"
CFG_WIN=$(ls -d /mnt/c/Users/*/.config/opencode 2>/dev/null | head -1)
CFG_LIN="$HOME/.config/opencode"
TS=$(date +%Y%m%d_%H%M)

echo "## Pack «code» — $(date '+%d/%m/%Y %H:%M')"
echo

# ── 1 · la scala nel cervello ───────────────────────────────────────────────
GRUPPI="$POSTA/portiere_gruppi.txt"
# tutto GRATIS, misurato il 2/12/2026 con un compito di codice vero (bug da correggere)
# e poi con un file dentro (~3.000 token).
SCALA='mistral/codestral-latest, nscale/Qwen/Qwen3.8-27B, nscale/zai-org/GLM-5.3, xkiro/qwen/qwen3-coder-plus:free, sail/zai-org/GLM-5.3, sail/moonshotai/Kimi-K3.1-Pro, groq/qwen/qwen3.8-27b, cloudflare/@cf/meta/llama-3.3-70b-instruct-fp8-fast, cohere/command-r-plus-08-2024, sealion/aisingapore/Qwen-SEA-LION-v4-32B-IT, nvidia/nvidia/nemotron-3-ultra-550b-a55b, llmtr/nvidia/nemotron-3-ultra-550b-a55b'

if [ -f "$GRUPPI" ]; then
  cp -p "$GRUPPI" "$GRUPPI.bak_$TS"
  echo "### 1. gruppo \`code\` nel cervello"
  echo "- copia di sicurezza: \`$GRUPPI.bak_$TS\`"
  python3 - "$GRUPPI" "$SCALA" <<'PYEOF'
import sys
percorso, scala = sys.argv[1], sys.argv[2]
righe = open(percorso, encoding="utf-8").read().splitlines()
commento = [
 "# ── categoria «code» (2/12): modelli per programmare, TUTTI GRATIS ─────────",
 "# tre corsie, ognuna misurata con un compito vero (bug da correggere) e poi",
 "# con un file di ~3.000 token dentro:",
 "#   corsia 1 · specialisti del codice",
 "#     mistral/codestral-latest        0,5 s · 256.000 token · il migliore",
 "#                                     (429 passeggero se lo martelli: torna subito)",
 "#     xkiro/qwen3-coder-plus:free     4 s (70 s con un file) · 1.048.576 token",
 "#   corsia 2 · generali forti, contesto grande",
 "#     nscale/Qwen3.8-27B              1,1 s · obbedisce al tetto di risposta",
 "#     nscale/GLM-5.3                  1,4 s · 1.048.576 · ragiona (serve tetto ampio)",
 "#     sail/GLM-5.3                    3,1 s · 1.048.576",
 "#     sail/Kimi-K3.1-Pro              3,1 s · 1.048.576 (con un file va in timeout)",
 "#   corsia 3 · rinforzi veloci",
 "#     groq/qwen3.8-27b 0,2 s · cohere/command-r-plus 0,4 s ·",
 "#     cloudflare/llama-3.3-70b 0,5 s · sealion/Qwen-SEA-LION 2,1 s ·",
 "#     nvidia/nemotron-3-ultra 3,6 s · llmtr/nemotron-3-ultra 9,6 s",
 "#",
 "# I «più forti» per il codice NON sono gratis, da nessuno (misurato):",
 "#   gpt-5.3-codex (opencode, llmtr, bazaarlink, openrouter) 402",
 "#   devstral-2-123b (blazeapi) 402 · claude-sonnet/opus (tokenharbor) 402",
 "#   Kimi-K2.7-Code (simplellm) 402 · qwen3-coder-480b (api-airforce) 402",
 "#   plugsky-coder 400 «non disponibile sul piano» · router9 deepseek-coder 429",
]
riga = "code = " + scala
fuori, fatto = [], False
for r in righe:
    if r.strip().startswith("code ="):
        fuori.extend(commento); fuori.append(riga); fatto = True
    else:
        fuori.append(r)
if not fatto:
    fuori.append(""); fuori.extend(commento); fuori.append(riga)
open(percorso, "w", encoding="utf-8").write("\n".join(fuori) + "\n")
print("- riga scritta (%s membri, da %s)" % (len(scala.split(",")), "sostituita" if fatto else "aggiunta"))
PYEOF
  echo
  echo '```'
  sed -n 's/^code *= *//p' "$GRUPPI" | tr ',' '\n' | sed 's/^ *//' | nl -w2 -s'. '
  echo '```'
  echo
else
  echo "### 1. gruppo \`code\` — NON FATTO: non trovo $GRUPPI"
  echo
fi

# ── 2 · le configurazioni di OpenCode ───────────────────────────────────────
echo "### 2. configurazioni di OpenCode"
CANDIDATI=""
for d in "$CFG_WIN" "$CFG_LIN"; do
  [ -n "$d" ] || continue
  for f in "$d/opencode.json" "$d/opencode.jsonc"; do
    [ -f "$f" ] && CANDIDATI="$CANDIDATI
$f"
  done
done
CANDIDATI=$(printf '%s\n' "$CANDIDATI" | grep -v '^$' | sort -u)

python3 - "$TS" <<PYEOF
import json, os, re, shutil, sys
ts = sys.argv[1]
files = """$CANDIDATI""".split()

def spoglia(t):
    """toglie commenti e virgole finali da un JSONC, lasciando il JSON valido."""
    fuori, i, n, in_str, esc = [], 0, len(t), False, False
    while i < n:
        c = t[i]
        if in_str:
            fuori.append(c)
            if esc: esc = False
            elif c == "\\\\": esc = True
            elif c == '"': in_str = False
            i += 1
            continue
        if c == '"':
            in_str = True; fuori.append(c); i += 1; continue
        if t.startswith("//", i):
            j = t.find("\n", i); i = n if j < 0 else j; continue
        if t.startswith("/*", i):
            j = t.find("*/", i + 2); i = n if j < 0 else j + 2; continue
        fuori.append(c); i += 1
    s = "".join(fuori)
    s = re.sub(r",(\s*[}\]] )".replace(" ", ""), r"\1", s)
    return s

NUOVO = {"code": {"name": "Code (scala: codestral → generali 1M → rinforzi veloci)"}}

for f in files:
    try:
        grezzo = open(f, encoding="utf-8", errors="replace").read()
    except Exception as e:
        print("- \`%s\`: non leggibile (%s)" % (f, e)); continue
    try:
        d = json.loads(spoglia(grezzo))
    except Exception as e:
        print("- \`%s\`: NON è JSON valido (%s) — non lo tocco" % (f, e)); continue
    if not isinstance(d, dict):
        print("- \`%s\`: formato inatteso — non lo tocco" % f); continue

    copia = "%s.bak_%s" % (f, ts)
    shutil.copy2(f, copia)
    prima = json.dumps(d.get("model"), ensure_ascii=False)

    prov = d.setdefault("provider", {})
    cerv = prov.setdefault("cervello", {})
    cerv["npm"] = cerv.get("npm") or "@ai-sdk/openai-compatible"
    cerv["name"] = cerv.get("name") or "Cervello (locale)"
    opt = cerv.setdefault("options", {})
    opt["baseURL"] = "http://127.0.0.1:20129/v1"
    opt["apiKey"] = opt.get("apiKey") or "cervello"
    modelli = dict(cerv.get("models") or {})
    modelli.update(NUOVO)              # si AGGIUNGE: deepseek resta dov'è
    cerv["models"] = modelli
    if d.get("\$schema") in ("https://opencode.ai", "", None):
        d["\$schema"] = "https://opencode.ai/config.json"
    # il modello predefinito NON si tocca: resta quello che c'è

    open(f, "w", encoding="utf-8").write(json.dumps(d, ensure_ascii=False, indent=2) + "\n")
    print("- \`%s\`" % f)
    print("    backup: \`%s\`" % copia)
    print("    modello predefinito: %s (invariato)" % prima)
    print("    cervello: modelli = %s" % ", ".join(sorted(modelli)))
PYEOF
echo

# ── 3 · la prova vera attraverso il cervello ────────────────────────────────
echo "### 3. prova vera: chiedo al cervello il pack code, e guardo chi risponde"
if curl -s -m 3 http://127.0.0.1:20129/v1/models >/dev/null 2>&1; then
  for DOMANDA in "Correggi e restituisci solo il codice: def somma(a, b): return a - b" \
                 "Scrivi una funzione Python che rovescia una stringa. Solo il codice."; do
    echo "- domanda: «$DOMANDA»"
    RISPOSTA=$(curl -s -m 180 -H 'Content-Type: application/json' \
      -d "{\"model\":\"code\",\"messages\":[{\"role\":\"user\",\"content\":\"$DOMANDA\"}],\"max_tokens\":400}" \
      http://127.0.0.1:20129/v1/chat/completions 2>/dev/null)
    echo "$RISPOSTA" | python3 -c "
import json,sys
try:
    d=json.load(sys.stdin)
except Exception:
    print('  - risposta non leggibile'); raise SystemExit
m=(d.get('choices') or [{}])[0].get('message') or {}
testo=(m.get('content') or '').strip()
print('  - modello servito: **%s**' % d.get('model'))
print('  - testo: %r' % (testo[:120],))
print('  - ha del codice: %s' % ('sì' if ('def ' in testo or '\`\`\`' in testo) else 'NO'))
"
  done
else
  echo "- il cervello non risponde su 127.0.0.1:20129: accendilo e rilancia la prova"
fi
echo

# ── 4 · com'è adesso ────────────────────────────────────────────────────────
echo "### 4. come sono rimaste le configurazioni (segreti mascherati)"
for f in $CANDIDATI; do
  [ -f "$f" ] || continue
  echo
  echo "\`$f\`:"
  echo '```json'
  python3 -c "
import json,re,sys
d=json.load(open(sys.argv[1],encoding='utf-8'))
for p in (d.get('provider') or {}).values():
    o=p.get('options') or {}
    for k in list(o):
        if 'key' in k.lower() or 'token' in k.lower():
            v=str(o[k]); o[k]= v[:3]+'…'+str(len(v))+' caratteri'
print(json.dumps(d, ensure_ascii=False, indent=1))
" "$f"
  echo '```'
done

echo
echo "<!-- fine opencode_code -->"
