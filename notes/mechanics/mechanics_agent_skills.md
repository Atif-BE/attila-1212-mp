# mechanics/mechanics_agent_skills.lua (new in 1212 25.11.26)

Spies, priests and assassins start with 2 skill points: each new agent at rank 1 gets `AGENT_START_EXPERIENCE` (8) through `cm:add_agent_experience`, from `CharacterCreated` (`original/campaigns/main_attila/mechanics/mechanics_agent_skills.lua:33-38`, `:75-80`), and every agent on the map gets the same once, when a new campaign starts (`:50-52`, `:82-99`). Upstream registers it in SP only (`mechanics/main.lua`, S-003, KPER-4 row in `STATUS.md`).

The test log (`AGENT_SKILLS_LOG_ENABLED`, `io.open`) is off by default and only reads the model, so it is left as upstream.

## AGS-1: experience commands at AI turns (HIGH if enabled as upstream)

`CharacterCreated` fires whenever the engine creates a character, so most new agents are created at an AI faction's turn. A script command issued there is not known to reach every PC: an unqueued `kill_character` at an AI turn start reached the host only (Q11, POPE-6). `add_agent_experience` at an AI turn has never been checked on two PCs (Q14). If it lands on one PC only, that PC's agent has an extra rank and the campaigns split.

- **Status:** FIXED (2026-11-27) | Confidence: MEDIUM
- **Fix:** `src/campaigns/main_attila/mechanics/mechanics_agent_skills.lua`: in MP, `CharacterCreated` only queues the new agent's cqi in `AGENT_SKILLS_PENDING` (saved with the game) when it needs its points. The experience is issued at the next human `FactionTurnStart` (`Give_Pending_Agent_Start_Points`), the one moment where script commands are proven on two PCs, with the rank check done again then; an agent that is gone by then is skipped. `mechanics/main.lua` registers `Add_Agent_Skills_Listeners` in MP. SP unchanged.
- **Proof:** `tests/mechanics/mechanics_agent_skills_test.lua`: "an agent created at an AI turn gets the same experience commands on both machines, at the next human turn start" (two machines with different local factions, equal logs and draws, no command at the AI turn, once only over two human turn starts); "an agent created before a save gets its experience after the load"; "an agent that is gone by the next human turn start is skipped". `tests/mechanics/decisions/mechanics_decisions_test.lua`: MP registers agent skills. Tracer v16 logs `CharacterCreated` (E) and `add_agent_experience` (C), `tests/tracer_test.lua` AGS-1.
- **Confidence reason:** the queue rests on `CharacterCreated` firing on every PC in the same order, which is a model event and expected to, but unseen in MP (Q14). The tracer now logs it; one rig session with an AI agent created raises this to HIGH.
- **In-game:** not yet tested. The rig check of the story (does a direct `add_agent_experience` from `CharacterCreated` at an AI turn reach both PCs?) was not run: this was an unattended build with no game. The deferred path is built either way, so the result only decides whether the deferral could be dropped later. It is part of S-018's rig session ("an agent created at an AI turn").

Deliberate MP difference: an agent gets its points at the next human turn start, not at once. An AI agent therefore spends them on its faction's next turn, as in SP; a human's newly recruited agent gets them at the next human turn start (the other human's, in a 2-player round).

## AGS-2: agents already on the map in an old MP save (MEDIUM)

Upstream hands out the points to agents on the map only when `cm:is_new_game()` (`:50-52`). An MP save made before agent skills ran in MP (any 1212 release, or Rebirth before S-017) would keep its agents without points forever, while every later agent has them.

- **Status:** FIXED (2026-11-27) | Confidence: HIGH
- **Fix:** in MP, `AGENT_SKILLS_EXISTING_DONE` (saved, `false` when missing) says whether the agents on the map have had their points. While it is false, the next human turn start runs upstream's `Give_Start_Points_To_Existing_Agents` (every faction in `faction_list` order, rank 1 only) and sets it. That covers a new MP game too (at the first human turn start instead of at start-up) and any agent queued before that turn start, so the queue is dropped then rather than given twice. SP keeps upstream's new-game handout and gives an old SP save nothing, as in `original/`.
- **Proof:** `tests/mechanics/mechanics_agent_skills_test.lua`: "loading an old MP save gives the agents already on the map their starting skills once" (spy and priest at rank 1 get 8, an assassin at rank 3 and a general nothing, a second turn start and a save-and-reload give nothing more); "an agent created between an old save's load and the first human turn start gets its points once"; "a new MP game gives the agents on the map their points at the first human turn start, not at start-up"; SP: "a new campaign and its new agents get their points as in original/", "a loaded save gives the agents on the map nothing, as in original/" (logs equal to `original/`).
- **Confidence reason:** the scan only reads the model and runs at a human turn start; the save key defaults safely for old saves.
- **In-game:** not yet tested.
