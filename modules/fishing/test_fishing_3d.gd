extends Control

const MODULE_SCRIPT: Script = preload("res://modules/fishing/fishing_module.gd")

var _module: Node
var _state_label: Label
var _test_spot: Area3D = Area3D.new()

func _ready() -> void:
	add_child(_test_spot)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var layout: VBoxContainer = VBoxContainer.new()
	layout.position = Vector2(24.0, 24.0)
	layout.add_theme_constant_override("separation", 12)
	add_child(layout)
	var title: Label = Label.new()
	title.text = "Fishing state machine test"
	layout.add_child(title)
	_state_label = Label.new()
	_state_label.text = "State: IDLE"
	layout.add_child(_state_label)
	_add_button(layout, "Start fishing", _start_test)
	_add_button(layout, "Tap bite", _tap_test)
	_module = MODULE_SCRIPT.new()
	add_child(_module)
	_module.connect("state_changed", _on_state_changed)
	EventBus.fish_hooked.connect(_on_fish_hooked)
	EventBus.fish_caught.connect(_on_fish_caught)
	EventBus.fishing_failed.connect(_on_fishing_failed)

func _add_button(parent: VBoxContainer, text_value: String, callback: Callable) -> void:
	var button: Button = Button.new()
	button.text = text_value
	button.custom_minimum_size = Vector2(180.0, 48.0)
	button.pressed.connect(callback)
	parent.add_child(button)

func _start_test() -> void:
	EventBus.fishing_started.emit(_test_spot)

func _tap_test() -> void:
	_module.call("submit_tap")

func _on_state_changed(state_name: StringName) -> void:
	_state_label.text = "State: %s" % state_name

func _on_fish_hooked(fish: FishData) -> void:
	print("TEST EVENT fish_hooked: %s" % fish.display_name)

func _on_fish_caught(fish: FishData) -> void:
	print("TEST EVENT fish_caught: %s" % fish.display_name)

func _on_fishing_failed(reason: String) -> void:
	print("TEST EVENT fishing_failed: %s" % reason)
