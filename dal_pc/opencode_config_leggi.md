# Risposta a «opencode_config_leggi»

_02/12/2026 14:53 · FilippoPC_

## Dove sta OpenCode
- opencode (Linux): 1.19.3
- cartella Windows: /mnt/c/Users/giopi/.config/opencode
- cartella Linux:   /home/agenti/.config/opencode

## File di configurazione trovati
- `/home/agenti/.config/opencode/opencode.json` · 790 byte · modificato 17/11/2026 18:49
- `/home/agenti/.config/opencode/opencode.jsonc` · 284 byte · modificato 03/11/2026 09:55
- `/mnt/c/Users/giopi/.config/opencode/opencode.json` · 461 byte · modificato 27/11/2026 11:36
- `/mnt/c/Users/giopi/.config/opencode/opencode.jsonc` · 1060 byte · modificato 02/12/2026 12:18

## Il contenuto, con i segreti mascherati

### /home/agenti/.config/opencode/opencode.json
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
    "auto": {
     "name": "Cervello (auto)"
    },
    "google/gemini-3.1-flash-lite": {
     "name": "Gemini 3.1 Flash Lite (cervello)"
    },
    "deepseek-v4-flash:free": {
     "name": "DeepSeek V4 Flash free (cervello)"
    },
    "deepseek/deepseek-v4-flash-0731free:free": {
     "name": "DeepSeek V4 0731 free (cervello)"
    }
   }
  }
 },
 "model": "cervello/deepseek-v4-flash:free",
 "permission": {
  "external_directory": "allow"
 }
}
```

### /home/agenti/.config/opencode/opencode.jsonc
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
 }
}
```

### /mnt/c/Users/giopi/.config/opencode/opencode.json
```json
{
 "$schema": "https://opencode.ai",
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
 }
}
```

### /mnt/c/Users/giopi/.config/opencode/opencode.jsonc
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
    "migliore": {
     "name": "Cervello - migliore (best-reasoning, tutte le chiavi)"
    },
    "code": {
     "name": "Cervello - code (coding)"
    },
    "forte": {
     "name": "Cervello - forte"
    },
    "rinforzi": {
     "name": "Cervello - rinforzi"
    },
    "auto": {
     "name": "Cervello - auto"
    },
    "gratis": {
     "name": "Cervello - gratis (solo keyless/free)"
    },
    "veloce": {
     "name": "Cervello - veloce (best-fast)"
    },
    "deepseek-v4-flash": {
     "name": "Cervello - DeepSeek V4 Flash (gratis)",
     "limit": {
      "context": 1048576,
      "output": 384000
     }
    }
   }
  }
 }
}
```

## Altri file utili (solo i NOMI dei provider, nessun valore)
- `/home/agenti/.local/share/opencode/auth.json` → provider configurati: opencode
- `/mnt/c/Users/giopi/.local/share/opencode/auth.json` → provider configurati: opencode

## I modelli nominati nella configurazione: esistono ancora nel roster corretto?
- ✅ `auto` — è nella lista del Portiere
- ❌ `cervello/deepseek-v4-flash:free` — NON è nella lista: questa composizione è da rifare
- ✅ `code` — è nella lista del Portiere
- ✅ `deepseek-v4-flash` — è nella lista del Portiere
- ✅ `deepseek-v4-flash:free` — è nella lista del Portiere
- ❌ `deepseek/deepseek-v4-flash-0731free:free` — NON è nella lista: questa composizione è da rifare
- ❌ `forte` — NON è nella lista: questa composizione è da rifare
- ❌ `google/gemini-3.1-flash-lite` — NON è nella lista: questa composizione è da rifare
- ✅ `gratis` — è nella lista del Portiere
- ✅ `migliore` — è una politica del Portiere (va sempre bene)
- ❌ `rinforzi` — NON è nella lista: questa composizione è da rifare
- ✅ `veloce` — è una politica del Portiere (va sempre bene)

## Che cosa risponde il Portiere adesso (127.0.0.1:20129)
- cervello ACCESO


<!-- fine opencode_config_leggi -->

<!-- fine opencode_config_leggi -->
