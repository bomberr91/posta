# Risposta a «cura_deepseek»

_02/12/2026 22:00 · FilippoPC_

## Il gruppo `deepseek`, rifatto dal migliore in giù — 02/12/2026 22:00

### 1. com'è adesso
```
57:deepseek = opencode/deepseek-v4.1-flash-free, septorlabs/deepseek-v4.1-flash-free, inferbase/deepseek-v4-1-flash, inferbase/deepseek-v4-1-flash-1017, blazeapi/free/deepseek-v4.1-flash, blazeapi/free/deepseek-v4.1-flash-1017, blazeapi/free/deepseek-v4.1-flash-free, orcarouter/deepseek/deepseek-v4.

gradini: 9

gli altri gruppi (non li tocco):
code  forte  rinforzi  deepseek  catena  extra  ```

### 2. chi ha un DeepSeek nel roster (da misurare uno per uno)
```
provider: opencode,septorlabs,inferbase,blazeapi,orcarouter,ghmodels,tokenharbor,router9,llm7
```

### 3. la misura vera (una domanda a ciascuno, campione di modelli)
```
provider        cat   mod   modello migliore                   ms       esito
opencode        200   74    -                                  -        ❌ {"error":{"type":"invalid_request_error","message":"Insufficient balance. This request is 
septorlabs      200   309   -                                  -        ❌ {"error":{"message":"No providers available for model: ministral-3b-2512","type":"service_
inferbase       200   156   qwen3-coder-480b-a35b-instruct     707      ✅ risponde «OK»
blazeapi        200   282   -                                  -        ❌ {"error":{"message":"Insufficient PAYG balance to call \"ministral-3-3b-instruct\" — this 
orcarouter      200   217   z-ai/glm-5.3-flash-free            1074     ✅ risponde «OK»
ghmodels        0     -6    -                                  -        ❌ 
tokenharbor     200   92    -                                  -        ❌ {"error":{"message":"No active plan was found on this account (API key thk_live_...Sxkd) a
router9         200   13    -                                  -        ❌ {"error":"Request rate limit exceeded. Resets at 2026-12-03T00:00:00.000Z"} 
llm7            200   91    -                                  -        ❌ {"error":{"message":"Model 'Voxtral-Mini-3B-2507' does not support this endpoint.","type":

dettaglio dei tentativi:
  opencode        kimi-k3.1-pro                      402 405ms {"error":{"type":"invalid_request_error","message":"Insufficient balance. This r
  opencode        glm-5.3                            402 295ms {"error":{"type":"invalid_request_error","message":"Insufficient balance. This r
  opencode        glm-5.3-flash                      402 259ms {"error":{"type":"invalid_request_error","message":"Insufficient balance. This r
  opencode        deepseek-v4.1-flash-free           429 225ms {"type":"error","error":{"type":"FreeUsageLimitError","message":"Free usage limi
  opencode        nemotron-3.5-super-vl-free         429 242ms {"type":"error","error":{"type":"FreeUsageLimitError","message":"Free usage limi
  opencode        nemotron-3.5-lightning-free        429 221ms {"type":"error","error":{"type":"FreeUsageLimitError","message":"Free usage limi
  opencode        glm-5.3-flash-free                 400 238ms {"error":{"type":"server_error","message":"Upstream request failed: Model is una
  opencode        gemini-nano-banana-2.1             400 239ms {"type":"error","error":{"type":"ModelProtocolUnsupported","message":"Model does
  opencode        claude-fable-5-1                   402 356ms {"error":{"type":"invalid_request_error","message":"Insufficient balance. This r
  septorlabs      qwen3.8-max-0902                   503 651ms {"error":{"message":"No providers available for model: qwen3.8-max-0902","type":
  septorlabs      qwen3.8-max                        503 334ms {"error":{"message":"No providers available for model: qwen3.8-max","type":"serv
  septorlabs      qwen3.8-max-prime                  503 693ms {"error":{"message":"No providers available for model: qwen3.8-max-prime","type"
  septorlabs      auto                               503 707ms {"error":{"message":"No providers available for model: glm-4.5-air","type":"serv
  septorlabs      ministral-3b-2512-free             429 634ms {"error":{"message":"Daily Token Cap exceeded (250,000 tokens/day). Use ministra
  septorlabs      ministral-3b-2512                  503 3849ms {"error":{"message":"No providers available for model: ministral-3b-2512","type"
  inferbase       deepseek-v4-pro-0813:fp8           402 581ms {"detail":"This model is outside the free plan's price band ($2.00 per 1M output
  inferbase       qwen3-coder-480b-a35b-instruct     200 707ms 
  blazeapi        free/qwen3.8-max-preview           402 280ms {"error":{"message":"Free tier daily limit reached (550,000 tokens/day). Resets 
  blazeapi        qwen3.8-max                        402 343ms {"error":{"message":"Insufficient PAYG balance to call \"qwen3.8-max\" — this mo
  blazeapi        free/glm-5.3-flash-uncensored-fp8  402 171ms {"error":{"message":"Free tier daily limit reached (550,000 tokens/day). Resets 
  blazeapi        free/kimi-k3.1-pro                 402 184ms {"error":{"message":"Free tier daily limit reached (550,000 tokens/day). Resets 
  blazeapi        free/glm-5.3                       402 157ms {"error":{"message":"Free tier daily limit reached (550,000 tokens/day). Resets 
  blazeapi        free/glm-5.3-flash                 402 149ms {"error":{"message":"Free tier daily limit reached (550,000 tokens/day). Resets 
  blazeapi        free/allam-2-7b                    402 167ms {"error":{"message":"Free tier daily limit reached (550,000 tokens/day). Resets 
  blazeapi        free/nano-banana-2-lite            402 154ms {"error":{"message":"Free tier daily limit reached (550,000 tokens/day). Resets 
  blazeapi        ministral-3-3b-instruct            402 211ms {"error":{"message":"Insufficient PAYG balance to call \"ministral-3-3b-instruct
  orcarouter      qwen/qwen3.8-max-0902              402 290ms {"error":{"message":"You're out of credits — this request needs $0.0012. Add cre
  orcarouter      qwen/qwen4-max                     402 289ms {"error":{"message":"You're out of credits — this request needs $0.0009. Add cre
```

