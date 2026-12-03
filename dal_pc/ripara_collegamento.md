# Risposta a «ripara_collegamento»

_03/12/2026 09:53 · FilippoPC_

## Il collegamento di OpenCode sul desktop — 03/12/2026 09:53

### 1. i collegamenti sul desktop
```
    Antigravity.lnk   ←   /mnt/c/Users/giopi/Desktop
    Blender 4.5.lnk   ←   /mnt/c/Users/giopi/Desktop
    Browser Opera.lnk   ←   /mnt/c/Users/giopi/Desktop
    Chatbox.lnk   ←   /mnt/c/Users/giopi/Desktop
    Comet.lnk   ←   /mnt/c/Users/giopi/Desktop
    FreeLLMAPI.lnk   ←   /mnt/c/Users/giopi/Desktop
    Freebuff.lnk   ←   /mnt/c/Users/giopi/Desktop
    Goose.lnk   ←   /mnt/c/Users/giopi/Desktop
    Handy.lnk   ←   /mnt/c/Users/giopi/Desktop
    Hermes.lnk   ←   /mnt/c/Users/giopi/Desktop
    OpenClaw.lnk   ←   /mnt/c/Users/giopi/Desktop
    OpenCode.lnk   ←   /mnt/c/Users/giopi/Desktop
    Secondhand.lnk   ←   /mnt/c/Users/giopi/Desktop
    ZCode.lnk   ←   /mnt/c/Users/giopi/Desktop
```

### 2. cosa dice ogni collegamento (bersaglio, argomenti, dove parte)
```
    nome      : Antigravity.lnk
    bersaglio : C:\Users\giopi\AppData\Local\agy\bin\agy.exe
    argomenti : 
    cartella  : C:\Users\giopi\Documents\AgentWorkspace
    icona     : C:\Users\giopi\AppData\Local\AgentiDesktop\icone\antigravity.ico,0
    esiste    : SI

    nome      : Chatbox.lnk
    bersaglio : C:\Users\giopi\AppData\Local\Programs\Chatbox\Chatbox.exe
    argomenti : 
    cartella  : C:\Users\giopi\AppData\Local\Programs\Chatbox
    icona     : C:\Users\giopi\AppData\Local\Programs\Chatbox\Chatbox.exe,0
    esiste    : SI

    nome      : Comet.lnk
    bersaglio : C:\Users\giopi\AppData\Local\Perplexity\Comet\Application\comet.exe
    argomenti : --source-shortcut-location=desktop
    cartella  : C:\Users\giopi\AppData\Local\Perplexity\Comet\Application
    icona     : C:\Users\giopi\AppData\Local\Perplexity\Comet\Application\comet.exe,0
    esiste    : SI

    nome      : FreeLLMAPI.lnk
    bersaglio : C:\Users\giopi\AppData\Local\Programs\freellmapi-desktop\FreeLLMAPI.exe
    argomenti : 
    cartella  : C:\Users\giopi\AppData\Local\Programs\freellmapi-desktop
    icona     : C:\Users\giopi\AppData\Local\Programs\freellmapi-desktop\FreeLLMAPI.exe,0
    esiste    : SI

    nome      : Freebuff.lnk
    bersaglio : C:\Windows\System32\wsl.exe
    argomenti : bash -lc ". ~/.nvm/nvm.sh; cd /mnt/c/Users/giopi/Documents/AgentWorkspace && freebuff"
    cartella  : C:\Users\giopi\Documents\AgentWorkspace
    icona     : C:\Users\giopi\AppData\Local\agenti\freebuff.ico,0
    esiste    : SI

    nome      : Goose.lnk
    bersaglio : C:\Users\giopi\AppData\Local\Programs\Goose\Goose.exe
    argomenti : 
    cartella  : C:\Users\giopi\AppData\Local\Programs\Goose
    icona     : C:\Users\giopi\AppData\Local\Programs\Goose\Goose.exe,0
    esiste    : SI

    nome      : Handy.lnk
    bersaglio : C:\Users\giopi\AppData\Local\Handy\handy.exe
    argomenti : 
    cartella  : C:\Users\giopi\AppData\Local\Handy
    icona     : ,0
    esiste    : SI

    nome      : Hermes.lnk
    bersaglio : C:\Users\giopi\AppData\Local\hermes\bin\hermes.exe
    argomenti : 
    cartella  : %USERPROFILE%\Documents\AgentWorkspace
    icona     : C:\Users\giopi\AppData\Local\AgentiDesktop\icone\hermes.ico,0
    esiste    : SI

    nome      : OpenClaw.lnk
    bersaglio : C:\Users\giopi\Documents\OpenClaw Chat.bat
    argomenti : 
    cartella  : C:\Users\giopi\Desktop
    icona     : C:\Users\giopi\Desktop\OpenClaw-Official-Logo-Black.ico,0
    esiste    : SI

    nome      : OpenCode.lnk
    bersaglio : C:\Users\giopi\AppData\Roaming\npm\opencode.cmd
    argomenti : 
    cartella  : C:\Users\giopi\Documents\AgentWorkspace
    icona     : C:\Users\giopi\AppData\Local\AgentiDesktop\icone\opencode.ico,0
    esiste    : NO  <<< ecco perch� Windows si lamenta

    nome      : Secondhand.lnk
    bersaglio : C:\Users\giopi\AppData\Local\Programs\Open Interpreter\bin\interpreter.exe
    argomenti : 
    cartella  : C:\Users\giopi\Documents\AgentWorkspace
    icona     : C:\Users\giopi\AppData\Local\AgentiDesktop\icone\secondhand.ico,0
    esiste    : SI

    nome      : ZCode.lnk
    bersaglio : C:\Users\giopi\AppData\Local\Programs\ZCode\ZCode.exe
    argomenti : 
    cartella  : C:\Users\giopi\AppData\Local\Programs\ZCode
    icona     : C:\Users\giopi\AppData\Local\Programs\ZCode\ZCode.exe,0
    esiste    : SI

```

