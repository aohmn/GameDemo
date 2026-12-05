# fishing — Fishing interaction flow, fish encounters, and catch results.

## Map

| Logic | File | Entry (func/signal) |
|---|---|---|
| Species resource schema, legacy rarity, selected rank, and rolled kg result fields | `modules/fishing/fish_data.gd` | `FishData` |
| Per-species rank resource schema | `modules/fishing/fish_rank_data.gd` | `FishRankData` |
| Per-species rank resources (five cultivation ranks per species) | `data/fish/<fish_id>/ranks/*.tres` | `juvenile, young, mature, elite, boss` for all six registered fish |
| Reusable River Carp low-poly model, rank palette, scale-pattern shader | `data/fish/river_carp/model/river_carp.tscn`, `river_carp.gd`, `river_carp.gdshader` | `set_rank_style`; shared by all five River Carp ranks |
| Silver Minnow low-poly model, metallic palette, glint stripe, and tail-sway shader | `data/fish/silver_minnow/model/silver_minnow.tscn`, `silver_minnow.gd`, `silver_minnow.gdshader` | `set_rank_style`; shared by all five Silver Minnow ranks |
| Jade Catfish low-poly model, four barbels, jade veins, rim light, and tail-sway shader | `data/fish/jade_catfish/model/jade_catfish.tscn`, `jade_catfish.gd`, `jade_catfish.gdshader` | `set_rank_style`; shared by all five Jade Catfish ranks |
| Registered fish species resources | `data/fish/<fish_id>.tres` | Six map-pool species only; obsolete `fish_common.tres`, `fish_rare.tres`, and `fish_legendary.tres` resources were removed because they referenced deleted legacy model scenes |
| Rod tier resource schema and Stats modifiers | `modules/fishing/rod_data.gd` | `RodData, display_name, zone_width_bonus, bite_time_mult, rod_scene, rod_color` |
| Independent fishing rod scene & controller (owns model, line, hook, bobber, animations, durability, and public API) | `modules/fishing/rods/fishing_rod.gd`, `fishing_rod.tscn` | `FishingRod`: `configure, is_usable, consume_durability, repair, get_durability_ratio, consume_catch_durability, cast_to, set_bite_active, retract, get_bobber_position, get_tip_position, play_animation` |
| Bamboo rod package (low-poly segmented bamboo model, idle/cast/pull/catch animations, durability API) | `modules/fishing/rods/bamboo_rod/bamboo_rod.gd`, `bamboo_rod.tscn` | `BambooRod`: `is_usable, consume_durability, repair, get_durability_ratio` |
| Jade rod package (independent low-poly model and animations; inherits shared durability API) | `modules/fishing/rods/jade_rod/jade_rod.gd`, `jade_rod.tscn` | `JadeRod` |
| Spirit rod package (independent low-poly model and animations; inherits shared durability API) | `modules/fishing/rods/spirit_rod/spirit_rod.gd`, `spirit_rod.tscn` | `SpiritRod` |
| Independent fishing line data, scene, model, durability, strength, and tension API | `modules/fishing/lines/line_data.gd`, `fishing_line.gd`, `fishing_line.tscn`, `data/lines/line_hemp.tres` | `LineData`, `FishingLine`: `configure, is_broken, is_usable, apply_tension, consume_durability, repair, get_durability_ratio, set_active, update_endpoints` |
| Independent fishing hook data, scene, model, durability, and hooking strength API | `modules/fishing/hooks/hook_data.gd`, `fishing_hook.gd`, `fishing_hook.tscn`, `data/hooks/hook_iron.tres` | `HookData`, `FishingHook`: `configure, is_broken, is_usable, consume_durability, repair, get_durability_ratio, get_hooking_strength, set_active, set_world_position` |
| Independent fishing bobber data, scene, low-poly model, idle/bite/dip/splash animations, and public API (no durability) | `modules/fishing/bobbers/bobber_data.gd`, `fishing_bobber.gd`, `fishing_bobber.tscn`, `data/bobbers/bobber_cork.tres` | `BobberData`, `FishingBobber`: `configure, set_active, set_bite_active, trigger_dip, trigger_splash, play_animation, get_world_position` |
| Touch-friendly fishing equipment UI (displays rod/line/hook/bobber, durability bars, broken status, part switching) | `modules/fishing/ui/fishing_equipment_panel.gd` | `FishingEquipmentPanel`: `refresh` |
| Rod tier definitions (bamboo default, jade, spirit) | `data/rods/*.tres` | `rod_bamboo, rod_jade, rod_spirit` |
| Fish combat/reeling physics (force, tension, line/rod break, fish HP, held-reel damage) | `modules/fishing/reeling_physics.gd` | `setup, step, get_tension_ratio` |
| Fish combat AI (personality force changes, MP regeneration, skill warning and execution) | `modules/fishing/fish_reeling_ai.gd` | `setup, step, skill_warning, skill_cleared` |
| Reeling cross-section presentation (underwater viewport, tension display, rod bend, hold control) | `modules/fishing/ui/reeling_cross_section_view.gd`, `reeling_cross_section_view.tscn` | `set_active, set_tension, show_skill_warning, get_underwater_fish_anchor, update_line_to_fish, reel_held` |
| Fishing state transitions including charge, cast, bite, reeling, and result validation | `modules/fishing/fishing_state_machine.gd` | `transition_to, get_state_name, _is_valid_transition` |
| Context action routing, power-bar water casting, persistent rod selection, Stats modifiers, cast/wait/bite timers, map-pool weighted selection, tap minigame, result events, and session reset | `modules/fishing/fishing_module.gd` | `_ready, set_rod, _process, _input, submit_tap, _update_charging, _lock_cast, _on_player_moved, _get_cast_direction, _start_reeling, _update_reeling, _evaluate_minigame_hit, _choose_fish, _choose_rank, _finish, _reset_session, _current_duration, _on_state_changed` |
| Player fishing animation, rod/line/bobber and splash at the stored cast target, hooked-fish approach/shadow, and caught-fish arc | `modules/fishing/fishing_visual.gd` | `_ready, _process, _on_fishing_started, _on_fishing_cast_requested, _on_fishing_state_changed, _on_fish_hooked, _build_fish_shadow, _clear_bite_fish, _on_fish_caught, _spawn_fish, _build_rank_ball` |
| Fishing area detection, water visuals, expanding ripple rings at the selected cast target, and context-action offer/clear | `modules/fishing/fishing_spot.gd` | `_ready, _process, _build_visuals, _on_fishing_started, _on_fishing_cast_requested, _on_fishing_state_changed, _on_body_entered, _on_body_exited`; each spot uses a 10×13×3 box trigger and shared overlap counting so the full pond stays actionable across overlapping zones |
| Fishing spot collision and script attachment | `modules/fishing/fishing_spot.tscn` | `FishingSpot` |

