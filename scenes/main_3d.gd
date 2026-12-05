extends Node3D

const FISHING_MODULE_SCRIPT: Script = preload("res://modules/fishing/fishing_module.gd")
const CULTIVATION_MODULE_SCRIPT: Script = preload("res://modules/cultivation/cultivation_module.gd")
const TIMING_BAR_SCRIPT: Script = preload("res://modules/ui/timing_bar.gd")
const CULTIVATION_HUD_SCRIPT: Script = preload("res://modules/cultivation/ui/cultivation_hud.gd")
const ACTION_BUTTON_SCRIPT: Script = preload("res://modules/ui/action_button.gd")
const TOAST_SCRIPT: Script = preload("res://modules/ui/toast.gd")
const PANEL_HOST_SCRIPT: Script = preload("res://modules/ui/panel_host.gd")

var _world_service: WorldService

func _ready() -> void:
	var fishing_module: Node = FISHING_MODULE_SCRIPT.new()
	fishing_module.name = "FishingModule"
	add_child(fishing_module)
	Registry.register_service(&"fishing", fishing_module)
	_world_service = WorldService.new()
	Registry.register_service(&"world", _world_service)
	_world_service.initialize()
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
	EventBus.map_changed.emit(_world_service.get_current_map_id())

func _add_ui(ui_root: Control) -> void:
	var scripts: Array[Script] = [
		TIMING_BAR_SCRIPT, CULTIVATION_HUD_SCRIPT, ACTION_BUTTON_SCRIPT,
		TOAST_SCRIPT, PANEL_HOST_SCRIPT
	]
	var names: Array[String] = [
		"TimingBar", "CultivationHUD", "ActionButton", "Toast", "PanelHost"
	]
	for index: int in range(scripts.size()):
		var control: Control = scripts[index].new() as Control
		control.name = names[index]
		ui_root.add_child(control)
