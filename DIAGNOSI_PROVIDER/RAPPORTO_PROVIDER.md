# Diagnosi provider — perché «sono quasi tutti giù»

_1 novembre 2026 · misure fatte adesso, non lette dai referti vecchi_

## Come ho guardato (e cosa non ho toccato)

Ho letto il cervello che sta nel workspace: `posta_ponte/portiere_lista.txt` (il roster, 55 voci),
`cervello.py` (2.347 righe: `riserva()`, `classifica_errore()`, `castiga()`, `segna()`, `sonda()`),
`portiere_stato.json`, `portiere_log.jsonl`, `prova_provider.sh`, `chiave_di.py` e i referti in `dal_pc/`.

Poi ho fatto la cosa che i referti non fanno: **una domanda vera a ogni provider**, adesso, con la
chiave del portachiavi. Non ho stampato, copiato o salvato nessuna chiave: solo codici HTTP e
messaggi d'errore. **Non ho modificato nessun file del cervello.**

Gli script delle prove sono qui accanto: `sonda_vera.py`, `modelli_veri.py`; i dati in
`sonda_vera.json`, `modelli_veri.json`.

> Avvertenza onesta: le prove partono da una macchina in datacenter, non dal tuo PC. Dove il
> provider filtra per IP (AgentRouter) l'esito può cambiare. Tutto il resto è indipendente dall'IP.

---

## Il numero che spiega tutto

**19 provider su 49** hanno nel roster un **modello che il provider stesso non elenca più**.
Il Portiere però prova **un solo modello per provider** (`BASE[pid][1]`, dentro `riserva()`):
se quel nome è vecchio, il provider è «giù» — anche se è acceso e la chiave è buona.

| | |
|---|---|
| provider nel roster | **55** (49 che fanno chat + 6 che non la fanno) |
| **rispondono adesso** | **22** |
| modello vecchio, ma **riprovati con un altro modello e RISPOSTA OK** | **5** |
| modello vecchio **e** provider comunque chiuso/a pagamento | 7 |
| chiave o pannello da sistemare a mano | 3 |
| quota/limite giornaliero finito, o piano chiuso | 8 |
| incerti / passeggeri | 4 |

Quindi «quasi tutti giù» non è il mondo: è **il tuo elenco dei nomi che è invecchiato**, più un
pugno di provider che hanno davvero chiuso il gratis.

---

## I 22 che rispondono (prova vera, adesso)

`agnes` 642 ms · `bazaarlink` 4,3 s · `cloudflare` 292 ms · `cohere` 213 ms · `dreamprompting` 686 ms ·
`electronhub` 2,3 s · `freeai` 3,1 s · `ghmodels` 179 ms · `groq` 387 ms · `inferbase` 862 ms ·
`kilo` 590 ms · `llmtr` 2,3 s · `logfare` 2,3 s · `mistral` 353 ms · `nvidia` 3,4 s ·
`openrouter` 4,5 s · `orcarouter` 1,4 s · `pollinations` 5,8 s · `pollinationsfree` 441 ms ·
`routeway` 1,7 s · `typhoon` 3,2 s · `unorouter` 1,6 s

## I 5 che sono «giù» solo per il nome del modello — e che ho fatto rispondere

Non sono opinioni: ho mandato la domanda col nome nuovo e hanno risposto.

| provider | modello nel roster (morto) | modello che risponde adesso |
|---|---|---|
| nscale | `Qwen/Qwen3-4B-Instruct-2507` | **`Qwen/Qwen3.8-27B`** |
| sail | `moonshotai/Kimi-K3` | **`deepseek-ai/DeepSeek-V4.1-Flash-1017`** |
| sealion | `aisingapore/Llama-SEA-LION-v3-70B-IT` | **`aisingapore/Qwen-SEA-LION-v4-32B-IT`** |
| xkiro | `mistralai/ministral-14b` | **`qwen/qwen3.8-omni-flash:free`** |
| blazeapi | `free/claude-haiku-4.5` | **`free/allam-2-7b`** |

## Modello vecchio **e** provider chiuso comunque (7)

`lucidity` (i modelli free sono stati ritirati), `requesty` (id modello non valido),
`router9` (403 `model_requires_upgrade`), `septorlabs` (503 «no providers»),
`simplellm` (402), `ollamacloud` (402), `zhipu` (429).

## Chiave o pannello: roba tua, non del codice (3)

