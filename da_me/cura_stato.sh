#!/usr/bin/env bash
# cura_stato.sh — il file temporaneo dello stato non deve essere uno solo.
#
# Dal registro del cervello (2/12):
#   errore-stato · salvataggio stato fallito: [Errno 2] No such file or directory:
#   '/home/agenti/posta/portiere_stato.json.tmp' -> '/home/agenti/posta/portiere_stato.json'
#
# Due salvataggi nello stesso istante scrivevano SULLO STESSO temporaneo: il
# primo lo rinominava, il secondo non lo trovava piu'. Salvataggio perso.
# Qui ogni scrittura prende il suo temporaneo, e la sostituzione finale e'
# protetta anche tra processi diversi (fcntl).
#
# Non tocca provider, gruppi, catena, modello predefinito. Copia datata,
# controllo di sintassi, prova di concorrenza PRIMA di scrivere.
set -u
echo "## Cura dello stato che si salva sempre — $(date '+%d/%m/%Y %H:%M')"
echo
cd "$HOME/posta" || { echo "❌ non trovo ~/posta"; exit 1; }
mkdir -p /tmp/cura_stato && cat > /tmp/cura_stato/cura_stato.py <<'PYEOF'
#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""cura_stato.py — il file temporaneo dello stato non deve essere uno solo.

IL DIFETTO (dal registro del portiere, 2/12):

    errore-stato · salvataggio stato fallito:
    [Errno 2] No such file or directory:
    '/home/agenti/posta/portiere_stato.json.tmp' -> '/home/agenti/posta/portiere_stato.json'

`stato_salva()` scriveva sempre sullo STESSO temporaneo:

    tmp = STATO_FILE + ".tmp"
    ... open(tmp, "w") ... os.replace(tmp, STATO_FILE)

Con due salvataggi nello stesso istante (due richieste che finiscono insieme,
oppure il cervello + uno script lanciato a mano) succede questo:

    1. la richiesta A scrive  portiere_stato.json.tmp
    2. la richiesta B scrive  portiere_stato.json.tmp   (lo stesso file!)
    3. A fa os.replace: il .tmp sparisce, il file di stato e' aggiornato
    4. B fa os.replace: il suo .tmp non c'e' piu' -> [Errno 2] -> salvataggio PERSO

Il lucchetto che c'e' (threading.Lock) mette in fila i thread dello stesso
processo, ma non due processi diversi: ed e' proprio il caso che si e' visto.

