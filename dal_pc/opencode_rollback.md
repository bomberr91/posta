# Risposta a «opencode_rollback»

_02/12/2026 17:07 · FilippoPC_

## Ritorno allo stato di prima — 02/12/2026 17:07

### 1. config e backup, con la data

- `/mnt/c/Users/giopi/.config/opencode`
    opencode.json                                            966 B  02/12 16:04
    opencode.json.bak_20261202_1525                          461 B  27/11 11:36
    opencode.json.bak_20261202_1604                          857 B  02/12 15:25
    opencode.json.prima_della_riparazione_20261202_1705      966 B  02/12 16:04
    opencode.jsonc                                           572 B  02/12 16:04
    opencode.jsonc.bak-2026-11-26                             50 B  25/10 12:13
    opencode.jsonc.bak_20261202_1525                        1060 B  02/12 12:18
    opencode.jsonc.bak_20261202_1604                         463 B  02/12 15:25
    opencode.jsonc.prima_della_riparazione_20261202_1705     572 B  02/12 16:04

- `/home/agenti/.config/opencode`
    opencode.json                                            617 B  02/12 16:04
    opencode.json.bak-16-11                                  389 B  16/11 22:52
    opencode.json.bak-modello                                772 B  17/11 18:49
    opencode.json.bak_20261202_1525                          790 B  17/11 18:49
    opencode.json.bak_20261202_1604                          508 B  02/12 15:25
    opencode.json.prima_della_riparazione_20261202_1705      617 B  02/12 16:04
    opencode.jsonc                                           799 B  02/12 16:04
    opencode.jsonc.bak_20261202_1525                         284 B  03/11 09:55
    opencode.jsonc.bak_20261202_1604                         690 B  02/12 15:25
    opencode.jsonc.prima_della_riparazione_20261202_1705     799 B  02/12 16:04

### 2-4. ripristino

- `/mnt/c/Users/giopi/.config/opencode`
    `opencode.json`: ✅ riportato a com'era il **27/11 11:36** (da `opencode.json.bak_20261202_1525`)
        la versione dei miei script resta in `opencode.json.dopo_i_miei_script_20261202_1707`
    `opencode.jsonc`: ✅ riportato a com'era il **02/12 12:18** (da `opencode.jsonc.bak_20261202_1525`)
        la versione dei miei script resta in `opencode.jsonc.dopo_i_miei_script_20261202_1707`
    provider definiti: cervello×1
    modelli totali: 8 · predefinito: —

- `/home/agenti/.config/opencode`
    `opencode.json`: ✅ riportato a com'era il **17/11 18:49** (da `opencode.json.bak_20261202_1525`)
        la versione dei miei script resta in `opencode.json.dopo_i_miei_script_20261202_1707`
    `opencode.jsonc`: ✅ riportato a com'era il **03/11 09:55** (da `opencode.jsonc.bak_20261202_1525`)
        la versione dei miei script resta in `opencode.jsonc.dopo_i_miei_script_20261202_1707`
    provider definiti: cervello×1
    modelli totali: 4 · predefinito: cervello/deepseek-v4-flash:free

### 5. cosa dice OpenCode quando parte
- trovato: `/home/agenti/.opencode/bin/opencode`
  versione:
    1.19.3
  avvio con registro (10 secondi):
          --log-level     log level                 [string] [choices: "DEBUG", "INFO", "WARN", "ERROR"]
          --pure          run without external plugins                                         [boolean]
          --port          port to listen on                                        [number] [default: 0]
          --hostname      hostname to listen on                          [string] [default: "127.0.0.1"]
          --mdns          enable mDNS service discovery (defaults hostname to 0.0.0.0)
                                                                              [boolean] [default: false]
          --mdns-domain   custom domain name for mDNS service (default: opencode.local)
                                                                    [string] [default: "opencode.local"]
          --cors          additional domains to allow for CORS                     [array] [default: []]
      -m, --model         model to use in the format of provider/model                          [string]
      -c, --continue      continue the last session                                            [boolean]
      -s, --session       session id to continue                                                [string]
          --fork          fork the session when continuing (use with --continue or --session)  [boolean]
          --prompt        prompt to use                                                         [string]
          --agent         agent to use                                                          [string]
          --auto          auto-approve permissions that are not explicitly denied (dangerous!)
                                                                              [boolean] [default: false]
          --mini          start the minimal interactive interface             [boolean] [default: false]
          --no-replay     disable mini session history replay on resume and after resize       [boolean]
          --replay-limit  cap visible mini replay to the newest N messages                      [number]

