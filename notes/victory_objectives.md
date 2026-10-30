# Victory objectives in MP (campaign data, not scripts)

**MP status:** fixed for new campaigns, not yet seen in game. In unpatched 1212 the Objectives screen is empty (reported by the user, 2026-10-29).

## VICT-1 MEDIUM — 1212's start position has no multiplayer victory missions
- **Status:** FIXED (2026-10-30) | Confidence: MEDIUM
- **Fix:** `tools/gen_mp_victory.py` adds versus and co-op missions for all 58 playable factions to 1212's start position, in both copies of the block, and writes `src/campaigns/main_attila/startpos.esf` (git-ignored, generated). `tools/attila_esf.py` reads and writes the format. `packtool.py` now packs `.esf` and refuses to build `src` without the file. The fix only reaches **new** campaigns: a campaign's victory missions are set when it starts.
- **Proof:** `tools/test_mp_victory.py` (byte-identical round trip of 1212's file, 58 factions with both missions, SP missions unchanged, both copies agree, both files change only in the options block, the string table and, for the outer one, the compressed data, CA's own stream replays to the same end state as ours, deterministic). By hand on 2026-10-30: a separate parser read both copies to the end, xz decoded the same bytes, and a generated mission differs from vanilla's real `att_victory_mp_versus` only in its numbers, province list and objective order.
- **Confidence reason:** the cause and the fix are understood and the data is proven, but nothing has run in the game. Three things need a campaign: Attila accepts the re-compressed file (it has no end marker, as CA's stream, because a strict decoder rejected Python's marker), the MP screen reads these blocks by type as the layout suggests, and an entry with no type 0 is harmless in SP. A new campaign in each mode raises this to HIGH.
- **In-game:** not yet tested. Check: (1) in SP, the faction-selection screen and a new campaign work as England (four usual objectives) and as Milan and Portugal (none, as before). Do this before giving the pack to other players: these 18 entries have no type 0, and neither vanilla nor TDD has an entry like that; (2) a new MP campaign shows Objectives in versus and in co-op; (3) the host and client see the same goals; (4) does finishing a co-op mission need both allies, and do allies' provinces count together?
- **Where:** `campaigns/main_attila/startpos.esf` in `1212compbuild_v2.pack` (7.7 MB; the only pack in the load order that ships it), compared with vanilla's loose `data/campaigns/main_attila/startpos.esf`.
- **Layout (parsed, 2026-10-30):** the file is a `CAMPAIGN_STARTPOS` record. Its `CAMPAIGN_PREOPEN_MAP_INFO` holds `VICTORY_MISSION_OPTIONS`, one entry per faction: the faction key plus a `VICTORY_MISSIONS_BY_TYPE_BLOCK`, keyed by an integer. `COMPRESSED_DATA` (LZMA, props `5d 00 00 04 00`) holds a whole second ESF with its own string table and **its own copy of the same block**, so a fix must change both.
  - **Vanilla:** 29 factions, each with types `0` (SP: four missions), `2` (`att_victory_mp_versus`, victory type `att_mp_versus`) and `4` (`att_victory_mp_coop`, `att_mp_coop`). The 2 and 4 match TDD's reading of `campaign_type()` (head-to-head, co-op).
  - **1212:** 40 factions, each with type `0` only.
- **What:** an MP campaign looks up its type, finds nothing, and shows an empty screen. Every entry already lacks 2 and 4 and the game copes, so a missing type is not a crash.
- **Not missing:** the `att_victory_mp_*` rows in 1212's `missions` table, `att_mp_*` in vanilla's `victory_types` (1212 does not replace it), and the titles, descriptions and `..._type_x_coop` text in 1212's `.loc` files. Only the start position lost them.
- **Not scripts:** no 1212 Lua touches victory conditions. `mk1212_global_ui.lua:86-99` only sets `MISSION_PANEL_OPEN` when the screen opens. The `MissionIssued` / `MissionSucceeded` listeners all match on specific mission keys. Unrelated to desyncs: it is the same on every machine.
- **Vanilla's missions can't simply be copied:** they name `att_prov_*` provinces, and 1212's map uses `mk_prov_*`.
- **Related 1212 data slips, seen in SP too:** only 40 of the 58 playable factions have missions. Portugal's four are stored under `mk_fact_castile` (eight missions, the last four naming Portuguese provinces), so Portugal has none. The other 17 without missions: Austria, Bohemia, Brabant, Burgundy, Flanders, Genoa, HRE, Ildegizids, Kiev, Lorraine, Milan, Pisa, Schwyz, Sicily, Toulouse, Trier, Venice.

**Options considered:** (1) patch the start position, (2) scripted missions, which show under Missions and don't end the campaign, (3) ask the 1212 team. Chosen: option 1, generated from 1212's own file, so a 1212 update means re-running a tool, and no 1212 binary goes into git. Option 3 is still the cleanest long-term home for it: TDD's start position shows a mod can keep these entries.

**Mission design (decided 2026-10-30; the numbers are constants in `tools/gen_mp_victory.py`):** SP is the baseline, in vanilla's MP shape. Each faction's `att_victory_mission_2_military_victory`, cut down to the four objective kinds every vanilla MP mission has (some vanilla factions add a raiding or wonder objective):

| Objective | Versus (type 2) | Co-op (type 4) |
|---|---|---|
| Regions | SP value (50) | half (25), as vanilla's 80 / 40 |
| Provinces | SP count and list | two thirds (vanilla's 15 / 10), **no named list** |
| Techs | SP count (10), civil + military as vanilla | same, with CA's `_coop` text |
| Units | SP value (150, or 75 for the Golden Horde and Ilkhanate) | same |

Dropped: the date (vanilla's MP missions have none), and fame, subjugation, buildings and the objectives naming a faction (which could be the other human, or be impossible). The Golden Horde and Ilkhanate also lose their raze and raiding objectives, on purpose: keeping them would only make winning harder. Portugal uses the Portuguese set stored under Castile. The other 17 get a generic mission (same numbers, no required provinces, 14 / 9 provinces, the median of the 40). Their entries have no type 0, so SP stays exactly as it is for them.

**Why co-op names no provinces:** 1212's lists name every province the count asks for (40 of 41), and allies' lists overlap: Hungary and Croatia 15 of 15, Latin Empire / Nicaea / Trebizond 12, Castile and Aragon 10 of 11. A province has one owner, and the objective text mentions tributaries but not allies, so such a pair might never win. Vanilla's co-op lists leave free slots (about 7 named of 10). Versus keeps its lists: only one player wins there anyway. The lists are 1212's own, including a few repeated names (Epirus, Seljuks).
