# player — Player body, movement, and third-person camera.

## Map

| Logic | File | Entry (func) |
|---|---|---|
| CharacterBody3D movement, gravity, animation selection, run dust, rod animation sync, and service registration | `modules/player/player_controller.gd` | `_ready, _physics_process, _update_model_animation, equip_rod, _sync_rod_animation` |
| Low-poly cultivation robe, sash, hair, blob shadow, and owned Idle/Walk/Run AnimationLibrary | `modules/player/player_model.tscn` | `PlayerModel` scene |
| Player collision, model, camera, and FishingVisual attachment | `modules/player/player.tscn` | `Player` scene |
| Smooth camera follow, touch/mouse orbit, pitch clamp, run FOV, and camera shake | `modules/player/player_camera.gd` | `_ready, _process, _input, _orbit, _on_camera_shook` |

## Contract
- Player is a CharacterBody3D and registers itself as `Registry.register(&"player", self)`.
- Movement reads `InputRouter.get_move_vector()`; WASD and left-half touch joystick are supported by InputRouter.
- Movement is camera-yaw-relative on XZ at 5 m/s; while moving, the character rotates to face the movement direction. Camera drag rotates only the camera.
- Gravity uses the project default value.
- EventBus.player_moved carries the player's global position each physics frame while moving.
- PlayerModel is a separate native 3D scene. It owns its AnimationPlayer and AnimationLibrary (Idle, Walk, Run); the controller blends Idle/Walk/Run from movement input. It contains the low-poly robe, sash, hair, and blob shadow, with no movement or fishing logic.
- Run dust is a lightweight CPUParticles3D child of Player, enabled only while running on the floor.
- Camera follows smoothly; right-half touch drag or right-half mouse drag orbits the SpringArm3D camera; pitch is clamped, SpringArm collision margin is set, and FOV widens while running. camera_shook animates a short Camera3D position offset with Tween.
- Player.tscn attaches FishingVisual as a child node; its script is owned by the fishing module and still finds the visual root at `Mesh`. `PlayerController` synchronizes equipped rod animations (`idle`, `cast`, `pull`, `catch`, `bite`) and rod switching (`equip_rod`) via `Registry.service(&"fishing")` public APIs only.
- Listens: InputRouter.get_move_vector; EventBus.camera_shook; Registry.register; EventBus.player_moved is emitted, not consumed.
- Data: None.

## Needs
- Core: InputRouter, Registry, EventBus.camera_shook.
- Core dependency for coordinate-based fishing: EventBus.fishing_cast_requested(position: Vector3) exists in core/event_bus.gd; Fishing emits it after a power-bar cast.
- World: pond water surface raycast target on collision layer 2; Player must raycast only that layer from the camera.
- Fishing: FishingVisual child script from modules/fishing/fishing_visual.gd.

## Roadmap
[x] M1 basic 3D movement and third-person camera
[x] M4 visual polish — cultivation-style low-poly model, run animation/dust, and smoother camera
[x] P1 rod visual/animation sync (`idle`, `cast`, `pull`, `catch`) and rod switching via `Registry.service(&"fishing")` public APIs
[ ] M5 touch-to-select pond surface and emit coordinate-based fishing cast (blocked by Core signal and World cast-surface API)