## Contract

- API: FishingModule is registered as `Registry.service(&"fishing")` in `scenes/main_3d.gd` before UI creation; exposes `equipped_rod_id`, `set_rod(rod_id: StringName) -> bool`, and `cast_power_updated(power: float, is_charging: bool)`. Valid rod IDs load from Registry data kind `rods`. The `fish` context action starts IDLE → CHARGING; `submit_tap()` locks cast power while CHARGING, starts reeling from BITE, and scores a tap during REELING. A charging touch locks on release only when it was not dragged, so right-side camera orbit remains available.
- FishingSpot offers action id &"fish", label "Câu cá", priority 10 when the player enters; it clears the offer when the player exits.
- FishData exports species-level display_name and spawn_weight, legacy reel_resistance/cultivation_yield/rarity/difficulty/model_3d/catch_offset fields, plus an ordered typed `Array[FishRankData]` named `ranks` and runtime result fields `selected_rank` and `weight_kg`. The caught FishData is a deep duplicate, so rank stats do not mutate Registry data.
- Current fish selection reads ONLY the current map ids from `Registry.service(&"world").get_fish_pool()`, resolves them through `Registry.get_data(&"fish", id)`, and performs weighted species selection using positive FishData.spawn_weight. It then selects a rank conditionally using positive FishRankData.spawn_weight and rolls weight_kg inside that rank's valid min/max range. The caught FishData is a deep runtime duplicate with selected_rank, weight_kg, rank combat stats and catch offset; the Registry resource is never mutated. Rank difficulty controls the minigame zone and base marker speed; reel_resistance adds a bounded marker-speed penalty. An empty or invalid pool/rank list emits toast "Không có cá ở đây" and aborts.
- Map fish pools: Làng Hồ has river_carp/silver_minnow; Suối Linh has jade_catfish/spirit_koi; Biển Đông has thunder_eel/golden_dragonfish. Legacy rarity-based fish model scenes and their obsolete generic species resources (`fish_common/rare/legendary.tres`) were removed; species FishData.model_3d remains unset, and FishingVisual uses temporary rank-scaled spheres when a rank has no model.
- Emits: EventBus.fishing_cast_requested carries the world-space water hit position (Vector3); EventBus.fishing_state_changed carries the current state name; fish_hooked/fish_caught carry FishData; fishing_failed carries a reason; toast_requested carries user-facing toast text. `cast_power_updated` emits every CHARGING frame and once with `is_charging=false` on lock. FishingModule.state_changed remains a local state notification.
- Casting: CHARGING power travels 0→1 and 1→0 in approximately 1.2s each way. A tap raycasts vertically at the camera-facing point, 3–14m from the cached player position, against collision layer 2 only. If the ray misses water, it steps back toward the player in 0.5 m steps (down to `MIN_CAST_DISTANCE`) to use the farthest water hit, then pulls the landing point 0.4 m back toward the player. A hit emits `fishing_cast_requested` and enters CASTING; only if no step hits water does it show "Chưa trúng nước, thử lại" and return to IDLE. Existing timers remain unchanged: CASTING 0.5s; WAITING random 2–5s multiplied by the equipped rod's effective `fishing.bite_time_mult`; BITE 1.5s; RESULT 0.8s before IDLE. BITE tap timeout displays "Cá chạy mất!".
- Rods: `data/rods/rod_bamboo.tres` is the default (0.00 width bonus, 1.00 bite multiplier); jade adds 0.04 width and uses 0.90 bite time; spirit adds 0.08 width and uses 0.80 bite time. RodData is sell-neutral: rods do not change fish sale value. The module persists `equipped_rod_id` using Save.load_module/save_module(&"fishing"). Stats modifiers use source `&"fishing_rod"`; bite_time_mult is stored as an additive offset from 1.0 because Stats supports additive modifiers.
- Minigame: REELING moves a marker between 0 and 1 at lerp(0.8, 1.6, difficulty). The sweet-spot width is clamp(lerp(0.35, 0.12, difficulty) + Stats.get_value(&"fishing.zone_width"), 0.05, 0.95). A tap inside scores a hit and rerolls the zone; a miss displays "Cá thoát!". Common/rare/legendary currently require 1/2/3 hits.
- Success displays "Câu được <name>!" and emits fish_caught. BITE still requests camera shake at intensity 0.3. Fish visuals instantiate selected_rank.model_3d when assigned and scale it between the rank's visual bounds using rolled kg; unassigned ranks retain the temporary sphere fallback.
- Visual-only fishing presentation: FishingVisual builds a primitive rod, line, bobber and CPUParticles3D splash at the stored water hit position; the bobber bobs and dips during BITE. On fish_hooked it instantiates the selected rank model (or sphere fallback), scaled by rolled kg, swimming it from underwater toward the bobber while a matching circular surface shadow follows above it. The approach fish and shadow are cleared when reeling/result/idle begins. FishingSpot animates expanding translucent ripple rings. Caught fish use the same rank model and follow a two-segment jump arc; rarity overlay remains on the caught-fish presentation. River Carp, Silver Minnow, and Jade Catfish each share one low-poly mesh across all five ranks; rank changes only shader palette and emission (0 / 0 / 0.1 / 0.4 / 1.0), with boss emission pulsing. Silver Minnow has metallic silver shading and a body glint stripe; Jade Catfish has a flattened head, four barbels, jade vein pattern, and rim lighting. Both new meshes are below 300 triangles, use vertex-shader tail sway, and avoid screen/depth textures and transparency. These visuals do not alter state transitions, timers, events, or Registry access.
- UI TimingBar only draws the marker, sweet spot, and hit progress from FishingModule.minigame_updated; it does not own fishing logic.