### 6. registri di OpenCode (i più recenti)
- `/home/agenti/.local/share/opencode/log/opencode.log` (14/11 18:10)
    timestamp=2026-11-13T22:51:05.772Z level=ERROR run=d66972ba message="stream error" providerID=cervello modelID=auto session.id=ses_e28ef41adffeRydcupCdlTjeBf small=false agent=build mode=primary error.error="AI_APICallError: Cannot connect to API: Unable to connect. Is the computer able to access the url? (cause: Error: Unable to connect. Is the computer able to access the url?)"
    timestamp=2026-11-13T22:51:14.983Z level=ERROR run=d66972ba message="stream error" providerID=cervello modelID=auto session.id=ses_e28ef41adffeRydcupCdlTjeBf small=false agent=build mode=primary error.error="AI_APICallError: Cannot connect to API: Unable to connect. Is the computer able to access the url? (cause: Error: Unable to connect. Is the computer able to access the url?)"
    timestamp=2026-11-13T22:51:32.234Z level=ERROR run=d66972ba message="stream error" providerID=cervello modelID=auto session.id=ses_e28ef41adffeRydcupCdlTjeBf small=false agent=build mode=primary error.error="AI_APICallError: Cannot connect to API: Unable to connect. Is the computer able to access the url? (cause: Error: Unable to connect. Is the computer able to access the url?)"
    timestamp=2026-11-13T23:00:13.654Z level=WARN run=5f4c0701 message="failed to add snapshot files" exitCode=128 stderr="fatal: Unable to create '/home/agenti/.local/share/opencode/snapshot/6611c83db9e976fa52eef2dd30102592e4dabc31/01c058e43aaf3b5db72064ba6232a422304c3667/index.lock': File exists.\n\nAnother git process seems to be running in this repository, e.g.\nan editor opened by 'git commit'. Please make sure all processes\nare terminated then try again. If it still fails, a git process\nmay have crashed in this repository earlier:\nremove the file manually to continue.\n"
    timestamp=2026-11-13T23:00:46.212Z level=WARN run=5f4c0701 message="server unavailable" key=chrome-devtools type=local status=failed
    timestamp=2026-11-13T23:00:47.090Z level=WARN run=5d71446b message="server unavailable" key=chrome-devtools type=local status=failed
    timestamp=2026-11-13T23:00:55.399Z level=WARN run=5f4c0701 message="cleanup failed" exitCode=128 stderr="fatal: gc is already running on machine 'FilippoPC' pid 930244 (use --force if not)\n"
    timestamp=2026-11-14T16:48:12.206Z level=ERROR run=9af8223b message="stream error" providerID=opencode modelID=gpt-5.4-nano session.id=ses_e250a79bfffemcPNqMSZIzKRBm small=true agent=title mode=primary error.error="AI_APICallError: Insufficient balance. This request is pay-as-you-go, billed to OpenCode Models credits. Top up at https://opencode.ai/console/org_01M505QKNVC8PRGF868GZG42DT/billing?credits=1. OpenCode Go covers only requests to the OpenCode Go provider."
    — coda:
    timestamp=2026-11-14T17:09:33.795Z level=INFO run=9af8223b message=loop session.id=ses_e250a79bfffemcPNqMSZIzKRBm step=47
    timestamp=2026-11-14T17:09:33.934Z level=INFO run=9af8223b message=tracking hash=c62bdf339beeaa33a4173317da05efc9e0f3519d cwd=/home/agenti/lemo-opuscar git=/home/agenti/.local/share/opencode/snapshot/b81cde40ba7a5d660d18acc610d6eed6db6548fa/2b1d4ed5a2ff3fd4ad174bc875ab8fa31e818034
    timestamp=2026-11-14T17:09:33.983Z level=INFO run=9af8223b message=process session.id=ses_e250a79bfffemcPNqMSZIzKRBm messageID=msg_1db092bed001mIoTxDmk6vqNxC
    timestamp=2026-11-14T17:09:33.985Z level=INFO run=9af8223b message=stream providerID=opencode modelID=deepseek-v4.1-flash-free session.id=ses_e250a79bfffemcPNqMSZIzKRBm small=false agent=build mode=primary
    timestamp=2026-11-14T17:09:34.002Z level=INFO run=9af8223b message="llm runtime selected" llm.runtime=ai-sdk llm.provider=opencode llm.model=deepseek-v4.1-flash-free
    timestamp=2026-11-14T17:09:40.857Z level=INFO run=9af8223b message=evaluated permission=bash pattern=".venv/bin/python core/tts/asr_check.py films/tiny-newsroom/lines.json films/tiny-newsroom/vo --lang en --model base.en 2>&1" action.permission=bash action.action=allow action.pattern=*
    timestamp=2026-11-14T17:09:40.857Z level=INFO run=9af8223b message=evaluated permission=bash pattern="tail -30" action.permission=bash action.action=allow action.pattern=*
    timestamp=2026-11-14T17:10:47.650Z level=INFO run=9af8223b message=tracking hash=c62bdf339beeaa33a4173317da05efc9e0f3519d cwd=/home/agenti/lemo-opuscar git=/home/agenti/.local/share/opencode/snapshot/b81cde40ba7a5d660d18acc610d6eed6db6548fa/2b1d4ed5a2ff3fd4ad174bc875ab8fa31e818034
