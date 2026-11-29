extends Control
## Cụm nút hành động câu cá (Thả Cần / GIẬT CẦN!). Một nút hiện tại một thời điểm,
## đổi bên theo tay thuận, phóng theo cỡ nút trong Cài Đặt.

signal cast_pressed
signal strike_pressed

const LAYOUT: Script = preload("res://presentation/touch/touch_layout.gd")
const PREFS: Script = preload("res://presentation/touch/touch_prefs.gd")
const THEME_UTIL: Script = preload("res://presentation/fishing_ui/fishing_ui_theme.gd")
const BASE_SIZE: Vector2 = Vector2(150.0, 52.0)
const MARGIN: float = 16.0

var _btn_cast: Button
var _btn_strike: Button


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_btn_cast = _make("Thả Cần", Color(0.12, 0.45, 0.40))
	_btn_strike = _make("GIẬT CẦN!", Color(0.85, 0.28, 0.18))
	_btn_cast.pressed.connect(func() -> void: cast_pressed.emit())
	_btn_strike.pressed.connect(func() -> void: strike_pressed.emit())
	_btn_cast.visible = false
	_btn_strike.visible = false
	_subscribe()
	_relayout()


func cast_button() -> Button:
	return _btn_cast


func strike_button() -> Button:
	return _btn_strike


## mode: "cast" (chờ thả), "strike" (cá cắn), "none" (ẩn hết).
func set_mode(mode: String) -> void:
	if _btn_cast == null:
		return
	_btn_cast.visible = mode == "cast"
	_btn_strike.visible = mode == "strike"


func set_cast_enabled(enabled: bool, label: String) -> void:
	if _btn_cast == null:
		return
	_btn_cast.disabled = not enabled
	_btn_cast.text = label


func _make(txt: String, col: Color) -> Button:
	var btn: Button = THEME_UTIL.make_btn(txt, BASE_SIZE, Vector2.ZERO, col)
	add_child(btn)
	return btn


func _subscribe() -> void:
	var bus: Node = get_node_or_null("/root/EventBus")
	if bus != null and bus.has_method("subscribe"):
		bus.call("subscribe", PREFS.EVENT_CHANGED, Callable(self, "_on_prefs_changed"))


func _on_prefs_changed(_payload: Dictionary) -> void:
	_relayout()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_relayout()


func _relayout() -> void:
	var prefs: RefCounted = PREFS.new() as RefCounted
	prefs.call("load_from_disk")
	var sz: Vector2 = prefs.call("touch_size", BASE_SIZE)
	var font_size: int = int(roundf(14.0 * float(prefs.call("scale_factor"))))
	custom_minimum_size = sz
	size = sz
	for b in [_btn_cast, _btn_strike]:
		if b == null:
			continue
		b.size = sz
		b.custom_minimum_size = sz
		b.position = Vector2.ZERO
		b.add_theme_font_size_override("font_size", font_size)
	LAYOUT.place_corner(self, not bool(prefs.get("left_handed")), true, MARGIN)
