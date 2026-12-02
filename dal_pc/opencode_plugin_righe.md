# Risposta a «opencode_plugin_righe»

_02/12/2026 18:14 · FilippoPC_

## Dentro il plugin — 02/12/2026 18:14

### 1. i file che ci sono
- `/mnt/c/Users/giopi/.config/opencode/plugins/cervello-fallback.js` — 121 righe, ultima modifica 02/12 17:43

### 2. le configurazioni
- `/mnt/c/Users/giopi/.config/opencode/opencode.jsonc` — 26 righe, 02/12 17:38
    chiavi di primo livello: $schema, model, provider
    voce plugin: ASSENTE
    modello predefinito: "cervello/deepseek"
    provider `cervello` · 3 modelli· catena, code, deepseek
- `/mnt/c/Users/giopi/.config/opencode/opencode.json` — 23 righe, 27/11 11:36
    chiavi di primo livello: $schema, permission
    voce plugin: ASSENTE
    modello predefinito: non dichiarato
- `/home/agenti/.config/opencode/opencode.jsonc` — 16 righe, 03/11 09:55
    chiavi di primo livello: $schema, mcp
    voce plugin: ASSENTE
    modello predefinito: non dichiarato
- `/home/agenti/.config/opencode/opencode.json` — 29 righe, 02/12 17:38
    chiavi di primo livello: $schema, model, permission, provider
    voce plugin: ASSENTE
    modello predefinito: "cervello/deepseek"
    provider `cervello` · 3 modelli· catena, code, deepseek

### 3. il plugin, riga per riga (mascherato)

#### `/mnt/c/Users/giopi/.config/opencode/plugins/cervello-fallback.js`
```js
  1| // cervello-fallback.js — plugin OpenCode V2 (2.x)
  2| //
  3| // QUANDO IL MODELLO BASE FINISCE LA QUOTA FREE (429 / free-limit) la sessione
  4| // scende lungo una CATENA di ripieghi, TUTTI GRATIS, in quest'ordine:
  5| //
  6| //   1. opencode/deepseek-v4.1-flash-free   lo stesso modello, gratis (200k)
  7| //   2. cervello/deepseek          DeepSeek V4 Flash gratis via Inferbase
  8| //   3. cervello/code                       groq -> nvidia -> typhoon -> blockrun -> anyapi
  9| //   4. cervello/code                     solo keyless/free
 10| //
 11| // Ogni gradino si prova UNA volta: se anche lui e' a secco, si scende al
 12| // successivo. Arrivati in fondo non si rimbalza piu' (niente loop).
 13| //
 14| // NOTA SUI 200k: per i modelli free di opencode 200k e' il limite VERO della
 15| // fascia gratuita (quella a pagamento ha 1M). Per i modelli del cervello 200k
 16| // e' il valore di ripiego di OpenCode, che non conosce quei modelli: il limite
 17| // reale dipende dal provider che il portiere sceglie.
 18| //
 19| // Log: ~/.config/opencode/cervello-fallback.log
 20| 
 21| import { appendFileSync } from "node:fs"
 22| import { homedir } from "node:os"
 23| import { join } from "node:path"
 24| 
 25| const CATENA = [
 26|   { providerID: "opencode", id: "deepseek-v4.1-flash-free" },
 27|   { providerID: "cervello", id: "deepseek-v4-flash" },
 28|   { providerID: "cervello", id: "code" },
 29|   { providerID: "cervello", id: "gratis" },
 30| ]
 31| 
 32| const LOG = join(homedir(), ".config", "opencode", "cervello-fallback.log")
 33| 
 34| // Solo i casi "quota/limite": un timeout o un errore di rete transitorio
 35| // deve restare in mano ai retry normali di OpenCode, senza cambiare provider.
 36| const RETRY_TYPES = new Set([
 37|   "provider.free-limit",
 38|   "provider.quota",
 39|   "provider.budget-limit",
 40|   "provider.go-limit",
 41|   "provider.chatgpt-limit",
 42|   "provider.chatgpt-workspace-limit",
 43|   "provider.rate-limit",
 44| ])
 45| 
 46| const RETRY_PATTERNS = [
 47|   /free.?usage.?limit/i,
 48|   /usage.?limit/i,
 49|   /quota/i,
 50|   /exceeded/i,
 51|   /rate.?limit/i,
 52|   /too.?many.?requests/i,
 53|   /(?:^|\D)429(?:\D|$)/,
 54| ]
 55| 
 56| function log(msg) {
 57|   try {
 58|     appendFileSync(LOG, `[${new Date().toISOString()}] ${msg}\n`)
 59|   } catch {}
 60| }
 61| 
 62| function shouldFallback(error) {
 63|   if (!error || typeof error !== "object") return false
 64|   if (typeof error.status === "number" && [402, 429, 503].includes(error.status)) return true
 65|   if (typeof error.type === "string" && RETRY_TYPES.has(error.type)) return true
 66|   const text = [error.type, error.message, error.response?.body].filter(Boolean).join(" ")
 67|   return RETRY_PATTERNS.some((re) => re.test(text))
 68| }
 69| 
 70| function indice(modello) {
 71|   if (!modello) return -1
 72|   return CATENA.findIndex((m) => m.providerID === modello.providerID && m.id === modello.id)
 73| }
 74| 
 75| function prossimo(modello) {
 76|   const i = indice(modello)
 77|   if (i === -1) {
 78|     // non e' in catena: si parte dal primo, ma non da se stesso
 79|     const primo = CATENA[0]
 80|     if (primo.providerID === modello?.providerID && primo.id === modello?.id) {
 81|       return CATENA[1]
 82|     }
 83|     return primo
 84|   }
 85|   return CATENA[i + 1] // undefined quando siamo in fondo
 86| }
 87| 
 88| export default {
 89|   id: "cervello-fallback",
 90|   async setup(ctx) {
 91|     log(
 92|       `plugin V2 caricato (catena: ${CATENA.map((m) => `${m.providerID}/${m.id}`).join(" -> ")})`,
 93|     )
 94| 
 95|     await ctx.session.hook("retry", async (event) => {
 96|       try {
 97|         if (!event || typeof event.sessionID !== "string") return
 98|         if (!shouldFallback(event.error)) return
 99| 
100|         const dopo = prossimo(event.model)
101|         if (!dopo) {
102|           log(`catena finita su ${event.model?.providerID}/${event.model?.id}`)
103|           return
104|         }
105|         // mai riswitchare sullo stesso modello: sarebbe un loop
106|         if (event.model && dopo.providerID === event.model.providerID && dopo.id === event.model.id) {
107|           return
108|         }
109| 
110|         await ctx.session.switchModel({ sessionID: event.sessionID, model: dopo })
111|         event.decision = { retry: true, delay: 0 }
112|         log(
113|           `tentativo ${event.attempt}: ${event.error?.type ?? "errore"} ` +
114|             `(${event.model?.providerID}/${event.model?.id}) -> ${dopo.providerID}/${dopo.id}`,
115|         )
116|       } catch (e) {
117|         log(`errore hook retry: ${e?.stack ?? e?.message ?? String(e)}`)
118|       }
119|     })
120|   },
121| }
```

