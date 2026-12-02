#!/usr/bin/env python3
"""cerca_migliore.py — per ogni provider: qual è il SUO modello migliore che risponde
davvero, restando nel gratis.

Non si fida dei nomi scritti nel roster: legge il catalogo del provider (/models),
scarta per nome quello che è chiaramente a pagamento o non-chat, ordina i candidati
per qualità presunta, e poi li PROVA uno per uno con una domanda vera. Vince il
primo che risponde con del testo.

Non stampa e non salva chiavi. Uso:
    python3 cerca_migliore.py --solo gemini,zhipu --quanti 3
"""
import json
import os
import re
import subprocess
import sys
import threading
import time
import urllib.error
import urllib.request

QUI = os.path.dirname(os.path.abspath(__file__))
UA = {"User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) cervello/2.1",
      "Accept": "application/json"}

# ── quello che NON vogliamo: roba a pagamento o non-chat ────────────────────
CARI = ("opus", "gpt-6", "gpt-5", "-sol", "/sol", "astra", "terra", "luna", "haiku-5",
        "sonnet-5", "fable", "preview-tts", "o3", "o4-mini", "gpt-4.5", "gpt-4o-audio")
NON_CHAT = ("image", "tts", "whisper", "embed", "embedding", "moderation", "sdxl",
            "stable-diffusion", "albedobase", "anything-", "pony", "dreamshaper",
            "voxtral", "rerank", "transcribe", "audio", "video", "veo", "sora")

# ── quello che vale: pesi di qualità presunta (ordine del capo: prima i grossi) ──
PESI = [
    (r":free", 15),
    (r"gemini-3\.5-flash|gemini-flash-latest", 34),
    (r"gemini-3\.1-pro|gemini-pro-latest|gemini-2\.5-pro", 33),
    (r"glm-5\.4|glm-5\.3|glm-5\b|glm-5-turbo", 32),
    (r"qwen3\.8-max|qwen4-max|qwen3\.8-27b|qwen3-coder", 31),
    (r"kimi-k3\.1-pro|kimi-pro|kimi-k3", 30),
    (r"deepseek-v4\.1|deepseek-v4-pro|deepseek-v4", 29),
    (r"codestral|devstral|mistral-large", 26),
    (r"gpt-oss", 24),
    (r"llama-3\.3|llama-4|llama-3\.1", 18),
    (r"mimo-v2\.6-pro|mimo-v2\.5-pro", 22),
    (r"grok-4", 16),
    (r"command-r", 14),
    (r"nemotron", 13),
    (r"gemma-4|gemma-3", 12),
    (r"step-5|solar-pro", 11),
(   r"ling-3|lingsante", 10),
]


def roster():
    out = {}
    for l in open(os.path.join(QUI, "portiere_lista.txt"), encoding="utf-8"):
        l = l.strip()
        if not l or l.startswith("#"):
            continue
        p = (l + "|" * 10).split("|")
        if re.match(r"^[a-z0-9_-]+$", p[0]):
            out[p[0]] = {"id": p[0], "etichetta": p[2], "base": p[3], "modello": p[4],
                         "modo": p[5] or "chat", "extra": p[8] if len(p) > 8 else "",
                         "auth": p[9] if len(p) > 9 else ""}
    return out


_cache = {}


def chiave(etichetta):
    if not etichetta or etichetta.upper() == "SENZA":
        return ""
    if etichetta in _cache:
        return _cache[etichetta]
    try:
        out = subprocess.run(["python3", os.path.join(QUI, "chiave_di.py"), etichetta],
                             capture_output=True, text=True, timeout=15).stdout.strip()
    except Exception:
        out = ""
    _cache[etichetta] = out
    return out


def chiama(url, corpo=None, testate=None, secondi=45):
    h = dict(UA)
    if testate:
        h.update(testate)
    d = None
    if corpo is not None:
        d = json.dumps(corpo).encode()
        h["Content-Type"] = "application/json"
    rq = urllib.request.Request(url, data=d, headers=h,
                                method="POST" if corpo is not None else "GET")
    t0 = time.time()
    try:
        with urllib.request.urlopen(rq, timeout=secondi) as r:
            return r.status, r.read(8 * 1024 * 1024).decode("utf-8", "replace"), int((time.time() - t0) * 1000)
    except urllib.error.HTTPError as e:
        return e.code, e.read(4000).decode("utf-8", "replace"), int((time.time() - t0) * 1000)
    except Exception as e:
        return 0, "ERR %s: %s" % (type(e).__name__, str(e)[:100]), int((time.time() - t0) * 1000)


