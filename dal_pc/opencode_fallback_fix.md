# Risposta a «opencode_fallback_fix»

_02/12/2026 17:40 · FilippoPC_

## Catena automatica del plugin — 02/12/2026 17:40

### 1. il plugin che faceva il cambio
- cartelle: /home/agenti/.config/opencode /mnt/c/Users/giopi/.config/opencode 

- `/home/agenti/.config/opencode`
  file in `plugins/`:
  file che parlano di cervello-fallback o free-limit:

- `/mnt/c/Users/giopi/.config/opencode`
  file in `plugins/`:
    total 16
    drwxrwxrwx 1 agenti agenti 4096 Nov 27 10:08 .
    drwxrwxrwx 1 agenti agenti 4096 Dec  2 17:38 ..
    -rwxrwxrwx 1 agenti agenti 4169 Dec  2 12:02 cervello-fallback.js
    -rwxrwxrwx 1 agenti agenti 6024 Nov 26 21:52 cervello-fallback.v1.bak
  file che parlano di cervello-fallback o free-limit:
    /mnt/c/Users/giopi/.config/opencode/plugins/cervello-fallback.js

### 2. la voce del plugin nella configurazione
  altre chiavi: nessuna
  altre chiavi: nessuna
  altre chiavi: nessuna
  altre chiavi: nessuna

### 3. dentro il plugin (righe con la catena)

- `/mnt/c/Users/giopi/.config/opencode/plugins/cervello-fallback.js` (121 righe, 02/12 12:02)
    1:// cervello-fallback.js — plugin OpenCode V2 (2.x)
    6://   1. opencode/deepseek-v4.1-flash-free   lo stesso modello, gratis (200k)
    7://   2. cervello/deepseek-v4-flash          DeepSeek V4 Flash gratis via Inferbase
    8://   3. cervello/code                       groq -> nvidia -> typhoon -> blockrun -> anyapi
    9://   4. cervello/gratis                     solo keyless/free
    19:// Log: ~/.config/opencode/cervello-fallback.log
    32:const LOG = join(homedir(), ".config", "opencode", "cervello-fallback.log")
    78:    // non e' in catena: si parte dal primo, ma non da se stesso
    89:  id: "cervello-fallback",
    92:      `plugin V2 caricato (catena: ${CATENA.map((m) => `${m.providerID}/${m.id}`).join(" -> ")})`,
    102:          log(`catena finita su ${event.model?.providerID}/${event.model?.id}`)

### 4. aggiornamento della catena
- `/mnt/c/Users/giopi/.config/opencode/plugins/cervello-fallback.js`: cambiati 2 nomi morti · copia in `/mnt/c/Users/giopi/.config/opencode/plugins/../cervello-fallback.js.bak_fallback_20261202_1740`

### 5. la catena adesso
- `/mnt/c/Users/giopi/.config/opencode/plugins/cervello-fallback.js`:
    6://   1. opencode/deepseek-v4.1-flash-free   lo stesso modello, gratis (200k)
    7://   2. cervello/deepseek          DeepSeek V4 Flash gratis via Inferbase
    8://   3. cervello/code                       groq -> nvidia -> typhoon -> blockrun -> anyapi
    9://   4. cervello/code                     solo keyless/free

Riavvia OpenCode per far ricaricare il plugin. Il registro da guardare è
`~/.config/opencode/cervello-fallback.log`: deve comparire «plugin V2 caricato»
con la catena opencode/deepseek-v4.1-flash-free -> cervello/deepseek -> cervello/code.

<!-- fine opencode_fallback_fix -->

<!-- fine opencode_fallback_fix -->