### 4. il registro del plugin (coda)
- `/mnt/c/Users/giopi/.config/opencode/cervello-fallback.log` — ultime 8 righe:
```
    [2026-12-02T12:56:53.616Z] tentativo 2: provider.free-limit (opencode/deepseek-v4.1-flash-free) -> cervello/deepseek-v4-flash
    [2026-12-02T13:03:04.417Z] tentativo 2: provider.internal (cervello/deepseek-v4-flash) -> cervello/code
    [2026-12-02T13:26:20.204Z] tentativo 2: provider.internal (cervello/code) -> cervello/gratis
    [2026-12-02T13:37:45.125Z] tentativo 2: provider.internal (cervello/code) -> cervello/gratis
    [2026-12-02T16:20:38.765Z] plugin V2 caricato (catena: opencode/deepseek-v4.1-flash-free -> cervello/deepseek-v4-flash -> cervello/code -> cervello/gratis)
    [2026-12-02T16:22:26.599Z] plugin V2 caricato (catena: opencode/deepseek-v4.1-flash-free -> cervello/deepseek-v4-flash -> cervello/code -> cervello/gratis)
    [2026-12-02T16:43:24.763Z] plugin V2 caricato (catena: opencode/deepseek-v4.1-flash-free -> cervello/deepseek-v4-flash -> cervello/code -> cervello/gratis)
    [2026-12-02T16:43:24.812Z] plugin V2 caricato (catena: opencode/deepseek-v4.1-flash-free -> cervello/deepseek-v4-flash -> cervello/code -> cervello/gratis)
```

### 5. le spie che dicono chi carica i plugin
- opencode: /home/agenti/.opencode/bin/opencode
- cartella `/mnt/c/Users/giopi/.config/opencode`:
    -rwxrwxrwx 1 agenti agenti   200 Nov 27 09:53 cli.json
    -rwxrwxrwx 1 agenti agenti    64 Oct 25 12:15 package.json
    drwxrwxrwx 1 agenti agenti  4096 Nov 27 10:08 plugins
    -rwxrwxrwx 1 agenti agenti    64 Dec  2 17:20 service.json
    -rwxrwxrwx 1 agenti agenti    64 Nov 27 09:53 service.json.rotto_1720
    · `package.json` (mascherato):
      {
        "dependencies": {
          "@opencode-ai/plugin": "1.19.4"
        }
      }
    · `cli.json` (mascherato):
      {
        "$schema": "https://opencode.ai/v2/cli.json",
        "diffs": {
          "wrap": "word"
        },
        "session": {
          "sidebar": "auto",
          "scrollbar": false,
          "thinking": "hide"
        },
        "animations": true
      }
    · `service.json` (mascherato):
      {
        "password": "***"
      }
- cartella `/home/agenti/.config/opencode`:
    -rw-r--r--  1 agenti agenti   64 Oct 19 10:32 package.json
    · `package.json` (mascherato):
      {
        "dependencies": {
          "@opencode-ai/plugin": "1.19.3"
        }
      }

<!-- fine opencode_plugin_righe -->

<!-- fine opencode_plugin_righe -->
