# 🛡️ Sentinella delle chiavi — 27/12/2026 14:59

## 1. Catalogo freellmapi
```
catalogo 2026.12.27.1485cf · 28 provider · 328 modelli · 132 quirk
scritto: /home/agenti/posta/lavori/catalogo_freellmapi.json
```

## 2. Appello (solo i problemi)
```
  [33m◐[0m Aion Labs            1894 ms  limite o credito finito adesso
  [33m◐[0m AnyAPI               1525 ms  limite o credito finito adesso
  [33m◐[0m Api.Airforce         1531 ms  limite o credito finito adesso
  [31m✗[0m BlazeAPI              583 ms  {"error":{"message":"Model \"free/claude-haiku-4.5\" not found or unavailable.","type":"in
  [31m✗[0m CLōD                1383 ms  chiave rifiutata
  [33m◐[0m Google AI Studio     4434 ms  limite o credito finito adesso
  [32m✓[0m Gizmo                4569 ms  ha risposto davvero (nvidia/nemotron-3.5-lightning:free)
  [33m◐[0m Inferbase             930 ms  limite o credito finito adesso
  [31m✗[0m LLM7                  651 ms  {"error":{"message":"Model 'DeepSeek-V4-Flash-0731' is currently unavailable.","type":"inv
  [31m✗[0m Logfare               546 ms  non raggiungibile
  [33m◐[0m Lucidity             1321 ms  limite o credito finito adesso
  [33m◐[0m Nscale                707 ms  limite o credito finito adesso
  [31m✗[0m NVIDIA              90710 ms  non raggiungibile
  [33m◐[0m OpenCode Zen         1283 ms  limite o credito finito adesso
  [33m◐[0m OrcaRouter           1015 ms  limite o credito finito adesso
  [33m—[0m Qdrant Cloud       nessuna chiave nel portachiavi
  [31m✗[0m Router9              2379 ms  {"error":{"code":"model_requires_upgrade","message":"Model \"deepseek/deepseek-v4-flash\" 
  [33m◐[0m Sail                 1382 ms  limite o credito finito adesso
  [31m✗[0m SimpleLLM            1505 ms  {"error":{"message":"Modell nicht gefunden oder nicht aktiviert","type":"error","code":"mo
  [31m✗[0m UnoRouter            1944 ms  {"error":{"code":"model_not_found","message":"Model \"qwen/qwen3.8-27b\" is not offered he
  [31m✗[0m xKiro                 750 ms  chiave rifiutata
  [32m✓[0m Zhipu                2118 ms  ha risposto davvero (glm-4.7-flash)

  Rapporto: /home/agenti/posta/dal_pc/appello_chiavi.md
  Riserva pronta: /home/agenti/.posta_appello.json
```

riserva ora: 10 su 61 provider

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
# 📡 Sentinella dei servizi parcheggiati — 27/12/2026 15:01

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
