# skills — Skill definitions, activation, cooldowns, and effects.

## Map

| Logic | File | Entry (func/signal) |
|---|---|---|
| Skill resource schema | `modules/skills/skill_data.gd` | exported skill fields |
| Skill activation, rank unlock, timed Stats modifiers, and cooldowns | `modules/skills/skill_module.gd` | `_ready, _process, _on_skill_requested, _on_realm_changed` |
| Skill definitions | `data/skills/*.tres` | Registry category `skills`, ids match resource basenames |

## Contract
- API: Activate by emitting `EventBus.skill_requested(skill_id)`.
- Emits: `EventBus.skill_state_changed(skill_id, state, remaining)`; states are `locked`, `ready`, `active`, and `cooldown`.
- Listens: `EventBus.skill_requested` and `EventBus.realm_changed(realm_id, rank)`.
- Unlock: A skill is available when current realm rank is at least its `min_rank`.
- Cooldown: Starts on activation; cooldown continues while the skill is active. Cooldown state begins when the effect expires. Cooldowns are runtime-only and reset on boot.
- Effects: `Stats.set_modifier` applies one additive modifier per skill source; expiry sets that source modifier to zero.
- Data: `SkillData` defines display_name, stat_key, modifier_value, duration, cooldown, and min_rank. Tu Linh adds 0.15 to `fishing.zone_width` for 10 seconds (60-second cooldown, rank 0). Than Nhan adds -0.25 to `fishing.bite_time_mult` for 10 seconds (60-second cooldown, rank 1).
- Stats keys: `fishing.zone_width`, `fishing.bite_time_mult`.

## Needs
- Core: Registry.get_data/list_ids, Stats.set_modifier, EventBus.skill_requested, skill_state_changed, and realm_changed.

## Roadmap
[x] M2 two skills as Stats modifiers
[x] M3 unlock by rank, cooldown
[ ] M4 element skills, upgrades
