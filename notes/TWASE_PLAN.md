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

## Phase 2 result: the carrier (2026-11-03)

**`CCQ_SET_UNIT_CUSTOM_NAME` for unit id 0, with the message as its text.** Full engine notes: the fork's `docs/engine/commands.md`. RVAs are for the Steam build.

What the code shows:

- **One queue for player commands.** The UI writes every player command (recruitment `0x1522B60`, settlement rename `0x14528A0`, diplomacy) into `*(*(*g_Campaign + 0xA54) + 0x2C) + 4`, a 0x5000-byte buffer with its cursor after it. Recruitment through it is proven from a client (2026-10-31), so a command written there by a client reaches every PC. A script command (`create_force`, `0x742A80`) goes into the script interface's own queue, which fits Q14 (a client's queued script commands ran nowhere).
- **The format is plain bytes:** `u16` length (LE), `u32` command hash (BE), a flag byte (0), then the arguments as tag + data. A unit is tag `0x88` + a 4-byte id; text is tag `0x0D` + a length byte + UTF-16LE, **at most 255 code units**. The engine's writers are byte copies with a bounds check, so TWASE writes the same bytes itself, without calling them.
- **The handler runs on every PC in queue order**, from the tick's executor `0xB0B6A0`: `__cdecl void handler(READER*, MODEL*)`. The rename's handler (`0xAE55C0`) reads the unit and the text and renames only if the read worked and **the unit exists**. Id 0 reads as "no unit" without an error.
- **No checks on the sender.** The handlers don't check ownership (the UI does before issuing) and a batch carries no sender, so the sender goes into the text.

Why this carrier, over the four rename commands:

| | Unit (chosen) | Settlement / region | Army legacy name |
|---|---|---|---|
| Needs an object the sender owns | no (id 0) | the UI's path needs one; a horde may own none | an army |
| Effect without TWASE | **none on any PC** (no unit 0) | a real rename on that PC unless id 0 | same |
| Real traffic of the same type | **none**: no UI in Attila issues it (its hash is read only by its registration) | players rename settlements | players rename armies |

