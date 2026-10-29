# common/mk1212_networking.lua
**MP status:** DISABLED — the only call is commented out (`mk1212_start.lua:76`, inside the `cm:is_multiplayer()` branch), and the file is never `require`d (common/main.lua:10-23 omits it; grep finds no other reference).
**Purpose:** An experimental "chat-hack" sync channel: on clicking the missions button, focus the MP chat box and simulate typing `TEST5`; a self-rescheduling 0.5 s `tick` time trigger.

## Findings

### NET-1 HIGH — `TimeTrigger` handler name mismatch, and the module clobbers the Pope UI handler
- Where: `original/campaigns/main_attila/common/mk1212_networking.lua:18-24` registers `function(context) TimeTrigger_Networking(context) end`, but no `TimeTrigger_Networking` exists. The file instead defines `TimeTrigger_Pope_UI` at `:60-64`.
- What: if enabled, every `TimeTrigger` raises "attempt to call nil". Also, if this file were required after `mechanics/pope/mechanics_pope_ui.lua` (which defines its own `TimeTrigger_Pope_UI` at `:516`, active in MP), it would replace the global Pope UI handler with a 3-line tick handler, breaking Pope UI. Load order puts `common/main` before `mechanics/main`, so a require from common/main would be overwritten by Pope instead. Either way, `ProcessTick` would only run once (`:41-43`) because nothing calls it again.
- Fix direction: rename to `TimeTrigger_Networking` before any use.

### NET-2 HIGH — Chat-hack is driven from the UI and does nothing synced yet
- Where: `:45-58` (`ComponentLClickUp` "button_missions" → `chat_input_box_uic:SimulateClick()`, `root:SimulateKey("T")...`)
- What: a proof-of-concept that types into the MP chat. It neither sends (no Enter) nor parses received chat. There is no receive listener, so it is not a sync mechanism yet. `SetupChatBox` (`:30-39`) is a no-op.
- Why it matters: it is the only existing attempt at a UI→all-machines channel in the mod. Enabling it as-is would only inject keystrokes into the local chat box (and capture the player's keyboard focus).
- Fix direction: n/a. A real synced path needs a receive side, and its delivery guarantees must be established first (UNVERIFIED in Attila).

## Dependencies
- None loaded. If enabled, it would interact with `TimeTrigger_Pope_UI` (mechanics/pope/mechanics_pope_ui.lua:516).
