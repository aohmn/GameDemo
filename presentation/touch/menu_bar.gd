extends Control
## Thanh menu HUD: xếp các nút mở bảng thành lưới, đổi bên theo tay thuận,
## phóng theo cỡ nút và tự ẩn khi có bảng đang mở (tránh chồng nút).

const PREFS_SCRIPT: Script = preload("res://presentation/touch/touch_prefs.gd")
const BASE_SIZE: Vector2 = Vector2(92.0, 44.0)
const GAP: float = 6.0
const MARGIN: float = 12.0
const STATUS_PANEL_WIDTH: float = 376.0

var _buttons: Array[Button] = []
var _order: Array[int] = []
var _panels: Array[Control] = []
var _prefs: RefCounted


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prefs = PREFS_SCRIPT.new()
	_prefs.call("load_from_disk")
	_subscribe()
	_layout()


func add_button(btn: Button, order_index: int) -> void:
	if btn == null:
		return
	if btn.get_parent() != self:
		if btn.get_parent() != null:
			btn.reparent(self)
		else:
			add_child(btn)
	_buttons.append(btn)
	_order.append(order_index)
	_layout()


func watch_panel(panel: Control) -> void:
	if panel == null or _panels.has(panel):
		return
	_panels.append(panel)
	panel.visibility_changed.connect(_refresh_visible)
	_refresh_visible()


func _subscribe() -> void:
	var bus: Node = get_node_or_null("/root/EventBus")
	if bus != null and bus.has_method("subscribe"):
		bus.call("subscribe", PREFS_SCRIPT.EVENT_CHANGED, Callable(self, "_on_prefs_changed"))


func _on_prefs_changed(_payload: Dictionary) -> void:
	if _prefs != null:
		_prefs.call("load_from_disk")
	_layout()


func _refresh_visible() -> void:
	var any_open := false
	for p in _panels:
		if is_instance_valid(p) and p.visible:
			any_open = true
			break
	visible = not any_open


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_layout()


func _layout() -> void:
	if _prefs == null or _buttons.is_empty():
		return
	var vp: Vector2 = get_viewport_rect().size
	var left_handed: bool = bool(_prefs.get("left_handed"))
	var btn_size: Vector2 = _prefs.call("touch_size", BASE_SIZE)
	var avail: float = maxf(btn_size.x, vp.x - STATUS_PANEL_WIDTH - MARGIN * 2.0)
	var cols: int = clampi(int(floorf((avail + GAP) / (btn_size.x + GAP))), 1, 4)
	var grid_w: float = float(cols) * btn_size.x + float(cols - 1) * GAP
	var x0: float = MARGIN if not left_handed else vp.x - MARGIN - grid_w
	var y0: float = MARGIN
	var sorted_idx: Array[int] = _sorted_indices()
	for slot in range(sorted_idx.size()):
		var btn: Button = _buttons[sorted_idx[slot]]
		if btn == null or not is_instance_valid(btn):
			continue
		var row: int = int(slot / cols)
		var col: int = slot % cols
		var col_visual: int = col if not left_handed else (cols - 1 - col)
		btn.size = btn_size
		btn.custom_minimum_size = btn_size
		btn.position = Vector2(roundf(x0 + float(col_visual) * (btn_size.x + GAP)), roundf(y0 + float(row) * (btn_size.y + GAP)))


func _sorted_indices() -> Array[int]:
	var idx: Array[int] = []
	for i in range(_buttons.size()):
		idx.append(i)
	for i in range(idx.size()):
		for j in range(i + 1, idx.size()):
			if _order[idx[j]] < _order[idx[i]]:
				var tmp: int = idx[i]
				idx[i] = idx[j]
				idx[j] = tmp
	return idx