With id 0, a PC without TWASE does nothing at all: no rename, no change to the model. What it misses is our Lua handler, so a handler that changes state still needs every PC to run TWASE (phase 5's check). That closes the old "a marked command is a real rename" risk.

**Review (2026-11-03, a separate agent on the disassembly):** the byte layout, the executor and its call (`cdecl (READER*, MODEL*)`), the id-0 read without error and the hash are all confirmed. No filter was found anywhere (the MP layer passes the bytes on unread, the executor checks only length ≥ 7 and the hash). The code that hands the UI queue to the network was not found, so the recruitment probe is still the evidence that a client's commands travel. New points, all handled or noted in the fork's `docs/engine/commands.md`: the header's flag byte is the command's version (0, unchecked); the begin writer has no bounds check, so TWASE checks `cursor + size ≤ 0x5000` itself; a malformed command drops the rest of its tick's batch on every PC, so the writer must be exact (unit tests); the queue is re-resolved on every send and written only from the game thread (Lua); a pending submission makes the session refuse a new one, so when a command leaves depends on timing.

Limits: 255 UTF-16 code units per message, the marker and the sender included. Text is sent one byte per code unit (bytes 1-255 as is), so Lua gets back exactly the bytes it sent; NUL isn't allowed. Longer data would need several messages (phase 5, if needed). Untested so far: whether the engine sends a client's command at any moment, e.g. during another player's turn (phase 3 tests it).

## Phase 3: send and a logging hook (code done 2026-11-03; rig test with phase 4)

Fork branch `script-messages`, commit `c44ea8d`:

- `src/core/ScriptMessageFormat.hpp`: the command's bytes. `Encode(hash, sender, text)` gives `u16 length | u32 hash (BE) | 0 | 0x88 00000000 | 0x0D n | n UTF-16LE units` for the text `twase1|<sender>|<text>`, one code unit per byte (1-255). It refuses NUL, an empty sender or one with `|`, and anything over 255 units. `Decode(data, start, length, cursor)` does the reverse, bounds-checked against the command's end, and returns nothing unless it's unit 0, the text tag, all units ≤ 0xFF and our marker.
- `src/platform/win32/dll/Hooks/ScriptMessages.cpp`:
  - `Send(text)` reads the sender from `Campaign_LocalFaction` → `Faction_Record` key and the hash from `0x24694A8`, and resolves the queue chain with `SafeRead` on every call. It appends the encoded command and advances the cursor, keeping 0x400 bytes free for the engine's next command.
  - The Detours hook on `0xAE55C0` decodes the command before calling the original handler (which renames nothing for unit 0), then logs `[ScriptMessages] ran: from <sender>, <n> bytes: <text>` to the TWASE log and the console.
  - It's attached in its own transaction after the main hooks. It is skipped on a build without the addresses (GOG: 0).
- `twase.send(text)` in `LuaApi.cpp` (flag `TWASE_HAS_SCRIPT_MESSAGES`: 1 on Windows, 0 on Mac). It raises a Lua error with the reason when a send fails.
- Tests: `tests/script_message_format.cpp`, an `xmake` target `tests` that isn't in the default build (`xmake build tests; xmake run tests`). They cover the exact bytes, round trips (at an offset, all bytes 1-255), the 255 limit, refusals, and that nothing of the engine's (a real unit, another tag, no marker, wide units, truncated or malformed commands) decodes. All pass.
- Review (separate agent): no bugs. Fixed from it: the 0x400 headroom (the engine's begin writer has no bounds check, so a nearly full queue could break the player's next command), more edge tests, `TWASE_THISCALL`. Still noted: the sender is self-reported (fine for co-op), and the existing `Hook::Detach` sets its flag the wrong way round (upstream code, not ours, harmless here).

## Phase 4: deliver to Lua (code done 2026-11-03; rig test pending)

Fork commit `55101f7` (branch `script-messages`):

- `twase.set_message_handler(fn | nil)` stores `fn` in the registry field `twase_message_handler` of the state it's called in.
- When a message runs, `Deliver` finds the campaign scripts' state by its `decoda_name` (`EpisodicScriptingEnv`, new `LuaGameEnvironment::FindState`). It looks the state up on every message, because battles and loads replace states. It then calls `fn(sender_key, text)` under `pcall`. Errors are logged (`[ScriptMessages] the message handler failed: ...`). A PC with no handler logs "no message handler set". The message is also logged as before.
- Docs: the fork's `docs/modding/lua-api.md`, "Synced script messages".
- Test mod `tests/rig/twase_msgtest/scripting.lua` (a loose TWASE script mod):
  - It sets the handler on every PC.
  - `msgtest(text)` sends a message.
  - `msgtest_gold(n)` sends one that gives the sender `n` gold through `cm:treasury_mod` on every PC. That's a state change, so a PC that missed it would desync.
  - Each PC logs `[msgtest] ran: turn <t>, from <key> (treasury <n>): <text>`.
- Review (separate agent): the C++ is sound (stack balance, no `longjmp` across C++ objects, no metamethods on the registry, NUL-free strings). It fixed three doc errors itself:
  - the example's pattern: `%w` doesn't match `_`
  - the framing size: 8 bytes, the key not included
  - a warning never to call `twase.send` in the handler: every PC would send its own copy

  I added a line that every PC needs the same mods and `auto_load_mods`, and a null-faction guard in the test mod.
- Open points (none blocks the rig test):
  - one handler per campaign, so a second mod's call replaces the first (a dispatcher by prefix belongs in our pack, phase 5)
  - re-entrancy if a script function ever ran a model tick synchronously (unverified, low)
  - `FindState` takes the first `EpisodicScriptingEnv` if two ever exist at once
  - script commands such as `create_force` called inside the handler are untested
- **Deployed to the rig (2026-11-03):** our build's `winmm.dll` and `TWASE\TWASE.dll` in `C:\AttilaTest\Host` and `C:\AttilaTest\Player2` (hashes checked), and the test mod in `data\campaigns\main_attila\mods\twase_msgtest\` of both. Both have `auto_load_mods = true`. To go back to the v1.4.0 release: `C:\AttilaTest\twase-release-1.4.0\`.

### Rig test (phases 1, 3 and 4 together)

Logs: `C:\Sandbox\Atif\Attila1\drive\C\AttilaTest\Host\TWASE\logs\` and `...\Attila2\drive\C\AttilaTest\Player2\TWASE\logs\` (the newest `twase-*.log`).

1. **Phase 1:**
   - Start both instances. In each, the console (key below Esc) opens, and `print(twase.version)` gives `1.4.0`.
   - The log has `The script messages hook was attached`.
   - Load a campaign. The log has `[msgtest] handler set`.
2. **SP, one instance:**
   - In the campaign console, `msgtest("hello")`.
   - The log should show `[ScriptMessages] sent: ...`, then a moment later `[ScriptMessages] ran: from <your faction>, 5 bytes: hello` and `[msgtest] ran: ...`.
   - Then `msgtest_gold(10)`: the treasury goes up by 10. No unit gets renamed.
3. **MP co-op (host from Host, join from Player2):**
   - a. Host, at its own turn: `msgtest("h1")`.
   - b. Client, at its own turn: `msgtest("c1")`.
   - c. Client, during the host's turn: `msgtest("c2")`.
   - d. Host, during the client's turn: `msgtest("h2")`.
   - e. Both: `msgtest_gold(10)` once each.
   - **Pass:**
     - Both logs show every `[msgtest] ran` line, in the same order, with the same turn and treasury.
     - The treasuries match on both PCs.
     - There's no desync up to two turns later.
   - Note which sends never ran, or ran late (c and d test whether the engine sends a command outside the sender's turn).

### Rig test 1 (2026-11-03, MP co-op, 2 instances, 1 PC; host Sicily, client Genoa)

**Messages from both the host and the client ran on both PCs, in the same order, about 0.1-0.5 s after the send.** From the TWASE logs (`twase-2026-11-03-19-26-23.log` Host, `...-19-26-24.log` Player2):

| Sent by | Text | Ran on Host | Ran on Player2 |
|---|---|---|---|
| host | `h2` | 19:28:56.088 | 19:28:55.940 |
| client | `c1` | 19:29:30.905 | 19:29:30.821 |
| client | `gold:10` | 19:29:51.617 | 19:29:51.540 |
| host | `gold:10` | 19:30:16.522 | 19:30:16.497 |
| client | `c2` | 19:30:52.553 | 19:30:52.832 |
| host | `h1` | 19:31:02.930 | 19:31:03.232 |

- Phase 1 passes. Both run our build: `The script messages hook was attached`, the Steam build ID, v1.4.0.
- Phase 3 passes. A client's message reaches the host, so player commands carry what queued script commands couldn't (Q14). Nothing was renamed.
- Phase 4 was not proven. The test mod's handler failed on both PCs at its first line: `out` is a table in Attila's campaign (its log function is `output`). So the gold messages changed nothing anywhere, and nothing reached Lua beyond the call. The failure was the same on both PCs, which shows the handler was called on both. Fixed in the fork (`7d4e410`): the mod logs with `output` and to its own `twase_msgtest.log` in each game folder, because TWASE writes the game's Lua output only at `debug` level. Deployed to both instances.
- Still to note from the user: which turns the sends were made in (c and d of the procedure), and whether a desync came later.

### Rig test 2 (2026-11-03, same session, the fixed test mod; the campaign reloaded at 19:34:26)

**Phase 4 passes (2 instances, 1 PC): a message changed the campaign the same way on both PCs.** From `twase_msgtest.log` in each game folder:

| Sent by | Host | Player2 |
|---|---|---|
| host, `gold:10` (19:35:38) | ran turn 1, Sicily 14000 → 14010 | ran turn 1, Sicily 14000 → 14010 |
| client, `gold:10` (19:35:57) | ran turn 1, Genoa 6000 → 6010 | ran turn 1, Genoa 6000 → 6010 |

- Each message ran once per PC, at the same turn, from the same treasury, with the same result, and the handler ran without errors.
- One PC only: a two-PC Steam session must confirm it (phase 7).
- The client's send was made during the host's turn and ran at once on both PCs (user). There was no desync afterwards (user). So a client can act at any moment, not only in its own turn.

Status: phases 0-4 done. Next: phase 5 (`MP_Send` in our pack, with the TWASE check and the dilemma fallback).

## Phase 5: `MP_Send` in our pack (code done 2026-11-03; rig check pending)

New library `src/campaigns/main_attila/common/mk1212_mp_send.lua`, loaded and set up by `common/main.lua` (`Add_MP_Send_Listeners` in `Common_Initializer`). Note: `notes/common/mk1212_mp_send.md`.

- **API:**
  - `MP_Send_Register(action, handler)` at load.
  - `MP_Send(action, data)` from a click. It returns true if sent, false if the path is off.
  - `handler(sender_faction, data)` runs on every PC.
  - `MP_Send_Available()`: the same on every PC.
  - Wire format `mpfix1|<action>|k=v,...`, keys sorted.
- **TWASE check (the request/reply handshake):**
  - At each first tick, every PC with TWASE sets its handler, then sends a request `hello`.
  - A request resets every PC's table to its sender, and the other PCs reply. Only the PC whose local faction it is sends.
  - The path is on when every human faction has announced the same protocol and TWASE version.
  - A PC without TWASE never sees messages and never announces, so every PC keeps the path off.
  - Nothing is saved. The proof is repeated in every session.
- **Fallback:** when `MP_Send` returns false, the feature does nothing locally and keeps its `MP_Choice` turn-start dilemma (or stays SP-only). That's wired per feature in phase 6.
- **Receivers run every message** they get, whatever their own availability says. Only the sender checks.
- **Tracer v13** logs `twase` (the version or `none`) and `twase_send` per PC in its header.
- **Tests:** `tests/common/mk1212_mp_send_test.lua` has 23 tests, with a fake TWASE network `tests/lib/twase_net.lua` that runs each message on every attached machine in send order. Among them:
  - determinism between host and client
  - no TWASE, mixed versions or protocols, and SP all keep it off
  - a late handler, one-sided rebuilds and three humans
- **Review (separate agent, twice):** the first round found MPS-1, the first design's one-sided "on", which the handshake fixes. The second found no desync. That round brought the three-human test, the rule to bump `MP_SEND_PROTOCOL` whenever a handler changes, and the open point that the reply is sent from inside the handler, during the model's command processing. Full suite 776 passed.
- **Deployed to the rig (2026-11-03):** the built fixes pack (with `mk1212_mp_send.lua`) and tracer v13 in both instances' `data` (hashes checked). The TWASE test mod was removed from both, because our library now owns the TWASE handler. It's still in the fork under `tests/rig/`.

### Rig check (phase 5)

1. Load the MP co-op campaign on both instances (host first, as usual).
2. After loading, in the TWASE console on **both**, run `print(MP_Send_Available())`.
   - **Pass:** `true` on both.
   - The TWASE logs then show one `hello` with `r=1` per PC and one reply (`r=0`) from the other, all `ran` on both PCs. The reply proves that a send from inside a handler (during the command processing) works.
3. The tracer headers show `twase 1.4.0` and `twase_send true` on both.
4. Optional: reload the save once and check step 2 again.

**Result (2026-11-03, MP co-op, 2 instances, 1 PC; host Sicily, client Genoa): passed.**

- `MP_Send_Available()` printed `true` on both (user).
- TWASE logs (`twase-2026-11-03-19-59-34.log` Host, `...-19-59-36.log` Player2): both PCs ran the same four hellos in the same order, about 0.4 s apart:
  1. Sicily's request (20:01:26.741 / .738)
  2. Genoa's request (.742 / .739)
  3. Sicily's reply (27.334 / 27.125)
  4. Genoa's reply (.335 / .125)
- Each reply was sent from inside the handler, within a millisecond of the request running, and ran on both. **A send during the model's command processing works**, which closes that review point.
- Genoa's reply to Sicily's request ran after Genoa's own request had reset the tables: the "late reply" case, the same on both PCs.
- Tracer v13 headers: `twase 1.4.0`, `twase_send true` on both.
- The `SERR` lines were all known ones, the same on both: the startup errors and `CharacterEntersGarrison_Constantinople` (`kingdom_byzantium.lua:127`, `TEST_CAMPAIGN.md`).

Phase 5 done. Next: phase 6, Decisions Accept through `MP_Send`.

## Phase 6, step 1: Decisions (code done 2026-11-03; rig test pending)

- **Accept in the MP Decisions panel acts at once when `MP_Send_Available()` (DEC-UI-5, `notes/mechanics/decisions/mechanics_decisions_ui.md`).**
  - The click sends `accept_decision{decision}`. On every PC, `Decision_MP_Accept` checks from model state that:
    - it's the sender's turn (`FACTION_TURN`)
    - the sender holds the decision enabled
    - the decision isn't automatic
  - It then calls the decision's own `MP_Choice` handler (`mpfix_<key>`) with choice 0. That's the handler the dilemma's first choice uses, and it re-checks the conditions and applies the decision.
  - Covers all 10 MP decisions: 7 region kingdoms, the Byzantine and Roman empires, and Pope money.
  - The tooltip shows 1212's SP text.
- **No decision pop-ups while the path is on (DEC-UI-6):** the 10 offers go through `Decision_MP_Offer`, which skips the dilemma then. SP is the baseline, so a decision waits in the panel. Annexation and crusade joins keep their dilemmas.
- **Without TWASE nothing changes:** view only, plus the turn-start dilemmas (MPC-1).
- `MP_SEND_PROTOCOL` went to 2, for the new action.
- Pope money's MP entry now follows the favour at once (`Update_Pope_Favour`), as in SP (found in review).
- **Tests:**
  - `tests/mechanics/decisions/mechanics_decisions_mp_send_test.lua`, 13 tests, including Poland and Pope money end to end on two machines: the kingdom formed or 5000 gold paid once, identical saves.
  - `pope_money_mp_test.lua`: the mid-turn entry update.
  - Full suite: 778 passed.
- **Review (separate agent):** no desync, no SP change, no save change. It read each of the 10 handlers' re-checks. MEDIUM: the Pope money entry (fixed). LOW: docs and tests (fixed). Accepted: the HRE-emperor gap (the same in SP), and a stale click's button staying inactive (UI only).

**The test-trigger pack, slimmed (user, 2026-11-03).**
- The pre-TWASE Blocker 1 probes are gone, with their tests: `q14` event notes, `q15_relay` (chat relay, queued spawn and clean-up), `u1_click_dilemma` (behind DSYNC-8). Their results stay in `BLOCKER1.md` and in `TEST_CAMPAIGN.md`'s session log.
- `kpol2_regions` now feeds the panel test.
- The new `pfav7_favour` (turn 2) sets each human Catholic's favour to 8, so "Ask the Pope for money" can be accepted from the panel.
- Kept, still open: `com6_transfer`, `annex1_*`, `stop1_separatist_region`, the moved crusade dates.
- `TEST_CAMPAIGN.md` is rewritten to match. Turn 2 is the phase 6 rig test.

## Tooling (how to repeat it)

- **xmake** v3.1.2: `xmake-v3.1.2.win64.zip` from the xmake-io/xmake GitHub release, SHA-256 checked against its `.sha256`, extracted to `C:\Tools\xmake` (not on PATH). Build the fork from its root: `$env:PATH="C:\Tools\xmake;$env:PATH"; xmake f -p windows -a x86 -m release --disable_copy=y -y; xmake -y`. Output `build\windows\x86\release\{winmm,TWASE}.dll`. `-p windows` is required: in this shell xmake otherwise picks Git's MinGW, finds no target and still says "build ok".
- **Ghidra** 12.2 (`ghidra_12.2_PUBLIC_20261016.zip`, SHA-256 from the release notes checked) in `C:\Tools\ghidra_12.2_PUBLIC`, with **Temurin JDK 25.0.5+8** (checksum checked) in `C:\Tools\jdk-25.0.5+8`; Ghidra 12 refuses JDK 21. Nothing installed system-wide.
- **Project** `C:\Tools\ghidra_projects\attila`, made from a copy of the Host's `empire.retail.dll` (Steam build, SHA-256 `8A40CBCF...353D`, the one TWASE supports) in `C:\Tools\ghidra_projects\input\`. `C:\Tools\ghidra_projects\headless.ps1` runs `analyzeHeadless` with the JDK and an 8 GB heap. Import and analysis: `headless.ps1 C:\Tools\ghidra_projects attila -import <dll> -overwrite`.
- **Scripts** in `C:\Tools\ghidra_projects\scripts\` (Java, compiled by Ghidra): `StringXrefs.java <out> <string>...` (references to a string, and the vtables of small getter functions), `XrefsTo.java <out> <rva>...` (references to an address), `Decompile.java <out> <rva>...` (C of functions, with their references), `Disasm.java <out> <rva>[:<count>]...` (instructions), `DumpPtrs.java <out> <rva>:<count>...` (pointer tables). `C:\Tools\ghidra_projects\run.ps1 <Script.java> <args>` runs one on the analysed program (`-process empire.retail.dll -noanalysis`), about 12 s each; outputs in `C:\Tools\ghidra_projects\out\`.
- **The trail of phase 2**, to check it: `StringXrefs` on `CCQ_SET_UNIT_CUSTOM_NAME` → its registration `0x761D0` (hash global `0x24694A8`, handler `0xAE55C0`); `XrefsTo 703A50` (the command table) → the executor `0xB0B6A0` and a debug dump `0xB1CDB0`; `XrefsTo 24694AC` (settlement rename hash) → its UI issuer `0x14528A0`; `Decompile` on the writers `0x14324C0`, `0x325860`, `0xD464A0`, `0x1BB580` and readers `0xAB1CF0`, `0xD45A90`; `Disasm AE55C0` and `Disasm B0B7D4:12` for the calling convention.

## Risks

- Every MP player must run the same TWASE build. With the phase 2 carrier a PC without it changes nothing, but it misses the Lua handler, so a handler that changes state desyncs there: phase 5 needs a check, and the tracer header should log TWASE's version.
- Text length or encoding limits may be tight (phase 2; long messages could be split).
- The engine's checks on a rename may reject a client's command in some cases (phase 3).
- Addresses are per game build (Steam, GOG). Mac and Epic are out unless worked on separately.

## Status

- 2026-11-03: plan agreed. Fork created and cloned. TWASE v1.4.0 release installed on both rig instances (`winmm.dll`, `TWASE\TWASE.dll`), not yet started. Next: phase 0 (user), Ghidra for phase 2 (the user's go-ahead asked).
- 2026-11-03: phase 0 done (the user reports both rig instances start TWASE). Next: phase 1.
- 2026-11-03: phases 2-4 done in code and reviewed (sections above), our build and the test mod deployed to the rig. Next: the user's rig test (above), then phase 5.
- 2026-11-03: rig tests 1-2 passed. Phases 1, 3 and 4 are confirmed on 2 instances, 1 PC: messages from the host and the client ran on both PCs in order, and changed the treasury identically. Next: phase 5.
- 2026-11-03: phase 5 code done and reviewed (MPS-1 found and fixed), deployed to the rig. Next: the phase 5 rig check, then phase 6 (Decisions Accept first).
- 2026-11-03: phase 5 rig check passed. Phase 6 step 1 (Decisions) done in code and reviewed; the test pack slimmed to the probes still open. Next: the test campaign's turn 2 on the rig, then the next panel buttons (Annex, HRE, ...).
- 2026-11-03: **phase 6 step 1 passed on the rig** (2 instances, 1 PC): Pope money and Poland's kingdom were accepted from the MP panel and ran identically on both PCs, with no pop-up and every hash equal through turn 3 (`TEST_CAMPAIGN.md`). The first run's client left on an engine tick-data overflow (not a desync, most likely the rig). Next: the next panel buttons (Annex, HRE, ...) and the two-PC Steam test.
- 2026-11-03: phase 6 step 2 (Annex Vassals, ANNEX-7) done in code and reviewed: the diplomacy annex button starts or aborts on every PC through `MP_Send` (protocol 3), with no annex pop-up while the path is on. Next: the crusade join button (the user's request), then crusader recruitment (it needs a decision on per-faction caps).
- 2026-11-03: phase 6 step 3 (the crusade join button, PUI-5) done in code and reviewed: SP's army button joins on every PC through `MP_Send` (protocol 4), with the bundle on the army clicked, and no join pop-up while the path is on. PUI-6 (user): the armies on crusade are wiped when a crusade ends. Next: crusader recruitment (PUI-2) with separate caps per faction (user, 2026-11-03).
- 2026-11-03: phase 6 step 4 (crusader recruitment, PUI-2) done in code and reviewed: SP's crusader panel recruits on every PC through `MP_Send` (protocol 5), with caps per faction, and MP never fires the auto-merge shortcut. Next: the rig test of steps 2-4 (`TEST_CAMPAIGN.md` turns 3-4), then the HRE.
- 2026-11-03: rig test of step 3: the join button showed but its click sent nothing. The click checked the button's UI state for `active`, which it never is at `ComponentLClickUp`. It now checks the handler's model rule (`Crusade_Join_MP_Click_Allowed`) instead (PUI-5 rig note). Protocol unchanged: no handler or message changed.
- 2026-11-03: phase 6 step 5 (the HRE panel, HREU-4) done in code and reviewed. With the path on, the vote, back-candidate, decree and reform buttons act on every PC through `MP_Send` (protocol 6), after a model re-check of the SP button rules. Without the path the panel stays view only, and no HRE dilemmas are built (user). Reform 9 leaves human members independent and re-allows war between them (HRER-6). Next: the rig test with HRE on (`STATUS.md` queue, Q13 / HRE).
- 2026-11-03: the HRE rig run passed (`TEST_CAMPAIGN.md`). `MP_SEND_PROTOCOL` 7: the kingdom and Rome answer handlers, which `accept_decision` reaches, now re-check the HRE (HREF-11). The reform button greys out until its message lands (HREU-5).
- 2026-11-03: phase 1 build done. xmake v3.1.2 (latest stable, checksum checked) in `C:\Tools\xmake`. In the fork: `xmake f -p windows -a x86 -m release --disable_copy=y -y`, then `xmake -y` (without `-p windows` xmake picks Git's MinGW and builds nothing). Output `build\windows\x86\release\{winmm,TWASE}.dll`, both v1.4.0, built with VS 2026. Release DLLs backed up to `C:\AttilaTest\twase-release-1.4.0\`. Left: put our build on both rig instances (games closed) and check it behaves like the release.
- 2026-11-03: the user approved Ghidra for phase 2 (run headless, reading `empire.retail.dll` only, no game changes).
