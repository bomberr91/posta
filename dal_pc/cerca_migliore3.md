# Risposta a «cerca_migliore3»

_02/12/2026 20:13 · FilippoPC_

## Il modello migliore di ogni provider — 02/12/2026 20:13

### i 7 velocisti (gruppo A)
```
provider        cat   mod   modello migliore                   ms       esito
ghmodels        0     -6    -                                  -        ❌ 
pollinations    200   1     openai-fast                        289      ✅ risponde «OK»
openrouter      200   434   qwen/qwen3.8-max-0902              3429     ✅ risponde «OK»
dreamprompting  200   29    openrouter/nvidia/nemotron-3-ultra 1547     ✅ risponde «OK»
routeway        200   277   -                                  -        ❌ {"error":{"message":"Insufficient balance. This request can cost up to $0.000990 (prompt p
freeai          200   488   -                                  -        ❌ {"error":"'qwen/qwen4-max' is not served by this endpoint. Self-hosted chat here: qwen7b (
electronhub     200   536   -                                  -        ❌ {"error":{"message":"To prevent abuse and high traffic on free models, Discord verificatio

dettaglio dei tentativi:
  ghmodels        openai/Llama-3.3-70B-Instruct      200 753ms 
  ghmodels        openai/gpt-4.1                     200 750ms 
  ghmodels        gpt-4.1                            200 710ms 
  pollinations    openai-fast                        200 289ms 
  openrouter      qwen/qwen3.8-max-0902              200 3429ms 
  dreamprompting  openrouter/nvidia/nemotron-3-ultra 200 1547ms 
  routeway        qwen3.8-max                        402 157ms {"error":{"message":"Insufficient balance. This request can cost up to $0.000404
  routeway        deepseek-v4-pro-0813               402 133ms {"error":{"message":"Insufficient balance. This request can cost up to $0.000173
  routeway        kimi-k3.1-pro-cybersecurity        402 135ms {"error":{"message":"Insufficient balance. This request can cost up to $0.000990
  freeai          qwen/qwen3.8-max-0902              400 523ms {"error":"'qwen/qwen3.8-max-0902' is not served by this endpoint. Self-hosted ch
  freeai          qwen/qwen3.8-max-0902:batch        400 594ms {"error":"'qwen/qwen3.8-max-0902:batch' is not served by this endpoint. Self-hos
  freeai          qwen/qwen4-max                     400 629ms {"error":"'qwen/qwen4-max' is not served by this endpoint. Self-hosted chat here
  electronhub     glm-5.3-flash:free                 403 266ms {"error":{"message":"To prevent abuse and high traffic on free models, Discord v
  electronhub     glm-5.2:free                       403 377ms {"error":{"message":"To prevent abuse and high traffic on free models, Discord v
  electronhub     glm-5:free                         403 251ms {"error":{"message":"To prevent abuse and high traffic on free models, Discord v

scritto: /home/agenti/posta/cerca_migliore_A.json
```

