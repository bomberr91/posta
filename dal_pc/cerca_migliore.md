# Risposta a «cerca_migliore»

_02/12/2026 19:49 · FilippoPC_

## Il modello migliore di ogni provider — 02/12/2026 19:49

### i 7 velocisti (gruppo A)
```
provider        cat   mod   modello migliore                   ms       esito
ghmodels        200   0     -                                  -        ❌ catalogo illeggibile o vuoto (200) OK

pollinations    200   1     openai-fast                        300      ✅ risponde «OK»
openrouter      200   0     -                                  -        ❌ catalogo illeggibile o vuoto (200) {"data":[{"id":"z-ai/glm-5.4","canonical_slug":"z-ai/gl
dreamprompting  200   29    openrouter/nvidia/nemotron-3-ultra 649      ✅ risponde «OK»
routeway        200   0     -                                  -        ❌ catalogo illeggibile o vuoto (200) {
  "object": "list",
  "data": [
    {
      "id": "ki
freeai          200   488   -                                  -        ❌ {"error":"'qwen/qwen4-max' is not served by this endpoint. Self-hosted chat here: qwen7b (
electronhub     200   0     -                                  -        ❌ catalogo illeggibile o vuoto (200) {
  "object": "list",
  "data": [
    {
      "name": "

dettaglio dei tentativi:
  pollinations    openai-fast                        200 300ms 
  dreamprompting  openrouter/nvidia/nemotron-3-ultra 200 649ms 
  freeai          qwen/qwen3.8-max-0902              400 581ms {"error":"'qwen/qwen3.8-max-0902' is not served by this endpoint. Self-hosted ch
  freeai          qwen/qwen3.8-max-0902:batch        400 641ms {"error":"'qwen/qwen3.8-max-0902:batch' is not served by this endpoint. Self-hos
  freeai          qwen/qwen4-max                     400 497ms {"error":"'qwen/qwen4-max' is not served by this endpoint. Self-hosted chat here
```

### i 7 aggregatori (gruppo C)
```
    risultati[i] = sonda(voci[i], quanti)
                   ^^^^^^^^^^^^^^^^^^^^^^
  File "/home/agenti/posta/cerca_migliore.py", line 200, in sonda
    t = testo(cb)
        ^^^^^^^^^
  File "/home/agenti/posta/cerca_migliore.py", line 118, in testo
    if isinstance(d.get(k), str):
                  ^^^^^
AttributeError: 'list' object has no attribute 'get'
provider        cat   mod   modello migliore                   ms       esito
requesty        200   0     -                                  -        ❌ catalogo illeggibile o vuoto (200) {"object":"list","data":[{"api":"chat","id":"mistral/gl
zhipu           200   13    -                                  -        ❌ {"error":{"code":"1113","message":"余额不足或无可用资源包,请充值。"}}
llm7            200   90    -                                  -        ❌ {"error":{"message":"Your API key is invalid, expired, or revoked. Generate a new key at h
kilo            200   0     -                                  -        ❌ catalogo illeggibile o vuoto (200) {"data":[{"id":"kilo-auto/efficient","name":"Auto Effic
tokenharbor     200   92    -                                  -        ❌ {"error":{"message":"qwen4-max is available to pay-as-you-go, Office Pass and Frontier Pas
unorouter       200   307   -                                  -        ❌ {"error":{"code":"consent_required","message":"deepseek-v4-flash:free needs your consent f

dettaglio dei tentativi:
  zhipu           glm-5.4                            429 314ms {"error":{"code":"1113","message":"余额不足或无可用资源包,请充值。"}}
  zhipu           glm-5.3                            429 45336ms {"error":{"code":"1113","message":"余额不足或无可用资源包,请充值。"}}
  zhipu           glm-5.3-flash                      429 331ms {"error":{"code":"1113","message":"余额不足或无可用资源包,请充值。"}}
  llm7            glm-5-3-flash-uncensored           401 191ms {"error":{"message":"Your API key is invalid, expired, or revoked. Generate a ne
  llm7            kimi-k3.1-pro                      401 253ms {"error":{"message":"Your API key is invalid, expired, or revoked. Generate a ne
  llm7            glm-5.3                            401 179ms {"error":{"message":"Your API key is invalid, expired, or revoked. Generate a ne
  tokenharbor     deepseek-v4.1-flash:free           403 575ms {"error":{"message":"Please confirm free-model data sharing in your dashboard to
  tokenharbor     deepseek-v4-flash:free             403 587ms {"error":{"message":"Please confirm free-model data sharing in your dashboard to
  tokenharbor     qwen4-max                          402 437ms {"error":{"message":"qwen4-max is available to pay-as-you-go, Office Pass and Fr
  unorouter       glm-5.3-flash:free                 403 169ms {"error":{"code":"consent_required","message":"glm-5.3-flash:free needs your con
  unorouter       deepseek-v4.1-flash:free           403 371ms {"error":{"code":"consent_required","message":"deepseek-v4.1-flash:free needs yo
  unorouter       deepseek-v4-flash:free             403 147ms {"error":{"code":"consent_required","message":"deepseek-v4-flash:free needs your
```

### chi resta fuori e perché (il conto finale)
DENTRO (rispondono):
FUORI (6):
  - requesty       catalogo illeggibile o vuoto (200) {"object":"list","data":[{"api":"chat","id":"mistral/glm-5-4","object":"mod
  - zhipu          {"error":{"code":"1113","message":"余额不足或无可用资源包,请充值。"}}
  - llm7           {"error":{"message":"Your API key is invalid, expired, or revoked. Generate a new key at https://dash.llm7.io/
  - kilo           catalogo illeggibile o vuoto (200) {"data":[{"id":"kilo-auto/efficient","name":"Auto Efficient","created":0,"d
  - tokenharbor    {"error":{"message":"qwen4-max is available to pay-as-you-go, Office Pass and Frontier Pass customers only. Ad
  - unorouter      {"error":{"code":"consent_required","message":"deepseek-v4-flash:free needs your consent for ltr (United State

<!-- fine cerca_migliore -->

<!-- fine cerca_migliore -->