def testo(b):
    try:
        d = json.loads(b)
    except Exception:
        return ""
    if isinstance(d, list):                      # alcuni provider rispondono con una lista
        d = d[0] if d else {}
    if not isinstance(d, dict):
        return ""
    try:
        m = d["choices"][0]["message"]
        # i modelli che ragionano mettono il testo in reasoning / reasoning_content
        return (m.get("content") or "") or (m.get("reasoning_content") or "") or (m.get("reasoning") or "")
    except Exception:
        pass
    try:
        return d["choices"][0].get("text") or ""
    except Exception:
        pass
    for k in ("output_text", "text", "response", "content"):
        if isinstance(d.get(k), str):
            return d[k]
    return ""


# i modellini: il capo vuole qualita', non il fratello piccolo dello stesso nome
PICCOLI = [("lite", 6), ("mini", 5), ("nano", 7), ("air", 5), ("small", 4),
           ("flashx", 3), ("1b", 8), ("2b", 8), ("3b", 8), ("7b", 8), ("8b", 6),
           ("27b", 2), ("32b", 3)]
GRANDI = [("max", 4), ("pro", 3), ("ultra", 2)]


def punteggio(nome):
    n = nome.lower()
    if any(x in n for x in NON_CHAT):
        return None
    if any(x in n for x in CARI) and ":free" not in n:
        return None
    p = 0
    for rx, w in PESI:
        if re.search(rx, n):
            p += w
    if p == 0:
        p = 5
    # la versione piu' alta vince a pari famiglia (glm-5.4 > glm-5.3 > glm-5)
    for v in re.findall(r"(\d+(?:\.\d+)?)", n):
        try:
            p += min(float(v), 9.0) / 4.0
        except ValueError:
            pass
    for parola, peso in PICCOLI:
        if parola in n:
            p -= peso
    for parola, peso in GRANDI:
        if parola in n:
            p += peso
    return p


def candidati(ids):
    visti, out = set(), []
    for i in ids:
        n = str(i)
        s = punteggio(n)
        if s is None or n in visti:
            continue
        visti.add(n)
        out.append((s, n))
    out.sort(key=lambda x: -x[0])
    return [n for _, n in out]


def sonda(p, quanti=3):
    pid, base = p["id"], p["base"].rstrip("/")
    k = chiave(p["etichetta"])
    testate = {}
    if p["auth"] == "none" or p["etichetta"].upper() == "SENZA":
        pass
    elif p["auth"] == "sentinel":
        testate["Authorization"] = "Bearer 0000000000"
    elif k:
        testate["Authorization"] = "Bearer " + k

    ms, mb, _ = chiama(base + "/models", None, testate, 25)
    ids, perche = [], ""
    try:
        d = json.loads(mb)
        if isinstance(d, dict):
            m = d.get("data") or d.get("models") or d.get("result") or []
            if isinstance(m, dict):
                m = m.get("data") or m.get("models") or []
        elif isinstance(d, list):
            m = d
        else:
            m = []
        for x in m:
            if isinstance(x, dict):
                n = x.get("id") or x.get("name") or x.get("model")
                if n:
                    ids.append(str(n))
            elif isinstance(x, str):
                ids.append(x)
    except Exception as e:
        perche = "%s: %s" % (type(e).__name__, str(e)[:70])

    fuori = {"id": pid, "catalogo": ms, "modelli": len(ids), "provati": [], "migliore": None}
    if not ids:
        # alcuni provider non espongono il catalogo (ghmodels risponde vuoto): allora
        # provo quello che il roster dichiara — il nome principale e i suoi "extra"
        ripiego = [p["modello"]] + [x.strip() for x in (p.get("extra") or "").split(";") if x.strip()]
        ids = [x for x in ripiego if x]
        fuori["nota"] = "catalogo non disponibile (HTTP %s)%s: provo i nomi del roster" % (
            ms, (" · " + perche) if perche else "")
        if not ids:
            fuori["nota"] += " · e il roster non dichiara nessun modello"
            return fuori
        fuori["catalogo"] = 0
        fuori["modelli"] = -len(ids)     # negativo = nomi presi dal roster, non dal catalogo

    def prova(nome):
        inviato = nome[len("models/"):] if nome.startswith("models/") else nome
        corpo = {"model": inviato,
                 "messages": [{"role": "user", "content": "Rispondi soltanto con la parola OK"}],
                 "max_tokens": 64}
        cs, cb, cms = chiama(base + "/chat/completions", corpo, testate, 45)
        tc = testo(cb)
        if cs == 200 and not tc.strip():
            # modelli che ragionano: serve budget (lezione di portiere_lista.txt)
            corpo2 = dict(corpo, max_tokens=900)
            cs, cb, cms = chiama(base + "/chat/completions", corpo2, testate, 60)
            tc = testo(cb)
        voce = {"modello": nome, "inviato": inviato, "codice": cs, "ms": cms,
                "testo": re.sub(r"\s+", " ", tc)[:30],
                "errore": "" if cs == 200 else re.sub(r"\s+", " ", cb)[:110],
                # se risponde 200 ma senza testo, qui c'e' cosa torna davvero
                "corpo": re.sub(r"\s+", " ", cb)[:140] if (cs == 200 and not tc.strip()) else ""}
        fuori["provati"].append(voce)
        return voce if (cs == 200 and tc.strip()) else None

    gia_fatti = set()

    def tenta(lista, massimo):
        n = 0
        for nome in lista:
            if nome in gia_fatti:
                continue
            if n >= massimo:
                break
            gia_fatti.add(nome)
            n += 1
            vinto = prova(nome)
            if vinto:
                fuori["migliore"] = vinto
                return True
        return False

    # 1° giro: i migliori per qualità presunta
    if tenta(candidati(ids), quanti):
        return fuori

    codici = set(v["codice"] for v in fuori["provati"])

    # 2° giro: se è caduto per soldi o autorizzazione, i GRATUITI dello stesso provider
    if codici & {401, 402, 403}:
        liberi = [n for n in ids if "free" in n.lower()]
        liberi.sort(key=lambda n: -(punteggio(n) or 0))
        if tenta(liberi, 3):
            fuori["migliore"]["nota"] = "scelto perché è il gratuito che risponde"
            return fuori

    # 3° giro: quello che il ROSTER dichiara (spesso è il compromesso giusto:
    # electronhub, kilo e ghmodels rispondono proprio con quello) e i modelli leggeri
    dichiarati = [p["modello"]] + [x.strip() for x in (p.get("extra") or "").split(";") if x.strip()]
    if tenta(dichiarati, 2):
        fuori["migliore"]["nota"] = "scelto perché è il modello che il roster dichiara"
        return fuori
    leggeri = sorted(ids, key=lambda n: (punteggio(n) or 0))
    if tenta(leggeri, 2):
        fuori["migliore"]["nota"] = "scelto perché è il modello più leggero che risponde"
    return fuori


