# mk1212_mp_tracer.lua (new, tracer pack `src-tracer/`)

Writes a per-machine log of what the campaign scripts see and do, so the logs of two MP machines can be diffed after a session. Strictly passive: it only reads the game model and appends to its own file. It never issues game commands and never draws from the model RNG. Every tracer step is protected, so a tracer failure can never break a game listener.

It must be required right after `cm` is created in `scripting.lua` (before any other campaign script), so its wrappers are in place before other scripts run and its listeners are registered first.

## Line format

Tab-separated: turn, acting faction, kind, then kind-specific fields.

| Kind | Fields | Meaning |
|---|---|---|
| `H` | key value | header (machine environment) |
| `MOD` | line | one line of `used_mods.txt` (pack list and order; may contain local paths) |
| `E` | event details | model event (fires on every machine; `IncidentOccuredEvent`/`DilemmaIssuedEvent` unverified, Q12) |
| `L` | event details | local-only event (UI, timers): expected to differ between machines |
| `C` | method args | state-changing `cm` call made by a script (forwarded unchanged). Arguments longer than 256 characters (e.g. serialized save tables) are cut, plus a hash of the full value |
| `R` | max,min result | `cm:random_number` call (synced model RNG) |
| `M` | args result | `math.random` call (machine-local RNG: any `M` line in MP is suspect) |
| `X` | scope faction hash | fingerprint: `world`/`world_after_load` once per turn, a faction at its turn start/end |
| `S` | faction\|regions ... | full world snapshot, once per turn |
| `D` | entity details | at each faction's turn end, one line for each faction, character, force or region that changed since it was last logged (`gone` once it no longer exists). Two machines log the same `D` lines until they split, and the first line that differs says what split. From v14 a region line ends with `pop=`/`mp=` totals once Population tracks it |
| `A` | probe details | engine probe or test note (below) |
| `SERR` | message | a game script called `script_error` (incl. errors the fixes pack's guards report); a `SERR` on one machine only is a desync lead |
| `ERR` | where message | tracer error (the game continues) |

`A` lines:

- Q9 `liberation liberator liberated allied=bool at=event|turn_end:faction`
- Q10 `humans_allied a b allied=bool` (once, at the first world snapshot)
- Q13 `hre_stance member emperor stance=n` (each member, at the emperor's turn start)
- `scenario name step ...`, written by the test-trigger pack via `MK1212_MP_TRACER_NOTE`. From such a note until the next round's first turn start, every line is written at once (crash watch, v7)
- `script_error_rewrapped moment`: `script_error` came or changed after the tracer loaded

**Not traced:** model RNG draws made directly through `cm:model():random_percent` (they cannot be wrapped passively). They show up indirectly when later `R`/`C`/`X` lines diverge.

**v16 (S-017, AGS-1):** `add_agent_experience` is a traced `C` command and `CharacterCreated` a model `E` event (with the character's cqi and faction), so the rig can check that new agents and their starting skills match on both PCs (`notes/mechanics/mechanics_agent_skills.md`).

**v17 (S-015, PFAV-8):** `CharacterSkillPointAllocated` and `CharacterGarrisonTargetAction` are model `E` events (with the character's cqi and faction). Neither has been seen in MP; the rig shows whether each fires on the owner's PC only or on every PC (`notes/mechanics/pope/mechanics_pope_favour.md`). Either way the favour script sends from the owner's PC only.
