extends RefCounted
## Tiện ích bố cục cảm ứng: đọc tuỳ chọn, cỡ nút tối thiểu 44 px, đặt theo góc,
## gắn nút mở bảng vào thanh menu dùng chung của HUD.

const PREFS_SCRIPT: Script = preload("res://presentation/touch/touch_prefs.gd")
const MENU_BAR_SCRIPT: Script = preload("res://presentation/touch/menu_bar.gd")


static func read_prefs() -> RefCounted:
	var p: RefCounted = PREFS_SCRIPT.new() as RefCounted
	p.call("load_from_disk")
	return p


static func is_left_handed() -> bool:
	return bool(read_prefs().get("left_handed"))


static func touch_size(base: Vector2) -> Vector2:
	var sz: Vector2 = read_prefs().call("touch_size", base)
	return sz


## Đặt control vào một góc màn hình (toạ độ canvas), cách mép `margin` px.
static func place_corner(ctrl: Control, at_right: bool, at_bottom: bool, margin: float) -> void:
	if ctrl == null:
		return
	var vp: Vector2 = ctrl.get_viewport_rect().size
	var sz: Vector2 = ctrl.size
	if sz.x <= 0.0 or sz.y <= 0.0:
		sz = ctrl.custom_minimum_size
	ctrl.size = sz
	var x: float = vp.x - margin - sz.x if at_right else margin
	var y: float = vp.y - margin - sz.y if at_bottom else margin
	ctrl.position = Vector2(roundf(x), roundf(y))


## Gắn nút mở bảng vào thanh menu chung (tạo nếu chưa có) và xếp theo thứ tự.
static func attach_menu_button(btn: Button, order_index: int) -> void:
	if btn == null:
		return
	var ui_root: Control = btn.get_parent() as Control
	if ui_root == null:
		return
	var bar: Control = _shared_bar(ui_root)
	if bar == null:
		return
	bar.call("add_button", btn, order_index)


## Báo thanh menu ẩn đi khi bảng này mở để không chồng nút.
static func register_menu_panel(ui_root: Control, panel: Control) -> void:
	if ui_root == null or panel == null:
		return
	var bar: Control = _shared_bar(ui_root)
	if bar != null:
		bar.call("watch_panel", panel)


static func _shared_bar(node: Node) -> Control:
	var host: Node = node.get_parent()
	if host == null:
		return null
	var bar: Control = host.get_node_or_null("TouchMenuBar") as Control
	if bar == null:
		bar = MENU_BAR_SCRIPT.new() as Control
		bar.name = "TouchMenuBar"
		host.add_child(bar)
	return bar
