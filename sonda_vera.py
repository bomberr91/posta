#!/usr/bin/env python3
"""sonda_vera.py — collaudo VERO di tutti i provider del portiere.

Per ogni provider del roster (portiere_lista.txt):
  1. GET  <base>/models            → la chiave è accettata?
  2. POST <base>/chat/completions  → il provider risponde davvero? (una domanda vera)

Non stampa e non salva nessuna chiave: solo codici HTTP e i messaggi d'errore.
Uso:  python3 sonda_vera.py [--solo id,id,...]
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

QUI = sys.argv[1] if len(sys.argv) > 1 and not sys.argv[1].startswith("--") \
    else os.path.dirname(os.path.abspath(__file__))
UA = {"User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) cervello/2.1",
      "Accept": "application/json"}


def roster():
    righe = []
    for l in open(os.path.join(QUI, "portiere_lista.txt"), encoding="utf-8"):
        l = l.strip()
        if not l or l.startswith("#"):
            continue
        p = (l + "|" * 10).split("|")
        if re.match(r"^[a-z0-9_-]+$", p[0]):
            righe.append({"id": p[0], "etichetta": p[2], "base": p[3], "modello": p[4],
                          "modo": p[5] or "chat", "extra": p[8] if len(p) > 8 else "",
                          "auth": p[9] if len(p) > 9 else ""})
    return righe


_cache = {}


def chiave(etichetta):
    if etichetta.upper() == "SENZA" or not etichetta:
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


def chiama(url, corpo=None, testate=None, secondi=30):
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
            return r.status, r.read(400000).decode("utf-8", "replace"), int((time.time() - t0) * 1000), ""
    except urllib.error.HTTPError as e:
        return e.code, e.read(8000).decode("utf-8", "replace"), int((time.time() - t0) * 1000), ""
    except Exception as e:
        return 0, "ERR %s" % type(e).__name__ + ": " + str(e)[:120], int((time.time() - t0) * 1000), "rete"


def accorcia(t):
    t = re.sub(r"\s+", " ", t or "")
    return t[:150]


def pagina_web(b):
    """È arrivata una pagina HTML (WAF/Cloudflare) e non una risposta API?"""
    t = (b or "").lstrip()[:400].lower()
    return t.startswith("<") or "<!doctype" in t or "<html" in t


def testo_risposta(b):
    """Il testo della risposta, tenendo conto dei modelli che ragionano."""
    try:
        d = json.loads(b)
    except Exception:
        return ""
    try:
        m = d["choices"][0]["message"]
        return (m.get("content") or "") or (m.get("reasoning_content") or "")
    except Exception:
        pass
    for k in ("output_text", "text", "response", "content"):
        if isinstance(d.get(k), str):
            return d[k]
    return ""


def sonda(p):
    pid, base, modello = p["id"], p["base"], p["modello"]
    k = chiave(p["etichetta"])
    testate = dict(UA)
    if p["auth"] == "none" or p["etichetta"].upper() == "SENZA":
        pass
    elif p["auth"] == "sentinel":
        testate["Authorization"] = "Bearer 0000000000"
    elif k:
        testate["Authorization"] = "Bearer " + k

    # Cloudflare ha un formato suo (account:token)
    url_base = base
    if base == "SPECIALE-CLOUDFLARE":
        acc, _, tok = (k or "").partition(":")
        if not acc or not tok:
            return {"id": pid, "etichetta": p["etichetta"], "chiave": "manca/illeggibile",
                    "models": (0, "chiave non nel formato account:token"), "chat": (0, "saltato")}
        url_base = "https://api.cloudflare.com/client/v4/accounts/%s/ai/v1" % acc
        testate["Authorization"] = "Bearer " + tok

    if p["modo"] == "no":
        return {"id": pid, "etichetta": p["etichetta"], "chiave": "si" if k else "",
                "models": (0, "non chat: saltato"), "chat": (0, "non chat: saltato"), "saltato": True}

    chiave_stato = "no" if (p["auth"] == "none" or p["etichetta"].upper() == "SENZA") else ("si" if k else "MANCA")

    # 1) elenco modelli
    ms, mb, mms, _ = chiama(url_base.rstrip("/") + "/models", None, testate, 20)

    # 2) chat vera — con la testata giusta per chi parla «anthropic»
    corpo = {"model": modello,
             "messages": [{"role": "user", "content": "Rispondi soltanto con la parola OK"}],
             "max_tokens": 64}
    if p["modo"] == "anthropic":
        t2 = dict(testate)
        t2["x-api-key"] = k
        t2["anthropic-version"] = "2023-06-01"
        t2.pop("Authorization", None)
        cs, cb, cms, _ = chiama(url_base.rstrip("/") + "/messages", corpo, t2, 45)
    else:
        cs, cb, cms, _ = chiama(url_base.rstrip("/") + "/chat/completions", corpo, testate, 45)

    # 3) se il modello non esiste, prova quelli «extra» della lista
    provati = [modello]
    if cs in (400, 404) and p["extra"]:
        for alt in [x for x in p["extra"].split(";") if x][:2]:
            corpo2 = dict(corpo, model=alt)
            cs2, cb2, _, _ = chiama(url_base.rstrip("/") + "/chat/completions", corpo2, testate, 45)
            provati.append(alt)
            if cs2 == 200:
                cs, cb, cms, modello = cs2, cb2, cms, alt
                break
            if cs2 not in (400, 404):
                cs, cb = cs2, cb2
                break

    fuori = testo_risposta(cb) if cs == 200 else ""
    vuota = cs == 200 and not fuori.strip()
    pagina = cs == 200 and pagina_web(cb)
    if vuota and not pagina:                      # secondo giro con più budget
        corpo3 = dict(corpo, model=modello, max_tokens=512)
        percorso = "/messages" if p["modo"] == "anthropic" else "/chat/completions"
        t3 = testate if p["modo"] != "anthropic" else t2
        cs, cb, cms, _ = chiama(url_base.rstrip("/") + percorso, corpo3, t3, 60)
        fuori = testo_risposta(cb) if cs == 200 else ""
        vuota = cs == 200 and not fuori.strip()
        pagina = cs == 200 and pagina_web(cb)
    return {"id": pid, "etichetta": p["etichetta"], "chiave": chiave_stato,
            "models": (ms, accorcia(mb)), "chat": (cs, accorcia(cb)),
            "ms": cms, "testo": accorcia(fuori)[:40], "vuota": vuota, "pagina": pagina,
            "modello": modello, "provati": provati}


def main():
    solo = ""
    if "--solo" in sys.argv:
        solo = sys.argv[sys.argv.index("--solo") + 1]
    voci = [p for p in roster() if not solo or p["id"] in solo.split(",")]
    risultati = [None] * len(voci)
    lock = threading.Lock()
    idx = [0]

    def operaio():
        while True:
            with lock:
                i = idx[0]
                idx[0] += 1
            if i >= len(voci):
                return
            risultati[i] = sonda(voci[i])

    fili = [threading.Thread(target=operaio) for _ in range(8)]
    [f.start() for f in fili]
    [f.join() for f in fili]

    out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "sonda_vera.json")
    json.dump({"quando": time.strftime("%Y-%m-%d %H:%M"), "voci": risultati},
              open(out, "w"), ensure_ascii=False, indent=1)

    ordine = sorted([r for r in risultati if r], key=lambda r: (
        0 if (r["chat"][0] == 200 and not r.get("vuota") and not r.get("pagina")) else 1, r["id"]))
    print("%-16s %-8s %-6s %-6s %s" % ("provider", "chiave", "models", "chat", "esito"))
    for r in ordine:
        if r.get("saltato"):
            print("%-16s %-8s %-6s %-6s (non chat)" % (r["id"], r["chiave"], "-", "-"))
            continue
        esito = ""
        if r.get("pagina"):
            esito = "🔴 bloccato · è arrivata una PAGINA WEB (WAF), non l'API · %s ms" % r.get("ms", 0)
        elif r["chat"][0] == 200:
            esito = "✅ risponde · %s ms · «%s»" % (r.get("ms", 0), r.get("testo", ""))
            if r.get("vuota"):
                esito = "⚠️ 200 ma TESTO VUOTO (modello che ragiona? max_tokens?) · %s ms" % r.get("ms", 0)
        elif r["chat"][0] == 0:
            esito = "⚪ non raggiungibile · %s" % r["chat"][1][:80]
        else:
            esito = "🔴 %s · %s" % (r["chat"][0], r["chat"][1][:100])
        print("%-16s %-8s %-6s %-6s %s" % (r["id"], r["chiave"], r["models"][0], r["chat"][0], esito))
    print("\nscritto:", out)


if __name__ == "__main__":
    main()
