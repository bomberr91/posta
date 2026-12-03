# 🛡️ Sentinella delle chiavi — 03/12/2026 09:37

## 1. Catalogo freellmapi
```
catalogo 2026.12.02.20e850 · 30 provider · 310 modelli · 140 quirk
scritto: /home/agenti/posta/lavori/catalogo_freellmapi.json
```

## 2. Appello (solo i problemi)
```
  [31m✗[0m AI Horde            57417 ms  {"error":{"message":"No worker is currently serving the model 'koboldcpp/gemma-4-31B-it-he
  [33m◐[0m AnyAPI               1927 ms  limite o credito finito adesso
  [33m◐[0m Api.Airforce         4589 ms  limite o credito finito adesso
  [33m◐[0m BazaarLink           5140 ms  limite o credito finito adesso
  [32m✓[0m BlazeAPI             3575 ms  ha risposto davvero (free/allam-2-7b)
  [31m✗[0m CLōD                3924 ms  chiave rifiutata
  [33m◐[0m Google AI Studio     7625 ms  limite o credito finito adesso
  [33m◐[0m Gizmo                2718 ms  limite o credito finito adesso
  [31m✗[0m LLM7                 1193 ms  {"error":{"message":"Model 'DeepSeek-V4-Flash-0731' is currently unavailable.","type":"inv
  [33m◐[0m Lucidity             2757 ms  limite o credito finito adesso
  [31m✗[0m Nscale               1904 ms  {"error":{"message":"No matching route found. It is likely because the model specified in 
  [33m◐[0m OpenCode Zen         3532 ms  limite o credito finito adesso
  [33m◐[0m OrcaRouter           1324 ms  limite o credito finito adesso
  [32m✓[0m Plugsky              4127 ms  ha risposto davvero (plugsky-micro)
  [33m—[0m Qdrant Cloud       nessuna chiave nel portachiavi
  [31m✗[0m Router9              3255 ms  {"error":{"code":"model_requires_upgrade","message":"Model \"deepseek/deepseek-v4-flash\" 
  [32m✓[0m Sail                 2656 ms  ha risposto davvero (moonshotai/Kimi-K3.1-Pro)
  [33m◐[0m Septor Labs          4053 ms  limite o credito finito adesso
  [31m✗[0m SimpleLLM            2961 ms  {"error":{"message":"Modell nicht gefunden oder nicht aktiviert","type":"error","code":"mo
  [33m◐[0m Speka                2030 ms  limite o credito finito adesso
  [33m◐[0m UnoRouter            3429 ms  limite o credito finito adesso
  [32m✓[0m xKiro                9535 ms  ha risposto davvero (sensenova/sensenova-6.8-flash-lite)

  Rapporto: /home/agenti/posta/dal_pc/appello_chiavi.md
  Riserva pronta: /home/agenti/.posta_appello.json
```

riserva ora: 31 su 61 provider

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