## Fish rank resource design (approved)

- Folder layout: `data/fish/<fish_id>/<fish_id>.tres` is the species resource; its rank resources live in `data/fish/<fish_id>/ranks/*.tres`. Preserve the six existing fish IDs so World map pools and Registry lookups remain compatible.
- `FishData` represents the species: species display name, species-level spawn weight (the current `spawn_weight` role), and an ordered `Array[FishRankData]` containing that species' ranks.
- A new `FishRankData` Resource represents one rank: stable rank ID/name/order, minimum and maximum weight in kg, rank spawn weight within the species, reel resistance, cultivation yield, difficulty, rank model, catch offset, skill IDs, personality ID, boss flag, and visual scale range across that rank's weight range.
- Selection order: choose a species from the current map pool using species spawn weight; then choose one of that species' rank resources using rank spawn weight; then roll a kg value inside that rank's min/max range. Rank chance is conditional on the selected species, not a second global map-pool chance.
- Each species will have 5–8 rank resources. Do not hardcode eight ranks into code; rank count is defined by the resources. The final/highest rank for each species is its boss and is marked explicitly.
- Kg and rank both affect presentation: rank chooses the model/appearance and visual scale range; rolled kg determines scale within that range. Rank also owns its combat/difficulty values, skill IDs, and personality ID.
- Keep cultivation rank separate from the existing rarity field. Existing rarity is legacy presentation/minigame data and must not be silently reinterpreted as a cultivation rank; migrate its remaining uses deliberately in a later task.
- `FishRankData` is implemented as a standalone Resource schema. Each of the six registered species has five `.tres` ranks (`juvenile`, `young`, `mature`, `elite`, `boss`) with kg ranges, conditional spawn weights, resistance/yield/difficulty, boss flag, and visual scale ranges. Rank names and numeric balance are provisional. `FishData.ranks` exposes an ordered typed array for these resources; all six species `.tres` files reference their five ordered rank resources. Rank selection and kg rolls are implemented in FishingModule; rank models are per-rank PackedScene references, with River Carp, Silver Minnow, and Jade Catfish sharing one model across their five ranks. Skills and personalities remain independent data hooks.

