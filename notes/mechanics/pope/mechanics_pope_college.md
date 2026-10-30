# mechanics/pope/mechanics_pope_college.lua
**MP status:** DISABLED in both SP and MP. The `require` is commented out (`original/campaigns/main_attila/mechanics/pope/mechanics_pope.lua:16`) and so is `Add_Pope_College_Listeners()` (`mechanics_pope.lua:55`). Nothing in this file is loaded, including its save callbacks.
**Purpose:** An unfinished College of Cardinals Pope election, where Catholic priests vote for a new Pope.

## Findings

### PCOL-1 HIGH — `pairs()` order decides the election winner and the state changes that follow
- Where: `original/campaigns/main_attila/mechanics/pope/mechanics_pope_college.lua:273-289` (`Process_Pope_College_Election`) and `:155-191` (`Check_Votes_...`), plus the nested `pairs(election_factors)` at `:175`. Further `pairs` loops over cqi-string-keyed tables at `:100`, `:137`, `:228`.
- What: Ties in votes or points go to whichever key `pairs` visits first. The winner is then passed to `Set_Papal_Controller`, `Pope_Changeover` and `kill_character` (`:292-297`).
- Why it would desync: If hash order differs between machines (e.g. after reload or rejoin), they pick different Popes, kill different characters and set a different controller.
- Fix direction: iterate over sorted cqi keys, and break ties deterministically.

### PCOL-2 HIGH — The election is UI-driven with no synced path, and it runs once per human
- Where: `:52-63`. At every human faction's turn start, `CreatePopeElectionPanel()` (UI) is called for Catholic humans. The voting buttons in `mechanics_pope_ui.lua:449-454` only redraw the UI and record nothing in the model.
- Why it would break MP: The panel opens on every machine for each human's turn, whoever the local player is. Votes, if they were ever implemented on button clicks, would be local only. The Papacy-turn block (`:67-93`) assumes there is one player.
- Fix direction: drive votes through synced UI-trigger events, and run the election once on a world tick.

## Other (non-MP) bugs seen
- `:119` sets the whole table `COLLEGE_OF_CARDINALS_CHARACTERS = nil` when any cardinal dies.
- `:177` loops `for i = 1, v2.traits` over a table, which raises an error.
- `:68` applies `#` to a hash table, which is always 0.
- `:214` never updates `highest_rank`.

## K1 (latent)
- The winner path kills the old Pope with `kill_character(..., false, false)` (`:297`) and runs `Pope_Changeover`, the same kind of unqueued kill as POPE-6. Only relevant if the college is ever enabled in MP (PLAYBOOK K1).

## Dependencies
- `mechanics_pope.lua` (`POPE_DEAD`, `Set_Papal_Controller`, `Pope_Changeover`) and `mechanics_pope_ui.lua` (`CreatePopeElectionPanel`).
