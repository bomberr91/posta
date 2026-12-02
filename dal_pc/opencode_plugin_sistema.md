# Risposta a «opencode_plugin_sistema»

_02/12/2026 18:17 · FilippoPC_

## La catena del plugin, sistemata — 02/12/2026 18:17

### 1. i file del plugin
- `/mnt/c/Users/giopi/.config/opencode/plugins/cervello-fallback.js` — 121 righe, ultima modifica 02/12 17:43

### 2. la catena: com'e' adesso e come diventerebbe

#### `/mnt/c/Users/giopi/.config/opencode/plugins/cervello-fallback.js` — 121 righe

righe della catena (com'e' adesso):
```js
  4| // scende lungo una CATENA di ripieghi, TUTTI GRATIS, in quest'ordine:
  7| //   2. cervello/deepseek          DeepSeek V4 Flash gratis via Inferbase
  8| //   3. cervello/code                       groq -> nvidia -> typhoon -> blockrun -> anyapi
  9| //   4. cervello/code                     solo keyless/free
 25| const CATENA = [
 26|   { providerID: "opencode", id: "deepseek-v4.1-flash-free" },
 27|   { providerID: "cervello", id: "deepseek-v4-flash" },
 28|   { providerID: "cervello", id: "code" },
 29|   { providerID: "cervello", id: "gratis" },
 72|   return CATENA.findIndex((m) => m.providerID === modello.providerID && m.id === modello.id)
 79|     const primo = CATENA[0]
 80|     if (primo.providerID === modello?.providerID && primo.id === modello?.id) {
 81|       return CATENA[1]
 85|   return CATENA[i + 1] // undefined quando siamo in fondo
 89|   id: "cervello-fallback",
 92|       `plugin V2 caricato (catena: ${CATENA.map((m) => `${m.providerID}/${m.id}`).join(" -> ")})`,
102|           log(`catena finita su ${event.model?.providerID}/${event.model?.id}`)
106|         if (event.model && dopo.providerID === event.model.providerID && dopo.id === event.model.id) {
114|             `(${event.model?.providerID}/${event.model?.id}) -> ${dopo.providerID}/${dopo.id}`,
```

- riga 27: `deepseek-v4-flash` → `deepseek`
- riga 29: `gratis` → `code`

```diff
--- com'e' adesso
+++ come diventa
@@ -25,7 +25,7 @@
 const CATENA = [
   { providerID: "opencode", id: "deepseek-v4.1-flash-free" },
-  { providerID: "cervello", id: "deepseek-v4-flash" },
+  { providerID: "cervello", id: "deepseek" },
   { providerID: "cervello", id: "code" },
-  { providerID: "cervello", id: "gratis" },
+  { providerID: "cervello", id: "code" },
 ]
 
```

- controllo di sintassi: **OK** (node --check)

- **applicato**: copia di sicurezza in `/mnt/c/Users/giopi/.config/opencode/plugins/cervello-fallback.js.bak_catena_20261202_1817`
- la catena adesso:
```js
  4| // scende lungo una CATENA di ripieghi, TUTTI GRATIS, in quest'ordine:
  7| //   2. cervello/deepseek          DeepSeek V4 Flash gratis via Inferbase
  8| //   3. cervello/code                       groq -> nvidia -> typhoon -> blockrun -> anyapi
  9| //   4. cervello/code                     solo keyless/free
 25| const CATENA = [
 26|   { providerID: "opencode", id: "deepseek-v4.1-flash-free" },
 27|   { providerID: "cervello", id: "deepseek" },
 28|   { providerID: "cervello", id: "code" },
 29|   { providerID: "cervello", id: "code" },
 72|   return CATENA.findIndex((m) => m.providerID === modello.providerID && m.id === modello.id)
 79|     const primo = CATENA[0]
 80|     if (primo.providerID === modello?.providerID && primo.id === modello?.id) {
 81|       return CATENA[1]
 85|   return CATENA[i + 1] // undefined quando siamo in fondo
 89|   id: "cervello-fallback",
 92|       `plugin V2 caricato (catena: ${CATENA.map((m) => `${m.providerID}/${m.id}`).join(" -> ")})`,
102|           log(`catena finita su ${event.model?.providerID}/${event.model?.id}`)
106|         if (event.model && dopo.providerID === event.model.providerID && dopo.id === event.model.id) {
114|             `(${event.model?.providerID}/${event.model?.id}) -> ${dopo.providerID}/${dopo.id}`,
```

### 3. le configurazioni (mascherate)
- `/mnt/c/Users/giopi/.config/opencode/opencode.jsonc` (02/12 17:38)
    chiavi: $schema, model, provider
    voce plugin: ASSENTE (il plugin si carica lo stesso: lo dimostra il registro)
    modello predefinito: "cervello/deepseek"
    provider `cervello` · 3 modelli: catena, code, deepseek
- `/mnt/c/Users/giopi/.config/opencode/opencode.json` (27/11 11:36)
    chiavi: $schema, permission
    voce plugin: ASSENTE (il plugin si carica lo stesso: lo dimostra il registro)
    modello predefinito: non dichiarato
- `/home/agenti/.config/opencode/opencode.jsonc` (03/11 09:55)
    chiavi: $schema, mcp
    voce plugin: ASSENTE (il plugin si carica lo stesso: lo dimostra il registro)
    modello predefinito: non dichiarato
- `/home/agenti/.config/opencode/opencode.json` (02/12 17:38)
    chiavi: $schema, model, permission, provider
    voce plugin: ASSENTE (il plugin si carica lo stesso: lo dimostra il registro)
    modello predefinito: "cervello/deepseek"
    provider `cervello` · 3 modelli: catena, code, deepseek

### 4. il registro del plugin (coda)
- `/mnt/c/Users/giopi/.config/opencode/cervello-fallback.log`:
```
    [2026-12-02T13:37:45.125Z] tentativo 2: provider.internal (cervello/code) -> cervello/gratis
    [2026-12-02T16:20:38.765Z] plugin V2 caricato (catena: opencode/deepseek-v4.1-flash-free -> cervello/deepseek-v4-flash -> cervello/code -> cervello/gratis)
    [2026-12-02T16:22:26.599Z] plugin V2 caricato (catena: opencode/deepseek-v4.1-flash-free -> cervello/deepseek-v4-flash -> cervello/code -> cervello/gratis)
    [2026-12-02T16:43:24.763Z] plugin V2 caricato (catena: opencode/deepseek-v4.1-flash-free -> cervello/deepseek-v4-flash -> cervello/code -> cervello/gratis)
    [2026-12-02T16:43:24.812Z] plugin V2 caricato (catena: opencode/deepseek-v4.1-flash-free -> cervello/deepseek-v4-flash -> cervello/code -> cervello/gratis)
    [2026-12-02T17:17:51.683Z] plugin V2 caricato (catena: opencode/deepseek-v4.1-flash-free -> cervello/deepseek -> cervello/code -> cervello/code)
```

**Adesso riavvia OpenCode** e guarda il registro: deve comparire «plugin V2 caricato»
con la catena `opencode/deepseek-v4.1-flash-free -> cervello/deepseek -> cervello/code`.

<!-- fine opencode_plugin_sistema -->

<!-- fine opencode_plugin_sistema -->
