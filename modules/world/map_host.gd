extends Node3D

var _active_map: Node3D
var _day_night := WorldDayNight.new()
var _day_night_active: bool = false
var _day_night_elapsed: float = 0.0
@onready var _environment_node: WorldEnvironment = get_parent().get_node("WorldEnvironment") as WorldEnvironment
@onready var _directional_light: DirectionalLight3D = get_parent().get_node("DirectionalLight3D") as DirectionalLight3D

func _ready() -> void:
	EventBus.map_changed.connect(_on_map_changed)

func _process(delta: float) -> void:
	var world: WorldService = Registry.service(&"world") as WorldService
	if world == null:
		return
	world.advance_game_time(delta)
	if not _day_night_active:
		return
	_day_night_elapsed += delta
	if _day_night_elapsed < 10.0:
		return
	_day_night_elapsed = 0.0
	var game_state: Dictionary = world.get_game_state()
	var game_hour: float = float(game_state.get("hour", 8)) + float(game_state.get("minute", 0)) / 60.0
	_day_night.update_time(game_hour)

func _on_map_changed(map_id: StringName) -> void:
	var world: WorldService = Registry.service(&"world") as WorldService
	if world == null:
		return
	var map_data: MapData = world.get_map(map_id)
	if map_data == null:
		return
	if _active_map != null:
		remove_child(_active_map)
		_active_map.queue_free()
	var builder := MapBuilder.new()
	_active_map = builder.build(map_data)
	add_child(_active_map)
	_apply_environment(map_data)
	var profile: MapProfile = WorldMapProfileLibrary.get_profile(map_id)
	_day_night_active = profile.is_day_night_enabled()
	_day_night_elapsed = 0.0
	if _day_night_active:
		var game_state: Dictionary = world.get_game_state()
		var game_hour: float = float(game_state.get("hour", 8)) + float(game_state.get("minute", 0)) / 60.0
		_day_night.configure(_environment_node.environment, _directional_light, game_hour)
	var player: Node = Registry.service(&"player") as Node
	if player != null:
		player.call("teleport_to", map_data.spawn)

func _apply_environment(map_data: MapData) -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = map_data.sky_color
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = map_data.light_color * 0.35
	environment.fog_enabled = true
	environment.fog_light_color = map_data.fog_color
	environment.fog_density = map_data.fog_density
	_environment_node.environment = environment
	_directional_light.light_color = map_data.light_color
	_directional_light.light_energy = map_data.light_energy
	_directional_light.shadow_enabled = false
