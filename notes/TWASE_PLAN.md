# Synced script event through our TWASE fork (Blocker 1)

Agreed with the user on 2026-11-03. Background and the probes that led here: `notes/BLOCKER1.md` (Q14, Q15, the simulated-click probes).

## Goal

Give campaign scripts what later Total War games call `UITriggerScriptEvent`: a player's click makes a script event, with text, fire on every PC at the same model point. Any human can send it, host or client. Every panel button (Decisions, Annex, HRE votes, ...) can then act at once in MP, instead of through turn-start dilemmas.

## Why a command, and why an existing one

- Only the command queue is synced: every PC runs the same commands in the same order, and a client's own player commands reach every PC (the recruitment probe, 2026-10-31).
- A new command type would mean reverse-engineering how the engine serialises commands for the network, and every engine would have to accept an unknown type. An existing command that already carries text travels as it is.
- The commands that carry free text (from the engine's `CCQ_*` names): `SET_UNIT_CUSTOM_NAME`, `SET_ARMY_LEGACY_NAME`, `SET_SETTLEMENT_CUSTOM_NAME`, `SET_REGION_CUSTOM_NAME`. All cosmetic, issued by the owner only.
- TWASE (fork `Atif-BE/TWASE`, cloned beside this repo) supplies both ends: a function that issues the command with a marker in the text, and a hook on the code that runs it on each PC, which skips the rename for marked text and calls a Lua handler with the sender and the text.
- The carrier is not chosen yet: phase 2 decides it from the code. Units are the first guess, because every faction always has some (a horde may have no settlement).

## Phases

| Phase | What | Done when |
|---|---|---|
| 0. TWASE runs | The user starts both rig instances; the console opens, `twase.version` is `1.4.0` | Both instances pass |
| 1. Build our fork | Build `TWASE.dll` from our fork (Visual Studio is installed; check their build setup) | Our build behaves like the release on the rig |
| 2. Engine research (no game changes) | In `empire.retail.dll`, for the four rename commands: how the UI issues each, the handler that runs it on each PC, text limits and encoding, the engine's checks. Tool: Ghidra, run headless | The carrier is chosen, with reasons, and the user agrees |
| 3. Prototype send (rig) | `twase.dev_send(text)` issues the command; a hook logs on each PC when it runs; no suppression yet | Host and client sends run on both PCs with the text intact, no desync |
| 4. Deliver as an event | The hook skips marked renames and calls a Lua handler (sender, text); more Lua functions resolved (e.g. `lua_pcall`) | Rig test: the event on both PCs at the same point, nothing renamed |
| 5. Into our pack | `MP_Send(action, data)`, its handler, determinism tests; without TWASE, fall back to turn-start dilemmas | Tests green, review clean |
| 6. Use it | Decisions Accept first, then Annex, HRE, ... | Each through the usual workflow |
| 7. Release | Two-PC Steam test, a release of our fork, install docs for players | Confirmed off the rig |

## Risks

- Every MP player must run the same TWASE build. On a PC without it a marked command is a real rename, which may desync: phase 5 needs a check, and the tracer header should log TWASE's version.
- Text length or encoding limits may be tight (phase 2; long messages could be split).
- The engine's checks on a rename may reject a client's command in some cases (phase 3).
- Addresses are per game build (Steam, GOG). Mac and Epic are out unless worked on separately.

## Status

- 2026-11-03: plan agreed. Fork created and cloned. TWASE v1.4.0 release installed on both rig instances (`winmm.dll`, `TWASE\TWASE.dll`), not yet started. Next: phase 0 (user), Ghidra for phase 2 (the user's go-ahead asked).
- 2026-11-03: phase 0 done (the user reports both rig instances start TWASE). Next: phase 1.
- 2026-11-03: phase 1 build done. xmake v3.1.2 (latest stable, checksum checked) in `C:\Tools\xmake`. In the fork: `xmake f -p windows -a x86 -m release --disable_copy=y -y`, then `xmake -y` (without `-p windows` xmake picks Git's MinGW and builds nothing). Output `build\windows\x86\release\{winmm,TWASE}.dll`, both v1.4.0, built with VS 2026. Release DLLs backed up to `C:\AttilaTest\twase-release-1.4.0\`. Left: put our build on both rig instances (games closed) and check it behaves like the release.
- 2026-11-03: the user approved Ghidra for phase 2 (run headless, reading `empire.retail.dll` only, no game changes).