| provider | cosa dice il provider | cosa fare |
|---|---|---|
| **clod** | `401 Invalid API key format` | **è un bug nostro**: `chiave_di.py` per CLōD pesca una stringa da **2.835 caratteri che comincia con `eyJ`** (un token di sessione, non una chiave API). Va corretta la riga nel portachiavi o il formato in `chiave_di.py`. |
| **tokenharbor** | `403 … confirm free-model data sharing in your dashboard` | una spunta nel pannello del provider e torna: `/models` è già 200 |
| **llm7** | `401 … Generate a new key at dash.llm7.io` | la chiave è stata revocata: serve una chiave nuova |

## Quota finita o piano chiuso (8) — niente da aggiustare, solo da aspettare o pagare

`anyapi` 429 (cap giornaliero condiviso) · `gizmo` 429 · `blockrun` 429 · `opencode` 429 (limite gratis) ·
`plugsky` 429 (capacità condivisa esaurita) · `speka` 402 (solo paganti) · `api-airforce` 402 ·
`navy` 403 («Free plan temporaneamente sospeso per tutti»)

## Passeggeri / da riprovare (4)

`gemini` 503 «high demand» (riprovare) · `aihorde` 503 (nessun worker online) ·
`aion` **funziona**: con `max_tokens` 512 risponde «OK», con 64 restituisce solo `reasoning` ·
`agentrouter` risponde **HTTP 200 ma con una pagina HTML del WAF** (`aliyun_waf`), non con l'API

---

# I quattro bug veri del cervello

### Bug 1 — un solo modello per provider, e nessun ripiego quando il nome è vecchio
`riserva()` gira su `BASE[pid][1]`: un nome. Se il provider risponde «model not found», il Portiere
**non chiede mai `/models`** per sceglierne un altro. Il catalogo ce l'ha già (`portiere_catalogo.json`,
`scopri()`), ma non lo usa nel momento del guasto. **Questo è il motivo numero uno del «tutto giù».**

### Bug 2 — la tassonomia punisce il provider per un errore di *modello*
`classifica_errore()` (riga 699) guarda solo il codice HTTP, non cosa ha scritto il provider:

| risposta | come viene letto | effetto |
|---|---|---|
| `404` «model not found» | `pensionato` | `castiga(..., globale=True)` → **6 ore** a quel modello, per tutti |
| `400` «model is not available» | `altro` | castigo che **raddoppia** fino a 15 min |
| `403` «Model X is not available for your account» (sealion) | `chiave` | **30 minuti su tutta la chiave** |

Tre pene diverse per la stessa malattia — il nome del modello — e in due casi la pena colpisce un
provider sano.

### Bug 3 — una pagina web al posto dell'API viene contata come guasto del provider
AgentRouter risponde `200` con una pagina HTML di WAF. Il corpo non è JSON → finisce nel ramo
`json.JSONDecodeError`, che lo registra come «risposta oltre il tetto di lettura» e fa `segna(pid, False)`.
Nessuno si accorge che è una pagina di blocco: non c'è un ramo «mi ha risposto una pagina».

### Bug 4 — le due diagnosi che hai in mano ti dicono il falso
- `sonda()` dichiara **«chiave valida»** se `GET /models` risponde 200. Ma `tokenharbor`, `clod`, `navy`
  rispondono 200 su `/models` **e poi rifiutano la chat**: la sonda dice «ok» dove il lavoro è «ko».
- `prova_provider.sh` manda `max_tokens: 12`. I modelli che ragionano (aion, agentrouter, Routeway,
  UnoRouter, Gizmo, OVH — è scritto anche in testa a `portiere_lista.txt`) con 12 token restituiscono
  `content` vuoto e il `reasoning` pieno → **🔴 errore**, ma il provider sta benissimo.
  È la tabella che ti fa dire «quasi tutti giù».

---

# Cosa proporrei di fare (non ho toccato niente)

| # | intervento | dove | rischio |
|---|---|---|---|
| 1 | **ripiego automatico del modello**: se l'errore è «modello», chiedi `/models`, scegli un candidato gratis, riprova **subito** sullo stesso provider; il vincente si salva in `portiere_modelli.json` e la volta dopo si parte da lì | `riserva()`, nuovo `ripara_modello()` | basso, è un ramo in più |
| 2 | **non punire il provider per un errore di modello**: 400/404 «model…» → castigo corto (120 s) sulla sola coppia, `globale` solo se il corpo dice «deprecated/retired»; 403 «model not available» non deve toccare la chiave | `classifica_errore()` + i rami in `riserva()` | basso |
| 3 | **riconoscere la pagina web**: corpo che comincia con `<` (o `<!doctype`) → «bloccato», nessun castigo lungo, voce sua nel log | `riserva()`, ramo nuovo | basso |
| 4 | **correggere la chiave CLōD** in `chiave_di.py` (oggi pesca un token `eyJ…` da 2.835 caratteri) | `chiave_di.py` | basso |
| 5 | **riallineare il roster** al catalogo vero dei provider (i 5 nomi già trovati + controllo periodico di tutti) | `portiere_lista.txt` + `scopri()` | basso |
| 6 | `prova_provider.sh`: `max_tokens` almeno 256 e giudizio «risponde» anche se il testo è nel `reasoning` | `prova_provider.sh` | nullo |

