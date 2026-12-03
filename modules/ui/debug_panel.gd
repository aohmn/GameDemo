class_name DebugPanel
extends PanelContainer

const DEBUG_TITLE: String = "Bảng gỡ lỗi"
const RANK_BUTTON_LABEL: String = "+1 cấp"

var _rank: int = 0
var _map_buttons: VBoxContainer

func _ready() -> void:
	var layout: VBoxContainer = VBoxContainer.new()
	add_child(layout)
	var title: Label = Label.new()
	title.text = DEBUG_TITLE
	layout.add_child(title)
	_map_buttons = VBoxContainer.new()
	layout.add_child(_map_buttons)
	var rank_button: Button = Button.new()
	rank_button.text = RANK_BUTTON_LABEL
	rank_button.custom_minimum_size = Vector2(120.0, 64.0)
	rank_button.pressed.connect(_on_rank_pressed)
	layout.add_child(rank_button)
	EventBus.map_unlocked.connect(_on_map_unlocked)
	EventBus.realm_changed.connect(_on_realm_changed)
	_refresh_maps()

func _refresh_maps() -> void:
	for child: Node in _map_buttons.get_children():
		child.queue_free()
	var world: WorldService = Registry.service(&"world") as WorldService
	if world == null:
		return
	for map_data: MapData in world.list_maps():
		var button: Button = Button.new()
		button.text = "%s (cấp %d)" % [map_data.display_name, map_data.required_rank]
		button.disabled = not world.is_unlocked(map_data.id)
		button.custom_minimum_size = Vector2(200.0, 64.0)
		button.pressed.connect(_on_map_pressed.bind(map_data.id))
		_map_buttons.add_child(button)

func _on_map_pressed(map_id: StringName) -> void:
	EventBus.map_change_requested.emit(map_id)

func _on_rank_pressed() -> void:
	_rank += 1
	EventBus.realm_changed.emit(&"debug_realm", _rank)

func _on_map_unlocked(_map_id: StringName) -> void:
	_refresh_maps()

func _on_realm_changed(_realm_id: StringName, rank: int) -> void:
	_rank = maxi(_rank, rank)
