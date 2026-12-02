# AGENTS.md
Godot 4.7 · GL Compatibility · GDScript · 2D touch-first fishing + tu tiên game.

## Output
- Reply to user in Vietnamese, max 3 lines: what changed, what to test. No explanations unless asked.
- Code/comments in English. Small diffs only. No unrequested refactor/rename/format.
- Read only files needed. Never print whole files back.

## Architecture (hard rules)
- Layout: `core/` · `modules/<name>/` · `data/<kind>/` · `ui` is a module.
- Modules: fishing, inventory, cultivation, skills, world, economy, ui. Each has `module.md`: API / Emits / Listens / Data / Stat keys.
- Autoload ONLY: EventBus, Registry, Stats, Save. Do not add more.
- Module services are resolved via `Registry.service(id)`; each module registers its service during boot in `main.gd`. Never keep direct references to another module's service or nodes.
- Cross-module talk ONLY via:
  1. EventBus signals carrying ids (`fish_caught(fish_id, size)`).
  2. Public API of a module's service script (documented in module.md).
  3. `Registry.get_data(kind, id)` for static data.
- Never `load/preload/get_node` another module's files or nodes. Never read its variables.
- Dependency direction: ui -> modules -> core. No cycles.
- Effects (skill, realm, rod, bait) = `Stats.add_modifier(source_id, stat_key, op, value)`. Consumers call `Stats.get_value(stat_key)`. Stat keys: `module.name` (e.g. `fishing.pull_power`).
- Save: each module implements `save_data() -> Dictionary` / `load_data(d)`. `Save` only merges, via ConfigFile `user://save.cfg`, one section per module.

## Data
- Static data = `.tres` Resources in `data/<kind>/<id>.tres`. No JSON.
- Resource class lives in its owner module (`class_name FishData extends Resource`, typed `@export` fields only, flat).
- File name == `id` (StringName, snake_case). Reference other data by id string, never by resource link.
- New .tres: copy an existing one as template. Keep it flat and minimal.
- No balance numbers or content in code; put them in .tres.

## Code
- Static typing everywhere. snake_case. One responsibility per script.
- `.tscn`: minimal (root node + script). Build UI/nodes in code. Never hand-write complex `.tscn` (no editor available).
- Signals for cross-module live only in EventBus. Local signals stay local.

## Workflow
- Edit ONLY inside the module named in the task. Need another module/core change? Add a line under `Needs:` in your `module.md` and stop.
- Change a public API/event/stat key => update `module.md` in the same commit.
- If Godot is available: `godot --headless --path . --quit` must show no errors. Otherwise self-review against these rules.
- Commit small: `<module>: <what>`.
