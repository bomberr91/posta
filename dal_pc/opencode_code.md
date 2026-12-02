# Risposta a «opencode_code»

_02/12/2026 16:04 · FilippoPC_

## Pack «code» — 02/12/2026 16:04

### 1. gruppo `code` nel cervello
- copia di sicurezza: `/home/agenti/posta/portiere_gruppi.txt.bak_20261202_1604`
- riga scritta (12 membri, da sostituita)

```
 1. mistral/codestral-latest
 2. nscale/Qwen/Qwen3.8-27B
 3. nscale/zai-org/GLM-5.3
 4. xkiro/qwen/qwen3-coder-plus:free
 5. sail/zai-org/GLM-5.3
 6. sail/moonshotai/Kimi-K3.1-Pro
 7. groq/qwen/qwen3.8-27b
 8. cloudflare/@cf/meta/llama-3.3-70b-instruct-fp8-fast
 9. cohere/command-r-plus-08-2024
10. sealion/aisingapore/Qwen-SEA-LION-v4-32B-IT
11. nvidia/nvidia/nemotron-3-ultra-550b-a55b
12. llmtr/nvidia/nemotron-3-ultra-550b-a55b
```

### 2. configurazioni di OpenCode
- `/home/agenti/.config/opencode/opencode.json`
    backup: `/home/agenti/.config/opencode/opencode.json.bak_20261202_1604`
    modello predefinito: "cervello/deepseek" (invariato)
    cervello: modelli = code, deepseek
- `/home/agenti/.config/opencode/opencode.jsonc`
    backup: `/home/agenti/.config/opencode/opencode.jsonc.bak_20261202_1604`
    modello predefinito: "cervello/deepseek" (invariato)
    cervello: modelli = code, deepseek
- `/mnt/c/Users/giopi/.config/opencode/opencode.json`
    backup: `/mnt/c/Users/giopi/.config/opencode/opencode.json.bak_20261202_1604`
    modello predefinito: "cervello/deepseek" (invariato)
    cervello: modelli = code, deepseek
- `/mnt/c/Users/giopi/.config/opencode/opencode.jsonc`
    backup: `/mnt/c/Users/giopi/.config/opencode/opencode.jsonc.bak_20261202_1604`
    modello predefinito: "cervello/deepseek" (invariato)
    cervello: modelli = code, deepseek

### 3. prova vera: chiedo al cervello il pack code, e guardo chi risponde
- domanda: «Correggi e restituisci solo il codice: def somma(a, b): return a - b»
  - modello servito: **codestral-latest (riserva Mistral)**
  - testo: 'Ecco il codice corretto:\n\n```python\ndef somma(a, b):\n    return a + b\n```'
  - ha del codice: sì
- domanda: «Scrivi una funzione Python che rovescia una stringa. Solo il codice.»
  - modello servito: **codestral-latest (riserva Mistral)**
  - testo: '```python\ndef rovescia_stringa(s):\n    return s[::-1]\n```'
  - ha del codice: sì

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
    "apiKey": "sk-…11 caratteri"
   },
   "models": {
    "deepseek": {
     "name": "DeepSeek (scala: opencode free → free dei provider → v4.1 flash)"
    },
    "code": {
     "name": "Code (scala: codestral → generali 1M → rinforzi veloci)"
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
    "apiKey": "cer…8 caratteri"
   },
   "models": {
    "deepseek": {
     "name": "DeepSeek (scala: opencode free → free dei provider → v4.1 flash)"
    },
    "code": {
     "name": "Code (scala: codestral → generali 1M → rinforzi veloci)"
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
    "apiKey": "cer…8 caratteri"
   },
   "models": {
    "deepseek": {
     "name": "DeepSeek (scala: opencode free → free dei provider → v4.1 flash)"
    },
    "code": {
     "name": "Code (scala: codestral → generali 1M → rinforzi veloci)"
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
    "apiKey": "loc…5 caratteri"
   },
   "models": {
    "deepseek": {
     "name": "DeepSeek (scala: opencode free → free dei provider → v4.1 flash)"
    },
    "code": {
     "name": "Code (scala: codestral → generali 1M → rinforzi veloci)"
    }
   }
  }
 },
 "model": "cervello/deepseek"
}
```

<!-- fine opencode_code -->

<!-- fine opencode_code -->
