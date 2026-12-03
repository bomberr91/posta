# Risposta a «guarda_ocr»

_03/12/2026 13:36 · FilippoPC_

## Il lettore di testo dei post, com'è fatto oggi — 03/12/2026 13:36

### 0. dov'è il progetto
```
    cartella : /home/agenti/ig_check
    remote   : https://***@github.com/bomberr91/instagram-studio.git
    branch   : main
    ultimo   : 9735eac file SPUNTI (13/11/2026): il registro delle repo utili alle missioni — prima voce lossless-cut (l'analisi che hermes non era riuscito a consegnare) 
    modifiche non salvate:
    righe api/handler.py: 2132
```

### 1. dove si parla di lettura del testo (righe con ocr/frase/caption)
```
    1635:def _compose_caption(hook, title, text, source, matched, people, cat):
```

### 2. il codice intero delle funzioni che leggono il testo
```
    # ---- riga 1635: _compose_caption ----
    def _compose_caption(hook, title, text, source, matched, people, cat):
        """#23 (test utente): la didascalia porta la storia completa — paragrafi pieni + fonte + CTA + tag."""
        body = re.sub(r"\s+", " ", text or "").strip()
        sents = re.split(r"(?<=[.!?])\s+(?=[A-ZÀ-ÖØ-Ý0-9«\"'])", body)
        paras, cur = [], ""
        for s in sents:
            s = s.strip()
            if len(s) <= 20 or any(j in s.lower() for j in _STRONG_JUNK):
                continue
            if len(cur) + len(s) + 1 <= 340:
                cur = (cur + " " + s).strip()
            else:
                if cur:
                    paras.append(cur)
                cur = s
            if len(" ".join(paras + [cur])) > 700:
                break
        if cur and len(" ".join(paras + [cur])) <= 780:
            paras.append(cur)
        righe = [hook, ""]
        for p in paras[:2]:
            righe += [p, ""]
        site = (source or {}).get("name") or ""
        if site:
            extra = f" · ripreso da {len(matched)} testate" if matched and len(matched) >= 2 else ""
            righe += [f"📰 Fonte: {site}{extra}", ""]
        righe += ["💬 Tu da che parte stai? Scrivilo nei commenti!",
                  "💾 Salva il post e seguici per il prossimo aggiornamento 🔔", "",
                  " ".join(_make_hashtags(cat, people, title))]
        return "\n".join(righe)

    # funzioni trovate: _compose_caption
```

### 3. le costanti e le chiavi di configurazione del lettore
```
    365:# (bug segnalato: nelle slide finiva il banner «Aggiungi Biccy tra le tue fonti preferite su Google»)
    373:    re.compile(r"(?i)\b(?:seguici|iscriviti|abbonati|unisciti|resta aggiornato)\b[^.!?\n]{0,90}?\b(?:canale|whatsapp|telegram|newsletter|google news|fonti preferite)\b[^.!?\n]*[.!?]?"),
    852:            if not dom or dom.endswith(("bing.com", "duckduckgo.com", "google.com")):
    1607:    "TV": ("tv", "televisione", "serietv"),
    1608:    "TELEVISIONE": ("tv", "televisione", "serietv"),
    1693:        "TELEVISIONE": "TV",
    (le chiavi non si stampano: solo i nomi delle variabili)
```

### 4. chi chiama il lettore, e cosa riceve indietro
```
```

### 5. il front-end: come mostra la frase letta
```
    --- app.js ---
    --- index.html ---
```

### 6. cosa mi serve sapere per decidere
```
    - il lettore restituisce SOLO il testo, o anche dove sta (le posizioni)?
      Se dà solo il testo, per separare dentro/fuori dalla foto bisogna
      mandargli un'immagine già ripulita della parte foto.
    - la funzione che trova la fascia della foto (ig_split_photo) è già lì:
      si può riusare per sapere dov'è la foto e non leggere dentro.
```

<!-- fine guarda_ocr -->

<!-- fine guarda_ocr -->