### 4. cosa ho messo nel gruppo
```
trovati che rispondono: 1
   1. ghmodels       openai/deepseek-R1                           644 ms

⚠️ ne risponde UNO solo: un gruppo da un gradino è fragile.
   Lo scrivo lo stesso (meglio di un gruppo che non risponde),
   ma la sezione 5 dice cosa serve per rinforzarlo.

- scritto il gruppo `deepseek` (1 gradini)
- copia di prima: `portiere_gruppi.txt.bak_deepseek_20261202_2201`
- ordine: dal DeepSeek più alto al più debole (i flash in fondo)
```

### 5. il cervello l'ha preso? e chi risponde davvero?
```
gruppi dichiarati: 6
domanda al gruppo: {"id": "testo-nudo", "object": "chat.completion", "created": 1796245300, "model": "openai/gpt-4.1 (riserva GitHub Models)", "choices": [{"index": 0, "finish_reason": "stop", "message": {"role": "assistant", "content": "OK"}}], "usage": {"prompt_tokens": 0, "completion_tokens": 0, "total_tokens": 0}}
chi ha risposto, secondo il registro:
    - {"tipo": "fallita", "agente": "cervello-a6329df7ee2e09f2", "politica": "gruppo:deepseek", "rotta": "riserva", "quando": "2026-12-02 22:00:08"}
    - {"tipo": "hot-reload", "nota": "lista ricaricata: 54 provider", "quando": "2026-12-02 22:01:39"}
    - {"tipo": "igiene", "provider": "ghmodels", "modello": "openai/gpt-4.1", "nota": "200 con testo nudo (non JSON): accettato", "quando": "2026-12-02 22:01:40"}
    - {"tipo": "richiesta", "agente": "cervello-2de5c12e398bc6e0", "politica": "gruppo:deepseek", "rotta": "riserva", "provider": "ghmodels", "modello": "openai/gpt-4.1", "ms": 612, "tentativi": 1, "quando": "2026-12-02 22:01:40"}
```

### 6. perché è caduto la sera del 2/12 (i fatti, non le ipotesi)
```
    19:06:07 · opencode       · deepseek-v4.1-flash-free                 · 429
    19:51:31 · opencode       · deepseek-v4.1-flash-free                 · 429
    19:51:38 · septorlabs     · deepseek-v4.1-flash-free                 · 429
    19:51:41 · inferbase      · deepseek-v4-1-flash                      · 422
    19:51:43 · inferbase      · deepseek-v4-1-flash-1017                 · 422
    19:52:08 · blazeapi       · free/deepseek-direct                     · 503
    19:52:32 · blazeapi       · free/deepseek-direct                     · 503
    19:52:56 · blazeapi       · free/deepseek-direct                     · 503
    19:53:05 · orcarouter     · deepseek/deepseek-v4.1-flash-free        · 429
    19:53:07 · inferbase      · deepseek-v3                              · 422
    (429 = rate limit del gratis · 402 = quota/piano finito)
```

### 7. cosa serve ancora (e non è in questo script)
```
- la compaction mandava 179.3K token: solo i modelli con contesto grande possono
  prendersela. Un gradino da 32K la rifiuta con 413 e fa perdere tempo.
- 'Compaction summary reached the output token limit' vuol dire max_tokens corto:
  la richiesta di riassunto va mandata con un tetto di uscita più alto.
- i pack restano separati: deepseek → code → extra, ognuno per conto suo.
```

<!-- fine cura_deepseek -->

<!-- fine cura_deepseek -->
