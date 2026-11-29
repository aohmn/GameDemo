extends Control
## HUD nhỏ hiển thị số lượt mồi và độ bền dây đang trang bị (chỉ vẽ lại khi có sự kiện).

const FISHING_EVENTS: Script = preload("res://core/contracts/fishing_events.gd")

var _equipment_api: RefCounted
var _label: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label = Label.new()
	_label.name = "GearStatusLabel"
	_label.position = Vector2(16.0, 134.0)
	_label.add_theme_font_size_override("font_size", 12)
	_label.add_theme_color_override("font_color", Color(0.88, 0.94, 0.98, 0.9))
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label)
	_subscribe_events()
	refresh()


func setup(equipment_api: RefCounted) -> void:
	_equipment_api = equipment_api
	refresh()


func refresh(_payload: Dictionary = {}) -> void:
	if _label == null or _equipment_api == null:
		return
	var bait_id: String = str(_equipment_api.call("get_equipped_item_id", "bait"))
	var line_id: String = str(_equipment_api.call("get_equipped_item_id", "line"))
	var bait_txt: String = "Không"
	if not bait_id.is_empty():
		var b_spec: Resource = _equipment_api.call("get_item_spec", bait_id) as Resource
		var b_name: String = str(b_spec.get("display_name")) if b_spec != null else bait_id
		var uses: int = int(_equipment_api.call("get_item_durability", bait_id))
		bait_txt = "%s (%d lượt)" % [b_name, uses]
	var line_txt: String = "Mặc định"
	if not line_id.is_empty():
		var l_spec: Resource = _equipment_api.call("get_item_spec", line_id) as Resource
		var l_name: String = str(l_spec.get("display_name")) if l_spec != null else line_id
		var dur: int = int(roundf(float(_equipment_api.call("get_item_durability", line_id))))
		line_txt = "%s (%d%%)" % [l_name, dur]
	_label.text = "Mồi: %s | Dây: %s" % [bait_txt, line_txt]


func _subscribe_events() -> void:
	if not is_inside_tree():
		return
	var eb: Node = get_node_or_null("/root/EventBus")
	if eb == null or not eb.has_method("subscribe"):
		return
	var cb := Callable(self, "refresh")
	eb.call("subscribe", "equipment_stats_updated", cb)
	eb.call("subscribe", FISHING_EVENTS.FISH_CAUGHT, cb)
	eb.call("subscribe", FISHING_EVENTS.FISH_ESCAPED, cb)