## Needs

- Core: EventBus.context_action_offered/cleared/pressed, fishing_started, fishing_state_changed, fishing_cast_requested(position: Vector3), fish_hooked, fish_caught, fishing_failed, toast_requested. The cast-position signal already exists; FishingModule emits only the world-space Vector3, never a Node.
- Player: Player scene hosts FishingVisual; PlayerCamera consumes camera_shook. FishingModule caches the player position/facing from EventBus.player_moved and reads the active viewport camera; no Player-module node access or edits are required.
- World: Registry.service(&"world").get_fish_pool() returns the current map's fish ids. Water-target casting requires a queryable pond surface/collision target, while shoreline/deep-water collision prevents the Player entering the pond.
- UI: ActionButton renders offered context actions; TimingBar subscribes to FishingModule.minigame_updated and only draws the legacy tap minigame. The new reeling view still needs UI-module hosting and signal wiring (`reel_held`, tension, skill warnings, underwater fish anchor); do not preload UI files from FishingModule.

## Roadmap

[x] M1 cast>bite>tap timing minigame>catch or escape>result>idle, 6 map-specific fish, emit fish_caught/fishing_failed
[x] P1 route fish context action through ActionButton
[x] M2 rod tiers via Stats
[x] P16 independent rod module (`modules/fishing/rods/fishing_rod.gd`, `fishing_rod.tscn`) owning model, scene, animations, line, hook, bobber, and public API
[x] P17 first rod package (`modules/fishing/rods/bamboo_rod/bamboo_rod.gd`, `bamboo_rod.tscn`) with low-poly model, idle/cast/pull/catch animations, and durability API
[x] P18 independent fishing line system (`modules/fishing/lines/line_data.gd`, `fishing_line.gd`, `fishing_line.tscn`, `data/lines/line_hemp.tres`) with durability, strength, tension handling, and rod equip API
[x] P19 independent fishing hook system (`modules/fishing/hooks/hook_data.gd`, `fishing_hook.gd`, `fishing_hook.tscn`, `data/hooks/hook_iron.tres`) with durability, hooking strength, and rod equip API
[x] P20 independent fishing bobber system (`modules/fishing/bobbers/bobber_data.gd`, `fishing_bobber.gd`, `fishing_bobber.tscn`, `data/bobbers/bobber_cork.tres`) with idle/bite/dip/splash animations and rod equip API
[x] P21 integrate independent rod/line/hook/bobber public APIs into `FishingModule` (usability checks, cast, tension, catch durability)
[x] P22 touch-friendly fishing equipment UI (`modules/fishing/ui/fishing_equipment_panel.gd`) showing rod/line/hook/bobber, durability, and part replacement
[x] P23 fishing equipment save/load (`save_equipment`, `_load_equipment_state` in `FishingModule`) persisting rod/line/hook/bobber IDs and individual durabilities via `Save`
[x] P24 expanded fishing equipment catalog (`jade_rod`, `spirit_rod`, `line_silk`, `line_spirit`, `hook_bronze`, `hook_jade`, `bobber_jade`, `bobber_spirit`) with rod compatibility lists
[x] P25 final static audit of fishing equipment system (contracts, compatibility, UI variants, save/load, and cross-module boundaries)
[x] P26 shared rod durability, catch wear for rod and hook, preservation of line/hook wear during same-part configuration, and lint exemptions for long controllers
[x] P27 fishing lint fixes for global constant ordering and the rod controller's cohesive public API
[x] P12 reusable River Carp low-poly model, shader rank palette, boss emission, and kg-driven scale
[x] P13 reusable Silver Minnow low-poly model, metallic glint, tail sway, and rank emission
[x] P14 reusable Jade Catfish low-poly model, four barbels, jade veins, rim light, and rank emission
[x] P15 power-bar cast to camera-facing pond water point; emit cast target for bobber, fish visuals, and ripples
[ ] M3 bait, element, skill hooks
[ ] M4 boss fish, auto-fish
[x] P2 visual polish — primitive rod/line/bobber, cast and bite splashes, expanding water ripples, catch arc, rarity glow
[x] P3 hooked-fish presentation — approach/shadow animation now instantiates rank model with sphere fallback
[x] P4 fish-rank resource architecture — species resource + per-species rank resources; 5–8 ranks, boss final, kg/rank-driven stats and appearance
[x] P5 FishRankData Resource schema — typed fields for rank identity, kg range, spawn weight, gameplay stats, model, skills, personality, boss, and visual scale
[x] P6 create per-species rank directories for all six existing fish IDs
[x] P7 create five provisional rank `.tres` resources per species, with final rank marked as boss
[x] P8 add typed ordered FishRankData array to FishData
[x] P9 create five provisional rank resources per species and connect them to all six FishData resources
[x] P10 weighted rank selection after species selection; roll kg and apply rank stats to a runtime FishData duplicate
[x] P11 connect rank difficulty/resistance to the reeling minigame and show kg/rank scale using model hooks
