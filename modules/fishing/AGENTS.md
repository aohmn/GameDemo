# fishing — Fishing interaction flow, fish encounters, and catch results.

## Map

| Logic | File | Entry (func/signal) |
|---|---|---|
| Fishing area detection, visuals, and start-event logging | `modules/fishing/fishing_spot.gd` | `_ready, _build_visuals, _on_body_entered, _on_body_exited, _on_fishing_started` |
| Fishing spot collision and script attachment | `modules/fishing/fishing_spot.tscn` | `FishingSpot` scene |

## Contract
- API: FishingSpot is an Area3D; detects bodies in group `player`.
- Emits: EventBus.fishing_spot_entered/fishing_spot_exited carrying itself.
- Listens: EventBus.fishing_started; logs when the event targets this spot.
- Data: None.
- Stats keys: None.

## Needs

## Roadmap
[ ] M1 cast>bite>tension bar>catch, 5 fish, emit fish_caught
[ ] M2 rod tiers via Stats
[ ] M3 bait, element, skill hooks
[ ] M4 boss fish, auto-fish
