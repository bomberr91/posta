# Risposta a «cerca_migliore2»

_02/12/2026 19:57 · FilippoPC_

## Il modello migliore di ogni provider — 02/12/2026 19:57

### i 7 velocisti (gruppo A)
```
provider        cat   mod   modello migliore                   ms       esito
ghmodels        200   0     -                                  -        ❌ catalogo illeggibile o vuoto (HTTP 200) · JSONDecodeError: Expecting value: line 1 column 
pollinations    200   1     openai-fast                        272      ✅ risponde «OK»
openrouter      200   0     -                                  -        ❌ catalogo illeggibile o vuoto (HTTP 200) · JSONDecodeError: Expecting value: line 1 column 
dreamprompting  200   29    openrouter/nvidia/nemotron-3-ultra 1918     ✅ risponde «OK»
routeway        200   0     -                                  -        ❌ catalogo illeggibile o vuoto (HTTP 200) · JSONDecodeError: Unterminated string starting at
freeai          200   488   -                                  -        ❌ {"error":"'qwen/qwen4-max' is not served by this endpoint. Self-hosted chat here: qwen7b (
electronhub     200   0     -                                  -        ❌ catalogo illeggibile o vuoto (HTTP 200) · JSONDecodeError: Expecting ',' delimiter: line 6

dettaglio dei tentativi:
  pollinations    openai-fast                        200 272ms 
  dreamprompting  openrouter/nvidia/nemotron-3-ultra 200 1918ms 
  freeai          qwen/qwen3.8-max-0902              400 501ms {"error":"'qwen/qwen3.8-max-0902' is not served by this endpoint. Self-hosted ch
  freeai          qwen/qwen3.8-max-0902:batch        400 656ms {"error":"'qwen/qwen3.8-max-0902:batch' is not served by this endpoint. Self-hos
  freeai          qwen/qwen4-max                     400 378ms {"error":"'qwen/qwen4-max' is not served by this endpoint. Self-hosted chat here

scritto: /home/agenti/posta/cerca_migliore_A.json
```

### i 7 aggregatori (gruppo C)
```
provider        cat   mod   modello migliore                   ms       esito
gemini          200   67    -                                  -        ❌ [{ "error": { "code": 404, "message": "This model models/gemini-2.5-pro is no longer avail
requesty        200   0     -                                  -        ❌ catalogo illeggibile o vuoto (HTTP 200) · JSONDecodeError: Unterminated string starting at
zhipu           200   13    -                                  -        ❌ {"error":{"code":"1113","message":"余额不足或无可用资源包,请充值。"}}
llm7            200   90    -                                  -        ❌ {"error":{"message":"Your API key is invalid, expired, or revoked. Generate a new key at h
kilo            200   0     -                                  -        ❌ catalogo illeggibile o vuoto (HTTP 200) · JSONDecodeError: Unterminated string starting at
tokenharbor     200   92    -                                  -        ❌ {"error":{"message":"qwen4-max is available to pay-as-you-go, Office Pass and Frontier Pas
unorouter       200   304   -                                  -        ❌ {"error":{"code":"consent_required","message":"deepseek-v4-flash:free needs your consent f

dettaglio dei tentativi:
  gemini          models/gemini-3.1-pro-preview      429 360ms [{ "error": { "code": 429, "message": "You exceeded your current quota, please c
  gemini          models/gemini-3.1-pro-preview-cust 429 185ms [{ "error": { "code": 429, "message": "You exceeded your current quota, please c
  gemini          models/gemini-2.5-pro              404 185ms [{ "error": { "code": 404, "message": "This model models/gemini-2.5-pro is no lo
  zhipu           glm-5.4                            429 473ms {"error":{"code":"1113","message":"余额不足或无可用资源包,请充值。"}}
  zhipu           glm-5.3                            429 292ms {"error":{"code":"1113","message":"余额不足或无可用资源包,请充值。"}}
  zhipu           glm-5.3-flash                      429 45438ms {"error":{"code":"1113","message":"余额不足或无可用资源包,请充值。"}}
  llm7            glm-5-3-flash-uncensored           401 225ms {"error":{"message":"Your API key is invalid, expired, or revoked. Generate a ne
  llm7            kimi-k3.1-pro                      401 258ms {"error":{"message":"Your API key is invalid, expired, or revoked. Generate a ne
  llm7            glm-5.3                            401 173ms {"error":{"message":"Your API key is invalid, expired, or revoked. Generate a ne
  tokenharbor     deepseek-v4.1-flash:free           403 434ms {"error":{"message":"Please confirm free-model data sharing in your dashboard to
  tokenharbor     deepseek-v4-flash:free             403 614ms {"error":{"message":"Please confirm free-model data sharing in your dashboard to
  tokenharbor     qwen4-max                          402 571ms {"error":{"message":"qwen4-max is available to pay-as-you-go, Office Pass and Fr
  unorouter       glm-5.3-flash:free                 403 142ms {"error":{"code":"consent_required","message":"glm-5.3-flash:free needs your con
  unorouter       deepseek-v4.1-flash:free           403 189ms {"error":{"code":"consent_required","message":"deepseek-v4.1-flash:free needs yo
  unorouter       deepseek-v4-flash:free             403 138ms {"error":{"code":"consent_required","message":"deepseek-v4-flash:free needs your

scritto: /home/agenti/posta/cerca_migliore_C.json
```

### il conto finale: chi entra e con quale modello

DENTRO (2) — pronti da impacchettare:
  - dreamprompting openrouter/nvidia/nemotron-3-ultra-550b-a55b:free   1918 ms
  - pollinations   openai-fast                           272 ms

FUORI (12) — con il motivo:
  - electronhub    catalogo illeggibile o vuoto (HTTP 200) · JSONDecodeError: Expecting ',' delimiter: line 6210 column 3 (char 199952) · i
  - freeai         {"error":"'qwen/qwen4-max' is not served by this endpoint. Self-hosted chat here: qwen7b (Qwen 3.6 35B, also h
  - gemini         [{ "error": { "code": 404, "message": "This model models/gemini-2.5-pro is no longer available to new users. P
  - ghmodels       catalogo illeggibile o vuoto (HTTP 200) · JSONDecodeError: Expecting value: line 1 column 1 (char 0) · inizio risposta: 
  - kilo           catalogo illeggibile o vuoto (HTTP 200) · JSONDecodeError: Unterminated string starting at: line 1 column 199982 (char 1
  - llm7           {"error":{"message":"Your API key is invalid, expired, or revoked. Generate a new key at https://dash.llm7.io/
  - openrouter     catalogo illeggibile o vuoto (HTTP 200) · JSONDecodeError: Expecting value: line 1 column 199992 (char 199991) · inizio 
  - requesty       catalogo illeggibile o vuoto (HTTP 200) · JSONDecodeError: Unterminated string starting at: line 1 column 199965 (char 1
  - routeway       catalogo illeggibile o vuoto (HTTP 200) · JSONDecodeError: Unterminated string starting at: line 7333 column 9 (char 199
  - tokenharbor    {"error":{"message":"qwen4-max is available to pay-as-you-go, Office Pass and Frontier Pass customers only. Ad
  - unorouter      {"error":{"code":"consent_required","message":"deepseek-v4-flash:free needs your consent for ltr (United State
  - zhipu          {"error":{"code":"1113","message":"余额不足或无可用资源包,请充值。"}}

<!-- fine cerca_migliore -->

<!-- fine cerca_migliore2 -->
