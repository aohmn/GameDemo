# player — Player body, movement, and third-person camera.

## Map

| Logic | File | Entry (func) |
|---|---|---|
| CharacterBody3D movement, gravity, and service registration | `player_controller.gd` | `_ready, _physics_process` |
| Smooth camera follow and touch/mouse orbit | `player_camera.gd` | `_ready, _process, _unhandled_input, _orbit` |
| Player capsule body, mesh, and SpringArm camera | `player.tscn` | `Player` scene |
| Standalone movement test floor | `test_player.tscn` | `TestPlayer` scene |

## Contract
- Player is a CharacterBody3D and registers itself as `Registry.register(&"player", self)`.
- Movement reads `InputRouter.get_move_vector()`; WASD and left-half touch joystick are supported by InputRouter.
- Movement is camera-yaw-relative on XZ at 5 m/s; gravity uses the project default value.
- EventBus.player_moved carries the player's global position each physics frame while moving.
- Camera follows smoothly; right-half touch drag or right-half mouse drag orbits the SpringArm3D camera.
- Listens: InputRouter.get_move_vector; Registry.register; EventBus.player_moved is emitted, not consumed.
- Data: None.

## Needs
- Core: InputRouter, Registry, EventBus.

## Roadmap
[x] M1 basic 3D movement and third-person camera
