extends RefCounted
## Tuỳ chọn cảm ứng dùng chung: thuận tay trái, cỡ nút, rung.
## Lưu ở mục [touch] trong user://settings.cfg, không ghi đè mục [graphics].

const SAVE_PATH: String = "user://settings.cfg"
const SECTION: String = "touch"
const EVENT_CHANGED: String = "touch_prefs_changed"
const MIN_TOUCH: float = 44.0
const SCALES: Array[float] = [1.0, 1.2, 1.4]

var left_handed: bool = false
var scale_index: int = 0
var vibrate: bool = true


func load_from_disk(path: String = SAVE_PATH) -> void:
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return
	left_handed = bool(cfg.get_value(SECTION, "left_handed", false))
	scale_index = clampi(int(cfg.get_value(SECTION, "scale_index", 0)), 0, SCALES.size() - 1)
	vibrate = bool(cfg.get_value(SECTION, "vibrate", true))


func save_to_disk(path: String = SAVE_PATH) -> bool:
	var cfg := ConfigFile.new()
	var _loaded: int = cfg.load(path)
	cfg.set_value(SECTION, "left_handed", left_handed)
	cfg.set_value(SECTION, "scale_index", scale_index)
	cfg.set_value(SECTION, "vibrate", vibrate)
	return cfg.save(path) == OK


func scale_factor() -> float:
	return SCALES[clampi(scale_index, 0, SCALES.size() - 1)]


## Kích thước chạm: nhân cỡ nút nhưng không bao giờ nhỏ hơn 44 px mỗi chiều.
func touch_size(base: Vector2) -> Vector2:
	var s: float = scale_factor()
	return Vector2(maxf(MIN_TOUCH, base.x * s), maxf(MIN_TOUCH, base.y * s))


func notify_changed() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return
	var bus: Node = tree.root.get_node_or_null("EventBus")
	if bus != null and bus.has_method("emit_event"):
		bus.call("emit_event", EVENT_CHANGED, {"left_handed": left_handed, "scale_index": scale_index})