- `/home/agenti/.local/share/opencode/log/opencode.log` (14/11 18:10)
    timestamp=2026-11-13T22:51:05.772Z level=ERROR run=d66972ba message="stream error" providerID=cervello modelID=auto session.id=ses_e28ef41adffeRydcupCdlTjeBf small=false agent=build mode=primary error.error="AI_APICallError: Cannot connect to API: Unable to connect. Is the computer able to access the url? (cause: Error: Unable to connect. Is the computer able to access the url?)"
    timestamp=2026-11-13T22:51:14.983Z level=ERROR run=d66972ba message="stream error" providerID=cervello modelID=auto session.id=ses_e28ef41adffeRydcupCdlTjeBf small=false agent=build mode=primary error.error="AI_APICallError: Cannot connect to API: Unable to connect. Is the computer able to access the url? (cause: Error: Unable to connect. Is the computer able to access the url?)"
    timestamp=2026-11-13T22:51:32.234Z level=ERROR run=d66972ba message="stream error" providerID=cervello modelID=auto session.id=ses_e28ef41adffeRydcupCdlTjeBf small=false agent=build mode=primary error.error="AI_APICallError: Cannot connect to API: Unable to connect. Is the computer able to access the url? (cause: Error: Unable to connect. Is the computer able to access the url?)"
    timestamp=2026-11-13T23:00:13.654Z level=WARN run=5f4c0701 message="failed to add snapshot files" exitCode=128 stderr="fatal: Unable to create '/home/agenti/.local/share/opencode/snapshot/6611c83db9e976fa52eef2dd30102592e4dabc31/01c058e43aaf3b5db72064ba6232a422304c3667/index.lock': File exists.\n\nAnother git process seems to be running in this repository, e.g.\nan editor opened by 'git commit'. Please make sure all processes\nare terminated then try again. If it still fails, a git process\nmay have crashed in this repository earlier:\nremove the file manually to continue.\n"
    timestamp=2026-11-13T23:00:46.212Z level=WARN run=5f4c0701 message="server unavailable" key=chrome-devtools type=local status=failed
    timestamp=2026-11-13T23:00:47.090Z level=WARN run=5d71446b message="server unavailable" key=chrome-devtools type=local status=failed
    timestamp=2026-11-13T23:00:55.399Z level=WARN run=5f4c0701 message="cleanup failed" exitCode=128 stderr="fatal: gc is already running on machine 'FilippoPC' pid 930244 (use --force if not)\n"
    timestamp=2026-11-14T16:48:12.206Z level=ERROR run=9af8223b message="stream error" providerID=opencode modelID=gpt-5.4-nano session.id=ses_e250a79bfffemcPNqMSZIzKRBm small=true agent=title mode=primary error.error="AI_APICallError: Insufficient balance. This request is pay-as-you-go, billed to OpenCode Models credits. Top up at https://opencode.ai/console/org_01M505QKNVC8PRGF868GZG42DT/billing?credits=1. OpenCode Go covers only requests to the OpenCode Go provider."
    — coda:
    timestamp=2026-11-14T17:09:33.795Z level=INFO run=9af8223b message=loop session.id=ses_e250a79bfffemcPNqMSZIzKRBm step=47
    timestamp=2026-11-14T17:09:33.934Z level=INFO run=9af8223b message=tracking hash=c62bdf339beeaa33a4173317da05efc9e0f3519d cwd=/home/agenti/lemo-opuscar git=/home/agenti/.local/share/opencode/snapshot/b81cde40ba7a5d660d18acc610d6eed6db6548fa/2b1d4ed5a2ff3fd4ad174bc875ab8fa31e818034
    timestamp=2026-11-14T17:09:33.983Z level=INFO run=9af8223b message=process session.id=ses_e250a79bfffemcPNqMSZIzKRBm messageID=msg_1db092bed001mIoTxDmk6vqNxC
    timestamp=2026-11-14T17:09:33.985Z level=INFO run=9af8223b message=stream providerID=opencode modelID=deepseek-v4.1-flash-free session.id=ses_e250a79bfffemcPNqMSZIzKRBm small=false agent=build mode=primary
    timestamp=2026-11-14T17:09:34.002Z level=INFO run=9af8223b message="llm runtime selected" llm.runtime=ai-sdk llm.provider=opencode llm.model=deepseek-v4.1-flash-free
    timestamp=2026-11-14T17:09:40.857Z level=INFO run=9af8223b message=evaluated permission=bash pattern=".venv/bin/python core/tts/asr_check.py films/tiny-newsroom/lines.json films/tiny-newsroom/vo --lang en --model base.en 2>&1" action.permission=bash action.action=allow action.pattern=*
    timestamp=2026-11-14T17:09:40.857Z level=INFO run=9af8223b message=evaluated permission=bash pattern="tail -30" action.permission=bash action.action=allow action.pattern=*
    timestamp=2026-11-14T17:10:47.650Z level=INFO run=9af8223b message=tracking hash=c62bdf339beeaa33a4173317da05efc9e0f3519d cwd=/home/agenti/lemo-opuscar git=/home/agenti/.local/share/opencode/snapshot/b81cde40ba7a5d660d18acc610d6eed6db6548fa/2b1d4ed5a2ff3fd4ad174bc875ab8fa31e818034

<!-- fine opencode_rollback -->

<!-- fine opencode_rollback -->
