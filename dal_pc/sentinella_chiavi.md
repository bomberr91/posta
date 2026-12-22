# 🛡️ Sentinella delle chiavi — 22/12/2026 11:26

## 1. Catalogo freellmapi
```
catalogo 2026.12.22.d6e16b · 30 provider · 343 modelli · 135 quirk
scritto: /home/agenti/posta/lavori/catalogo_freellmapi.json
```

## 2. Appello (solo i problemi)
```
  [31m✗[0m NVIDIA              99508 ms  non raggiungibile
  [33m◐[0m OpenCode Zen         1021 ms  limite o credito finito adesso
  [32m✓[0m OpenRouter          10840 ms  ha risposto davvero (nvidia/nemotron-3.5-super-vl:free)
  [33m◐[0m OrcaRouter           3215 ms  limite o credito finito adesso
  [32m✓[0m Plugsky              3094 ms  ha risposto davvero (plugsky-micro)
  [31m✗[0m Pollinations         2580 ms  {"success":false,"error":{"message":"Invalid model or alias: \"openai/gpt-6-luna:classic\"
  [33m—[0m Qdrant Cloud       nessuna chiave nel portachiavi
  [32m✓[0m Requesty             1460 ms  ha risposto davvero (nvidia/nemotron-3-ultra-550b-a55b)
  [31m✗[0m Router9              2243 ms  {"error":{"code":"model_requires_upgrade","message":"Model \"deepseek/deepseek-v4-flash\" 
  [32m✓[0m Routeway             4234 ms  ha risposto davvero (gemma-4-26b-a4b-it-chimerax:free)
  [33m◐[0m Sail                 5393 ms  limite o credito finito adesso
  [32m✓[0m SeaLION              5890 ms  ha risposto davvero (aisingapore/Qwen-SEA-LION-v4.5-27B-IT)
  [32m✓[0m Septor Labs          4394 ms  ha risposto davvero (minimax-m2.5-free)
  [31m✗[0m SimpleLLM             903 ms  {"error":{"message":"Modell nicht gefunden oder nicht aktiviert","type":"error","code":"mo
  · Speechify          non-chat: escluso dall'appello (il cervello lo usa su richiesta)
  [33m◐[0m Speka                2606 ms  limite o credito finito adesso
  [31m✗[0m Token Harbor         1534 ms  {"error":{"message":"Please confirm free-model data sharing in your dashboard to keep usin
  [32m✓[0m Typhoon             16393 ms  ha risposto davvero (typhoon-v2.5-30b-a3b-instruct)
  [31m✗[0m UnoRouter            1316 ms  {"error":{"code":"model_not_found","message":"Model \"qwen/qwen3.8-27b\" is not offered he
  · WaveSpeedAI        non-chat: escluso dall'appello (il cervello lo usa su richiesta)
  [31m✗[0m xKiro                2898 ms  chiave rifiutata
  [33m◐[0m Zhipu                3728 ms  limite o credito finito adesso

  Rapporto: /home/agenti/posta/dal_pc/appello_chiavi.md
  Riserva pronta: /home/agenti/.posta_appello.json
```

riserva ora: 22 su 61 provider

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
# 📡 Sentinella dei servizi parcheggiati — 22/12/2026 11:28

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
