# Risposta a «cervello_extra»

_02/12/2026 21:06 · FilippoPC_

## L'anello `extra` in fondo alla catena del plugin — 02/12/2026 21:06

### 1. il pack `extra` esiste ancora?
```
gradini del gruppo extra: 9
/mnt/c/Users/giopi/.config/opencode/opencode.jsonc : il modello extra c'è
/home/agenti/.config/opencode/opencode.json : il modello extra c'è
```

### 2. la catena prima
```
· /mnt/c/Users/giopi/.config/opencode/plugins/cervello-fallback.js  (la copia di prima, se c'è)
const CATENA = [
  { providerID: "opencode", id: "deepseek-v4.1-flash-free" },
  { providerID: "cervello", id: "deepseek" },
  { providerID: "cervello", id: "code" },
]

```

### 3. cosa ho fatto
```
- /mnt/c/Users/giopi/.config/opencode/plugins/cervello-fallback.js
    aggiunto in fondo a `CATENA`: { providerID: "cervello", id: "extra" }
    copia: cervello-fallback.js.bak_cervello_extra_20261202_2106
    controllo: node --check: sintassi ok
```

### 4. la catena dopo
```
· /mnt/c/Users/giopi/.config/opencode/plugins/cervello-fallback.js
const CATENA = [
  { providerID: "opencode", id: "deepseek-v4.1-flash-free" },
  { providerID: "cervello", id: "deepseek" },
  { providerID: "cervello", id: "code" },
  { providerID: "cervello", id: "extra" },
]

```

### 5. se un giorno va rimesso com'era
```
cp /mnt/c/Users/giopi/.config/opencode/plugins/cervello-fallback.js.bak_cervello_extra_20261202_2106 /mnt/c/Users/giopi/.config/opencode/plugins/cervello-fallback.js
```

### 6. il registro del plugin (qui si legge la catena caricata)
```
· /mnt/c/Users/giopi/.config/opencode/cervello-fallback.log
    [2026-12-02T17:59:19.703Z] plugin V2 caricato (catena: opencode/deepseek-v4.1-flash-free -> cervello/deepseek -> cervello/code)
    [2026-12-02T18:31:54.273Z] plugin V2 caricato (catena: opencode/deepseek-v4.1-flash-free -> cervello/deepseek -> cervello/code)
    [2026-12-02T20:06:06.382Z] plugin V2 caricato (catena: opencode/deepseek-v4.1-flash-free -> cervello/deepseek -> cervello/code -> cervello/extra)
    (la riga con la catena nuova comparirà alla prossima apertura di OpenCode)

```

### 7. il pack risponde ancora?
```
{"choices": [{"finish_reason": "stop", "index": 0, "message": {"content": "Pronto.", "role": "assistant"}}], "model": "openrouter/nvidia/nemotron-3-ultra-550b-a55b:free (riserva DreamPrompting)", "object": "chat.completion", "provider": "chat", "usage": {"completion_tokens": 1, "estimated": true, "prompt_tokens": 5, "total_tokens": 6}}
```

<!-- fine cervello_extra -->

<!-- fine cervello_extra -->
