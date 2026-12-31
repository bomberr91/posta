# 🛡️ Sentinella delle chiavi — 31/12/2026 13:39

## 1. Catalogo freellmapi
```
catalogo 2026.12.30.8e2e1d · 27 provider · 320 modelli · 132 quirk
scritto: /home/agenti/posta/lavori/catalogo_freellmapi.json
```

## 2. Appello (solo i problemi)
```
  [32m✓[0m CLōD                1786 ms  ha risposto davvero (Gemma 4 31B IT)
  [33m◐[0m DreamPrompting       1382 ms  limite o credito finito adesso
  [33m◐[0m Google AI Studio    41156 ms  limite o credito finito adesso
  [31m✗[0m GitHub Models        2008 ms  OK
  [33m◐[0m Inferbase            1177 ms  limite o credito finito adesso
  [31m✗[0m LLM7                  679 ms  {"error":{"message":"Model 'DeepSeek-V4-Flash-0731' is currently unavailable.","type":"inv
  [33m◐[0m LLMTR                 862 ms  limite o credito finito adesso
  [31m✗[0m Logfare               592 ms  non raggiungibile
  [33m◐[0m Lucidity             1678 ms  limite o credito finito adesso
  [33m◐[0m Nscale                920 ms  limite o credito finito adesso
  [33m◐[0m OpenCode Zen          848 ms  limite o credito finito adesso
  [33m◐[0m OrcaRouter            763 ms  limite o credito finito adesso
  [32m✓[0m Plugsky              3626 ms  ha risposto davvero (plugsky-micro)
  [33m—[0m Qdrant Cloud       nessuna chiave nel portachiavi
  [32m✓[0m Requesty             1185 ms  ha risposto davvero (nvidia/nemotron-3-ultra-550b-a55b)
  [31m✗[0m Router9              1611 ms  {"error":{"code":"model_requires_upgrade","message":"Model \"deepseek/deepseek-v4-flash\" 
  [33m◐[0m Sail                 1454 ms  limite o credito finito adesso
  [31m✗[0m SimpleLLM             722 ms  {"error":{"message":"Modell nicht gefunden oder nicht aktiviert","type":"error","code":"mo
  [33m◐[0m Speka                1119 ms  limite o credito finito adesso
  [31m✗[0m Token Harbor         1110 ms  {"error":{"message":"Please confirm free-model data sharing in your dashboard to keep usin
  [31m✗[0m UnoRouter            1231 ms  {"error":{"code":"model_not_found","message":"Model \"qwen/qwen3.8-27b\" is not offered he
  [31m✗[0m xKiro                 790 ms  chiave rifiutata

  Rapporto: /home/agenti/posta/dal_pc/appello_chiavi.md
  Riserva pronta: /home/agenti/.posta_appello.json
```

riserva ora: 24 su 61 provider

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
# 📡 Sentinella dei servizi parcheggiati — 31/12/2026 07:40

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
