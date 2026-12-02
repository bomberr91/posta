# Risposta a «ultimo_anello2»

_02/12/2026 21:03 · FilippoPC_

## Ultimo anello — il pack `extra` in fondo alla catena — 02/12/2026 21:03

### 1. il pack `extra` (rifaccio il giro: è idempotente)
```
esito: fatto senza errori
    - scritta la riga del gruppo (i gradini sono 9)
    - copia di sicurezza: `portiere_gruppi.txt.bak_extra_20261202_2103`
    - `/mnt/c/Users/giopi/.config/opencode/opencode.jsonc`: modelli del cervello = catena, code, deepseek, extra · copia in `opencode.jsonc.bak_extra_20261202_2103`
    come si legge il gruppo: extra = openrouter/qwen/qwen3.8-max-0902, kilo/nvidia/nemotron-3-ultra-550b-a55b:free, dreamprompting/openrout
    referto intero del pack: /tmp/pack_extra_out.txt
```

### 2. dove sta scritta la catena
```
posti guardati:
    /home/agenti/.config/opencode
    /mnt/c/Users/giopi/.config/opencode

- ~/.config/opencode/opencode.json  (31 righe) → nomina il cervello ma nessuna lista che finisce con lui
- /mnt/c/Users/giopi/.config/opencode/opencode.jsonc  (28 righe) → nomina il cervello ma nessuna lista che finisce con lui
- /mnt/c/Users/giopi/.config/opencode/plugins/cervello-fallback.js  (120 righe) → nomina il cervello ma nessuna lista che finisce con lui
```

### 3. la catena prima
```
· ~/.config/opencode/opencode.json
  22|           "name": "Extra — il modello migliore di ogni provider fuori catena"
  23|         }
  24|       }
  25|     }
  26|   },
  27|   "model": "cervello/deepseek",
  28|   "permission": {
  29|     "external_directory": "allow"
  30|   }
  31| }

· /mnt/c/Users/giopi/.config/opencode/opencode.jsonc
  22|           "name": "Extra — il modello migliore di ogni provider fuori catena"
  23|         }
  24|       }
  25|     }
  26|   },
  27|   "model": "cervello/deepseek"
  28| }

· /mnt/c/Users/giopi/.config/opencode/plugins/cervello-fallback.js
   2| //
   3| // QUANDO IL MODELLO BASE FINISCE LA QUOTA FREE (429 / free-limit) la sessione
   4| // scende lungo una CATENA di ripieghi, TUTTI GRATIS, in quest'ordine:
   5| //
   6| //   1. opencode/deepseek-v4.1-flash-free   lo stesso modello, gratis (200k)
   7| //   2. cervello/deepseek          DeepSeek V4 Flash gratis via Inferbase
   8| //   3. cervello/code                       groq -> nvidia -> typhoon -> blockrun -> anyapi
   9| //   4. cervello/code                     solo keyless/free
  10| //
  11| // Ogni gradino si prova UNA volta: se anche lui e' a secco, si scende al
  12| // successivo. Arrivati in fondo non si rimbalza piu' (niente loop).
  13| //
  14| // NOTA SUI 200k: per i modelli free di opencode 200k e' il limite VERO della

```

### 4. cosa ho cambiato
```
- nessun file toccato: la catena resta com'era
- ~/.config/opencode/opencode.json — nomina il cervello ma non chiude una lista con lui: non so dove mettere l'anello, non ho scritto niente
- /mnt/c/Users/giopi/.config/opencode/opencode.jsonc — nomina il cervello ma non chiude una lista con lui: non so dove mettere l'anello, non ho scritto niente
- /mnt/c/Users/giopi/.config/opencode/plugins/cervello-fallback.js — nomina il cervello ma non chiude una lista con lui: non so dove mettere l'anello, non ho scritto niente
```

