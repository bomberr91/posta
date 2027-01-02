# 🛡️ Sentinella delle chiavi — 02/01/2027 11:50

## 1. Catalogo freellmapi
```
catalogo 2027.01.02 · 27 provider · 327 modelli · 132 quirk
scritto: /home/agenti/posta/lavori/catalogo_freellmapi.json
```

## 2. Appello (solo i problemi)
```

  [31m✗[0m AgentRouter          5939 ms  {"error":{"message":"当前分组 default 下对于模型 gpt-5.6-sol 无可用渠道 (req
  [31m✗[0m AI Horde             2880 ms  {"error":{"message":"The model 'koboldcpp/gemma-4-26B-A4B-it-ultra-uncensored-heretic' is 
  [33m◐[0m Aion Labs            3511 ms  limite o credito finito adesso
  [33m◐[0m AnyAPI               1617 ms  limite o credito finito adesso
  [33m◐[0m Api.Airforce         3731 ms  limite o credito finito adesso
  [31m✗[0m BlazeAPI              922 ms  {"error":{"message":"Free models need a verified Google account. Link yours in one click (
  [32m✓[0m Gizmo                5515 ms  ha risposto davvero (nvidia/nemotron-3.5-lightning:free)
  [33m◐[0m Inferbase             874 ms  limite o credito finito adesso
  [33m◐[0m Kilo (senza chiave)    898 ms  limite o credito finito adesso
  [31m✗[0m LLM7                  614 ms  {"error":{"message":"Model 'DeepSeek-V4-Flash-0731' is currently unavailable.","type":"inv
  [33m◐[0m LLMTR                 847 ms  limite o credito finito adesso
  [31m✗[0m Logfare               587 ms  non raggiungibile
  [33m◐[0m Lucidity             1716 ms  limite o credito finito adesso
  [33m◐[0m Nscale                708 ms  limite o credito finito adesso
  [31m✗[0m NVIDIA              91180 ms  non raggiungibile
  [33m◐[0m OpenCode Zen         3186 ms  limite o credito finito adesso
  [33m—[0m Qdrant Cloud       nessuna chiave nel portachiavi
  [31m✗[0m Router9              1622 ms  {"error":{"code":"model_requires_upgrade","message":"Model \"deepseek/deepseek-v4-flash\" 
  [33m◐[0m Sail                 1484 ms  limite o credito finito adesso
  [31m✗[0m SimpleLLM            3002 ms  {"error":{"message":"Modell nicht gefunden oder nicht aktiviert","type":"error","code":"mo
  [31m✗[0m xKiro                 985 ms  chiave rifiutata

  Rapporto: /home/agenti/posta/dal_pc/appello_chiavi.md
  Riserva pronta: /home/agenti/.posta_appello.json
```

riserva ora: 9 su 61 provider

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
# 📡 Sentinella dei servizi parcheggiati — 02/01/2027 11:52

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
