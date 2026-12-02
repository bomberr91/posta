# Risposta a «pulizia_e_diagnosi»

_02/12/2026 18:58 · FilippoPC_

## Pulizia catena + stato del cervello — 02/12/2026 18:58

### 1. il gradino doppione nella catena

#### `/mnt/c/Users/giopi/.config/opencode/plugins/cervello-fallback.js`
- tolti 1 gradini doppioni · copia in `/mnt/c/Users/giopi/.config/opencode/plugins/cervello-fallback.js.bak_doppione_20261202_1858`
- catena adesso:
```js
 26|   { providerID: "opencode", id: "deepseek-v4.1-flash-free" },
 27|   { providerID: "cervello", id: "deepseek" },
 28|   { providerID: "cervello", id: "code" },
 79|     if (primo.providerID === modello?.providerID && primo.id === modello?.id) {
101|           log(`catena finita su ${event.model?.providerID}/${event.model?.id}`)
105|         if (event.model && dopo.providerID === event.model.providerID && dopo.id === event.model.id) {
113|             `(${event.model?.providerID}/${event.model?.id}) -> ${dopo.providerID}/${dopo.id}`,
```

### 2. il cervello: gira?
- processi: 4091974 /home/agenti/venv_cervello/bin/python cervello.py 
- porta 20129: **aperta** (il cervello risponde)

### 3. le due cure: ci sono gia' o no?
- righe con max_tentativi:
    178:    "max_tentativi": 5,          # idea 24: al massimo 5 tentativi totali per richiesta
    1598:        if tentativi >= CONFIG["max_tentativi"]:
    1664:        while tentativi < CONFIG["max_tentativi"]:
    1784:                        tentativi < CONFIG["max_tentativi"]:
    1833:                        tentativi < CONFIG["max_tentativi"]:
- il blocco 402/429:
    893:    if codice == 429 or codice == 402:    # 402 = "payment required" dei piani

### 4. com'e' modificato cervello.py rispetto al repository
```
 M cervello.py
 cervello.py | 247 ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++--
 1 file changed, 239 insertions(+), 8 deletions(-)
```
prime righe della differenza (mascherate, per capire di cosa si tratta):
```diff
diff --git a/cervello.py b/cervello.py
index 7d9a124..4f0789d 100644
--- a/cervello.py
+++ b/cervello.py
@@ -159,2 +159,5 @@ CONFIG = {
     "cooldown_pensionato": 21600,# 404/410: modello pensionato, 6 ore per tutti
+    "cooldown_modello": 120,     # CURA 1/12: nome modello vecchio → 2 min sulla COPPIA
+    "cooldown_bloccato": 300,    # CURA 1/12: pagina WAF al posto dell'API → 5 min
+    "max_riparazioni": 2,        # CURA 1/12: quanti nomi nuovi provare sullo stesso provider
     "cooldown_passeggero": 30,   # 5xx: incidente passeggero
@@ -226,2 +229,5 @@ _lista_mtime = [0.0]
 
+EXTRA = {}          # pid -> [altri modelli scritti nella lista]  (cura 1/12)
+
+
 def carica_lista():
@@ -254,7 +260,24 @@ def carica_lista():
         classi[pid] = classe
-        # CUCITURA 11/11: 9° campo "dialetto" (facoltativo): "anthropic" = il
+        # CUCITURA 11/11: campo "dialetto" (facoltativo): "anthropic" = il
         # provider parla il formato Messages nativo, non OpenAI-compatible.
-        dialetto = (pezzi[8] if len(pezzi) > 8 else "").strip().lower()
+        # CURA 1/12 (audit provider): il file però scrive il dialetto nella colonna
+        # «modo» (vedi agentrouter) e usa l'8ª colonna per i modelli «extra», la 9ª
+        # per l'auth. Prima si leggeva l'8ª: risultato, NESSUN provider poteva mai
+        # essere «anthropic» e la lista dei modelli extra finiva nel dialetto.
+        dialetto = ""
+        for campo in (pezzi[5] if len(pezzi) > 5 else "",
+                      pezzi[8] if len(pezzi) > 8 else "",
+                      pezzi[9] if len(pezzi) > 9 else ""):
+            c = (campo or "").strip().lower()
+            if c in ("anthropic", "openai"):
+                dialetto = c
+                break
         if dialetto:
             dialetti[pid] = dialetto
+            if dialetto == "anthropic" and modi.get(pid) == "anthropic":
+                modi[pid] = "chat"      # «anthropic» nella colonna modo non è un modo
+        extra = [m.strip() for m in (pezzi[8] if len(pezzi) > 8 else "").split(";")
+                 if m.strip() and m.strip().lower() not in ("anthropic", "openai", "none", "sentinel")]
+        if extra:
+            EXTRA[pid] = extra
     return base, etichette, nomi, modi, tipi, classi, dialetti
@@ -727,5 +750,140 @@ def agente_oltre(sess):
 
+# ── CURA 1/12 · IL MODELLO NON È IL PROVIDER ────────────────────────────────
+# Il guasto più caro che avevamo: i fornitori cambiano i nomi dei modelli (o li
+# ritirano) e il Portiere provava UNA sola volta, sempre con lo stesso nome. Un
+# nome vecchio diventava «provider giù»: 404 → 6 ore di castigo globale, 400 →
+# castigo che raddoppia, 403 «model not available» → 30 minuti su tutta la chiave.
+# Qui invece: si chiede il catalogo (/models), si prova un altro nome sullo STESSO
+# provider, e quello che risponde viene ricordato in portiere_modelli.json.
+MODELLI_FILE = os.path.join(QUI, "portiere_modelli.json")
+MODELLI = {}                 # pid -> il modello che ha risposto davvero
+_MODELLI_SCARTATI = {}       # pid -> nomi già provati in questa vita del processo
+_CATALOGO = {}               # pid -> (quando, [id dei modelli])
+_giudizio_lock = threading.Lock()
+_SALTATI_GUARDIA = set()     # (pid, modello) già annotati come «saltati dalla guardia»
+
+PAROLE_MODELLO = ("model", "modell", "模型", "not found", "does not exist", "not supported",
... (290 righe di differenza in tutto)
```

### 5. il cervello risponde?
{"ok": true, "nome": "Portiere", "porta": 20129, "f3": true, "provider": 54, "gruppi": 4, "regole": 0, "motore": true, "riserva": 29, "struttura": []}

<!-- fine pulizia_e_diagnosi -->

<!-- fine pulizia_e_diagnosi -->
