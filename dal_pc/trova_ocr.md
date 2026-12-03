# Risposta a «trova_ocr»

_03/12/2026 13:37 · FilippoPC_

## Tutte le copie del progetto, e quella viva — 03/12/2026 13:37

### 1. le copie (ogni cartella con api/handler.py)
```
    ------------------------------------------------------------
    cartella : /home/agenti/Instagram-Studio
    branch   : main
    ultimo   : 39417fb  27/11/2026 10:44  🔍 ricerca mirata: 2 foto per riga (griglia 2 colonne) — fix spazio eccessivo
    modifiche non salvate: 1 file
    versione nel codice: 
    file: GENERATORI_VIDEO_AI_GRATIS.md INSTAGRAM_STUDIO SPUNTI_13-11-2026.md api app.js index.html js requirements.txt vercel.json 
    ------------------------------------------------------------
    cartella : /home/agenti/ig_check
    branch   : main
    ultimo   : 9735eac  13/11/2026 17:11  file SPUNTI (13/11/2026): il registro delle repo utili alle missioni — prima voce lossless-cut (l'analisi che hermes non era riuscito a consegnare)
    modifiche non salvate: 0 file
    versione nel codice: 
    file: GENERATORI_VIDEO_AI_GRATIS.md INSTAGRAM_STUDIO SPUNTI_13-11-2026.md api app.js index.html requirements.txt vercel.json 
    ------------------------------------------------------------
    cartella : /mnt/c/Users/giopi/AppData/Local/Temp/Instagram-Studio
    branch   : main
    ultimo   : 09d0994  20/11/2026 17:55  🔎 la BARRA DI RICERCA mirata + la MODALITÀ PIGRA (l'idea del capo, 20/11): il photopack NON cerca più subito — la modalità lazy porta le PERSONE come caselle vuote e le foto dell'articolo, e le foto si cercano dal pannello quando il capo clicca; la rotta /api/cerca-foto: il capo scrive COSA cercare e da dove (web/instagram), max 5 anteprime da scegliere con la scala di tentativi (query piena -> nome secco -> ddg) e i guard tecnici (junk/duplicati/minuscoli — la pertinenza la giudica l'occhio del capo); nel pannello la barra di ricerca con la fonte selezionabile, il bottone ⤓ 5 foto di <persona> e le anteprime cliccabili che si assegnano alla slide corrente e al gruppo. Il Motore di ricerca (Bing/DDG scraping) è in DEGRADO da throttling dopo due giorni di test (Tina Cipollari -> un articolo di Natale spagnolo): serve una API di ricerca vera (Azure Bing/SerpAPI/Google CSE) oppure i crediti immagini — il pipeline è pronto a riceverle
    modifiche non salvate: 19 file
    versione nel codice: 
    file: GENERATORI_VIDEO_AI_GRATIS.md INSTAGRAM_STUDIO SPUNTI_13-11-2026.md api app.js index.html js requirements.txt vercel.json 
    ------------------------------------------------------------
    cartella : /mnt/c/Users/giopi/Documents/Codex/2026-09-26/ho
    (non è un repository git)
    versione nel codice: 
    file: __pycache__ api app (1).js app.js handler (1).py index (3).html index.html outputs vercel.json work 
```

### 2. in quale copia c'è un lettore di testo (la parola ocr)
```
    /home/agenti/Instagram-Studio → file che nominano ocr: 0
    /home/agenti/ig_check → file che nominano ocr: 0
    /mnt/c/Users/giopi/AppData/Local/Temp/Instagram-Studio → file che nominano ocr: 0
    /mnt/c/Users/giopi/Documents/Codex/2026-09-26/ho → file che nominano ocr: 0
```

### 3. la copia viva: /home/agenti/Instagram-Studio
```
    ultimi commit:
        39417fb 🔍 ricerca mirata: 2 foto per riga (griglia 2 colonne) — fix spazio eccessivo
        bc9591f 🧷 I TESTI DELLE SLIDE NON PARTONO PIÙ A METÀ (26/11, «sembra che mischi articoli diversi»)
        9a0724d 🧷 IL GANCIO DI COPERTINA NON INVENTA PIÙ I SOGGETTI (26/11, «sembra che mischi articoli diversi»)
        603ea79 🖼️ i RISULTATI della ricerca mirata ora si VEDONO (26/11, la «striscetta» da 4 px)
        b2763f2 🔍 ADATTARE LA FOTO ALLA SLIDE, non solo spostarla (26/11, precisazione del capo)
        ddfb7c9 🩹 le ANTEPRIME che non sparivano più e la FOTO CHE SI INQUADRA TRASCINANDOLA (26/11, le due cose chieste dal capo)

    righe di api/handler.py: 3697
    versione: 

    --- ogni riga che nomina ocr (tutti i file) ---
```

### 4. la funzione che legge il testo, per intero
```
    funzioni candidate: nessuna
```

### 5. se il lettore non è nel codice: dove sta
```
    chiamate a servizi esterni nel codice (host):
            111 https://upload.wikimedia.org
              3 https://www.tvblog.it
              3 https://www.gossipetv.com
              3 https://www.diregiovani.it
              3 https://www.biccy.it
              3 https://www.allmusicitalia.it
              3 https://duckduckgo.com
              1 https://www.rollingstone.it
              1 https://www.hallofseries.com
              1 https://www.donnaglamour.it
              1 https://www.deejay.it
              1 https://www.davidemaggio.it

    nel front-end, come viene chiesta la frase:
        1576:    /\b(?:leggi anche|continua a leggere|leggi tutto|leggi l['\u2019]?articolo(?: completo)?|ti potrebbe interessare|potrebbe interessarti|articoli correlati|notizie correlate|scopri di pi[u\u00f9]'?)\b[^.!?\n]*[.!?]?/gi,
```

<!-- fine trova_ocr -->

<!-- fine trova_ocr -->
