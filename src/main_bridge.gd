extends Node

const DEFAULT_ZONE_ID: StringName = &"starter_pond"
const DEFAULT_ROD_PATH: String = "res://data/rods/bamboo_rod.tres"
const DEFAULT_BAIT_PATH: String = "res://data/baits/worm_bait.tres"

var _player_api: PlayerAPI
var _player_controller: PlayerController
var _camera_rig: CameraRig
var _fishing_api: FishingAPI
var _bobber: BobberVisual
var _hud_api: HudAPI
var _paused: bool = false


func _ready() -> void:
	_setup_nodes()
	_connect_signals()
	WorldAPI.load_zone(DEFAULT_ZONE_ID)
	_player_api.teleport_to(WorldAPI.get_spawn_position(&"default"))
	GameState.set_state(GameState.AppState.PLAYING)


func _setup_nodes() -> void:
	_player_controller = PlayerController.new()
	_player_controller.name = "PlayerController"
	add_child(_player_controller)

	_player_api = PlayerAPI.new()
	_player_api.name = "PlayerAPI"
	add_child(_player_api)
	_player_api.bind_controller(_player_controller)

	_camera_rig = CameraRig.new()
	_camera_rig.name = "CameraRig"
	add_child(_camera_rig)
	_camera_rig.set_target(_player_controller)

	_bobber = BobberVisual.new()
	_bobber.name = "BobberVisual"
	add_child(_bobber)

	_fishing_api = FishingAPI.new()
	_fishing_api.name = "FishingAPI"
	add_child(_fishing_api)
	var rod: RodData = load(DEFAULT_ROD_PATH) as RodData
	var bait: BaitData = load(DEFAULT_BAIT_PATH) as BaitData
	_fishing_api.setup(_player_api, _bobber, rod, bait)

	_hud_api = HudAPI.new()
	_hud_api.name = "HudAPI"
	add_child(_hud_api)


func _connect_signals() -> void:
	_hud_api.move_changed.connect(_player_api.set_move_input)
	_hud_api.cast_hold_started.connect(_fishing_api.start_charge)
	_hud_api.cast_hold_released.connect(_fishing_api.release_cast)
	_hud_api.reel_pressed.connect(func() -> void: _fishing_api.set_reeling(true))
	_hud_api.reel_released.connect(func() -> void: _fishing_api.set_reeling(false))
	_hud_api.cancel_pressed.connect(_fishing_api.cancel_cast)
	_hud_api.bag_requested.connect(_on_bag_requested)
	_hud_api.pause_requested.connect(_toggle_pause)

	_fishing_api.phase_changed.connect(_hud_api.set_fishing_mode)
	_fishing_api.charge_changed.connect(_hud_api.update_charge)
	_fishing_api.tension_changed.connect(_hud_api.update_tension)
	_fishing_api.progress_changed.connect(_hud_api.update_progress)
	_fishing_api.fish_caught.connect(_on_fish_caught)
	_fishing_api.fish_escaped.connect(func(reason: StringName) -> void: _hud_api.show_toast(String(reason)))

	GameState.back_requested.connect(_toggle_pause)


func _on_fish_caught(fish_id: StringName, weight_g: int) -> void:
	var stats: Dictionary = InventoryAPI.get_fish_stats(fish_id)
	var fish_name: String = String(stats.get("display_name", String(fish_id)))
	_hud_api.show_catch_popup(fish_name, weight_g, false, false)


func _on_bag_requested() -> void:
	var count: int = InventoryAPI.get_bag_summary().size()
	var gold: int = InventoryAPI.get_gold()
	_hud_api.show_toast("Pouch: %d | Spirit Stones: %d" % [count, gold])


func _toggle_pause() -> void:
	_paused = not _paused
	_hud_api.toggle_pause_menu(_paused)
	GameState.set_state(GameState.AppState.PAUSED if _paused else GameState.AppState.PLAYING)
