# Risposta a «misura_resto»

_02/12/2026 19:39 · FilippoPC_

## Misura dei provider rimasti fuori — 02/12/2026 19:39

### A · velocisti (i 7 sotto i 3 s)
```
provider         chiave   models chat   esito
dreamprompting   si       200    200    ✅ risponde · 2570 ms · «OK»
electronhub      si       200    200    ✅ risponde · 2810 ms · «OK»
freeai           si       200    200    ✅ risponde · 669 ms · «OK»
openrouter       si       200    200    ✅ risponde · 1432 ms · «OK»
pollinations     si       200    200    ✅ risponde · 395 ms · «OK»
routeway         si       200    200    ✅ risponde · 3496 ms · «OK»
ghmodels         si       200    200    ⚠️ 200 ma TESTO VUOTO (modello che ragiona? max_tokens?) · 619 ms

scritto: /home/agenti/posta/sonda_vera.json
```

### C · gli aggregatori (i più forti, se rispondono)
```
provider         chiave   models chat   esito
kilo             no       200    200    ✅ risponde · 697 ms · «OK»
gemini           si       200    503    🔴 503 · [{ "error": { "code": 503, "message": "This model is currently experiencing high demand. Spikes in d
llm7             si       200    400    🔴 400 · {"error":{"message":"Model 'DeepSeek-V4-Flash-0731' is currently unavailable.","type":"invalid_reque
requesty         si       200    400    🔴 400 · {"error":{"origin":"router","message":"Invalid model ID. See https://app.requesty.ai/model-library a
tokenharbor      si       200    403    🔴 403 · {"error":{"message":"Please confirm free-model data sharing in your dashboard to keep using this rou
unorouter        si       200    403    🔴 403 · {"error":{"code":"consent_required","message":"qwen3.8-27b:free needs your consent for gq (United St
zhipu            si       200    400    🔴 400 · {"error":{"code":"1211","message":"模型不存在，请检查模型代码。"}}

scritto: /home/agenti/posta/sonda_vera.json
```

