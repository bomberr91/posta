# 🛡️ Sentinella delle chiavi — 15/12/2026 10:31

## 1. Catalogo freellmapi
```
catalogo 2026.12.15 · 30 provider · 320 modelli · 136 quirk
scritto: /home/agenti/posta/lavori/catalogo_freellmapi.json
```

## 2. Appello (solo i problemi)
```
  [33m◐[0m Api.Airforce         3087 ms  limite o credito finito adesso
  [31m✗[0m BlazeAPI             1737 ms  {"error":{"message":"Model \"free/allam-2-7b\" not found or unavailable.","type":"invalid_
  [31m✗[0m CLōD                1305 ms  chiave rifiutata
  [33m◐[0m Google AI Studio     5809 ms  limite o credito finito adesso
  [32m✓[0m Gizmo                3807 ms  ha risposto davvero (nvidia/nemotron-3.5-lightning:free)
  [32m✓[0m Kilo (senza chiave)   2777 ms  ha risposto davvero (nvidia/nemotron-3.5-super-vl:free)
  [31m✗[0m LLM7                 2015 ms  {"error":{"message":"Model 'DeepSeek-V4-Flash-0731' is currently unavailable.","type":"inv
  [33m◐[0m LLMTR                4274 ms  limite o credito finito adesso
  [33m◐[0m Lucidity             3032 ms  limite o credito finito adesso
  [31m✗[0m Nscale               2512 ms  {"error":{"message":"No matching route found. It is likely because the model specified in 
  [33m◐[0m OpenCode Zen         1503 ms  limite o credito finito adesso
  [33m◐[0m OrcaRouter           1673 ms  limite o credito finito adesso
  [33m—[0m Qdrant Cloud       nessuna chiave nel portachiavi
  [32m✓[0m Requesty             2356 ms  ha risposto davvero (nvidia/nemotron-3-ultra-550b-a55b)
  [31m✗[0m Router9              3308 ms  {"error":{"code":"model_requires_upgrade","message":"Model \"deepseek/deepseek-v4-flash\" 
  [33m◐[0m Sail                 1860 ms  limite o credito finito adesso
  [31m✗[0m SimpleLLM            2518 ms  {"error":{"message":"Modell nicht gefunden oder nicht aktiviert","type":"error","code":"mo
  [33m◐[0m Speka                1600 ms  limite o credito finito adesso
  [31m✗[0m Typhoon             32397 ms  non raggiungibile
  [31m✗[0m UnoRouter            4562 ms  {"error":{"code":"model_not_found","message":"Model \"qwen/qwen3.8-27b\" is not offered he
  [31m✗[0m xKiro                 810 ms  chiave rifiutata
  [32m✓[0m Zhipu                4420 ms  ha risposto davvero (glm-4.7-flash)

  Rapporto: /home/agenti/posta/dal_pc/appello_chiavi.md
  Riserva pronta: /home/agenti/.posta_appello.json
```

riserva ora: 12 su 61 provider

## 3. NavyAI (sentinella dedicata)
```
NavyAI: chiave trovata (51 caratteri)
  schizogpt -> HTTP 403 "message":"The Free plan is temporarily paused for all users. You can purchase a plan at ht
  gpt-6.1-sol -> HTTP 403 "message":"The Free plan is temporarily paused for all users. You can purchase a plan at ht
  gpt-6-astra -> HTTP 403 "message":"The Free plan is temporarily paused for all users. You can purchase a plan at ht
  gpt-5.6-sol -> HTTP 403 "message":"The Free plan is temporarily paused for all users. You can purchase a plan at ht
```

## 4. Check-in AgentRouter
check-in non eseguito: o non e' l'ora (dopo le 18:05), o il browser degli agenti non risponde, o e' gia' stato fatto oggi.

## 6. Servizi parcheggiati (Waterfall, NavyAI)
```
# 📡 Sentinella dei servizi parcheggiati — 15/12/2026 10:32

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
