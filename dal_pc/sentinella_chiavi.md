# 🛡️ Sentinella delle chiavi — 03/12/2026 15:37

## 1. Catalogo freellmapi
```
catalogo 2026.12.02.20e850 · 30 provider · 310 modelli · 140 quirk
scritto: /home/agenti/posta/lavori/catalogo_freellmapi.json
```

## 2. Appello (solo i problemi)
```
  · Moondream          non-chat: escluso dall'appello (il cervello lo usa su richiesta)
  [31m✗[0m Nscale               1830 ms  {"error":{"message":"No matching route found. It is likely because the model specified in 
  [32m✓[0m NVIDIA              43309 ms  ha risposto davvero (stepfun-ai/step-5-preview)
  [33m◐[0m OpenCode Zen          922 ms  limite o credito finito adesso
  [32m✓[0m OpenRouter           1922 ms  ha risposto davvero (nvidia/nemotron-3.5-super-vl:free)
  [33m◐[0m OrcaRouter            847 ms  limite o credito finito adesso
  [32m✓[0m Plugsky               917 ms  ha risposto davvero (plugsky-micro)
  [33m—[0m Qdrant Cloud       nessuna chiave nel portachiavi
  [32m✓[0m Requesty             4290 ms  ha risposto davvero (nvidia/nemotron-3-ultra-550b-a55b)
  [31m✗[0m Router9              1673 ms  {"error":{"code":"model_requires_upgrade","message":"Model \"deepseek/deepseek-v4-flash\" 
  [32m✓[0m Routeway             1491 ms  ha risposto davvero (gemma-4-26b-a4b-it-chimerax:free)
  [32m✓[0m Sail                 2456 ms  ha risposto davvero (moonshotai/Kimi-K3.1-Pro)
  [32m✓[0m SeaLION              4212 ms  ha risposto davvero (aisingapore/Qwen-SEA-LION-v4.5-27B-IT)
  [32m✓[0m Septor Labs         10329 ms  ha risposto davvero (minimax-m2.5-free)
  [31m✗[0m SimpleLLM             782 ms  {"error":{"message":"Modell nicht gefunden oder nicht aktiviert","type":"error","code":"mo
  · Speechify          non-chat: escluso dall'appello (il cervello lo usa su richiesta)
  [33m◐[0m Speka                1375 ms  limite o credito finito adesso
  [32m✓[0m Typhoon              1555 ms  ha risposto davvero (typhoon-v2.5-30b-a3b-instruct)
  [31m✗[0m UnoRouter            1062 ms  {"error":{"code":"model_not_found","message":"Model \"qwen/qwen3.8-27b\" is not offered he
  · WaveSpeedAI        non-chat: escluso dall'appello (il cervello lo usa su richiesta)
  [32m✓[0m xKiro                2666 ms  ha risposto davvero (sensenova/sensenova-6.8-flash-lite)
  [33m◐[0m Zhipu               28668 ms  limite o credito finito adesso

  Rapporto: /home/agenti/posta/dal_pc/appello_chiavi.md
  Riserva pronta: /home/agenti/.posta_appello.json
```

riserva ora: 30 su 61 provider

## 3. NavyAI (sentinella dedicata)
```
NavyAI: chiave trovata (51 caratteri)
  schizogpt -> HTTP 403 "message":"The Free plan is temporarily paused for all users. You can purchase a plan at ht
  gpt-6.1-sol -> HTTP 403 "message":"The Free plan is temporarily paused for all users. You can purchase a plan at ht
  gpt-6-astra -> HTTP 400 "message":"The model 'gpt-6-astra' does not exist or is not supported for chat completions.
  gpt-5.6-sol -> HTTP 403 "message":"The Free plan is temporarily paused for all users. You can purchase a plan at ht
```

## 4. Check-in AgentRouter
check-in non eseguito: o non e' l'ora (dopo le 18:05), o il browser degli agenti non risponde, o e' gia' stato fatto oggi.

## 6. Servizi parcheggiati (Waterfall, NavyAI)
```
# 📡 Sentinella dei servizi parcheggiati — 03/12/2026 09:39

Ogni giorno bussa a Waterfall e NavyAI (parcheggiati, fuori dal roster): aspettiamo che si muovano da soli.

## Waterfall (waterfall)
- indirizzo: https://api.getwaterfall.org/v1 · modello: auto · chiave: presente
- esito: HTTP 401
```
{"error":"invalid_api_key","message":"Unknown or revoked API key."}
```

## NavyAI (navy)
- indirizzo: https://api.navy/v1 · modello: schizogpt · chiave: presente
- esito: HTTP 403
```
{"error":{"message":"The Free plan is temporarily paused for all users. You can purchase a plan at https://api.navy/dashboard/billing to continue using the API.","type":"permission_error","code":"insufficient_plan"}}
```

--- fine sentinella servizi ---
```
