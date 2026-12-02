# Risposta a «ripristina_deepseek»

_02/12/2026 22:25 · FilippoPC_

## Ripristino del gruppo \deepseek\ — 02/12/2026 22:25

### 1. com'è adesso
```
56:deepseek = ghmodels/openai/deepseek-R1

gradini: 1
```

### 2. le copie che ci sono
```
    portiere_gruppi.txt.bak_deepseek_20261202_2201
```

### 3. cosa ho rimesso
```
copia usata: portiere_gruppi.txt.bak_deepseek_20261202_2201
gradini che rimetto: 9

- rimessa a posto la riga `deepseek`
- copia di com'era un minuto fa: `portiere_gruppi.txt.bak_prima_del_ripristino_20261202_2225`
```

### 4. come si legge adesso
```
56:deepseek = opencode/deepseek-v4.1-flash-free, septorlabs/deepseek-v4.1-flash-free, inferbase/deepseek-v4-1-flash, inferbase/deepseek-v4-1-flash-1017, blazeapi/free/deepseek-v4.1-flash, blazeapi/free/deepseek-v4.1-flash-1017, blazeapi/free/deepseek-v4.1-flash-free, orcarouter/deepseek/deepseek-v4.1-flash-free, inferb

gradini: 9

gli altri gruppi (non li ho toccati):
code  forte  rinforzi  deepseek  catena  extra  ```

### 5. il cervello l'ha ripreso? e chi risponde davvero?
```
gruppi dichiarati da /salute: 6
domanda al gruppo deepseek: {"id": "req-9dbb4a3ad9144c87984942856fcfbbc5", "object": "chat.completion", "created": 1796246751, "model": "deepseek-v4-1-flash (riserva Inferbase)", "choices": [{"index": 0, "message": {"role": "assistant", "content": "pronto", "tool_calls": null, "tool_call_id": null, "name": null, "refusal": null, "annotations": null, "audio": null, "function_call": null, "reasoning_content": null, "is_error": null}, "finish_reas

chi ha risposto, secondo il registro:
    - {"tipo": "fallita", "agente": "vision-reel-test", "politica": "google/gemini-3.1-flash-lite", "rotta": "nessuna", "quando": "2026-11-14 01:59:15"}
    - {"tipo": "hot-reload", "nota": "lista ricaricata: 54 provider", "quando": "2026-12-02 22:25:43"}
    - {"tipo": "errore-riserva", "provider": "opencode", "modello": "deepseek-v4.1-flash-free", "errore": "breve", "codice": 429, "tentativo": 2, "quando": "2026-12-02 22:25:46"}
    - {"tipo": "errore-riserva", "provider": "septorlabs", "modello": "deepseek-v4.1-flash-free", "errore": "breve", "codice": 429, "tentativo": 4, "quando": "2026-12-02 22:25:50"}
    - {"tipo": "richiesta", "agente": "cervello-2de5c12e398bc6e0", "politica": "gruppo:deepseek", "rotta": "riserva", "provider": "inferbase", "modello": "deepseek-v4-1-flash", "ms": 7148, "tentativi": 5, "quando": "2026-12-02 22:25:50"}
```

### 6. la lezione (scritta qui perché non si ripeta)
```
- un provider che risponde 200 NON e un provider che ha risposto: ghmodels
  torna 200 con testo vuoto o servito da un altro modello (gpt-4.1).
- il gruppo si cambia SOLO se almeno due gradini rispondono davvero, con il
  loro nome: la regola vecchia (ne basta uno, lo scrivo lo stesso) è stata
  la causa di questo pasticcio.
- stanotte i DeepSeek gratuiti sono TUTTI a secco per quota: opencode
  (free limit), blazeapi (550K/giorno), septorlabs (250K/giorno),
  inferbase (fuori fascia free), orcarouter (crediti finiti). Il gruppo non
  era rotto: era senza benzina. La scala code e quella che ha tenuto.
```

<!-- fine ripristina_deepseek -->

<!-- fine ripristina_deepseek -->
