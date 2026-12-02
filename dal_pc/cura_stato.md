# Risposta a «cura_stato»

_02/12/2026 21:12 · FilippoPC_

[0m
> build · big-pickle
[0m
[0m
> build · deepseek
[0m
[0m$ [0mcd /home/agenti/posta && ls -la | head -50 && echo "---" && ls cura_stato.py 2>/dev/null; echo "---"; grep -n "def stato_salva" cervello.py 2>/dev/null; echo "---"; grep -n "_stato_sostituisci\|_stato_pulisci_tmp\|STATO_FILE + \".tmp\"" cervello.py 2>/dev/null
total 2644
drwxr-xr-x 20 agenti agenti    4096 Dec  2 21:57 .
drwxr-x--- 57 agenti agenti    4096 Dec  2 21:12 ..
drwxr-xr-x  8 agenti agenti    4096 Dec  2 21:12 .git
-rw-r--r--  1 agenti agenti     165 Nov  1 18:21 .gitignore
-rw-r--r--  1 agenti agenti      10 Oct 27 15:20 .padrone
drwxr-xr-x  3 agenti agenti    4096 Oct 27 15:20 00_INSTALLA_AGENTI
-rw-r--r--  1 agenti agenti    1116 Oct 27 15:20 6_BROWSER_AGENTI.bat
-rw-r--r--  1 agenti agenti     134 Nov 13 21:25 7_SQUADRA_FUSION.bat
-rw-r--r--  1 agenti agenti     287 Nov 13 21:26 8_CENTRALE_GUI.bat
-rw-r--r--  1 agenti agenti    1897 Oct 27 15:20 APRI_OPENCLAW.bat
-rw-r--r--  1 agenti agenti     688 Nov 13 21:50 CENTRALE_AGENTI.bat
-rw-r--r--  1 agenti agenti    2376 Oct 27 15:20 CONFIGURA_OPENCLAW.bat
drwxr-xr-x  2 agenti agenti    4096 Dec  2 21:07 DIAGNOSI_PROVIDER
-rw-r--r--  1 agenti agenti    8674 Oct 27 15:20 GUIDA_OPENCLAW.md
-rw-r--r--  1 agenti agenti    2455 Nov  3 21:31 INDICE_CARTELLE.md
-rw-r--r--  1 agenti agenti   11568 Nov 13 21:26 INSTALLA_OPENCLAW.bat
-rw-r--r--  1 agenti agenti   11348 Nov  4 22:54 NOTE_CHIAVI_E_ROSTER.md
-rwxr-xr-x  1 agenti agenti    2323 Nov 16 00:08 PER_HERMES_16-11.md
-rw-r--r--  1 agenti agenti    5935 Dec  2 20:56 PROVIDER_DIFFICILI.md
-rw-r--r--  1 agenti agenti    3770 Oct 27 15:20 RAPPORTO_AGENTI.txt
-rw-r--r--  1 agenti agenti      49 Oct 27 15:20 README.md
drwxr-xr-x  2 agenti agenti    4096 Nov  2 10:48 RISPOSTE_AGENTI
drwxr-xr-x  2 agenti agenti    4096 Dec  2 21:11 __pycache__
-rw-r--r--  1 agenti agenti    8388 Nov 13 23:18 agenti_live.py
-rw-r--r--  1 agenti agenti    6179 Oct 27 15:20 agenti_stato.sh
-rwxr-xr-x  1 agenti agenti   13517 Nov  2 12:59 aggiorna_tutto.sh
-rw-r--r--  1 agenti agenti   19872 Nov  3 17:05 appello_chiavi.sh
drwxr-xr-x  2 agenti agenti    4096 Nov 18 22:31 approvazioni
-rwxr-xr-x  1 agenti agenti    3256 Oct 28 17:12 apri_free_llm_hub.sh
-rwxr-xr-x  1 agenti agenti    4074 Nov 13 21:26 apri_openclaw.sh
-rwxr-xr-x  1 agenti agenti     874 Nov 13 21:50 avvio_centrale.sh
-rwxr-xr-x  1 agenti agenti   13265 Nov 13 23:12 centrale.sh
-rw-r--r--  1 agenti agenti    3795 Dec  2 19:50 cerca_migliore.json
-rw-r--r--  1 agenti agenti   12913 Dec  2 20:48 cerca_migliore.py
-rw-r--r--  1 agenti agenti    8163 Dec  2 20:48 cerca_migliore_A.json
-rw-r--r--  1 agenti agenti   13320 Dec  2 20:50 cerca_migliore_C.json
-rw-r--r--  1 agenti agenti  130710 Dec  2 21:12 cervello.py
-rw-r--r--  1 agenti agenti  129611 Dec  2 19:04 cervello.py.bak_cure45_20261202_1904
-rw-r--r--  1 agenti agenti   22489 Oct 27 15:20 checkin_agentrouter.py
-rw-r--r--  1 agenti agenti    1573 Oct 27 15:20 checkin_agentrouter.sh
-rw-r--r--  1 agenti agenti    4439 Nov  3 17:20 chiave_di.py
-rw-r--r--  1 agenti agenti    4531 Oct 27 15:20 chiavi_env.sh
-rw-r--r--  1 agenti agenti    6493 Oct 31 18:53 compressione.py
drwxr-xr-x 58 agenti agenti    4096 Nov 11 13:04 consegne
drwxr-xr-x  2 agenti agenti    4096 Dec  2 21:12 da_me
drwxr-xr-x  4 agenti agenti   20480 Dec  2 21:12 dal_pc
drwxr-xr-x  3 agenti agenti   20480 Dec  2 21:12 fatti
drwxr-xr-x  5 agenti agenti    4096 Oct 28 17:12 free-llm-hub
-rw-r--r--  1 agenti agenti   17736 Oct 27 15:20 fusion_engine.py
---
---
543:def stato_salva(forza=False):
---
561:        tmp = STATO_FILE + ".tmp"
[0m
[0m$ [0mcd /home/agenti/posta && sed -n '535,600p' cervello.py
if not isinstance(a, dict) or not isinstance(a.get("n"), int) \
                        or not isinstance(a.get("token"), int):
                    ag.pop(nome, None)
    STATO = nuovo
    STATO.setdefault("castighi", {})
    STATO.setdefault("pagella", {})


def stato_salva(forza=False):
    """Freno 2s. CURA-AUDIT: lucchetto + sostituzione atomica: mai piu' JSON tronchi."""
    if not forza and time.time() - _ultimo_salvataggio[0] < 2:
        return
    try:
        with LOCK:
            if not forza and time.time() - _ultimo_salvataggio[0] < 2:
                return
            ora = time.time()
            STATO["castighi"] = {k: v for k, v in STATO["castighi"].items() if v > ora}
            # CURA-AUDIT (1/11 sera, F4 — audit ZCode): il dump avveniva
            # DENTRO il lucchetto ma le mutazioni di STATO (segna, conta_uso,
            # conta_agente, sentinella) NON lo prendevano: se una mutazione
            # arrivava durante il dump -> "dictionary changed size during
            # iteration" -> salvataggio saltato in silenzio -> castighi e
            # contatori persi al riavvio. Ora: snapshot coerente, e il
            # timestamp si segna DOPO che il salvataggio e' riuscito.
            testo = json.dumps(STATO)
        tmp = STATO_FILE + ".tmp"
        with open(tmp, "w", encoding="utf-8") as f:
            f.write(testo)
        os.replace(tmp, STATO_FILE)
        # AUDIT FINALE N9: il timestamp si segna DOPO che il file e' stato
        # scritto: se la scrittura fallisce, i salvataggi restavano muti 2s.
        _ultimo_salvataggio[0] = time.time()
    except Exception as e:
        logga(tipo="errore-stato", nota="salvataggio stato fallito: %s" % str(e)[:120])


def castiga(pid, modello, secondi, globale=False):
    """Idea 17: il castigo colpisce la coppia (chiave, modello), non tutta la chiave.
    modello=None → tutta la chiave. globale=True → quel modello per TUTTI (pensionato).
    CUCITURA 11/11 (da Agent Router): circuit breaker GRADUALE — ogni castigo
    consecutivo della stessa coppia raddoppia (tetto: castigo_cap). Il rientro
    è la SONDA (half-open): la prima richiesta dopo la scadenza prova il
    provider; se risponde, segna(True) azzera la fila e il breaker si chiude."""
    if globale:
        k = "*|" + (modello or "")
    elif modello is None:
        k = pid + "|*"
    else:
        k = pid + "|" + modello
    with LOCK:
        pag = STATO.setdefault("pagella", {}).setdefault(
            pid, {"ok": 0, "ko": 0, "ultimo_ko": 0, "fila_ko": 0})
        fila = pag.get("castigi_fila", 0)
        if globale:
            pag["castigi_fila"] = 0          # pensioni: chiuse per tutti, niente crescita
            effettivo = secondi
        else:
            pag["castigi_fila"] = min(fila + 1, 10)
            # il cap NON deve mai RIDURRE un castigo voluto più lungo del cap
            effettivo = min(secondi * (CONFIG.get("castigo_doppio", 2) ** fila),
                            max(secondi, CONFIG.get("castigo_cap", 900)))
        STATO.setdefault("castighi", {})[k] = time.time() + effettivo
    stato_salva(forza=True)              # i castighi DEVONO sopravvivere al riavvio
[0m
[0m$ [0mcd /home/agenti/posta && grep -n "^import\|^from" cervello.py | head -30 && echo "---" && grep -n "CURA 2/12" cervello.py; echo "exit:$?" && grep -n "STATO_FILE\s*=" cervello.py
117:import hashlib
118:import json
119:import os
120:import random
121:import re
122:import socket
123:import subprocess
124:import sys
125:import threading
126:import time
127:import urllib.error
128:import urllib.request
129:from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
---
exit:1
460:STATO_FILE = os.path.join(QUI, "portiere_stato.json")
[0m
The cure script isn't on disk yet. I'll write it exactly as given, then run it.
[0m← [0mWrite cura_stato.py
Wrote file successfully.
[0m
[91m[1mError: [0mNessun membro del gruppo 'deepseek' ha risposto.

<!-- FALLITO (exit 1) cura_stato -->
