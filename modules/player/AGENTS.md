# player — Player body, movement, and third-person camera.

## Map

| Logic | File | Entry (func) |
|---|---|---|
| CharacterBody3D movement, gravity, and service registration | `modules/player/player_controller.gd` | `_ready, _physics_process` |
| Smooth camera follow, touch/mouse orbit, and camera shake | `modules/player/player_camera.gd` | `_ready, _process, _unhandled_input, _orbit, _on_camera_shook` |
| Player capsule body, mesh, camera, and FishingVisual attachment | `modules/player/player.tscn` | `Player` scene |
| Standalone movement test floor | `modules/player/test_player.tscn` | `TestPlayer` scene |

## Contract
- Player is a CharacterBody3D and registers itself as `Registry.register(&"player", self)`.
- Movement reads `InputRouter.get_move_vector()`; WASD and left-half touch joystick are supported by InputRouter.
- Movement is camera-yaw-relative on XZ at 5 m/s; gravity uses the project default value.
- EventBus.player_moved carries the player's global position each physics frame while moving.
- Camera follows smoothly; right-half touch drag or right-half mouse drag orbits the SpringArm3D camera; camera_shook animates a short Camera3D position offset with Tween.
- Player.tscn attaches FishingVisual as a child node; its script is owned by the fishing module.
- Listens: InputRouter.get_move_vector; EventBus.camera_shook; Registry.register; EventBus.player_moved is emitted, not consumed.
- Data: None.

## Needs
- Core: InputRouter, Registry, EventBus.camera_shook.
- Fishing: FishingVisual child script from modules/fishing/fishing_visual.gd.

## Roadmap
[x] M1 basic 3D movement and third-person camera
