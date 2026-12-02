# fishing — Fishing interaction flow, fish encounters, and catch results.

## Map

| Logic | File | Entry (func/signal) |
|---|---|---|

## Contract
- API: 
- Emits: 
- Listens: 
- Data: 
- Stats keys: 

## Needs
- Core: add EventBus.fishing_spot_entered(spot) and EventBus.fishing_started(spot).
- UI: display a `Câu cá` prompt button and route its click to the active FishingSpot.
- World: compose three FishingSpot instances in the 3D test world scene.

## Roadmap
[ ] M1 cast>bite>tension bar>catch, 5 fish, emit fish_caught
[ ] M2 rod tiers via Stats
[ ] M3 bait, element, skill hooks
[ ] M4 boss fish, auto-fish