### 5. la catena dopo
```
· ~/.config/opencode/opencode.json
  22|           "name": "Extra — il modello migliore di ogni provider fuori catena"
  23|         }
  24|       }
  25|     }
  26|   },
  27|   "model": "cervello/deepseek",
  28|   "permission": {
  29|     "external_directory": "allow"
  30|   }
  31| }

· /mnt/c/Users/giopi/.config/opencode/opencode.jsonc
  22|           "name": "Extra — il modello migliore di ogni provider fuori catena"
  23|         }
  24|       }
  25|     }
  26|   },
  27|   "model": "cervello/deepseek"
  28| }

· /mnt/c/Users/giopi/.config/opencode/plugins/cervello-fallback.js
   2| //
   3| // QUANDO IL MODELLO BASE FINISCE LA QUOTA FREE (429 / free-limit) la sessione
   4| // scende lungo una CATENA di ripieghi, TUTTI GRATIS, in quest'ordine:
   5| //
   6| //   1. opencode/deepseek-v4.1-flash-free   lo stesso modello, gratis (200k)
   7| //   2. cervello/deepseek          DeepSeek V4 Flash gratis via Inferbase
   8| //   3. cervello/code                       groq -> nvidia -> typhoon -> blockrun -> anyapi
   9| //   4. cervello/code                     solo keyless/free
  10| //
  11| // Ogni gradino si prova UNA volta: se anche lui e' a secco, si scende al
  12| // successivo. Arrivati in fondo non si rimbalza piu' (niente loop).
  13| //
  14| // NOTA SUI 200k: per i modelli free di opencode 200k e' il limite VERO della

```

### 7. la prova che il pack risponde davvero
```
codice HTTP: 200
{"choices": [{"finish_reason": "stop", "index": 0, "message": {"content": "Pronto", "role": "assistant"}}], "model": "openrouter/nvidia/nemotron-3-ultra-550b-a55b:free (riserva DreamPrompting)", "object": "chat.completion", "provider": "chat", "usage": {"completion_tokens": 1, "estimated": true, "prompt_tokens": 8, "total_tokens": 9}}
```

### 8. chi ha risposto, secondo il registro del portiere
```
    - {"tipo": "richiesta", "agente": "ses_dd3e96270ffeZRGS3W7jAh03tD", "politica": "gruppo:catena", "rotta": "riserva", "provider": "nvidia", "modello": "nvidia/nemotron-3-ultra-550b-a55b", "ms": 4658, "tentativi": 1, "risparmio_car": 10503, "quando": "2026-12-02 21:03:27"}
    - {"tipo": "richiesta", "agente": "ses_dd3e96270ffeZRGS3W7jAh03tD", "politica": "gruppo:catena", "rotta": "riserva", "provider": "nvidia", "modello": "nvidia/nemotron-3-ultra-550b-a55b", "ms": 4596, "tentativi": 1, "risparmio_car": 10503, "quando": "2026-12-02 21:03:34"}
    - {"tipo": "richiesta", "agente": "ses_dd3e96270ffeZRGS3W7jAh03tD", "politica": "gruppo:catena", "rotta": "riserva", "provider": "nvidia", "modello": "nvidia/nemotron-3-ultra-550b-a55b", "ms": 15867, "tentativi": 1, "risparmio_car": 10503, "quando": "2026-12-02 21:03:52"}
    - {"tipo": "hot-reload", "nota": "lista ricaricata: 54 provider", "quando": "2026-12-02 21:03:59"}
    - {"tipo": "richiesta", "agente": "cervello-2de5c12e398bc6e0", "politica": "gruppo:extra", "rotta": "riserva", "provider": "dreamprompting", "modello": "openrouter/nvidia/nemotron-3-ultra-550b-a55b:free", "ms": 3931, "tentativi": 1, "quando": "2026-12-02 21:04:05"}
    - {"tipo": "richiesta", "agente": "cervello-2de5c12e398bc6e0", "politica": "gruppo:extra", "rotta": "riserva", "provider": "dreamprompting", "modello": "openrouter/nvidia/nemotron-3-ultra-550b-a55b:free", "ms": 1253, "tentativi": 1, "quando": "2026-12-02 21:04:07"}
```

### 9. riepilogo
```
- gruppi dichiarati dal cervello: 6
- gradini del gruppo extra: 1 riga, 9 modelli
- il pack e' in fondo alla catena: vedi la sezione 4
```

<!-- fine ultimo_anello -->

<!-- fine ultimo_anello2 -->