### che modelli dichiara ciascuno (per correggere i nomi sbagliati)
```
- gemini (dichiarato: gemini-3.8-flash) → models/gemini-2.5-flash-preview-tts, models/gemini-2.5-pro-preview-tts, models/gemma-4-26b-a4b-it, models/gemma-4-31b-it, models/gemini-flash-latest, models/gemini-flash-lite-latest, models/gemini-pro-latest, models/gemini-2.5-pro, models/gemini-2.5-flash, models/gemini-2.5-flash-lite, models/gemini-2.5-flash-image, models/gemini-3-flash-preview, models/gemini-3.1-pro-preview, models/gemini-3.1-pro-preview-customtools, models/gemini-3.1-flash-lite-preview, models/gemini-3.1-flash-lite, models/gemini-3-pro-image-preview, models/gemini-3-pro-image, models/nano-banana-pro-preview, models/gemini-3.1-flash-image-preview, models/gemini-3.1-flash-image, models/gemini-3.1-flash-lite-image, models/gemini-nano-banana-2.1, models/gemini-3.5-flash, models/gemini-3.5-flash-lite
- requesty (dichiarato: auto) → mistral/glm-5-4, zai/glm-5.4, sference/mammoth-1, bedrock/ergo-1.0, bedrock/ergo-1.0@us-west-2, bedrock/ergo-1.0@us-east-2, bedrock/ergo-1.0@us-east-1, vertex/gemini-4-neon, vertex/gemini-4-neon@eu, vertex/gemini-4-neon@us, azure/gpt-6.2-astra@eastus, azure/gpt-6.2-sol@eastus, azure/gpt-6.2-astra@francecentral, azure/gpt-6.2-astra@germanywestcentral, azure/gpt-6.2-astra@polandcentral, azure/gpt-6.2-astra@swedencentral, azure/gpt-6.2-astra@westeurope, azure/gpt-6.2-sol@francecentral, azure/gpt-6.2-sol@germanywestcentral, azure/gpt-6.2-sol@polandcentral, azure/gpt-6.2-sol@swedencentral, azure/gpt-6.2-sol@westeurope, openai/gpt-6.2-sol, openai/gpt-6.2-astra, bedrock/gpt-6.2-astra@us-east-1
- zhipu (dichiarato: auto) → glm-4.5, glm-4.5-air, glm-4.6, glm-4.7, glm-5, glm-5-turbo, glm-5.1, glm-5.2, glm-5.3, glm-5.3-flash, glm-5.3-flashx, glm-5.3-flashx-legal, glm-5.4
- llm7 (dichiarato: DeepSeek-V4-Flash-0731) → Inkling-Small, Qwen3.8-Flash, Voxtral-Mini-3B-2507, Voxtral-Small-24B-2507, XiaomiMiMo/MiMo-V2.6-Flash, XiaomiMiMo/MiMo-V2.6-Pro, anthropic/claude-opus-4-6, anthropic/claude-opus-4-7, anthropic/claude-opus-4-8, anthropic/claude-sonnet-4-6, anthropic/claude-sonnet-5, anthropic/claude-sonnet-5-5, chroma-v.46-flash, claude-fable-5, claude-fable-5-2, claude-haiku-4-5, claude-haiku-5-5, claude-opus-4-6, claude-opus-4-8, claude-opus-5, claude-opus-5-5, claude-opus-5.5, claude-sonnet-4-6, claude-sonnet-5, codestral-latest
- kilo (dichiarato: liquid/lfm-2.5-2.6b:free) → kilo-auto/efficient, kilo-auto/free, anthropic/claude-opus-5.5, openai/gpt-6.2-sol, deepseek/deepseek-v4.1-flash-1017, z-ai/glm-5.3-flash, z-ai/glm-5.4, amazon/ergo-1.0, scaledown/toolcall:free, ~google/gemini-hydrogen-latest, ~google/gemini-carbon-latest, ~google/gemini-neon-latest, ~moonshotai/kimi-pro-latest, stepfun/step-5, inclusionai/lingsante-3.1-air-vl, inclusionai/ling-3.2-air, upstage/solar-mini-4-5, upstage/solar-pro-4-contributor, xiaomi/mimo-v2.6-flash-mopd, thinkingmachines/inkling-2-mini, radixark/daisyrose-27b, mistralai/pixtral-large-2502, google/gemini-4-neon, openai/gpt-6.2-astra-pro, openai/gpt-6.2-astra
- tokenharbor (dichiarato: deepseek-v4-flash:free) → claude-sonnet-4.6, claude-opus-5.5, claude-opus-5, claude-sonnet-5, grok-4.6, glm-5.3, mimo-v2.5, mimo-v2.5-pro, gemini-3.8-flash, claude-fable-5.1, qwen3.7-max, glm-5.1, deepseek-v4-pro, claude-fable-5, claude-opus-4.8, deepseek-v4-flash, qwen4-max, qwen3.8-max, glm-5.3-flash, mimo-v2.6-pro, claude-sonnet-5.5, mistral-large-2512, gpt-6-luna, muse-spark-1.2, muse-spark-1-3
- unorouter (dichiarato: qwen3.8-27b:free) → absolutereality:free, agnes-image-2.0-flash:free, agnes-image-2.1-flash:free, agnes-image-2.5-flash:free, albedobase-xl-31:free, albedobase-xl-sdxl:free, allam-2-7b:free, amponyxl:free, anything-v5:free, anything-xl, autismmix-sdxl, beam, big-pickle:free, claude-fable-5, claude-fable-5.1, claude-fable-5.1[1m], claude-fable-5.2, claude-fable-5.2[1m], claude-fable-5[1m], claude-haiku-4-5-20251001, claude-haiku-4-5-20251001[1m], claude-haiku-5-5, claude-haiku-5-5:free, claude-haiku-5-5:free[1m], claude-haiku-5-5[1m]
- routeway (dichiarato: gemma-4-26b-a4b-it-chimerax:free) → kimi-k3.1-pro-cybersecurity, claude-fable-5-2, kimi-k3.1-pro, kimi-k3.1-pro-highspeed, mercury-3, minimax-m3.1-flash, deepseek-v4.1-flash-1017-fast, gpt-6.1-sol, gpt-6.1-terra, gpt-6.1-terra-pro, claude-haiku-5.5, claude-sonnet-5.5, gemma-4-26b-a4b-it-chimerax:free, gemma-4-26b-a4b-it-darksoul:free, gemma-4-26b-a4b-it-luminous:free, gemma-4-26b-a4b-it-moonlight:free, gemma-4-26b-a4b-it-musica:free, gpt-6-luna, gpt-6-luna-pro, gpt-6-sol, gpt-6-sol-pro, claude-opus-5-5, mimo-v2.6-flash, mimo-v2.6-pro, mimo-v2.6-pro-ultraspeed
- electronhub (dichiarato: gpt-4o) → auto, gpt-4o, gpt-4o-2024-05-13, gpt-4o-2024-08-06, gpt-4o-2024-11-20, gpt-4o-mini, gpt-4o-mini-2024-07-18, gpt-4.1-mini, gpt-4.1-mini-2025-04-14, gpt-4.1, gpt-4.1-2025-04-14, gpt-5-nano, gpt-5-mini, gpt-5, gpt-5.1, gpt-5.4-nano, gpt-5.4-mini, gpt-5.5, gpt-5.6-luna, gpt-5.6-terra, gpt-5.6-sol, gpt-6-luna, gpt-6-sol, gpt-6.1-terra, gpt-6.1-sol
```

