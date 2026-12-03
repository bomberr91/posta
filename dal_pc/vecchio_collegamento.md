# Risposta a «vecchio_collegamento»

_03/12/2026 10:00 · FilippoPC_

## Il vecchio collegamento, con la versione giusta — 03/12/2026 10:00

### 1. tutti gli opencode che ci sono (versione compresa)
```
    1.19.3  |  /home/agenti/.opencode/bin/opencode
          186013824 byte, 16/10 14:02

    npm globale in WSL:

    npm globale lato Windows (era il bersaglio del vecchio collegamento):
        _posta_openclaw.bat
        _posta_openclaw_config.bat
        agenttrace
        agenttrace.cmd
        agenttrace.ps1
        ccusage
        ccusage.cmd
        ccusage.ps1
        dashclaw
        dashclaw.cmd
        dashclaw.ps1
        llmtrim
        → node_modules/opencode-ai NON c'è
```

### 2. la versione più alta che ho trovato
```
    scelto: /home/agenti/.opencode/bin/opencode  (versione 1.19.3)
```

### 3. l'avvio nuovo, che punta a QUELLA versione
```
    scritto C:\Users\giopi\opencode_avvio.bat → /home/agenti/.opencode/bin/opencode (1.19.3)
        @echo off
        rem Avvio di OpenCode 1.19.3 dentro WSL (scelto dal ponte: la versione piu' alta trovata).
        rem Non dipende da opencode.cmd, che sparisce a ogni reinstallazione.
        wsl.exe -e bash -lc "cd /mnt/c/Users/giopi/Documents/AgentWorkspace 2>/dev/null || cd ~; exec /home/agenti/.opencode/bin/opencode"
        if not errorlevel 1 goto fine
        wsl.exe -e bash -lc "cd ~ ; exec /home/agenti/.opencode/bin/opencode"
        if not errorlevel 1 goto fine
        echo.
        echo Non sono riuscito ad aprire OpenCode.
        echo Apri il menu Start, scrivi wsl, e dentro WSL digita:  /home/agenti/.opencode/bin/opencode
        pause
        :fine
```

### 3b. la strada maestra: rifare opencode.cmd dov'era
```
    il pacchetto windows NON c'è (o non c'è più): quella strada non si può fare
```

### 4. il VECCHIO collegamento
```
    nome      : OpenCode.lnk
    bersaglio : C:\Users\giopi\opencode_avvio.bat
    cartella  : C:\Users\giopi\Documents\AgentWorkspace
    icona     : C:\Users\giopi\AppData\Local\AgentiDesktop\icone\opencode.ico,0
    esiste    : SI
    il file .lnk c'è (1802 byte)
    tolto il doppione OpenCode-avvio.lnk
```

### 5. com'è la situazione adesso
```
    collegamento sul desktop: 1802 byte
    avvio: C:\Users\giopi\opencode_avvio.bat → /home/agenti/.opencode/bin/opencode
    versione che partirà: 1.19.3
    opencode.cmd di npm (il bersaglio vecchio): 
    poi si rifà questo stesso lavoro e il collegamento prende la nuova.
```

<!-- fine vecchio_collegamento -->

<!-- fine vecchio_collegamento -->
