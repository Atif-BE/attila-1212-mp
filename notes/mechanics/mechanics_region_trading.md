# mechanics/mechanics_region_trading.lua
**MP status:** ENABLED in MP since 2026-11-04 with TWASE on every PC: trades with AI factions (RT-3), and offers to another human, who accepts or declines (RT-2). Without TWASE the trade button never activates in MP. 1212 only called `Add_Region_Trading_Listeners()` in the SP branch (`original/campaigns/main_attila/mechanics/main.lua:39`).
**Purpose:** Adds a "trade regions" mode to diplomacy: the player ticks own/other regions, a value heuristic enables "Send", and the regions are transferred.

## Findings
### RT-1 HIGH — Region transfers executed directly from a UI click
- **Status:** FIXED by RT-3 (2026-11-04) | Confidence: MEDIUM (see RT-3)
- Where: `original/campaigns/main_attila/mechanics/mechanics_region_trading.lua:313-314` (`button_send` in `ComponentLClickUp`) → `Process_Region_Trade` `:177-200`: `Transfer_Region_To_Faction(regions_giving[i], DIPLOMACY_SELECTED_FACTION)` and `Transfer_Region_To_Faction(regions_recieving[i], cm:get_local_faction())`.
- What: The lists come from the local UI checkbox state (`:122-153`). The receiver is the local faction. All of this runs on the clicking machine only.
- Why it would desync: host gives region X to an AI → only the host transfers it, so the client's map differs immediately.
- Fix direction: Send (giver, receiver, region list) through a synced UI→model event, and validate and transfer in its handler.

### RT-2 HIGH — No acceptance logic at commit; another human can be the target
- **Status:** FIXED (2026-11-04) | Confidence: MEDIUM. Re-validation from the model: RT-3. Human targets (user, 2026-11-04): the other player must accept, below.
- Where: acceptance is only the UI button state (`:155-174`). `Process_Region_Trade` does no re-check. `DIPLOMACY_SELECTED_FACTION` can be any faction, including another human (`:264`, `:341-357` only exclude hordes and war).
- What/Why: In MP a player could take ("demand") another human's regions with no consent. Even with a synced path, the trade has no counter-party acceptance for human targets. Multi-human assumption.
- Fix direction: Disallow human targets (or require a synced accept from the other human); re-validate value server-side in the synced handler.

## Safe local-only uses
- `Calculate_Region_Value`/`Calculate_Region_Trade_Value` (`:39-175`) only set UI states (reads `campaign_ai():strategic_stance_between_factions`). `Open_Region_Trading_Panel` (`:210-260`), `OnPanelOpenedCampaign_Region_Trading_UI`, `TimeTrigger_Region_Trading_UI` (`:324-364`): UI only, using `cm:get_local_faction()`.
- File-local `regions_giving`/`regions_recieving`/`region_trade_panel_open` (`:11-13`) are transient UI state, so they don't need saving.

## Dependencies
- `DIPLOMACY_SELECTED_FACTION`, `DIPLOMACY_PANEL_OPEN` (`common/ui/mk1212_global_ui.lua`), `Transfer_Region_To_Faction` (`common/mk1212_common.lua:539-562`, which defers AI-owned transfers on that AI's turn via `REGION_TO_TRANSFER` and uses a 0.1 s `cm:callback`), `FACTIONS_VASSALIZED_ANNEXING` (Annex), `REGION_TRADING_*` tables (`mechanics_lists.lua:659`, `:2209`).

### RT-3 — Region trades with AI factions act in MP through TWASE (user, 2026-11-04)
- **Decisions (user, 2026-11-04):** Region Trading on in MP. Without TWASE on every PC: off in MP. With a human on the other side, that player must accept (RT-2, next).
- **Status:** DONE for AI targets (2026-11-04) | Confidence: MEDIUM. The proven click pattern (Decisions, Annex), every check from model state. Region transfers from a TWASE message on the sender's turn: not seen in game yet. 1212's value rule reads `strategic_stance_between_factions` for the pair (sender, AI target). The HRE rig run found the stance identical on both PCs for the pairs it logged (members towards the emperor: AI to human and human to human, Q13); a human towards an AI was not logged, assumed the same.
- **Fix** (`src/campaigns/main_attila/mechanics/mechanics_region_trading.lua`, `src/campaigns/main_attila/mechanics/main.lua`, `src/campaigns/main_attila/common/mk1212_mp_send.lua`):
  - `mechanics/main.lua` calls `Add_Region_Trading_Listeners()` in MP too.
  - The panel is 1212's. In MP the trade button activates only when `MP_Send_Available()` (AI or human target, RT-2). Send stays inactive if the trade would not fit in one message (`MP_Send_Fits`, new in the send library: at most 255 units with TWASE's frame and the sender's key; about 6-8 regions).
  - In MP, Send sends `MP_Send("region_trade", {t = target, g1.. = regions given, d1.. = regions demanded})` and moves nothing itself.
  - `Region_Trade_MP(sender, data)` runs on every PC. It refuses the trade unless:
    - it is the sender's turn (`FACTION_TURN`), the target is another faction in the world, alive, an AI, not a horde (nor the sender), not at war with the sender, and not being annexed;
    - at least one region; each region in the world, listed once, owned by its side, not that side's capital, not under siege (the rules 1212's panel lists by);
    - 1212's value rule holds, computed by 1212's own `Calculate_Region_Value` for the target: what the target gets is worth at least what it gives, and a pure gift is worth at least 1500. This is exactly when 1212's Send button is active (tested on the same trades).
  - Then the regions move with `Transfer_Region_To_Faction`, given ones first, as SP's Send. The owner of each region is never the AI whose turn it is, so 1212's deferral doesn't apply.
  - A refused trade shows the sender "Region Trade Refused" (`src/text/db/mpfix_message_events.loc.tsv`), from the synced handler, on every PC. SP has no such case: its Send acts on the click.
  - `MP_SEND_PROTOCOL` 10 (a new action).
  - If `MP_Send` returns false at Send (the path went off after the panel opened, or TWASE refused it), the panel closes and nothing happens, as the send library's rule says (never act locally after a false); TWASE's refusal is reported with a `script_error`.