### il roster com'è adesso per questi (riga grezza, senza chiavi)
```
ghmodels|GitHub Models|GitHub Models|https://models.github.ai/inference|openai/gpt-4.1|chat||free-ricorrente|gpt-4.1;openai/gpt-4o;openai/Llama-3.3-70B-Instruct;openai/deepseek-R1;mistral-ai
pollinations|Pollinations|Pollinations|https://text.pollinations.ai/openai|openai-fast|chat||free-ricorrente||
openrouter|OpenRouter|OpenRouter|https://openrouter.ai/api/v1|openrouter/auto|chat||free-ricorrente||
dreamprompting|DreamPrompting|DreamPrompting|https://dreamprompting.com/api/v1|groq/openai/gpt-oss-20b|chat||free-ricorrente||
routeway|Routeway|Routeway|https://api.routeway.ai/v1|gemma-4-26b-a4b-it-chimerax:free|modelli||free-ricorrente|minimax-m3.1-flash:free|
freeai|FreeAI|FreeAI|https://api.free.ai/v1|qwen7b|chat||free-ricorrente||
electronhub|ElectronHub|ElectronHub|https://api.electronhub.ai/v1|gpt-4o|modelli||free-ricorrente||
gemini|Google AI Studio|Google AI Studio|https://generativelanguage.googleapis.com/v1beta/openai|gemini-3.8-flash|chat||free-ricorrente|gemini-flash-latest;models/gemini-3.8-flash|
requesty|Requesty|Requesty|https://router.requesty.ai/v1|auto|modelli||free-ricorrente||
zhipu|Zhipu|Zhipu|https://open.bigmodel.cn/api/paas/v4|auto|modelli||free-ricorrente||
llm7|LLM7|LLM7|https://api.llm7.io/v1|DeepSeek-V4-Flash-0731|modelli||free-ricorrente||
kilo|Kilo (senza chiave)|SENZA|https://api.kilo.ai/api/gateway/v1|liquid/lfm-2.5-2.6b:free|modelli||keyless|nvidia/nemotron-3-nano-omni-30b-a3b-reasoning:free;openrouter/free;kilo-auto/free|
tokenharbor|Token Harbor|Token Harbor|https://tokenharbor.ai/v1|deepseek-v4-flash:free|chat||free-ricorrente||
unorouter|UnoRouter|UnoRouter|https://api.unorouter.com/v1|qwen3.8-27b:free|modelli||free-ricorrente|glm-5.3:free;glm-5.3-flash:free;qwen/qwen3.8-27b|
```

<!-- fine misura_resto -->

<!-- fine misura_resto -->
