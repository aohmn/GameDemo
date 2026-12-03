# AGENTS.md
Godot 4.7 · GL Compatibility · GDScript · 3D mobile fishing + tu tiên game.

## Output
- Reply to user in Vietnamese, max 3 lines: what changed, what to test.
- Code/comments English. Small diffs. No unrequested refactor/rename/format.
- Never print whole files back.

## Find before open (token saving, mandatory)
1. Pick the module from Routing.
2. Read modules/<m>/AGENTS.md. Its `Map` says which file holds which logic.
3. Open ONLY those files. No repo-wide grep, no directory dumps, no other modules.
4. Logic missing from Map: search inside that module only, then add it to Map.
5. Add/move/rename/split a file or function with logic => update Map in the same commit.
6. Scripts max 150 lines, one logic per file, so Map stays precise.

## Routing
map, spot, unlock -> world | cast, bite, tension, catch -> fishing | item, stack, capacity -> inventory
realm, linh khi, breakthrough -> cultivation | skill, cooldown -> skills | gold, sell, shop -> economy
screen, button, HUD -> ui | player, movement, camera -> player | event, id, stat, save, registry -> core

## Architecture
- Layout: core/ · modules/<name>/ · data/<kind>/ . ui is a module.
- Autoload ONLY: EventBus, Registry, Stats, Save, InputRouter.
- Modules talk ONLY via: (1) EventBus signals carrying ids, (2) public API of a module service found by Registry.service(id) (registered in scenes/main_3d.gd), (3) Registry.get_data(kind,id).
- Never load/preload/get_node another module's files/nodes/variables. Dependency: ui -> modules -> core.
- Effects (skill, realm, rod, bait) = Stats.add_modifier(source_id, stat_key, op, value). Read with Stats.get_value(stat_key). Keys: module.name (fishing.pull_power).
- Save: module implements save_data()/load_data(d); Save merges into user://save.cfg (ConfigFile), one section per module.

## Data
- Static data = .tres in data/<kind>/<id>.tres. No JSON.
- Resource class in owner module (class_name X extends Resource, flat typed @export). File name == id (StringName snake_case). Reference other data by id string only.
- New .tres: copy an existing one. No balance numbers in code.

## Code
- Static typing. snake_case. Cross-module signals only in EventBus.
- .tscn minimal (root + script). Build UI/nodes in code. No hand-written complex .tscn (no editor).

## Workflow
- Edit ONLY the module named in the task. Need another module/core? Add a line under `Needs` in your AGENTS.md and stop.
- Contract change (API/event/stat key) => update that AGENTS.md same commit.
- Roadmap: build ONLY the first unchecked milestone, tick [x], never build ahead. Global milestones: M1 vertical slice · M2 linh khi + first realm · M3 skills, bait, element, sell/shop · M4 many maps, boss, weather. Current: M1.
- If Godot available: `godot --headless --path . --quit` must show no errors.
- Commit small: `<module>: <what>`.

## Conventions
- Touch-first, landscape. Touch targets >= 64px. No hardcoded screen positions: anchors/containers + safe area.
- User-visible strings: Vietnamese with diacritics, as consts at top of the emitting file. Code/ids: English ascii.
- Perf (Android, GL Compatibility): no shadows/glow, share meshes+materials, <= 80 MeshInstance3D and <= 3 lights per map, no per-frame allocations.
- Context actions: providers emit EventBus.context_action_offered(source, action_id, label, priority) / context_action_cleared(source). Only ui ActionButton shows them; owners listen to context_action_pressed(action_id, source).
- ui displays data only; game logic never lives in ui.
- A task may list "Allowed modules": edit only those. Do only the phase given, no extra features.

## Routing additions
- hub, portal, interact, spawn -> world
- toast, panel, action button, theme -> ui
- realm, breakthrough -> cultivation
- fish pool, minigame, reel -> fishing
