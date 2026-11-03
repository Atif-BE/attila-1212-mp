# mechanics/mechanics_region_trading.lua
**MP status:** ENABLED in MP since 2026-11-04 for trades with AI factions, with TWASE on every PC (RT-3); human targets next (RT-2). Without TWASE the trade button never activates in MP. 1212 only called `Add_Region_Trading_Listeners()` in the SP branch (`original/campaigns/main_attila/mechanics/main.lua:39`).
**Purpose:** Adds a "trade regions" mode to diplomacy: the player ticks own/other regions, a value heuristic enables "Send", and the regions are transferred.

## Findings
### RT-1 HIGH — Region transfers executed directly from a UI click
- **Status:** FIXED by RT-3 (2026-11-04) | Confidence: MEDIUM (see RT-3)
- Where: `original/campaigns/main_attila/mechanics/mechanics_region_trading.lua:313-314` (`button_send` in `ComponentLClickUp`) → `Process_Region_Trade` `:177-200`: `Transfer_Region_To_Faction(regions_giving[i], DIPLOMACY_SELECTED_FACTION)` and `Transfer_Region_To_Faction(regions_recieving[i], cm:get_local_faction())`.
- What: The lists come from the local UI checkbox state (`:122-153`). The receiver is the local faction. All of this runs on the clicking machine only.
- Why it would desync: host gives region X to an AI → only the host transfers it, so the client's map differs immediately.
- Fix direction: Send (giver, receiver, region list) through a synced UI→model event, and validate and transfer in its handler.

### RT-2 HIGH — No acceptance logic at commit; another human can be the target
- **Status:** IN PROGRESS. Re-validation from the model: done by RT-3. Human targets (user, 2026-11-04): the other player must accept; until that lands the trade button stays inactive for a human target in MP, and a message naming one is refused.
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
  - The panel is 1212's. In MP the trade button activates only when `MP_Send_Available()` and the target is an AI (for now). Send stays inactive if the trade would not fit in one message (`MP_Send_Fits`, new in the send library: at most 255 units with TWASE's frame and the sender's key; about 6-8 regions).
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
- **In-game:** not yet tested.
- **Review (separate agent):** no desync, no SP or save change; the handler's rule matches 1212's Send button and panel. Fixed from it: the fake panel had not really opened (its rows were added by hand), now 1212's code builds them and timer errors fail the test (MEDIUM); value-rule edge cases and the client's log in one test (LOW); the Q13 scope and what was seen in game (notes).
