# Risposta a «ultimo_anello»

_02/12/2026 20:57 · FilippoPC_

## Ultimo anello — il pack `extra` in fondo alla catena — 02/12/2026 20:57

### 1. il pack `extra` (rifaccio il giro: è idempotente)
```
esito: fatto senza errori
    - scritta la riga del gruppo (i gradini sono 9)
    - copia di sicurezza: `portiere_gruppi.txt.bak_extra_20261202_2057`
    - `/mnt/c/Users/giopi/.config/opencode/opencode.jsonc`: modelli del cervello = catena, code, deepseek, extra · copia in `opencode.jsonc.bak_extra_20261202_2057`
    come si legge il gruppo: extra = openrouter/qwen/qwen3.8-max-0902, kilo/nvidia/nemotron-3-ultra-550b-a55b:free, dreamprompting/openrout
    referto intero del pack: /tmp/pack_extra_out.txt
```

### 2. dove sta scritta la catena
```
nessun file nomina `cervello/code`: la catena forse sta in un altro posto
(ho guardato in /home/agenti/.config/opencode)
```
### 7. la prova che il pack risponde davvero
```
codice HTTP: 200
{"choices": [{"finish_reason": "stop", "index": 0, "message": {"content": "Pronto.", "role": "assistant"}}], "model": "openrouter/nvidia/nemotron-3-ultra-550b-a55b:free (riserva DreamPrompting)", "object": "chat.completion", "provider": "chat", "usage": {"completion_tokens": 1, "estimated": true, "prompt_tokens": 8, "total_tokens": 9}}
```

### 8. chi ha risposto, secondo il registro del portiere
```
    - {"tipo": "errore-riserva", "provider": "xkiro", "modello": "qwen/qwen3-coder-plus:free", "errore": "breve", "codice": 429, "tentativo": 4, "quando": "2026-12-02 20:57:20"}
    - {"tipo": "hot-reload", "nota": "lista ricaricata: 54 provider", "quando": "2026-12-02 20:57:36"}
    - {"tipo": "richiesta", "agente": "cervello-2de5c12e398bc6e0", "politica": "gruppo:extra", "rotta": "riserva", "provider": "dreamprompting", "modello": "openrouter/nvidia/nemotron-3-ultra-550b-a55b:free", "ms": 1323, "tentativi": 1, "quando": "2026-12-02 20:57:40"}
    - {"tipo": "richiesta", "agente": "cervello-2de5c12e398bc6e0", "politica": "gruppo:extra", "rotta": "riserva", "provider": "dreamprompting", "modello": "openrouter/nvidia/nemotron-3-ultra-550b-a55b:free", "ms": 2821, "tentativi": 1, "quando": "2026-12-02 20:57:44"}
    - {"tipo": "errore-stato", "nota": "salvataggio stato fallito: [Errno 2] No such file or directory: '/home/agenti/posta/portiere_stato.json.tmp' -> '/home/agenti/posta/portiere_stato.", "quando": "2026-12-02 20:57:44"}
    - {"tipo": "richiesta", "agente": "ses_dd3e96270ffeZRGS3W7jAh03tD", "politica": "gruppo:catena", "rotta": "riserva", "provider": "sail", "modello": "moonshotai/Kimi-K3.1-Pro", "ms": 51421, "tentativi": 5, "risparmio_car": 10503, "quando": "2026-12-02 20:57:44"}
```

### 9. riepilogo
```
- gruppi dichiarati dal cervello: 6
- gradini del gruppo extra: 1 riga, 9 modelli
- il pack e' in fondo alla catena: vedi la sezione 4
```

<!-- fine ultimo_anello -->

<!-- fine ultimo_anello -->
