# Risposta a «attiva_cura_stato2»

_02/12/2026 22:36 · FilippoPC_

## Attivo la cura dello stato, al secondo giro — 02/12/2026 22:36

### 1. la cura è nel file?
```
sì: temporaneo unico alla riga 572
vecchio difetto (deve essere 0): 0
errore-stato nel registro, PRIMA: 0
```

### 2. il processo vero, PRIMA
```
    257708 /home/agenti/venv_cervello/bin/python cervello.py 
    PID prima: 257708
    riga di comando: /home/agenti/venv_cervello/bin/python cervello.py 
```

### 3. riavvio (TERM, poi se non muore KILL)
```
    mandato TERM a 257708
    uscito dopo ~2s
```

### 4. aspetto che torni (max 150s)
```
    porta 20129 aperta dopo ~10s
```

### 5. la prova che è un processo NUOVO (il PID deve essere cambiato)
```
    PID prima:  257708
    PID dopo:   488597
    ✓ è un processo NUOVO: adesso gira il codice con la cura
    488597 /home/agenti/venv_cervello/bin/python cervello.py 
```

### 6. è vivo e sano?
```
    /salute: {"ok": true, "nome": "Portiere", "porta": 20129, "f3": true, "provider": 54, "gruppi": 6, "regole": 0, "motore": true, "riserva": 27, "struttura": []}
    una domanda vera al gruppo code: {"id": "b4a68190c7fd47109b19f0d7207e4d92", "created": 1796247568, "model": "codestral-latest (riserva Mistral)", "usage": {"prompt_tokens": 10, "total_tokens": 17, "completion_tokens": 7, "prompt_tokens_details": {"cached_tokens": 0}, "completion_tokens_details": {"reasoning_tokens": 0}, "service_ti
    e una al gruppo deepseek: {"id": "req-d5808ef9afb645119ba6f474b15155fe", "object": "chat.completion", "created": 1796247573, "model": "deepseek-v4-1-flash (riserva Inferbase)", "choices": [{"index": 0, "message": {"role": "assistant", "content": "pronto", "tool_calls": null, "tool_call_id": null, "name": null, "refusal": nul
```

### 7. dopo il riavvio
```
    errore-stato nel registro, DOPO: 0
    ultime righe del registro:
        {"tipo": "richiesta", "agente": "cervello-2de5c12e398bc6e0", "politica": "gruppo:code", "rotta": "riserva", "provider": "mistral", "modello": "codestral-latest", "ms": 686, "tentativi": 1, "
        {"tipo": "errore-riserva", "provider": "septorlabs", "modello": "deepseek-v4.1-flash-free", "errore": "breve", "codice": 429, "tentativo": 2, "quando": "2026-12-02 22:39:32"}
        {"tipo": "richiesta", "agente": "cervello-2de5c12e398bc6e0", "politica": "gruppo:deepseek", "rotta": "riserva", "provider": "inferbase", "modello": "deepseek-v4-1-flash", "ms": 4850, "tentat
```

<!-- fine attiva_cura_stato2 -->

<!-- fine attiva_cura_stato2 -->
