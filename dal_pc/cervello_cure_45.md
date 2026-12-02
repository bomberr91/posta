# Risposta a «cervello_cure_45»

_02/12/2026 19:04 · FilippoPC_

## Le due cure del cervello — 02/12/2026 19:04

### 1. il cervello che gira
- pid 4091974 · interprete `/home/agenti/venv_cervello/bin/python` · comando `cervello.py `
- cartella di lavoro: `/home/agenti/posta`
- file: `/home/agenti/posta/cervello.py` — 2665 righe, modificato 02/12 19:04

### 2. copie di sicurezza
- `/home/agenti/posta/cervello.py.bak_cure45_20261202_1904`
- `/home/agenti/copie_git/cervello_prima_delle_cure_20261202_1904.py`

### 3. applicazione
- scritto: cura 4/12: budget = lunghezza del gruppo (4 punti aggiornati) · cura 5/12: 402 = paga, non si ritenta (+ cura 3/12: 429 = passeggero)
- righe: 2666 → 2684
- come si vede adesso:
    894:        # CURA 5/12 · 402 = «paga»: piano finito, credito assente, prezzo fuori
    1613:    max_tent = len(GRUPPI[chiesto]) if chiesto in GRUPPI else CONFIG["max_tentativi"]
    1616:        if tentativi >= max_tent:
    1682:        while tentativi < max_tent:
    1802:                        tentativi < max_tent:
    1851:                        tentativi < max_tent:

### 4. collaudi del file
- ✓ compila (py_compile)
- autoprova in corso (puo' durare 20-60 s)…
    ✓ struttura: tutti i metodi chiamati esistono
    ✓ configurazione: 54 provider · 5 gruppi · 0 regole
    ✓ /cervello        risponde
    ✓ /portiere.json   risponde
    ✓ /v1/models       risponde
    ✓ /v1/chat/completions risponde (cervello/locale (ping: risposta in casa, 0 token))
    ✅ AUTOPROVA SUPERATA
- ✓ autoprova superata

### 5. riavvio
- fermo il pid 4091974 (per pochi secondi OpenCode non avra' il cervello)
- riavviato con: `/home/agenti/venv_cervello/bin/python cervello.py ` (log: /tmp/cervello.log)
- ✓ la porta 20129 risponde dopo ~5 s

### 6. il cervello risponde?
{"ok": true, "nome": "Portiere", "porta": 20129, "f3": true, "provider": 54, "gruppi": 5, "regole": 0, "motore": true, "riserva": 29, "struttura": []}

### 7. se un giorno le cure sparissero
Si rifanno cosi' (lo script resta in `fatti/` apposta):

```
bash /home/agenti/posta/fatti/cervello_cure_45.sh
```

<!-- fine cervello_cure_45 -->

<!-- fine cervello_cure_45 -->
