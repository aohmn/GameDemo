extends Node3D
## Composition root: creates modules and wires only their public APIs.

const MAP_SCENE := preload("res://module/maps/map_tan_thu/map.tscn")
const PLAYER_SCENE := preload("res://module/player/player.tscn")
const FISHING_SCENE := preload("res://module/fishing/fishing_module.tscn")
const HUD_SCENE := preload("res://module/ui/hud.tscn")
const INPUT_SCENE := preload("res://module/input/input_module.tscn")
const FISH_API_SCRIPT := preload("res://module/fish/api.gd")

@onready var _world_root: Node3D = $WorldRoot
@onready var _player_root: Node3D = $PlayerRoot
@onready var _camera: Camera3D = $Camera3D

var _map_api
var _player_api
var _fishing_api
var _hud_api
var _input_api
var _near_primary_spot := false


func _ready() -> void:
	_load_modules()
	get_viewport().size_changed.connect(_update_camera_layout)
	_update_camera_layout()
	_update_camera_position()
	_update_fishing_proximity()


func _process(_delta: float) -> void:
	_update_camera_position()
	_update_fishing_proximity()


func _on_world_tap(screen_position: Vector2) -> void:
	var ray_origin := _camera.project_ray_origin(screen_position)
	var ray_direction := _camera.project_ray_normal(screen_position)
	var floor_hit = Plane(Vector3.UP, 0.0).intersects_ray(ray_origin, ray_direction)
	if floor_hit == null or not _map_api.is_walkable(floor_hit):
		return
	_player_api.set_move_target(floor_hit)


func _load_modules() -> void:
	var fish_api: RefCounted = FISH_API_SCRIPT.new()
	_map_api = MAP_SCENE.instantiate()
	_map_api.name = "MapTanThu"
	_world_root.add_child(_map_api)
	var map_fish_texture = fish_api.call("get_species_sheet", "fish.ro_dong")
	if map_fish_texture is Texture2D:
		_map_api.set_ambient_fish_texture(map_fish_texture)

	_player_api = PLAYER_SCENE.instantiate()
	_player_api.name = "Player"
	_player_root.add_child(_player_api)
	_player_api.global_position = _map_api.get_spawn_position()

	_input_api = INPUT_SCENE.instantiate()
	_input_api.name = "Input"
	add_child(_input_api)
	_input_api.world_tap.connect(_on_world_tap)
	_input_api.movement_input_changed.connect(_player_api.set_move_input)

	_fishing_api = FISHING_SCENE.instantiate()
	_fishing_api.name = "Fishing"
	add_child(_fishing_api)
	_fishing_api.set_fish_api(fish_api)
	_fishing_api.state_changed.connect(_on_fishing_state_changed)
	_fishing_api.catch_completed.connect(_on_catch_completed)

	_hud_api = HUD_SCENE.instantiate()
	add_child(_hud_api)
	_hud_api.action_pressed.connect(_on_action_pressed)
	_hud_api.movement_input_changed.connect(_input_api.set_ui_movement_input)
	var map_info: Dictionary = _map_api.get_map_info()
	var primary_spot: Dictionary = _map_api.get_primary_fishing_spot()
	var fish_catalog: Array = fish_api.call("get_fish_for_spot", str(primary_spot["id"]))
	_hud_api.set_hub_context(map_info, primary_spot, fish_catalog)


func _update_camera_layout() -> void:
	_camera.keep_aspect = Camera3D.KEEP_HEIGHT
	_camera.size = 11.0


func _update_camera_position() -> void:
	if _player_api == null:
		return
	var focus: Vector3 = _player_api.global_position + Vector3(0.0, 0.45, 0.0)
	var viewport_size := get_viewport().get_visible_rect().size
	var aspect_ratio := viewport_size.x / maxf(viewport_size.y, 1.0)
	var view_height := _camera.size
	var view_width := view_height * aspect_ratio
	if _camera.keep_aspect == Camera3D.KEEP_WIDTH:
		view_width = _camera.size
		view_height = _camera.size / maxf(aspect_ratio, 0.001)
	var half_view_x := view_width * 0.5 + 1.0
	var camera_offset := Vector3(0.0, 16.0, 16.0)
	var elevation_sine := camera_offset.y / camera_offset.length()
	# Project the landscape orthographic footprint onto the terrain and leave room for 2.5 m hills.
	var half_view_z := view_height / (2.0 * elevation_sine) + 3.0
	var ground_focus_offset_z := focus.y * camera_offset.z / camera_offset.y
	focus.x = clampf(focus.x, -32.0 + half_view_x, 32.0 - half_view_x)
	var ground_focus_z := focus.z - ground_focus_offset_z
	ground_focus_z = clampf(ground_focus_z, -28.0 + half_view_z, 28.0 - half_view_z)
	focus.z = ground_focus_z + ground_focus_offset_z
	_camera.global_position = focus + camera_offset
	_camera.look_at(focus, Vector3.UP)


func _update_fishing_proximity() -> void:
	if _map_api == null or _player_api == null or _hud_api == null:
		return
	var is_near: bool = _map_api.is_near_primary_spot(_player_api.global_position)
	if is_near != _near_primary_spot:
		_near_primary_spot = is_near
		_hud_api.set_near_fishing_spot(is_near)


func _on_action_pressed() -> void:
	var state: String = _fishing_api.get_state()
	if state == "bite":
		_fishing_api.reel_in()
		return
	if state == "waiting":
		return
	if state == "caught" or state == "missed":
		_fishing_api.reset_round()
		state = "idle"
	if not _near_primary_spot:
		_player_api.set_move_target(_map_api.get_primary_fishing_spot()["position"])
		return
	var spot: Dictionary = _map_api.get_primary_fishing_spot()
	_fishing_api.start_cast(spot["id"])


func _on_fishing_state_changed(state: String, message: String) -> void:
	_player_api.set_fishing_state(state)
	_hud_api.set_fishing_state(state, message)


func _on_catch_completed(catch_record: Dictionary) -> void:
	_hud_api.show_catch(catch_record)
