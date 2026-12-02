# Risposta a «collaudo_pack»

_02/12/2026 19:06 · FilippoPC_

## Collaudo dei pack — 02/12/2026 19:06

### 0. il cervello è su?
{"ok": true, "nome": "Portiere", "porta": 20129, "f3": true, "provider": 54, "gruppi": 5, "regole": 0, "motore": true, "riserva": 7, "struttura": []}

### pack `deepseek`
- gradini dichiarati: 1
- tempo: 9 s
- risposta grezza (primi 500 caratteri):
```json
{"id": "chatcmpl-", "object": "chat.completion", "created": 1796234771, "model": "deepseek-v4.1-flash-free (riserva Septor Labs)", "choices": [{"index": 0, "message": {"role": "assistant", "content": "OK", "reasoning": "We need answer only \"OK\". Need comply."}, "finish_reason": "stop"}], "usage": {"prompt_tokens": 40, "completion_tokens": 12, "total_tokens": 52, "cost": 0, "cost_details": {"charged_usd": 0, "provider_estimated_usd": null, "cache_discount_usd": 0, "route": "septor-inference", "
```

### pack `code`
- gradini dichiarati: 1
- tempo: 0 s
- risposta grezza (primi 500 caratteri):
```json
{"id": "9486bcd3d7cf40afba88fdbdca133c6e", "created": 1796234771, "model": "codestral-latest (riserva Mistral)", "usage": {"prompt_tokens": 12, "total_tokens": 14, "completion_tokens": 2, "prompt_tokens_details": {"cached_tokens": 0}, "completion_tokens_details": {"reasoning_tokens": 0}, "service_tier": "standard"}, "object": "chat.completion", "choices": [{"index": 0, "finish_reason": "stop", "message": {"role": "assistant", "tool_calls": null, "content": "OK"}}]}

```

### pack `catena`
- gradini dichiarati: 1
- tempo: 1 s
- risposta grezza (primi 500 caratteri):
```json
{"id": "cc0df52ceed148978f9f502d5a401c51", "created": 1796234771, "model": "codestral-latest (riserva Mistral)", "usage": {"prompt_tokens": 12, "total_tokens": 14, "completion_tokens": 2, "prompt_tokens_details": {"cached_tokens": 0}, "completion_tokens_details": {"reasoning_tokens": 0}, "service_tier": "standard"}, "object": "chat.completion", "choices": [{"index": 0, "finish_reason": "stop", "message": {"role": "assistant", "tool_calls": null, "content": "OK"}}]}

```

### chi ha risposto (dal registro del portiere)
```
- 2026-11-14 01:59:06 · errore-riserva · dreamprompting · ?ms
- 2026-11-14 01:59:07 · errore-riserva · kilo · ?ms
- 2026-11-14 01:59:14 · errore-riserva · blockrun · ?ms
- 2026-11-14 01:59:15 · errore-riserva · requesty · ?ms
- 2026-11-14 01:59:15 · fallita · ? · ?ms
- 2026-12-02 18:58:44 · hot-reload · ? · ?ms
- 2026-12-02 19:06:00 · hot-reload · ? · ?ms
- 2026-12-02 19:06:02 · sentinella · ? · ?ms
- 2026-12-02 19:06:07 · errore-riserva · opencode · ?ms
- 2026-12-02 19:06:10 · richiesta · septorlabs · 9285ms
- 2026-12-02 19:06:10 · richiesta · mistral · 320ms
- 2026-12-02 19:06:11 · richiesta · mistral · 303ms
```

### la catena di OpenCode nel registro del plugin (ultime 5 righe)
```
[2026-12-02T16:43:24.763Z] plugin V2 caricato (catena: opencode/deepseek-v4.1-flash-free -> cervello/deepseek-v4-flash -> cervello/code -> cervello/gratis)
[2026-12-02T16:43:24.812Z] plugin V2 caricato (catena: opencode/deepseek-v4.1-flash-free -> cervello/deepseek-v4-flash -> cervello/code -> cervello/gratis)
[2026-12-02T17:17:51.683Z] plugin V2 caricato (catena: opencode/deepseek-v4.1-flash-free -> cervello/deepseek -> cervello/code -> cervello/code)
[2026-12-02T17:17:51.722Z] plugin V2 caricato (catena: opencode/deepseek-v4.1-flash-free -> cervello/deepseek -> cervello/code -> cervello/code)
[2026-12-02T17:59:19.703Z] plugin V2 caricato (catena: opencode/deepseek-v4.1-flash-free -> cervello/deepseek -> cervello/code)
```

<!-- fine collaudo_pack -->

<!-- fine collaudo_pack -->
