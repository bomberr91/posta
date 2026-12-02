# 🛡️ Sentinella delle chiavi — 02/12/2026 16:25

## 1. Catalogo freellmapi
```
catalogo 2026.12.02 · 30 provider · 312 modelli · 140 quirk
scritto: /home/agenti/posta/lavori/catalogo_freellmapi.json
```

## 2. Appello (solo i problemi)
```
  [31m✗[0m Nscale               2048 ms  {"error":{"message":"No matching route found. It is likely because the model specified in 
  [32m✓[0m NVIDIA              33760 ms  ha risposto davvero (stepfun-ai/step-5-preview)
  [33m◐[0m OpenCode Zen          698 ms  limite o credito finito adesso
  [32m✓[0m OpenRouter           1954 ms  ha risposto davvero (nvidia/nemotron-3.5-super-vl:free)
  [32m✓[0m OrcaRouter           3749 ms  ha risposto davvero (orcarouter/free)
  [33m◐[0m Plugsky               813 ms  limite o credito finito adesso
  · Pollinations (immagini, senza chiave) non-chat: escluso dall'appello (il cervello lo usa su richiesta)
  [33m—[0m Qdrant Cloud       nessuna chiave nel portachiavi
  [32m✓[0m Requesty             6530 ms  ha risposto davvero (nvidia/nemotron-3-ultra-550b-a55b)
  [33m◐[0m Router9              1099 ms  limite o credito finito adesso
  [32m✓[0m Routeway             3415 ms  ha risposto davvero (gemma-4-26b-a4b-it-chimerax:free)
  [32m✓[0m Sail                 4509 ms  ha risposto davvero (moonshotai/Kimi-K3.1-Pro)
  [32m✓[0m SeaLION              4931 ms  ha risposto davvero (aisingapore/Qwen-SEA-LION-v4.5-27B-IT)
  [32m✓[0m Septor Labs          6181 ms  ha risposto davvero (minimax-m2.5-free)
  [31m✗[0m SimpleLLM             729 ms  {"error":{"message":"Modell nicht gefunden oder nicht aktiviert","type":"error","code":"mo
  · Speechify          non-chat: escluso dall'appello (il cervello lo usa su richiesta)
  [33m◐[0m Speka                3011 ms  limite o credito finito adesso
  [32m✓[0m Typhoon             16121 ms  ha risposto davvero (typhoon-v2.5-30b-a3b-instruct)
  [33m◐[0m UnoRouter             949 ms  limite o credito finito adesso
  · WaveSpeedAI        non-chat: escluso dall'appello (il cervello lo usa su richiesta)
  [32m✓[0m xKiro                2535 ms  ha risposto davvero (sensenova/sensenova-6.8-flash-lite)
  [33m◐[0m Zhipu               16799 ms  limite o credito finito adesso

  Rapporto: /home/agenti/posta/dal_pc/appello_chiavi.md
  Riserva pronta: /home/agenti/.posta_appello.json
```

riserva ora: 29 su 61 provider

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
# 📡 Sentinella dei servizi parcheggiati — 02/12/2026 10:26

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