- **SP:** unchanged (baseline test against `original/`, including the Send button's states).
- **Proof:** `tests/mechanics/mechanics_region_trading_mp_send_test.lua`, 22 tests, with a small fake of the trade panel so the click flow is the sender's real one (the panel builds its rows with 1212's code; a timer error fails the test):
  - a trade moves the regions on both machines, identically; the click itself changes nothing;
  - refused on both machines: a bad value, a small gift, a human, a horde, a war, either capital, a siege, a region of the wrong side, a region twice, a region not in the world, no regions, the sender as target, not the sender's turn, a target being annexed;
  - the panel (1212's own listing code, run in the fake) lists neither capital nor a besieged region;
  - the handler accepts exactly the trades the sender's Send button allows (eleven trades: equal values, a gift of exactly 1500 and of 1499, the distance penalty, a stance modifier);
  - the button: AI with the path on only, never a human; with the path off nothing is sent;
  - a trade too long for one message cannot be sent;
  - SP against `original/`.
  `tests/common/mk1212_mp_send_test.lua`: `MP_Send_Fits` at the exact limit. The mock's regions gained `is_null_interface`, `garrison_residence` (siege, buildings), `adjacent_region_list` and `missing_regions`.
- **In-game (rig, 2026-11-04, 2 instances, 1 PC): PASSED.** The host gave Tulifurdum to Bavaria on turn 2 (`region_trade`). The region is Bavaria's in every `D` line on both PCs from then on (`TEST_CAMPAIGN.md`, 2026-11-04 20:03). The panel "loading twice" is 1212's own opening (it presses the faction panel's OK, then fills the panel a frame later), the same in SP. Not yet two real PCs.
- **Review (separate agent):** no desync, no SP or save change; the handler's rule matches 1212's Send button and panel. Fixed from it: the fake panel had not really opened (its rows were added by hand), now 1212's code builds them and timer errors fail the test (MEDIUM); value-rule edge cases and the client's log in one test (LOW); the Q13 scope and what was seen in game (notes).

### RT-2 fix — trades with another human: an offer the other player accepts (user, 2026-11-04)
- **Fix** (`src/campaigns/main_attila/mechanics/mechanics_region_trading.lua`):
  - With a human selected, Send is open whatever 1212's AI value rule says (the other player decides), the AI's likelihood line is hidden, and Send stays closed if either player already has an offer pending or the offer would not fit in one message.
  - Send sends `MP_Send("region_offer", {t, g1.., d1..})`. `Region_Trade_Offer_MP` runs on every PC and refuses it (the existing "Region Trade Refused" message, to the sender) unless: it is the sender's turn; the target is a human, alive, not a horde, not at war with the sender; both alive; the regions pass RT-3's region rules; neither player is in another pending offer (as proposer or target).
  - Then the offer is kept in `REGION_TRADE_OFFERS[target] = {id, from, turn, giving, receiving}` (saved in MP, sorted; `id` from a saved serial, `REGION_TRADE_OFFER_SERIAL`), the proposer gets "Region Trade Offered" and the target "Region Trade Offer" (both name the other faction).
  - On the target's PC only (UI, protected so a UI error can't stop anything), a pop-up shows the offer: a second instance of 1212's buffer-state prompt layout (`UI/new/buffer_warning`), named `Region_Trade_Offer`, listing what we give and receive, with the proposer's flag. It comes back at the target's turn start while the offer is pending (also after a reload).
  - Its Accept/Decline buttons (the layout's `button_buffer_confirm`/`button_buffer_cancel`) are told apart from the buffer prompt's by walking up the clicked component's parents to `Region_Trade_Offer` (stopping at `root`). Buffer States ignores those two buttons when they come from the pop-up, and its own confirm also requires its prompt (`Buffer_Warning`) to be visible. The click sends `region_offer_reply {f = proposer, n = offer id, a = 1|0}` from the target's PC and hides the pop-up only if the send went out. A client's message runs at once during another player's turn (TWASE_PLAN, rig test 1).
  - `Region_Trade_Offer_Reply_MP` acts only for the offer made to the sender of the reply by `f` with that id (a stale answer to a lapsed offer can never accept the proposer's next one; found in review), and clears it. Decline: "Region Trade Declined" to the proposer. Accept: everything is checked again from the model (as at the offer, without the turn); if it still holds, the regions move both ways (`Transfer_Region_To_Faction`, the proposer's given ones first; both owners are human, so 1212's deferral never applies) and both get "Region Trade Accepted"; if not, both get "Region Trade Refused".
  - An offer not answered by the proposer's next turn start lapses: cleared, "Region Trade Lapsed" to both, the pop-up hidden on the target's PC. It also lapses at any faction's turn start once either side is dead. A late answer then does nothing.
  - `MP_SEND_PROTOCOL` 10 (two new actions; 11 on its branch, merged into 10 with Buffer States and RT-3 after Population took 9). Text: `src/text/db/mpfix_message_events.loc.tsv`; the pop-up's own lines are Lua strings in English, as the other MP-only tooltips.
- **SP:** unchanged (no humans to trade with; every addition is behind `cm:is_multiplayer()`).
- **Proof:** `tests/mechanics/mechanics_region_trading_mp_send_test.lua`, 18 RT-2 tests: the offer kept identically on both machines, saves equal, the pop-up on the target's machine only, no script errors; Accept moves both ways on both machines; Decline; an Accept that no longer holds (war) refused for both; the lapse, with a late Accept ignored; one offer per player; replies from the wrong player or about another offer ignored; refusals (not the sender's turn, an AI target, the other's capital); save and reload with the pop-up back at the target's turn start; Send open regardless of value; the pop-up's buttons never release a buffer state, and the buffer prompt's own confirm still releases while a pop-up is open; a stale Accept never accepts a newer offer; a dead proposer's offer lapses; a failed send keeps the pop-up; an Accept is refused if the proposer is no longer human.
- **Risks to check in game (UNVERIFIED):**
  - a second instance of the buffer prompt layout can be created and shows correctly; the parent walk finds `Region_Trade_Offer` from its buttons;
  - region transfers from a message during another player's turn, or an AI's (an Accept can land in either);
  - `button_send` is the vanilla diplomacy Send, which 1212 forces active: with a human selected, the engine may also send them a vanilla (empty) proposal or show "awaiting reply". Not a desync (vanilla diplomacy is synced), but it may look odd;
  - after a reload during the target's turn, the pop-up only returns at their next turn start, and the proposer's turn start may lapse the offer first (the message events still show it).
- **In-game (rig, 2026-11-04 20:36, 2 instances, 1 PC): PASSED.** Bohemia offered Savaria (given by the test-trigger pack) to the HRE on turn 3; the host declined (`region_offer_reply a=0`) and nothing moved. On turn 4 the same offer was accepted (`a=1`): Savaria went to the HRE on both PCs. Every `D`/`S`/`E` line is identical. **Open (user):** the panel looks wrong: the vanilla offer panel shows, and a region must be ticked quickly, before "the 1212 panel" appears, after which no region can be ticked. Not in the logs (no `SERR`, one open per click); the panel code is 1212's (the MP changes touch only Send and the likelihood line). To check: the same panel in SP on the same instance (RT-4 if it differs). Not yet two real PCs.
- **Review (separate agent):** no desync. Fixed from it: the offer id in the reply (MEDIUM, consent); the vanilla Send risk recorded (MEDIUM); the parent walk stops at root and runs only for the two buttons, and the buffer confirm needs its own prompt visible (LOW); a dead side's offer lapses (LOW); a failed send keeps the pop-up (LOW); the flag placed as 1212 does (LOW); notes. Tests added for the gaps, including a failed send. A second review (clean) added: the proposer must still be human at Accept, the guard test with both prompts open, and the lapse text for a fallen side.