### i 7 aggregatori (gruppo C)
```
unorouter       200   312   deepseek-v4-pro-0813:free          4238     ✅ risponde «OK»

dettaglio dei tentativi:
  gemini          models/gemini-3.1-pro-preview      429 222ms [{ "error": { "code": 429, "message": "You exceeded your current quota, please c
  gemini          models/gemini-3.1-pro-preview-cust 429 430ms [{ "error": { "code": 429, "message": "You exceeded your current quota, please c
  gemini          models/gemini-2.5-pro              404 284ms [{ "error": { "code": 404, "message": "This model models/gemini-2.5-pro is no lo
  gemini          models/gemini-pro-latest           429 275ms [{ "error": { "code": 429, "message": "You exceeded your current quota, please c
  requesty        deepinfra/Qwen/Qwen3-Coder-480B-A3 402 192ms {"error":{"origin":"router","message":"Your organization's balance is too low to
  requesty        deepinfra/Qwen/Qwen3-Coder-480B-A3 402 161ms {"error":{"origin":"router","message":"Your organization's balance is too low to
  requesty        deepinfra/Qwen/Qwen3-Coder-480B-A3 402 155ms {"error":{"origin":"router","message":"Your organization's balance is too low to
  requesty        fireworks/qwen4-max                402 143ms {"error":{"origin":"router","message":"Your organization's balance is too low to
  zhipu           glm-5.4                            429 678ms {"error":{"code":"1113","message":"余额不足或无可用资源包,请充值。"}}
  zhipu           glm-5.3                            429 424ms {"error":{"code":"1113","message":"余额不足或无可用资源包,请充值。"}}
  zhipu           glm-5.3-flash                      429 282ms {"error":{"code":"1113","message":"余额不足或无可用资源包,请充值。"}}
  zhipu           glm-5.2                            429 294ms {"error":{"code":"1113","message":"余额不足或无可用资源包,请充值。"}}
  llm7            glm-5-3-flash-uncensored           401 385ms {"error":{"message":"Your API key is invalid, expired, or revoked. Generate a ne
  llm7            kimi-k3.1-pro                      401 457ms {"error":{"message":"Your API key is invalid, expired, or revoked. Generate a ne
  llm7            glm-5.3                            401 284ms {"error":{"message":"Your API key is invalid, expired, or revoked. Generate a ne
  llm7            glm-5.3-uncensored                 401 181ms {"error":{"message":"Your API key is invalid, expired, or revoked. Generate a ne
  kilo            qwen/qwen3.8-max-0902              401 351ms {"error":{"code":"PAID_MODEL_AUTH_REQUIRED","message":"You need to sign in to us
  kilo            qwen/qwen4-max                     401 235ms {"error":{"code":"PAID_MODEL_AUTH_REQUIRED","message":"You need to sign in to us
  kilo            qwen/qwen3.8-max-prime             401 156ms {"error":{"code":"PAID_MODEL_AUTH_REQUIRED","message":"You need to sign in to us
  kilo            qwen/qwen3.8-max                   401 204ms {"error":{"code":"PAID_MODEL_AUTH_REQUIRED","message":"You need to sign in to us
  tokenharbor     deepseek-v4.1-flash:free           403 704ms {"error":{"message":"Please confirm free-model data sharing in your dashboard to
  tokenharbor     deepseek-v4-flash:free             403 598ms {"error":{"message":"Please confirm free-model data sharing in your dashboard to
  tokenharbor     qwen4-max                          402 814ms {"error":{"message":"qwen4-max is available to pay-as-you-go, Office Pass and Fr
  tokenharbor     qwen3.8-max                        402 777ms {"error":{"message":"No active plan was found on this account (API key thk_live_
  unorouter       deepseek-v4-pro-0813:free          200 4238ms 

scritto: /home/agenti/posta/cerca_migliore_C.json
```

### il conto finale: chi entra e con quale modello

DENTRO (4) — pronti da impacchettare:
  - dreamprompting openrouter/nvidia/nemotron-3-ultra-550b-a55b:free   1547 ms
  - openrouter     qwen/qwen3.8-max-0902                3429 ms
  - pollinations   openai-fast                           289 ms
  - unorouter      deepseek-v4-pro-0813:free            4238 ms

FUORI (10) — con il motivo:
  - electronhub    {"error":{"message":"To prevent abuse and high traffic on free models, Discord verification is required. Visit
  - freeai         {"error":"'qwen/qwen4-max' is not served by this endpoint. Self-hosted chat here: qwen7b (Qwen 3.6 35B, also h
  - gemini         [{ "error": { "code": 429, "message": "You exceeded your current quota, please check your plan and billing det
  - ghmodels       catalogo non disponibile (HTTP 200) · JSONDecodeError: Expecting value: line 1 column 1 (char 0): provo i nomi del roste
  - kilo           {"error":{"code":"PAID_MODEL_AUTH_REQUIRED","message":"You need to sign in to use this model."},"error_type":"
  - llm7           {"error":{"message":"Your API key is invalid, expired, or revoked. Generate a new key at https://dash.llm7.io/
  - requesty       {"error":{"origin":"router","message":"Your organization's balance is too low to run this request. Top up at h
  - routeway       {"error":{"message":"Insufficient balance. This request can cost up to $0.000990 (prompt plus up to 64 output 
  - tokenharbor    {"error":{"message":"No active plan was found on this account (API key thk_live_...Sxkd) and the wallet balanc
  - zhipu          {"error":{"code":"1113","message":"余额不足或无可用资源包,请充值。"}}

<!-- fine cerca_migliore -->

<!-- fine cerca_migliore3 -->
