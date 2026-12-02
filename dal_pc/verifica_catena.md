# Risposta a «verifica_catena»

_02/12/2026 18:53 · FilippoPC_

## Verifica della catena — 02/12/2026 18:53

### 1. la catena scritta nel plugin (nomi dei modelli)
```
25:const CATENA = [
26:  { providerID: "opencode", id: "deepseek-v4.1-flash-free" },
27:  { providerID: "cervello", id: "deepseek" },
28:  { providerID: "cervello", id: "code" },
29:  { providerID: "cervello", id: "code" },
72:  return CATENA.findIndex((m) => m.providerID === modello.providerID && m.id === modello.id)
80:    if (primo.providerID === modello?.providerID && primo.id === modello?.id) {
92:      `plugin V2 caricato (catena: ${CATENA.map((m) => `${m.providerID}/${m.id}`).join(" -> ")})`,
102:          log(`catena finita su ${event.model?.providerID}/${event.model?.id}`)
106:        if (event.model && dopo.providerID === event.model.providerID && dopo.id === event.model.id) {
114:            `(${event.model?.providerID}/${event.model?.id}) -> ${dopo.providerID}/${dopo.id}`,
```

### 2. copie di sicurezza del plugin (le mie)
- cervello-fallback.js
- cervello-fallback.js.bak_catena_20261202_1817
- cervello-fallback.v1.bak

### 3. il registro del plugin (ultime 8 righe)
```
[2026-12-02T13:26:20.204Z] tentativo 2: provider.internal (cervello/code) -> cervello/gratis
[2026-12-02T13:37:45.125Z] tentativo 2: provider.internal (cervello/code) -> cervello/gratis
[2026-12-02T16:20:38.765Z] plugin V2 caricato (catena: opencode/deepseek-v4.1-flash-free -> cervello/deepseek-v4-flash -> cervello/code -> cervello/gratis)
[2026-12-02T16:22:26.599Z] plugin V2 caricato (catena: opencode/deepseek-v4.1-flash-free -> cervello/deepseek-v4-flash -> cervello/code -> cervello/gratis)
[2026-12-02T16:43:24.763Z] plugin V2 caricato (catena: opencode/deepseek-v4.1-flash-free -> cervello/deepseek-v4-flash -> cervello/code -> cervello/gratis)
[2026-12-02T16:43:24.812Z] plugin V2 caricato (catena: opencode/deepseek-v4.1-flash-free -> cervello/deepseek-v4-flash -> cervello/code -> cervello/gratis)
[2026-12-02T17:17:51.683Z] plugin V2 caricato (catena: opencode/deepseek-v4.1-flash-free -> cervello/deepseek -> cervello/code -> cervello/code)
[2026-12-02T17:17:51.722Z] plugin V2 caricato (catena: opencode/deepseek-v4.1-flash-free -> cervello/deepseek -> cervello/code -> cervello/code)
```

### 4. i pack del cervello (devono essere deepseek e code)
- `/mnt/c/Users/giopi/.config/opencode/opencode.jsonc`: "code" "deepseek" 
- `/mnt/c/Users/giopi/.config/opencode/opencode.json`: 

### 5. il repository (le commit ferme adesso devono essere salite)
8a260e7 postino 02/12 18:18
ef9756a postino 02/12 18:17
4a1c606 verifica: catena, registro e commit ferme (solo lettura)
d2a02ef catena plugin: tolgo anche il gradino doppione (code due volte)

referti rimasti in locale e non ancora pubblicati:
8a260e7 postino 02/12 18:18
ef9756a postino 02/12 18:17
4a1c606 verifica: catena, registro e commit ferme (solo lettura)

### 6. il gruppo catena nel cervello
```
65:catena = opencode/deepseek-v4.1-flash-free, septorlabs/deepseek-v4.1-flash-free, inferbase/deepseek-v4-1-flash, inferbase/deepseek-v4-1-flash-1017, blazeapi/free/deepseek-v4.1-flash, blazeapi/free/
```

<!-- fine verifica_catena -->

<!-- fine verifica_catena -->
