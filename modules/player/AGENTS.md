# player — Player body, movement, and third-person camera.

## Map

| Logic | File | Entry (func) |
|---|---|---|
| CharacterBody3D movement, gravity, and service registration | `modules/player/player_controller.gd` | `_ready, _physics_process` |
| Low-poly visual mesh and owned Idle/Walk/Run AnimationLibrary | `modules/player/player_model.tscn` | `PlayerModel` scene |
| Player collision, model, camera, and FishingVisual attachment | `modules/player/player.tscn` | `Player` scene |
| Smooth camera follow, touch/mouse orbit, and camera shake | `modules/player/player_camera.gd` | `_ready, _process, _unhandled_input, _orbit, _on_camera_shook` |
| Standalone movement test floor | `modules/player/test_player.tscn` | `TestPlayer` scene |

## Contract
- Player is a CharacterBody3D and registers itself as `Registry.register(&"player", self)`.
- Movement reads `InputRouter.get_move_vector()`; WASD and left-half touch joystick are supported by InputRouter.
- Movement is camera-yaw-relative on XZ at 5 m/s; gravity uses the project default value.
- EventBus.player_moved carries the player's global position each physics frame while moving.
- PlayerModel is a separate native 3D scene. It owns its AnimationPlayer and AnimationLibrary (Idle, Walk, Run); the controller selects Idle/Walk from movement input. It contains no movement or fishing logic.
- Camera follows smoothly; right-half touch drag or right-half mouse drag orbits the SpringArm3D camera; camera_shook animates a short Camera3D position offset with Tween.
- Player.tscn attaches FishingVisual as a child node; its script is owned by the fishing module and still finds the visual root at `Mesh`.
- Listens: InputRouter.get_move_vector; EventBus.camera_shook; Registry.register; EventBus.player_moved is emitted, not consumed.
- Data: None.

## Needs
- Core: InputRouter, Registry, EventBus.camera_shook.
- Fishing: FishingVisual child script from modules/fishing/fishing_visual.gd.
- World: verify the active map floor collision layer/mask and spawn placement; player capsule collision is present, so diagnosing a fall-through requires checking the world collision setup.

## Roadmap
[x] M1 basic 3D movement and third-person camera
