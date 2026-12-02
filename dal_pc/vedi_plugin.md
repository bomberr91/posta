# Risposta a «vedi_plugin»

_02/12/2026 21:05 · FilippoPC_

## Il plugin della catena, riga per riga — 02/12/2026 21:05

### /mnt/c/Users/giopi/.config/opencode/plugins/cervello-fallback.js — 120 righe, 4105 byte
```javascript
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
  27|   { providerID: "cervello", id: "deepseek" },
  28|   { providerID: "cervello", id: "code" },
  29| ]
  30| 
  31| const LOG = join(homedir(), ".config", "opencode", "cervello-fallback.log")
  32| 
  33| // Solo i casi "quota/limite": un timeout o un errore di rete transitorio
  34| // deve restare in mano ai retry normali di OpenCode, senza cambiare provider.
  35| const RETRY_TYPES = new Set([
  36|   "provider.free-limit",
  37|   "provider.quota",
  38|   "provider.budget-limit",
  39|   "provider.go-limit",
  40|   "provider.chatgpt-limit",
  41|   "provider.chatgpt-workspace-limit",
  42|   "provider.rate-limit",
  43| ])
  44| 
  45| const RETRY_PATTERNS = [
  46|   /free.?usage.?limit/i,
  47|   /usage.?limit/i,
  48|   /quota/i,
  49|   /exceeded/i,
  50|   /rate.?limit/i,
  51|   /too.?many.?requests/i,
  52|   /(?:^|\D)429(?:\D|$)/,
  53| ]
  54| 
  55| function log(msg) {
  56|   try {
  57|     appendFileSync(LOG, `[${new Date().toISOString()}] ${msg}\n`)
  58|   } catch {}
  59| }
  60| 
  61| function shouldFallback(error) {
  62|   if (!error || typeof error !== "object") return false
  63|   if (typeof error.status === "number" && [402, 429, 503].includes(error.status)) return true
  64|   if (typeof error.type === "string" && RETRY_TYPES.has(error.type)) return true
  65|   const text = [error.type, error.message, error.response?.body].filter(Boolean).join(" ")
  66|   return RETRY_PATTERNS.some((re) => re.test(text))
  67| }
  68| 
  69| function indice(modello) {
  70|   if (!modello) return -1
  71|   return CATENA.findIndex((m) => m.providerID === modello.providerID && m.id === modello.id)
  72| }
  73| 
  74| function prossimo(modello) {
  75|   const i = indice(modello)
  76|   if (i === -1) {
  77|     // non e' in catena: si parte dal primo, ma non da se stesso
  78|     const primo = CATENA[0]
  79|     if (primo.providerID === modello?.providerID && primo.id === modello?.id) {
  80|       return CATENA[1]
  81|     }
  82|     return primo
  83|   }
  84|   return CATENA[i + 1] // undefined quando siamo in fondo
  85| }
  86| 
  87| export default {
  88|   id: "cervello-fallback",
  89|   async setup(ctx) {
  90|     log(
  91|       `plugin V2 caricato (catena: ${CATENA.map((m) => `${m.providerID}/${m.id}`).join(" -> ")})`,
  92|     )
  93| 
  94|     await ctx.session.hook("retry", async (event) => {
  95|       try {
  96|         if (!event || typeof event.sessionID !== "string") return
  97|         if (!shouldFallback(event.error)) return
  98| 
  99|         const dopo = prossimo(event.model)
 100|         if (!dopo) {
 101|           log(`catena finita su ${event.model?.providerID}/${event.model?.id}`)
 102|           return
 103|         }
 104|         // mai riswitchare sullo stesso modello: sarebbe un loop
 105|         if (event.model && dopo.providerID === event.model.providerID && dopo.id === event.model.id) {
 106|           return
 107|         }
 108| 
 109|         await ctx.session.switchModel({ sessionID: event.sessionID, model: dopo })
 110|         event.decision = { retry: true, delay: 0 }
 111|         log(
 112|           `tentativo ${event.attempt}: ${event.error?.type ?? "errore"} ` +
 113|             `(${event.model?.providerID}/${event.model?.id}) -> ${dopo.providerID}/${dopo.id}`,
 114|         )
 115|       } catch (e) {
 116|         log(`errore hook retry: ${e?.stack ?? e?.message ?? String(e)}`)
 117|       }
 118|     })
 119|   },
 120| }
```

### le liste di modelli che ci sono dentro (solo le righe utili)
```
    1:// cervello-fallback.js — plugin OpenCode V2 (2.x)
    7://   2. cervello/deepseek          DeepSeek V4 Flash gratis via Inferbase
    8://   3. cervello/code                       groq -> nvidia -> typhoon -> blockrun -> anyapi
    9://   4. cervello/code                     solo keyless/free
    19:// Log: ~/.config/opencode/cervello-fallback.log
    25:const CATENA = [
    29:]
    31:const LOG = join(homedir(), ".config", "opencode", "cervello-fallback.log")
    35:const RETRY_TYPES = new Set([
    43:])
    45:const RETRY_PATTERNS = [
    53:]
    57:    appendFileSync(LOG, `[${new Date().toISOString()}] ${msg}\n`)
    63:  if (typeof error.status === "number" && [402, 429, 503].includes(error.status)) return true
    65:  const text = [error.type, error.message, error.response?.body].filter(Boolean).join(" ")
    78:    const primo = CATENA[0]
    80:      return CATENA[1]
    84:  return CATENA[i + 1] // undefined quando siamo in fondo
    88:  id: "cervello-fallback",
```

### controllo di sintassi
```
    /mnt/c/Users/giopi/.config/opencode/plugins/cervello-fallback.js : sintassi OK
```

<!-- fine vedi_plugin -->

<!-- fine vedi_plugin -->
