extends Node3D

const FISHING_MODULE_SCRIPT: Script = preload("res://modules/fishing/fishing_module.gd")
const FISHING_SPOT_SCENE: PackedScene = preload("res://modules/fishing/fishing_spot.tscn")
const CULTIVATION_MODULE_SCRIPT: Script = preload("res://modules/cultivation/cultivation_module.gd")
const TIMING_BAR_SCRIPT: Script = preload("res://modules/ui/timing_bar.gd")
const CULTIVATION_HUD_SCRIPT: Script = preload("res://modules/cultivation/ui/cultivation_hud.gd")
const ACTION_BUTTON_SCRIPT: Script = preload("res://modules/ui/action_button.gd")
const TOAST_SCRIPT: Script = preload("res://modules/ui/toast.gd")
const PANEL_HOST_SCRIPT: Script = preload("res://modules/ui/panel_host.gd")
const SETTINGS_BUTTON_LABEL: String = "Cài đặt"
const SETTINGS_PANEL_ID: StringName = &"settings"

var _world_service: WorldService
var _map_container: Node3D
var _menu_button: Button

func _ready() -> void:
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.08, 0.12, 0.2, 1.0)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.55, 0.68, 0.72)
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.48, 0.62, 0.66)
	environment.fog_density = 0.004
	var world_environment: WorldEnvironment = get_node("WorldEnvironment") as WorldEnvironment
	world_environment.environment = environment
	_map_container = get_node("MapContainer") as Node3D
	_world_service = WorldService.new()
	Registry.register_service(&"world", _world_service)
	EventBus.map_changed.connect(_on_map_changed)
	_world_service.initialize()
	var fishing_module: Node = FISHING_MODULE_SCRIPT.new()
	fishing_module.name = "FishingModule"
	add_child(fishing_module)
	var ui_layer: CanvasLayer = get_node("UILayer") as CanvasLayer
	var ui_root: Control = Control.new()
	ui_root.name = "UIRoot"
	ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_root.theme = UITheme.build_theme()
	ui_layer.add_child(ui_root)
	var joystick: Control = ui_layer.get_node("VirtualJoystick") as Control
	ui_layer.remove_child(joystick)
	ui_root.add_child(joystick)
	_add_ui(ui_root)
	var cultivation_module: Node = CULTIVATION_MODULE_SCRIPT.new()
	cultivation_module.name = "CultivationModule"
	add_child(cultivation_module)
	_on_map_changed(_world_service.get_current_map_id())

func _add_ui(ui_root: Control) -> void:
	_create_menu_button(ui_root)
	var scripts: Array[Script] = [TIMING_BAR_SCRIPT, CULTIVATION_HUD_SCRIPT, ACTION_BUTTON_SCRIPT, TOAST_SCRIPT, PANEL_HOST_SCRIPT]
	var names: Array[String] = ["TimingBar", "CultivationHUD", "ActionButton", "Toast", "PanelHost"]
	for index: int in range(scripts.size()):
		var control: Control = scripts[index].new() as Control
		control.name = names[index]
		ui_root.add_child(control)

func _create_menu_button(ui_root: Control) -> void:
	_menu_button = Button.new()
	_menu_button.text = SETTINGS_BUTTON_LABEL
	_menu_button.custom_minimum_size = Vector2(144.0, 72.0)
	_menu_button.pressed.connect(_on_menu_pressed)
	ui_root.add_child(_menu_button)
	get_viewport().size_changed.connect(_layout_menu_button)
	_layout_menu_button()

func _layout_menu_button() -> void:
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var safe_area: Rect2 = UITheme.safe_area_rect(viewport_size)
	var right_margin: float = viewport_size.x - safe_area.end.x
	_menu_button.anchor_left = 1.0
	_menu_button.anchor_top = 0.0
	_menu_button.anchor_right = 1.0
	_menu_button.anchor_bottom = 0.0
	_menu_button.offset_left = -(right_margin + 16.0 + 144.0)
	_menu_button.offset_right = -(right_margin + 16.0)
	_menu_button.offset_top = safe_area.position.y + 16.0
	_menu_button.offset_bottom = safe_area.position.y + 88.0

func _on_menu_pressed() -> void:
	EventBus.panel_requested.emit(SETTINGS_PANEL_ID)

func _on_map_changed(map_id: StringName) -> void:
	var map_data: MapData = _world_service.get_map(map_id)
	if map_data == null or map_data.scene_path.is_empty():
		return
	var packed_scene: PackedScene = load(map_data.scene_path) as PackedScene
	if packed_scene == null:
		push_error("World map scene could not be loaded: " + map_data.scene_path)
		return
	var map_instance: Node3D = packed_scene.instantiate() as Node3D
	if map_instance == null:
		push_error("World map scene root must be Node3D: " + map_data.scene_path)
		return
	for child: Node in _map_container.get_children():
		_map_container.remove_child(child)
		child.queue_free()
	_map_container.add_child(map_instance)
	var spot_ids: Array[StringName] = _world_service.get_spot_ids(map_id)
	var spot_positions: Array[Vector3] = _world_service.get_spot_positions(map_id)
	var spot_count: int = mini(spot_ids.size(), spot_positions.size())
	for index: int in range(spot_count):
		var spot: Node3D = FISHING_SPOT_SCENE.instantiate() as Node3D
		spot.name = spot_ids[index]
		spot.position = spot_positions[index]
		map_instance.add_child(spot)