Le cose che restano tue, perché non stanno nel codice: la spunta della condivisione dati su
**Token Harbor**, una chiave nuova su **LLM7**, e i piani chiusi di Navy/Speka/Api.Airforce.

Se mi dai il via parto da **1+2+3** (il cuore del bug), poi **4+5+6**. Dimmi tu se preferisci
tutto insieme o un pezzo alla volta — e se vuoi che le modifiche passino dal ponte `posta_ponte`
invece che a mano.

---

# Aggiornamento 2 dicembre 2026 — le trappole della seconda volta

Questa volta i provider «difficili» sono stati guardati uno per uno con uno strumento
nuovo (`cerca_migliore.py`), e sono uscite **cinque trappole** che il rapporto del
1 novembre non aveva ancora incontrato. Le scrivo qui perché la prossima volta non si
riparta da zero. Il manuale operativo sta accanto al cervello: **`PROVIDER_DIFFICILI.md`**.

| # | Trappola | Sintomo esatto | Cosa si fa |
|---|---|---|---|
| 1 | catalogo più grande del limite di lettura | `JSONDecodeError ... char 199952` (sempre lo stesso numero) | leggere fino a 8 MB |
| 2 | catalogo come **lista** invece che oggetto | `AttributeError: 'list' object has no attribute 'get'` | accettare `[...]` e `{"data": [...]}` |
| 3 | `/models` 200 **e** chat rifiutata | la sonda dice «chiave valida», il lavoro è «ko» | la chiave si giudica solo con una chat vera |
| 4 | testo nel campo `reasoning` | `200` con `content` vuoto | leggere `content` + `reasoning_content` + `reasoning`; `max_tokens` ≥ 600 |
| 5 | i nomi blasonati sono a pagamento | `401 PAID_MODEL_AUTH_REQUIRED`, `402 Insufficient balance` | se cade per soldi, riprovare i `:free` dello stesso provider |
| 6 | **il nome del roster è spesso quello giusto** | l'analisi «per qualità» sceglie un modello a pagamento e fallisce | terzo giro: provare il modello dichiarato nel roster |
| 7 | prefisso `models/` (Gemini) | «questo modello non esiste più» | togliere il prefisso quando si spedisce |

## Il metodo che ne è uscito: tre giri

1. **i migliori per qualità** (versione più alta vince; i mini/lite/nano perdono punti;
   opus, gpt-6, sol, astra esclusi perché a pagamento);
2. **i gratuiti dello stesso provider**, se il primo giro è caduto per 401/402/403;
3. **il nome dichiarato nel roster**, poi il più leggero che risponde.

## Esito del 2 dicembre

**Entrano (9)** — un modello per provider, dal più forte: `openrouter` `qwen/qwen3.8-max-0902`
· `kilo` `nvidia/nemotron-3-ultra-550b-a55b:free` · `dreamprompting` lo stesso nemotron
· `electronhub` `gpt-4o` · `unorouter` `gpt-oss-120b:free` · `gemini`
`gemini-flash-lite-latest` · `routeway` `gemma-4-26b-a4b-it-chimerax:free` · `freeai`
`qwen7b` · `pollinations` `openai-fast`. Gruppo del cervello: **`extra`**.

**Restano fuori (5)**: `zhipu` (429, credito/pacchetto esaurito) · `requesty` (402, saldo) ·
`tokenharbor` (403, consenso sulla condivisione dati) · `llm7` (la chiave **passa**, serve
un modello da chat: i nomi tipo `nano-banana` sono immagini) · `ghmodels` (200 con testo
vuoto su sei modelli diversi: da approfondire col corpo grezzo).

## Le due correzioni già entrate nel cervello in questa sessione

- **cura 4/12**: il budget dei tentativi diventa pari alla lunghezza del gruppo (prima,
  fisso a 5, una catena da 21 gradini si piantava al quinto);
- **cura 5/12 + 3/12**: il `402` è «paga» e non si ritenta; il `429` «rate limit» è
  passeggero, non una quota esaurita per un'ora.
