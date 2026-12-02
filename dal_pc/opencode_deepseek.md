# Risposta a «opencode_deepseek»

_02/12/2026 15:25 · FilippoPC_

## Scala DeepSeek — 02/12/2026 15:25

### 1. gruppo `deepseek` nel cervello
- copia di sicurezza: `/home/agenti/posta/portiere_gruppi.txt.bak_20261202_1525`
- riga scritta (9 membri, da aggiunta)

```
 1. opencode/deepseek-v4.1-flash-free
 2. septorlabs/deepseek-v4.1-flash-free
 3. inferbase/deepseek-v4-1-flash
 4. inferbase/deepseek-v4-1-flash-1017
 5. blazeapi/free/deepseek-v4.1-flash
 6. blazeapi/free/deepseek-v4.1-flash-1017
 7. blazeapi/free/deepseek-v4.1-flash-free
 8. orcarouter/deepseek/deepseek-v4.1-flash-free
 9. inferbase/deepseek-v3
```

### 2. configurazioni di OpenCode
- `/home/agenti/.config/opencode/opencode.json`
    backup: `/home/agenti/.config/opencode/opencode.json.bak_20261202_1525`
    modello predefinito: "cervello/deepseek-v4-flash:free" → **cervello/deepseek**
    cervello: 1 modello (`deepseek` = la scala)
- `/home/agenti/.config/opencode/opencode.jsonc`
    backup: `/home/agenti/.config/opencode/opencode.jsonc.bak_20261202_1525`
    modello predefinito: null → **cervello/deepseek**
    cervello: 1 modello (`deepseek` = la scala)
- `/mnt/c/Users/giopi/.config/opencode/opencode.json`
    backup: `/mnt/c/Users/giopi/.config/opencode/opencode.json.bak_20261202_1525`
    modello predefinito: null → **cervello/deepseek**
    cervello: 1 modello (`deepseek` = la scala)
- `/mnt/c/Users/giopi/.config/opencode/opencode.jsonc`
    backup: `/mnt/c/Users/giopi/.config/opencode/opencode.jsonc.bak_20261202_1525`
    modello predefinito: null → **cervello/deepseek**
    cervello: 1 modello (`deepseek` = la scala)

### 3. prova vera: chiedo a OpenCode la scala, e guardo chi risponde
- modello servito: **deepseek-v4.1-flash-free (riserva Septor Labs)**
- testo: 'OK'
- token: 52

### 4. come sono rimaste le configurazioni (segreti mascherati)

`/home/agenti/.config/opencode/opencode.json`:
```json
{
 "$schema": "https://opencode.ai/config.json",
 "provider": {
  "cervello": {
   "npm": "@ai-sdk/openai-compatible",
   "name": "Cervello",
   "options": {
    "baseURL": "http://127.0.0.1:20129/v1",
    "apiKey": "<nascosto>"
   },
   "models": {
    "deepseek": {
     "name": "DeepSeek (scala: opencode free → free dei provider → v4.1 flash)"
    }
   }
  }
 },
 "model": "cervello/deepseek",
 "permission": {
  "external_directory": "allow"
 }
}
```

`/home/agenti/.config/opencode/opencode.jsonc`:
```json
{
 "$schema": "https://opencode.ai/config.json",
 "mcp": {
  "chrome-devtools": {
   "type": "local",
   "command": [
    "npx",
    "-y",
    "chrome-devtools-mcp@latest",
    "--browserUrl=http://127.0.0.1:18800"
   ],
   "enabled": true
  }
 },
 "provider": {
  "cervello": {
   "npm": "@ai-sdk/openai-compatible",
   "name": "Cervello (locale)",
   "options": {
    "baseURL": "http://127.0.0.1:20129/v1",
    "apiKey": "<nascosto>"
   },
   "models": {
    "deepseek": {
     "name": "DeepSeek (scala: opencode free → free dei provider → v4.1 flash)"
    }
   }
  }
 },
 "model": "cervello/deepseek"
}
```

`/mnt/c/Users/giopi/.config/opencode/opencode.json`:
```json
{
 "$schema": "https://opencode.ai/config.json",
 "permission": {
  "read": "allow",
  "edit": "allow",
  "glob": "allow",
  "grep": "allow",
  "list": "allow",
  "external_directory": "ask",
  "doom_loop": "ask",
  "bash": {
   "*": "ask",
   "dir *": "allow",
   "ls *": "allow",
   "git status*": "allow",
   "git diff*": "allow",
   "rm *": "deny",
   "del *": "deny",
   "taskkill *": "deny"
  }
 },
 "provider": {
  "cervello": {
   "npm": "@ai-sdk/openai-compatible",
   "name": "Cervello (locale)",
   "options": {
    "baseURL": "http://127.0.0.1:20129/v1",
    "apiKey": "<nascosto>"
   },
   "models": {
    "deepseek": {
     "name": "DeepSeek (scala: opencode free → free dei provider → v4.1 flash)"
    }
   }
  }
 },
 "model": "cervello/deepseek"
}
```

`/mnt/c/Users/giopi/.config/opencode/opencode.jsonc`:
```json
{
 "$schema": "https://opencode.ai/config.json",
 "provider": {
  "cervello": {
   "npm": "@ai-sdk/openai-compatible",
   "name": "Cervello (fallback locale)",
   "options": {
    "baseURL": "http://127.0.0.1:20129/v1",
    "apiKey": "<nascosto>"
   },
   "models": {
    "deepseek": {
     "name": "DeepSeek (scala: opencode free → free dei provider → v4.1 flash)"
    }
   }
  }
 },
 "model": "cervello/deepseek"
}
```

<!-- fine opencode_deepseek -->

<!-- fine opencode_deepseek -->
