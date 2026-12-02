# Risposta a «pack_extra»

_02/12/2026 20:56 · FilippoPC_

## Pack `extra` — il meglio di ogni provider fuori catena · 02/12/2026 20:56

### 1. il gruppo `extra` nel cervello
- scritta la riga del gruppo (i gradini sono 9)
- copia di sicurezza: `portiere_gruppi.txt.bak_extra_20261202_2056`
- come si legge adesso:
    67:extra = openrouter/qwen/qwen3.8-max-0902, kilo/nvidia/nemotron-3-ultra-550b-a55b:free, dreamprompting/openrouter/nvidia/nemotron-3-ultra-550b-a55b:free, electronhub/gpt-4o, unorouter/gpt-oss-120b:free, gemini/gemini-flash-lite-latest, routeway/gemma-4-26b-a
- gli altri gruppi (non li ho toccati):
    code forte rinforzi deepseek catena extra 

### 2. il modello `cervello/extra` in OpenCode
- `/mnt/c/Users/giopi/.config/opencode/opencode.jsonc`: modelli del cervello = catena, code, deepseek, extra · copia in `opencode.jsonc.bak_extra_20261202_2056`
  (modello predefinito lasciato com'era: "cervello/deepseek")
- `/home/agenti/.config/opencode/opencode.json`: modelli del cervello = catena, code, deepseek, extra · copia in `opencode.json.bak_extra_20261202_2056`
  (modello predefinito lasciato com'era: "cervello/deepseek")

### 3. il cervello lo ha preso? (hot-reload dei gruppi)
- gruppi dichiarati da /salute: 5

### 4. la prova vera: una domanda al pack `extra`
- tempo: 6 s
```json
{"choices": [{"finish_reason": "stop", "index": 0, "message": {"content": "OK", "role": "assistant", "tool_calls": null}}], "created": 1796241394, "id": "dc021f587f4d4e98a6814715095889cf", "model": "openrouter/nvidia/nemotron-3-ultra-550b-a55b:free (riserva DreamPrompting)", "object": "chat.completion", "provider": "codestral", "usage": {"completion_tokens": 2, "completion_tokens_details": {"reasoning_tokens": 0}, "prompt_tokens": 114, "prompt_tokens_details": {"cached_tokens": 0}, "service_tier": "standard", "total_tokens": 116}}

```

- chi ha risposto, secondo il registro del portiere:
    - 2026-12-02 20:54:11 · richiesta · nscale · 8908ms
    - 2026-12-02 20:54:17 · richiesta · nscale · 4956ms
    - 2026-12-02 20:56:28 · hot-reload · ? · ?ms
    - 2026-12-02 20:56:33 · igiene · openrouter · ?ms
    - 2026-12-02 20:56:33 · errore-riserva · kilo · ?ms
    - 2026-12-02 20:56:36 · richiesta · dreamprompting · 5932ms

### 5. se un giorno questo pack va rimesso
```
bash /home/agenti/posta/fatti/pack_extra.sh
```

<!-- fine pack_extra -->

<!-- fine pack_extra -->
