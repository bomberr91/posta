# Provider difficili — il manuale operativo

_Scritto il 2 dicembre 2026, dopo la sessione che ha rimesso in piedi OpenCode.
Sta qui, accanto a `cervello.py`, perché è il file da leggere **prima** di dire
«questo provider è morto»._

---

## La regola numero uno

> **Un provider che "non risponde" quasi mai è rotto. È il nome del modello che è
> invecchiato, o è il nostro modo di chiedere che è sbagliato.**

Nella diagnosi del 1° novembre: 19 provider su 49 avevano nel roster un modello che il
provider stesso non elencava più. Cinque di quelli **rispondevano benissimo** con un
altro nome. Il 2 dicembre è successo di nuovo: `electronhub`, `kilo`, `routeway`,
`gemini`, `freeai` e `llm7` erano dati per «fuori» e invece erano vivi.

---

## Le cinque trappole (imparate a spese nostre)

| # | Trappola | Come si riconosce | Cosa si fa |
|---|---|---|---|
| 1 | **Il catalogo è più grande di quanto lo leggi** | `JSONDecodeError ... char 199952` — sempre lo stesso numero: è il troncamento | leggere tutto (8 MB), non 200 KB |
| 2 | **Il catalogo è una lista, non un oggetto** | `AttributeError: 'list' object has no attribute 'get'` | accettare sia `[...]` sia `{"data": [...]}` |
| 3 | **`/models` risponde 200 e la chat rifiuta** | sonda «chiave valida» ma il lavoro «ko» (tokenharbor, routeway, kilo) | la chiave si giudica **solo** con una chat vera, mai col catalogo |
| 4 | **Il testo sta nel `reasoning`, non nel `content`** | `200` con `content` vuoto; `max_tokens` piccolo | leggere `content` **e** `reasoning_content` **e** `reasoning`; dare almeno 600-900 token |
| 5 | **I nomi a pagamento sono i più blasonati** | `401 PAID_MODEL_AUTH_REQUIRED`, `402 Insufficient balance` | se cade per soldi, riprovare i modelli `:free` dello stesso provider |

Aggiunta del 2 dicembre, la più utile di tutte:

> **6. Il nome scritto nel roster spesso è quello giusto.** Il `gpt-4o` di electronhub,
> il `liquid/lfm-2.5-2.6b:free` di kilo, l'`openai/gpt-4.1` di ghmodels: sono i modelli
> che rispondono, anche se l'analisi «per qualità» ne sceglierebbe altri più potenti
> ma a pagamento. Per questo la ricerca ha **tre giri**, nell'ordine: *i migliori per
> qualità → i gratuiti → il nome del roster*.

Un altro: i nomi che iniziano con `models/` (Gemini) vanno spediti **senza** il prefisso,
altrimenti il provider risponde «questo modello non esiste più» e sembra morto.

---

## I tre giri di ricerca del modello giusto

```
1° giro   i migliori per qualità presunta (versione più alta, i mini/lite/nano perdono,
          opus/gpt-6/sol/astra esclusi perché a pagamento)
2° giro   se il 1° è caduto per 401/402/403 → i modelli con "free" nel nome
3° giro   il nome dichiarato nel roster, poi il più leggero che risponde
```

Strumento: `cerca_migliore.py` (accanto a questo file).

```
python3 cerca_migliore.py --quanti 4 --solo gemini,kilo,routeway --out risultato.json
```

---

## Esito del 2 dicembre 2026 (misura vera, non lette dai referti)

### Entrano — un modello per provider, ordinati dal più forte

| # | Provider | Modello che risponde | Tempo |
|---|---|---|---|
| 1 | `openrouter` | `qwen/qwen3.8-max-0902` | 3,3 s |
| 2 | `kilo` | `nvidia/nemotron-3-ultra-550b-a55b:free` | 1,3 s |
| 3 | `dreamprompting` | `openrouter/nvidia/nemotron-3-ultra-550b-a55b:free` | 1,2 s |
| 4 | `electronhub` | `gpt-4o` | 2,1 s |
| 5 | `unorouter` | `gpt-oss-120b:free` | 0,5 s |
| 6 | `gemini` | `gemini-flash-lite-latest` (senza `models/`) | 0,7 s |
| 7 | `routeway` | `gemma-4-26b-a4b-it-chimerax:free` | 0,3 s |
| 8 | `freeai` | `qwen7b` (l'unico servito) | 0,8 s |
| 9 | `pollinations` | `openai-fast` | 0,3 s |

Gruppo nel cervello: **`extra`** · modello in OpenCode: **`cervello/extra`**.
Il file si rifà da solo: `bash ~/posta/fatti/pack_extra.sh`.

### Restano fuori — e perché

| Provider | Cosa dice | Che fare |
|---|---|---|
| `zhipu` | `429 {"code":"1113"}` = 余额不足或无可用资源包 | credito/pacchetto esaurito: ricaricare o lasciar perdere |
| `requesty` | `402 organization's balance is too low` | serve saldo: non è gratis oggi |
| `tokenharbor` | `403 confirm free-model data sharing` | **una spunta** nel pannello del provider |
| `llm7` | `400 Model 'X' does not support this endpoint` | la chiave **passa**: serve solo un modello da chat (i nomi tipo `nano-banana` sono immagini) |
| `ghmodels` | `200` ma testo vuoto su 6 nomi diversi | probabilmente endpoint/parametri: da approfondire con il corpo grezzo |

---

## Le regole di igiene (non si negoziano)

- **Mai** stampare, copiare o salvare una chiave: solo codici HTTP e messaggi d'errore.
- Il catalogo non è una prova: **una chat vera è una prova**.
- Un modello che dichiara 1M di contesto e va in timeout **non conta**.
- Ogni file toccato lascia una copia datata (`.bak_<cosa>_AAAAMMGG_HHMM`).
- Se un fatto non è verificabile, si scrive **NON VERIFICATO** e si dice da dove viene.

---

## Gli strumenti, in ordine di utilità

| file | cosa fa |
|---|---|
| `sonda_vera.py` | una domanda vera a tutti i provider del roster: chiave accettata? modello esiste? risponde? |
| `cerca_migliore.py` | per ogni provider, il **miglior modello che risponde davvero**, coi tre giri |
| `modelli_veri.py` | per i provider «giù»: il modello del roster esiste ancora? quale risponde? |
| `PROVIDER_DIFFICILI.md` | questo file: le trappole e cosa si è imparato |

---

## Nota sul perché questo file esiste

Il 2 dicembre 2026 OpenCode non cambiava più modello a fine quota: il motivo era un
plugin (`~/.config/opencode/plugins/cervello-fallback.js`) che puntava a due modelli
cancellati dal nostro cervello (`cervello/deepseek-v4-flash`, `cervello/gratis`).
La riparazione è stata possibile **solo** perché i file di diagnosi dicevano come
leggere i provider difficili. Se un giorno un modello «sparisce», la prima cosa da
guardare è chi lo nomina — non il provider.
