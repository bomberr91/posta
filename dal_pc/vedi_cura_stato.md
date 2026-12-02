# Risposta a «vedi_cura_stato»

_02/12/2026 22:26 · FilippoPC_

## Cura dello stato: dentro il motore — 02/12/2026 22:26

### 1. la cura è dentro cervello.py?
```
SÌ: c'è il temporaneo unico (_stato_sostituisci)
    548:_STATO_LOCK_FILE = STATO_FILE + ".lock"
    551:def _stato_pulisci_tmp():
    572:def _stato_sostituisci(tmp):
    582:        f = open(_STATO_LOCK_FILE, "a")
    600:def stato_salva(forza=False):
    635:_stato_pulisci_tmp()

riga del vecchio difetto (deve essere 0):
    0
```

### 2. le copie di cervello.py
```
    cervello.py.bak_cura_stato_20261202_2201
```

### 3. errori di salvataggio nel registro (se ci sono ancora, la cura non è attiva)
```
    righe errore-stato in tutto: 0
```

### 4. la sintassi del cervello
```
    ✓ cervello.py compila
```

### 5. rilancio la cura ADESSO, con l'uscita in chiaro
```
## CURA 2/12 — temporaneo unico per ogni salvataggio

- file: `/home/agenti/posta/cervello.py` (2747 righe)
- **la cura c'è già**: non tocco niente

```
# CURA 2/12 — un temporaneo DIVERSO per ogni salvataggio.
# Prima era sempre portiere_stato.json.tmp: due salvataggi nello stesso istante
# si sovrascrivevano il temporaneo, il primo lo rinominava e il secondo moriva
# con "[Errno 2] No such file or directory ... .tmp -> portiere_stato.json"
# (salvataggio perso, castighi e pagella non aggiornati).
_STATO_LOCK_FILE = STATO_FILE + ".lock"
```
    --- uscita vera: 0 ---
```

### 6. riepilogo in una riga
```
la cura È nel file; per attivarla serve il riavvio del cervello
```

<!-- fine vedi_cura_stato -->

<!-- fine vedi_cura_stato -->