def main():    return fuori


def main():
    solo = ""
    quanti = 3
    if "--solo" in sys.argv:
        solo = sys.argv[sys.argv.index("--solo") + 1]
    if "--quanti" in sys.argv:
        quanti = int(sys.argv[sys.argv.index("--quanti") + 1])
    tutti = roster()
    voci = [tutti[i] for i in (solo.split(",") if solo else sorted(tutti)) if i in tutti]

    risultati = [None] * len(voci)
    lock, idx = threading.Lock(), [0]

    def operaio():
        while True:
            with lock:
                i = idx[0]
                idx[0] += 1
            if i >= len(voci):
                return
            try:
                risultati[i] = sonda(voci[i], quanti)
            except Exception as e:
                risultati[i] = {"id": voci[i]["id"], "catalogo": 0, "modelli": 0, "provati": [],
                                "migliore": None,
                                "nota": "errore interno: %s: %s" % (type(e).__name__, str(e)[:80])}

    fili = [threading.Thread(target=operaio) for _ in range(6)]
    [f.start() for f in fili]
    [f.join() for f in fili]

    print("%-15s %-5s %-5s %-34s %-8s %s" % ("provider", "cat", "mod", "modello migliore", "ms", "esito"))
    for r in risultati:
        if not r:
            continue
        m = r.get("migliore")
        if m:
            print("%-15s %-5s %-5d %-34s %-8d ✅ risponde «%s»" % (
                r["id"], r["catalogo"], r["modelli"], m["modello"][:34], m["ms"], m["testo"]))
        else:
            ultimo = r["provati"][-1]["errore"] if r["provati"] else r.get("nota", "")
            print("%-15s %-5s %-5d %-34s %-8s ❌ %s" % (
                r["id"], r["catalogo"], r["modelli"], "-", "-", ultimo[:90]))
    print()
    print("dettaglio dei tentativi:")
    for r in risultati:
        if not r:
            continue
        for v in r["provati"]:
            print("  %-15s %-34s %s %sms %s" % (r["id"], v["modello"][:34], v["codice"], v["ms"], v["errore"][:80]))
    out = "cerca_migliore.json"
    if "--out" in sys.argv:
        out = sys.argv[sys.argv.index("--out") + 1]
    json.dump({"quando": time.strftime("%Y-%m-%d %H:%M"), "voci": risultati},
              open(os.path.join(QUI, out), "w"), ensure_ascii=False, indent=1)
    print("\nscritto:", os.path.join(QUI, out))


if __name__ == "__main__":
    main()
