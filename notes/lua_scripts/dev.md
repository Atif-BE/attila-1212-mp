# lua_scripts/dev.lua
**MP status:** ACTIVE (library) — `require`d at campaign boot (scripting.lua:25) and by the frontend, ironman and util. At require time it does local file I/O.
**Purpose:** Local logging (`dev.log`), a local settings file (`MK1212_config.txt` → `dev.settings`), and the local achievements file (`read/write/changeAchievement`, `cipher/decipherAchievement`).

## Findings

### DEV-1 MEDIUM — Every data-returning helper reads machine-local files (non-deterministic helpers)
- Where: `original/lua_scripts/dev.lua:33-129` (achievements: `io.open`), `:132-181` (`writeSettings/changeSetting/readSettings`), `:200-205` (`settings = readSettings(...)` at load), `:19-30` (an `os.execute mkdir` branch, unused because `fileMethod="preface"`)
- What: `dev.settings`, `dev.readAchievements(...)` and friends return whatever is on this PC's disk.
- Why it breaks MP: any campaign logic that branches on them is per machine. Current campaign consumers are `ironman/ironman_achievements.lua:54-80,255-258` (ironman area) and commented-out code in mk1212_slots.lua:42-52,180-192. Other areas' notes should cite DEV-1 for any such use.
- Fix direction: never let these values drive model changes in MP.

### DEV-2 LOW — `dev.log` opens a file handle on every call even when logging is disabled
- Where: `:184-198` (`io.open` at `:188`/`:191`; `close` only inside `if loggingEnabled`)
- What: leaks a handle per call (the GC closes it eventually). Also, on a write-protected or failing filesystem, `io.open` returns nil and `logfile:write` (`:189`) throws. That can happen on one machine only, and inside a listener it triggers EH-1 (notes/script/_lib/lib_event_handler.md).
- Fix direction: return early when logging is disabled; nil-check the handle.

## Dependencies
- `lua_scripts/util.lua` (`fileExists`, also local I/O).
