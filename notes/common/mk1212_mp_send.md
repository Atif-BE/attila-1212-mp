# common/mk1212_mp_send.lua (new, MP fixes submod)

**MP status:** ACTIVE in MP only, loaded by `common/main.lua` (src). `Add_MP_Send_Listeners` runs in `Common_Initializer`. Used by: `accept_decision` (the Decisions panel, DEC-UI-5) `annex_vassal` (the diplomacy annex button, ANNEX-7) `crusade_join` (the army's join-crusade button, PUI-5), `crusade_recruit` (crusader recruitment, PUI-2), the HRE panel actions (HREU-4), `pop_recruit`, `pop_dequeue`, `pop_disband` and `pop_replace` (Population's clicks, POPUI-1..4), `buffer_release` and `buffer_transfer` (Buffer States, BUFF-4), and `region_trade`, `region_offer` and `region_offer_reply` (Region Trading, RT-3 and RT-2), `priest_favour_skill` and `spy_papal_intrigue` (a priest's Papal Favour purchase and a spy's Undermine Papal Favour result, S-015), and `conclave_vote` (a human's vote in the conclave, PCOL-7, S-014).
**Purpose:** blocker 1, TWASE_PLAN phase 5. A synced path from a click to game state, at once. The faster sibling of `mk1212_mp_choice.lua`, which needs a turn-start dilemma.

- `MP_Send_Register(action, handler)` runs when the feature's script loads.
- `MP_Send(action, data)` runs from the click, on the clicking PC only. It sends `action` and `data` through TWASE (`twase.send`, a synced script message: `TWASE_PLAN.md`), and returns true if it was sent.
- The message runs on every PC at the same point of the model: `handler(sender_faction, data)` there.

## Usage

```lua
MP_Send_Register("accept_decision", function(sender_faction, data) ... end); -- at load
if not MP_Send("accept_decision", {decision = key}) then ... end;          -- in the click handler
```

## Design rules

- **Every PC must agree whether the path is on.** `MP_Send_Available()` is true only when every human faction in the world's faction list has announced itself with the same protocol and TWASE version. There's no "living" check: Attila's interface has no `is_dead`. A dead human whose PC has left would keep the path off, the same on every PC. Announcements are messages, so they run on every PC in the same order (a handshake, MPS-1):
  - At the first tick of each load, after setting its handler, a PC with TWASE sends a **request** (`hello`, `r=1`).
  - A request resets the table to its sender, on every PC. Every other PC with TWASE then sends a **reply** (`r=0`). Only the PC whose local faction is that one sends: a local send, like a click.
  - A reply adds its sender. A late reply to an older request re-adds a faction that does have TWASE, the same on every PC.
  - The last request to run was sent after every PC had set its handler, so every PC ends with the same table, even if an earlier request ran on a PC that had no handler yet.
  - A PC whose own entry is missing at its own faction's turn start (its sends failed) sends a request again. A failed send is reported once per session.
  - A PC without TWASE gets no messages, so for it the path is off. The TWASE PCs never get its hello, so for them it's off too.
  - Nothing about it is saved: TWASE has to be proven again in every session. Until the announcements have run (a moment after loading) the path is off on every PC alike.
- **Receivers don't check whether the path is on.** A PC that has the handler set runs every message. Otherwise a click sent just before another PC's request reset the tables would run on the sender and be dropped elsewhere.
- **Off means the feature keeps its other path.** `MP_Send` returns false and sends nothing. The feature then keeps its turn-start dilemma (`MP_Choice`) or its SP-only status. A feature must never act locally after a false.
- **Decisions in model events may read `MP_Send_Available()`**, e.g. not to offer a turn-start dilemma when the panel button works. It's the same on every PC at every model point, except in the window described under Limits (a PC whose script state is new while the others' isn't). A feature that reads it in a model event takes that risk.
- **`MP_SEND_PROTOCOL` must change whenever any handler's behaviour changes** (every release that touches one). History: `1` the handshake only; `2` adds `accept_decision` (DEC-UI-5); `3` adds `annex_vassal` (ANNEX-7); `4` adds `crusade_join` (PUI-5); `5` adds `crusade_recruit` (PUI-2); `6` adds the HRE panel actions (HREU-4); `7` the kingdom and Rome answers that `accept_decision` reaches re-check the HRE (HREF-11); `8` `annex_vassal` skips a vassal that is not in the world (ANNEX-6); `9` adds the Population actions (POPUI-1..4); `10` adds `buffer_release` and `buffer_transfer` (BUFF-4), `region_trade` (RT-3), `region_offer` and `region_offer_reply` (RT-2). (On their branch these were 9, 10 and 11; never built into a pack, renumbered at the merge.) `11` adds the occupation gifts (OCC-3); `12` adds Change Capital and the hello's capability (CAP-3); `13` `crusade_join` follows 1212 25.11.26 (S-009): each army pledged gives 1 favour and a crusade against a Catholic gets its own bundle; a realm's first army no longer gives +2; `14` adds `priest_favour_skill` and `spy_papal_intrigue` (S-015), the only two sent from a model event, by the owner's PC alone; `15` the pope UI is 1212 25.11.26's (S-010): `crusade_recruit` is sent from upstream's card lookup, which finds the card the old check never matched (PUI-7); `16` adds the College panel's `college_approach`, `college_pope`, `college_assassinate` and `college_crusade` (S-013). `17` adds `conclave_vote` (PCOL-7, S-014), sent by the conclave panel's Confirm. Two pack versions with the same protocol would see the path on and run the same message differently. Receivers trust the protocol check of the announcements.
- **The handler decides from the message and the model only.** The sender comes from the message: the sending PC writes its own faction key (TWASE), so it is checked to be a human faction, and messages from anything else are dropped with a `script_error`. Handlers re-check their conditions, as with `MP_Choice`: the click was made on a UI that might be a moment out of date.
- **`data` holds explicit keys only**, as in `MP_Choice`: string keys and values without `; | , =`, sorted when sent, so the text doesn't depend on `pairs` order. A message has at most 255 bytes, framing and the sender's key included. `MP_Send` raises an error for bad data and returns false (with a `script_error`) if TWASE refuses the send.
- **Never send from a handler or a model event unless only one machine sends.** They run on every PC, so every PC would send its own copy. The handshake's reply and retry are gated to the PC whose local faction it is.
- **The reply is sent from inside the message handler**, during the model's command processing. TWASE writes into the UI queue, not the batch being run, so a refused send is caught and reported, the same on every PC. The engine accepts such a send: it was seen on the rig on 2026-11-03.
- **A turn start can add one extra round:** a PC whose reply is still in flight when its own turn starts sends a request too. It converges the same way on every PC, with a moment of "off".
- **Action names** must be non-empty strings without `; | , =`. `hello` is the library's own. An unknown action is dropped with a `script_error`. A handler error is reported with a `script_error` and doesn't stop later messages.
- **One TWASE handler per campaign:** `Add_MP_Send_Listeners` sets ours, and a loose TWASE mod loaded later on one PC could replace it there. Every PC needs the same mods (TWASE's docs ask for this too).
- **SP is untouched:** the library does nothing outside multiplayer, and the features keep 1212's SP code. In SP, `MP_Send` still raises for bad data, a programming error, before it returns false.

## Limits (not fixable in this file)

- **A message that runs where no campaign script state or handler exists is lost on that PC only.** This happens between a PC's script loading and its first tick, or if one PC's campaign state were rebuilt while the others' were not. Then, until that PC's request has run, the others still see the path on and it sees it off: a model event reading `MP_Send_Available()` in that window would differ. It's open whether that ever happens in Attila MP (a battle, a rejoin). Every PC loading a save together is fine.

## Wire format

`mpfix1|<action>|k=v,k=v` (data keys sorted). `hello` carries `p` (the protocol, `MP_SEND_PROTOCOL`), `r` (1 request, 0 reply) and `t` (`twase.version`). Any text without the `mpfix1|` prefix belongs to another mod and is ignored.

## Proof

`tests/common/mk1212_mp_send_test.lua`, with a fake TWASE network (`tests/lib/twase_net.lua`) that runs every sent text on every attached machine, in send order, with the sending machine's local faction as the sender, as TWASE does. The tests cover:
- the path on everywhere after the announcements, off before
- host and client clicks handled on both machines, identically
- the path off on every machine with no TWASE on one machine, mixed TWASE versions, or mixed protocols
- SP inert
- non-human senders and their announcements dropped and reported
- other mods' texts ignored
- unknown actions and failing handlers reported, with later messages still run
- data sorted and copied
- bad input raising
- too long refused
- nothing saved, and a reload needing new announcements
- a repeated announcement
- a handler set after another machine's request ran (MPS-1)
- one machine rebuilt, with a click in the window still run on both (MPS-1)
- the availability the same on both machines after each handshake message (MPS-1)
- the retry at the own turn start, reported once
- the wiring in `common/main.lua`

## Findings

### MPS-1 HIGH: the first design could leave one PC on and another off for the whole session (found in review, before release)

- **Status:** FIXED (2026-11-03) | Confidence: MEDIUM
- **Where:** the first version of `mk1212_mp_send.lua`. Each PC sent one `hello` at its first tick, a hello only added its sender, and a receiver dropped actions while its path was off.
- **What:** if the host's hello ran on the client before the client's first tick had set its handler, the client missed it for good: the host was on and the client off. The same happened if one PC's script state were rebuilt alone. A host click then ran on the host only.
- **Fix:** the request/reply handshake above, and receivers that don't check the path.
- **Proof:** the three MPS-1 tests above.
- **Confidence reason:** MEDIUM. The tests drive every order the fake allows, but the fake can't show what Attila does between script load and first tick, or during a battle. The handshake has not run in game yet.
- **In-game:** the handshake passed on 2026-11-03 (MP co-op, 2 instances, 1 PC). Both PCs ran the same 4 hellos in the same order, the replies sent from inside the handler ran on both, and `MP_Send_Available()` was true on both (`TWASE_PLAN.md`). No click has gone through it yet (phase 6).
