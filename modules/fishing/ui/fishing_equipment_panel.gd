# gdlint: disable=max-file-lines
class_name FishingEquipmentPanel
extends PanelContainer

const TITLE_TEXT: String = "Trang Bị Câu Cá"
const BROKEN_TEXT: String = "HỎNG"
const TOUCH_MIN_HEIGHT: float = 64.0
const ROD_IDS: Array[StringName] = [&"rod_bamboo", &"rod_jade", &"rod_spirit"]
const LINE_IDS: Array[StringName] = [&"line_hemp", &"line_silk", &"line_spirit"]
const HOOK_IDS: Array[StringName] = [&"hook_iron", &"hook_bronze", &"hook_jade"]
const BOBBER_IDS: Array[StringName] = [&"bobber_cork", &"bobber_jade", &"bobber_spirit"]

var _rod_label: Label
var _rod_bar: ProgressBar
var _line_label: Label
var _line_bar: ProgressBar
var _hook_label: Label
var _hook_bar: ProgressBar
var _bobber_label: Label


func _ready() -> void:
	_build_ui()
	refresh()


func refresh() -> void:
	var fishing_service: Object = Registry.service(&"fishing") as Object
	if fishing_service == null or not fishing_service.has_method("get_rod"):
		return
	var rod: FishingRod = fishing_service.call("get_rod") as FishingRod
	if rod == null:
		return
	_update_rod_row(fishing_service, rod)
	_update_line_row(rod)
	_update_hook_row(rod)
	_update_bobber_row(rod)


func _update_rod_row(fishing_service: Object, rod: FishingRod) -> void:
	var rod_id: StringName = fishing_service.get("equipped_rod_id")
	var rod_data: RodData = Registry.get_data(&"rods", rod_id) as RodData
	var title: String = rod_data.display_name if rod_data != null else String(rod_id)
	var ratio: float = float(rod.call("get_durability_ratio")) if rod.has_method("get_durability_ratio") else 1.0
	var usable: bool = bool(rod.call("is_usable")) if rod.has_method("is_usable") else true
	_rod_label.text = "Cần: %s%s" % [title, " [%s]" % BROKEN_TEXT if not usable else ""]
	_rod_bar.value = ratio * 100.0


func _update_line_row(rod: FishingRod) -> void:
	var line_id: StringName = rod.get_equipped_line_id()
	var line_data: LineData = Registry.get_data(&"lines", line_id) as LineData
	var title: String = line_data.display_name if line_data != null else String(line_id)
	var line_node: FishingLine = rod.get_line()
	var ratio: float = line_node.get_durability_ratio() if line_node != null else 1.0
	var broken: bool = line_node != null and line_node.is_broken()
	_line_label.text = "Dây: %s%s" % [title, " [%s]" % BROKEN_TEXT if broken else ""]
	_line_bar.value = ratio * 100.0


func _update_hook_row(rod: FishingRod) -> void:
	var hook_id: StringName = rod.get_equipped_hook_id()
	var hook_data: HookData = Registry.get_data(&"hooks", hook_id) as HookData
	var title: String = hook_data.display_name if hook_data != null else String(hook_id)
	var hook_node: FishingHook = rod.get_hook()
	var ratio: float = hook_node.get_durability_ratio() if hook_node != null else 1.0
	var broken: bool = hook_node != null and hook_node.is_broken()
	_hook_label.text = "Lưỡi: %s%s" % [title, " [%s]" % BROKEN_TEXT if broken else ""]
	_hook_bar.value = ratio * 100.0


func _update_bobber_row(rod: FishingRod) -> void:
	var bobber_id: StringName = rod.get_equipped_bobber_id()
	var bobber_data: BobberData = Registry.get_data(&"bobbers", bobber_id) as BobberData
	var title: String = bobber_data.display_name if bobber_data != null else String(bobber_id)
	_bobber_label.text = "Phao: %s" % title


func _build_ui() -> void:
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	add_child(vbox)
	var header := Label.new()
	header.text = TITLE_TEXT
	vbox.add_child(header)
	_rod_label = _add_label(vbox)
	_rod_bar = _add_bar(vbox)
	_add_cycle_button(vbox, "Đổi Cần", _on_cycle_rod)
	_line_label = _add_label(vbox)
	_line_bar = _add_bar(vbox)
	_add_cycle_button(vbox, "Đổi / Thay Dây", _on_cycle_line)
	_hook_label = _add_label(vbox)
	_hook_bar = _add_bar(vbox)
	_add_cycle_button(vbox, "Đổi / Thay Lưỡi", _on_cycle_hook)
	_bobber_label = _add_label(vbox)
	_add_cycle_button(vbox, "Đổi Phao", _on_cycle_bobber)


func _add_label(parent: Control) -> Label:
	var label := Label.new()
	parent.add_child(label)
	return label


func _add_bar(parent: Control) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.min_value = 0.0
	bar.max_value = 100.0
	bar.custom_minimum_size = Vector2(220.0, 20.0)
	parent.add_child(bar)
	return bar


func _add_cycle_button(parent: Control, text: String, callback: Callable) -> void:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(220.0, TOUCH_MIN_HEIGHT)
	btn.pressed.connect(callback)
	parent.add_child(btn)


func _on_cycle_rod() -> void:
	var fishing_service: Object = Registry.service(&"fishing") as Object
	if fishing_service == null or not fishing_service.has_method("set_rod"):
		return
	var current: StringName = fishing_service.get("equipped_rod_id")
	var next_id: StringName = ROD_IDS[(ROD_IDS.find(current) + 1) % ROD_IDS.size()]
	fishing_service.call("set_rod", next_id)
	refresh()


func _on_cycle_line() -> void:
	var rod: FishingRod = _get_rod()
	if rod == null:
		return
	var current: StringName = rod.get_equipped_line_id()
	var next_id: StringName = LINE_IDS[(LINE_IDS.find(current) + 1) % LINE_IDS.size()]
	rod.equip_line(next_id, Registry.get_data(&"lines", next_id) as LineData)
	refresh()


func _on_cycle_hook() -> void:
	var rod: FishingRod = _get_rod()
	if rod == null:
		return
	var current: StringName = rod.get_equipped_hook_id()
	var next_id: StringName = HOOK_IDS[(HOOK_IDS.find(current) + 1) % HOOK_IDS.size()]
	rod.equip_hook(next_id, Registry.get_data(&"hooks", next_id) as HookData)
	refresh()


func _on_cycle_bobber() -> void:
	var rod: FishingRod = _get_rod()
	if rod == null:
		return
	var current: StringName = rod.get_equipped_bobber_id()
	var next_id: StringName = BOBBER_IDS[(BOBBER_IDS.find(current) + 1) % BOBBER_IDS.size()]
	rod.equip_bobber(next_id, Registry.get_data(&"bobbers", next_id) as BobberData)
	refresh()


func _get_rod() -> FishingRod:
	var fishing_service: Object = Registry.service(&"fishing") as Object
	if fishing_service == null or not fishing_service.has_method("get_rod"):
		return null
	return fishing_service.call("get_rod") as FishingRod
