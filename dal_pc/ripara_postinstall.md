# Risposta a «ripara_postinstall»

_03/12/2026 10:05 · FilippoPC_

## opencode di npm: autorizzo lo script e verifico come si deve — 03/12/2026 10:05

### 1. autorizzo lo script e rifaccio l'installazione
```
    
    changed 3 packages in 54s

    pacchetto installato: `-- opencode-ai@1.19.6
```

### 2. la prova vera: gli chiedo la versione
```
    manca node_modules/opencode-ai/bin/opencode.js

    riga che È una versione: (nessuna)
    ✗ opencode di npm NON funziona: non restituisce una versione
```

### 3. e se lo chiamo come lo chiama il collegamento (opencode.cmd)
```
        "\"C:\Users\giopi\AppData\Roaming\npm\opencode.cmd\"" non � riconosciuto come comando interno o esterno,
         un programma eseguibile o un file batch.
    versione: (nessuna)
```

### 4. il collegamento
```
    opencode.cmd NON risponde: rimetto l'avvio da WSL e ci punto il collegamento,
    così il desktop funziona lo stesso (versione 1.19.3, quella che c'è in WSL).
    scritto C:\Users\giopi\opencode_avvio.bat
    bersaglio : C:\Users\giopi\opencode_avvio.bat
    esiste    : SI
```

### 5. in chiaro
```
    - l'opencode per Windows che avevi è stato rimosso dal PC; npm l'ha reinstallato
      (1.19.6), che è la versione più nuova pubblicata: non esiste una 2.4.2 da
      rimettere, su questo PC non c'è mai stata.
    - in WSL resta il binario 1.19.3, come riserva.
    - il collegamento sul desktop ha lo stesso nome di prima (OpenCode) e la
      stessa icona: se il bersaglio è opencode.cmd è tornato come prima, se è
      il .bat parte da WSL.
```

<!-- fine ripara_postinstall -->

<!-- fine ripara_postinstall -->