### 3. dove sta opencode, davvero
```
    in WSL:
        /home/agenti/.opencode/bin/opencode   (186013824 byte, 16/10 14:02)
        /home/agenti/.opencode/bin/opencode   (186013824 byte, 16/10 14:02)
    la versione: 1.19.3

    file opencode.cmd / .bat / .exe sul lato Windows:
        /mnt/c/Users/giopi/.cache/opencode/opencode-service-13484-c7b96322.exe
```

### 4. il desktop è su OneDrive?
```
    esiste: /mnt/c/Users/giopi/Desktop
```

### 5. costruisco un avvio che non si rompe
```
    scritto: C:\Users\giopi\opencode_avvio.bat
        @echo off
        rem Avvio di OpenCode dentro WSL.
        rem Creato dal ponte: non dipende da opencode.cmd, che si sposta a ogni aggiornamento.
        rem 1. prova la distribuzione predefinita
        wsl.exe -e bash -lc "cd ~ && exec /home/agenti/.opencode/bin/opencode"
        if not errorlevel 1 goto fine
        rem 2. se non c'e', prova per nome
        wsl.exe -d Ubuntu -e bash -lc "cd ~ && exec /home/agenti/.opencode/bin/opencode"
        if not errorlevel 1 goto fine
        echo.
        echo Non sono riuscito ad aprire OpenCode. Prova a scrivere  wsl  nel menu Start,
        echo poi dentro WSL:  ~/.opencode/bin/opencode
        pause
        :fine
    collegamento nuovo: C:\Users\giopi\Desktop\OpenCode-avvio.lnk
    bersaglio        : C:\Users\giopi\opencode_avvio.bat
    il file .lnk c'è: 1700 byte
```

### 6. che fare adesso
```
    1. sul desktop adesso c'è OpenCode-avvio.lnk, che parte dal .bat: doppio clic e
       funziona anche a WSL spento.
    2. il collegamento vecchio (quello rotto) NON l'ho toccato: se il nuovo funziona,
       puoi cancellarlo tu con tasto destro, Elimina.
    3. se Windows chiede ancora qualcosa sul vecchio, rispondi di no: è quello che va via.
```

<!-- fine ripara_collegamento -->

<!-- fine ripara_collegamento -->
