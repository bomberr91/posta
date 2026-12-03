# Risposta a «dentro_opencode_npm»

_03/12/2026 10:07 · FilippoPC_

## Dentro l'opencode di npm — 03/12/2026 10:07

### 1. i tre lanciatori che ha scritto npm
```
    --- opencode.cmd ---
        @ECHO off
        GOTO start
        :find_dp0
        SET dp0=%~dp0
        EXIT /b
        :start
        SETLOCAL
        CALL :find_dp0
        "%dp0%\node_modules\opencode-ai\bin\opencode.exe"   %*
    --- opencode.ps1 ---
        #!/usr/bin/env pwsh
        $basedir=Split-Path $MyInvocation.MyCommand.Definition -Parent
        
        $exe=""
        if ($PSVersionTable.PSVersion -lt "6.0" -or $IsWindows) {
          # Fix case when both the Windows and Linux builds of Node
          # are installed in the same directory
          $exe=".exe"
        }
        # Support pipeline input
        if ($MyInvocation.ExpectingInput) {
          $input | & "$basedir/node_modules/opencode-ai/bin/opencode.exe"   $args
        } else {
          & "$basedir/node_modules/opencode-ai/bin/opencode.exe"   $args
        }
        exit $LASTEXITCODE
    --- opencode ---
        #!/bin/sh
        basedir=$(dirname "$(echo "$0" | sed -e 's,\\,/,g')")
        
        case `uname` in
            *CYGWIN*|*MINGW*|*MSYS*)
                if command -v cygpath > /dev/null 2>&1; then
                    basedir=`cygpath -w "$basedir"`
                fi
            ;;
        esac
        
        exec "$basedir/node_modules/opencode-ai/bin/opencode.exe"   "$@"
```

### 2. cosa dichiara il pacchetto
```
    name:                  "opencode-ai"
    version:               "1.19.6"
    bin:                   {"opencode": "./bin/opencode.exe"}
    os:                    ["darwin", "linux", "win32"]
    cpu:                   ["arm64", "x64"]
    optionalDependencies:  {"opencode-linux-arm64-musl": "1.19.6", "opencode-linux-x64-baseline": "1.19.6", "opencode-darwin-x64": "1.19.6", "opencode-linux-x64-musl": "1.19.6", "opencode-windows-arm64": "1.
    scripts:               {"postinstall": "node ./postinstall.mjs"}
```

### 3. cosa c'è dentro (due livelli)
```
    total 16
    drwxrwxrwx 1 agenti agenti 4096 Dec  3 10:05 .
    drwxrwxrwx 1 agenti agenti 4096 Dec  3 10:06 ..
    -rwxrwxrwx 1 agenti agenti 1065 Dec  3 10:05 LICENSE
    drwxrwxrwx 1 agenti agenti 4096 Dec  3 10:06 bin
    drwxrwxrwx 1 agenti agenti 4096 Dec  3 10:05 node_modules
    -rwxrwxrwx 1 agenti agenti  812 Dec  3 10:05 package.json
    -rwxrwxrwx 1 agenti agenti 5496 Dec  3 10:05 postinstall.mjs

    /mnt/c/Users/giopi/AppData/Roaming/npm/node_modules/opencode-ai/bin/
        opencode.exe
    /mnt/c/Users/giopi/AppData/Roaming/npm/node_modules/opencode-ai/node_modules/
        opencode-windows-x64
        opencode-windows-x64-baseline

    file eseguibili o javascript dentro il pacchetto (max 3 livelli):
        /mnt/c/Users/giopi/AppData/Roaming/npm/node_modules/opencode-ai/bin/opencode.exe
        /mnt/c/Users/giopi/AppData/Roaming/npm/node_modules/opencode-ai/postinstall.mjs

    pacchetti di piattaforma accanto (win32/linux):
        @opencode
        opencode-ai
```

### 4. la prova: chiedo la versione a quello che c'è
```
    candidato: /mnt/c/Users/giopi/AppData/Roaming/npm/node_modules/opencode-ai/bin/opencode.exe
    uscita:
        "\"C:\Users\giopi\AppData\Roaming\npm\node_modules\opencode-ai\bin\opencode.exe\"" non � riconosciuto come comando interno o esterno,
         un programma eseguibile o un file batch.
    versione riconosciuta: (nessuna)
```

### 5. decisione
```
    ✗ non c'è niente, dentro il pacchetto npm, che risponda a --version.
      Il collegamento resta sul .bat che parte da WSL (1.19.3) e FUNZIONA:
      non tocco più niente da solo.
      Le vie per avere l'opencode di Windows, se lo vuoi:
        - installare l'ultimo Node e rifare: npm install -g opencode-ai --allow-scripts=opencode-ai
        - oppure usare l'installer ufficiale da opencode.ai (che non passa da npm)
```

### 6. quello che il desktop fa adesso
```
    OpenCode.lnk  C:\Users\giopi\opencode_avvio.bat
    cartella     : C:\Users\giopi\Documents\AgentWorkspace
    esiste       : SI
```

<!-- fine dentro_opencode_npm -->

<!-- fine dentro_opencode_npm -->
