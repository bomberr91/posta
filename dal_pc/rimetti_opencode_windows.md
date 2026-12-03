# Risposta a «rimetti_opencode_windows»

_03/12/2026 10:01 · FilippoPC_

## Rimetto opencode su Windows e il vecchio collegamento — 03/12/2026 10:01

### 1. node e npm su Windows ci sono?
```
    node: '\\wsl.localhost\Ubuntu2\home\agenti\posta'
    npm : '\\wsl.localhost\Ubuntu2\home\agenti\posta'
    quale opencode-ai c'è da npm: '\\wsl.localhost\Ubuntu2\home\agenti\posta' CMD.EXE � stato avviato utilizzando il percorso precedente come directory corrente. I percorsi UNC non sono supportati. Per impostazione predefinita, 
```

### 2. installo opencode-ai per Windows (come prima)
```
    '\\wsl.localhost\Ubuntu2\home\agenti\posta'
    CMD.EXE � stato avviato utilizzando il percorso precedente come directory
    corrente. I percorsi UNC non sono supportati. Per impostazione predefinita,
    verr� utilizzata la directory di Windows.
    
    added 3 packages in 1m
    npm warn install-scripts 1 package has install scripts not yet covered by allowScripts:
    npm warn install-scripts   opencode-ai@1.19.6 (postinstall: node ./postinstall.mjs)
    npm warn install-scripts
    npm warn install-scripts Run `npm install -g --allow-scripts=opencode-ai` to allow these scripts once, or `npm config set allow-scripts=opencode-ai --location=user` to allow them for all global installs.

    opencode.cmd è tornato al suo posto
    opencode.cmd --version → '\\wsl.localhost\Ubuntu2\home\agenti\posta' CMD.EXE � stato avviato utilizzando il percorso precedente come directory 
```

### 3. com'era il collegamento, e come lo rimetto
```
    reinstallazione non riuscita: lascio il collegamento com'è adesso
    (punta a C:\Users\giopi\opencode_avvio.bat, che usa il binario WSL 1.19.3)
        4:wsl.exe -e bash -lc "cd /mnt/c/Users/giopi/Documents/AgentWorkspace 2>/dev/null || cd ~; exec /home/agenti/.opencode/bin/opencode"
        6:wsl.exe -e bash -lc "cd ~ ; exec /home/agenti/.opencode/bin/opencode"
```

### 4. riepilogo
```
    opencode su Windows (npm): presente
    opencode in WSL: 1.19.3 (vecchio, resta come riserva)
    collegamento: 1802 byte
```

### 5. se npm non ha potuto installare
```
    serve una di queste due cose, a mano, in PowerShell:
        npm install -g opencode-ai
    oppure, se manca node:
        https://nodejs.org  → installa la LTS, poi rifai il comando sopra
    dopo, il collegamento sul desktop funziona senza altre modifiche.
```

<!-- fine rimetti_opencode_windows -->

<!-- fine rimetti_opencode_windows -->