LA CURA, in tre punti:

 1. ogni scrittura ha il SUO temporaneo  ->  portiere_stato.json.<pid>.<thread>.tmp
    (due scritture non possono piu' pestarsi i piedi)
 2. si scrive e si porta su disco (flush + fsync) FUORI dal lucchetto, cosi' il
    disco lento non blocca le altre richieste; la sostituzione finale resta
    atomica (os.replace)
 3. la sostituzione e' protetta anche da un lucchetto di FILE (fcntl), che vale
    anche tra processi diversi
 4. i temporanei rimasti da un crash si tolgono all'avvio, ma solo se hanno piu'
    di 5 minuti: un temporaneo fresco puo' essere di un'altra scrittura in corso
 5. se qualcosa va storto davvero, il temporaneo si cancella e resta il log

Si applica a qualunque versione di cervello.py: cerca la funzione per nome.
"""
import json
import os
import py_compile
import re
import shutil
import sys
import time

CHI = "CURA 2/12 — temporaneo unico per ogni salvataggio"

NUOVO = '''# CURA 2/12 — un temporaneo DIVERSO per ogni salvataggio.
# Prima era sempre portiere_stato.json.tmp: due salvataggi nello stesso istante
# si sovrascrivevano il temporaneo, il primo lo rinominava e il secondo moriva
# con "[Errno 2] No such file or directory ... .tmp -> portiere_stato.json"
# (salvataggio perso, castighi e pagella non aggiornati).
_STATO_LOCK_FILE = STATO_FILE + ".lock"


def _stato_pulisci_tmp():
    """Toglie i temporanei lasciati da un crash. Non tocca il file di stato.
    Solo quelli piu' vecchi di 5 minuti: uno fresco puo' essere di un'altra
    scrittura in corso, e cancellarlo rimetterebbe in piedi il difetto."""
    try:
        cartella = os.path.dirname(STATO_FILE) or "."
        base = os.path.basename(STATO_FILE)
        limite = time.time() - 300
        for nome in os.listdir(cartella):
            if not (nome.startswith(base + ".") and nome.endswith(".tmp")):
                continue
            percorso = os.path.join(cartella, nome)
            try:
                if os.path.getmtime(percorso) < limite:
                    os.unlink(percorso)
            except Exception:
                pass
    except Exception:
        pass


def _stato_sostituisci(tmp):
    """Porta il temporaneo al posto del file di stato, senza corse.

    Il threading.Lock vale dentro un processo solo; lo stato puo' essere
    scritto anche da uno script lanciato a mano mentre il cervello gira. Qui
    c'e' un lucchetto di file: se fcntl non c'e', os.replace e' atomico lo
    stesso e si va avanti."""
    f = None
    try:
        import fcntl
        f = open(_STATO_LOCK_FILE, "a")
        fcntl.flock(f.fileno(), fcntl.LOCK_EX)
    except Exception:
        f = None
    try:
        os.replace(tmp, STATO_FILE)
    finally:
        if f is not None:
            try:
                fcntl.flock(f.fileno(), fcntl.LOCK_UN)
            except Exception:
                pass
            try:
                f.close()
            except Exception:
                pass


def stato_salva(forza=False):
    """Freno 2s. Scrittura atomica e sicura anche con piu' scrittori insieme."""
    if not forza and time.time() - _ultimo_salvataggio[0] < 2:
        return
    tmp = None
    try:
        with LOCK:
            if not forza and time.time() - _ultimo_salvataggio[0] < 2:
                return
            ora = time.time()
            STATO["castighi"] = {k: v for k, v in STATO["castighi"].items() if v > ora}
            # CURA-AUDIT (1/11 sera, F4): il dump sta dentro il lucchetto, cosi'
            # lo snapshot e' coerente; il disco si tocca FUORI (sotto).
            testo = json.dumps(STATO)
            tmp = "%s.%d.%d.tmp" % (STATO_FILE, os.getpid(), threading.get_ident())
        with open(tmp, "w", encoding="utf-8") as f:
            f.write(testo)
            f.flush()
            try:
                os.fsync(f.fileno())
            except Exception:
                pass
        _stato_sostituisci(tmp)
        # AUDIT FINALE N9: il timestamp si segna DOPO che il file e' scritto.
        _ultimo_salvataggio[0] = time.time()
    except Exception as e:
        if tmp:
            try:
                if os.path.exists(tmp):
                    os.unlink(tmp)
            except Exception:
                pass
        logga(tipo="errore-stato", nota="salvataggio stato fallito: %s" % str(e)[:120])


_stato_pulisci_tmp()
'''


def trova_blocco(testo):
    """Restituisce (inizio, fine) della funzione stato_salva, docstring compresa."""
    m = re.search(r'^def stato_salva\(', testo, re.M)
    if not m:
        return None
    inizio = m.start()
    # la funzione finisce alla prima riga che comincia a colonna 0 e apre
    # un'altra definizione (o un decoratore)
    resto = testo[m.end():]
    fine_m = re.search(r'^(?:def |class |@)', resto, re.M)
    fine = m.end() + (fine_m.start() if fine_m else len(resto))
    return inizio, fine


def prova_concorrenza(testo_patchato, cartella, quante=12, giri=120):
    """Estrae il blocco nuovo e lo martella con piu' thread: nessun errore,
    file finale JSON valido. Restituisce (ok, messaggio)."""
    # il blocco nuovo va dal commento della cura fino alla fine di stato_salva,
    # helper compresi: se ne manca uno la prova lo direbbe come errore a vuoto
    inizio = testo_patchato.index("# CURA 2/12")
    blocco = trova_blocco(testo_patchato[inizio:])
    if not blocco:
        return False, "non trovo il blocco nuovo da provare"
    pezzo = testo_patchato[inizio: inizio + blocco[1]]

    errori = []
    file_stato = os.path.join(cartella, "portiere_stato.json")

    def logga(tipo=None, nota="", **kw):
        errori.append("%s: %s" % (tipo, nota))

    ns = {"json": json, "os": os, "time": time, "threading": __import__("threading"),
          "STATO_FILE": file_stato, "STATO": {"castighi": {}, "pagella": {}},
          "LOCK": __import__("threading").Lock(), "_ultimo_salvataggio": [0.0],
          "logga": logga}
    try:
        exec(compile(pezzo, "<prova>", "exec"), ns)
    except Exception as e:
        return False, "il blocco nuovo non si compila: %s" % e

    import threading as th
    def martella(n):
        for i in range(giri):
            ns["STATO"]["pagella"]["prov%d" % n] = {"ok": i, "ko": 0}
            ns["STATO"]["castighi"]["prov%d|m" % n] = time.time() + 60
            ns["stato_salva"](forza=True)

    fili = [th.Thread(target=martella, args=(n,)) for n in range(quante)]
    for f in fili:
        f.start()
    for f in fili:
        f.join()

    if errori:
        return False, "%d errori durante la prova, il primo: %s" % (len(errori), errori[0])
    try:
        d = json.load(open(file_stato, encoding="utf-8"))
    except Exception as e:
        return False, "il file di stato finale non e' JSON valido: %s" % e
    if not isinstance(d.get("pagella"), dict) or len(d["pagella"]) != quante:
        return False, "il file finale ha %d provider invece di %d" % (
            len(d.get("pagella") or {}), quante)
    rimasti = [n for n in os.listdir(cartella) if n.endswith(".tmp")]
    if rimasti:
        return False, "sono rimasti %d temporanei: %s" % (len(rimasti), rimasti[:3])
    return True, "%d scritture da %d thread insieme, zero errori, file valido" % (
        quante * giri, quante)


def main():
    casa = os.path.expanduser("~")
    percorsi = [os.path.join(casa, "posta", "cervello.py"),
                os.path.join(casa, "cervello.py")]
    percorso = next((p for p in percorsi if os.path.isfile(p)), None)
    if not percorso:
        print("❌ non trovo cervello.py in ~/posta")
        return 1

    print("## %s" % CHI)
    print()
    print("- file: `%s` (%d righe)" % (percorso, len(open(percorso, encoding="utf-8").read().splitlines())))
    testo = open(percorso, encoding="utf-8").read()

    if "_stato_sostituisci" in testo and "_stato_pulisci_tmp" in testo:
        print("- **la cura c'è già**: non tocco niente")
        print()
        print("```")
        i = testo.index("# CURA 2/12")
        print("\n".join(testo[i:].splitlines()[:6]))
        print("```")
        return 0

    blocco = trova_blocco(testo)
    if not blocco:
        print("- ❌ non trovo `def stato_salva(`: non tocco niente")
        return 1
    inizio, fine = blocco
    print("- la funzione `stato_salva` va dalla riga %d alla %d" % (
        testo[:inizio].count("\n") + 1, testo[:fine].count("\n") + 1))
    print('- riga del difetto: `tmp = STATO_FILE + ".tmp"` — %s' % (
        "presente" if 'STATO_FILE + ".tmp"' in testo else "non trovata (versione diversa)"))
    print()

    nuovo_testo = testo[:inizio] + NUOVO + testo[fine:]

    # controllo di sintassi PRIMA di toccare il file
    try:
        compile(nuovo_testo, "cervello.py", "exec")
    except SyntaxError as e:
        print("- ❌ il file nuovo non si compila (riga %s: %s): non tocco niente" % (e.lineno, e.msg))
        return 1

    cartella_prova = os.path.join(casa, ".cache", "cura_stato_prova")
    shutil.rmtree(cartella_prova, ignore_errors=True)
    os.makedirs(cartella_prova, exist_ok=True)
    ok, perche = prova_concorrenza(nuovo_testo, cartella_prova)
    print("- prova di concorrenza: %s — %s" % ("✓ superata" if ok else "✗ FALLITA", perche))
    if not ok:
        print("- ❌ non applico la cura: la prova dice che non è affidabile")
        return 1
    print()

    marca = time.strftime("%Y%m%d_%H%M")
    bak = "%s.bak_cura_stato_%s" % (percorso, marca)
    shutil.copy2(percorso, bak)
    open(percorso, "w", encoding="utf-8").write(nuovo_testo)
    try:
        py_compile.compile(percorso, doraise=True)
        print("- scritto: `%s`" % percorso)
        print("- copia di prima: `%s`" % bak)
        print("- `py_compile`: il file compila")
    except Exception as e:
        shutil.copy2(bak, percorso)
        print("- ❌ `py_compile` fallito (%s): ho rimesso la copia" % e)
        return 1

    print()
    print("### cosa cambia per te")
    print()
    print("- lo stato si salva **sempre**, anche se due richieste finiscono nello stesso istante")
    print("- sparisce dal registro la riga `errore-stato · salvataggio stato fallito`")
    print("- i gradini della catena non cambiano; i provider nemmeno")
    print()
    print("### cosa manca perché sia ATTIVA")
    print()
    print("Il cervello in memoria ha ancora il codice vecchio: la cura entra in vigore")
    print("al prossimo avvio. Quando OpenCode ha finito il compito:")
    print()
    print("```")
    print("bash $HOME/posta/fatti/cervello_restart.sh")
    print("```")
    print()
    print("(uccide il cervello, il guardiano lo risuscita col codice nuovo, poi collauda)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
PYEOF
python3 /tmp/cura_stato/cura_stato.py
ESITO=$?
echo
if [ "$ESITO" -eq 0 ]; then
  echo "<!-- esito: cura presente e controllata -->"
else
  echo "<!-- esito: ❌ NON applicata, vedi sopra -->"
fi
echo
echo "<!-- fine cura_stato -->"
