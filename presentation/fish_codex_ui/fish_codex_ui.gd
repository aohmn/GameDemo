extends Control
## UI Ngư Phổ (Sách tra cứu cá): hiển thị loài đã bắt, ẩn loài chưa gặp, lưu kỷ lục khối lượng.

const FISHING_EVENTS: Script = preload("res://core/contracts/fishing_events.gd")
const SAVE_PATH: String = "user://fish_codex.cfg"
const SAVE_VERSION: int = 1

const FISH_PATHS: Array[String] = [
	"res://modules/fishing/data/resources/fish_ca_com.tres",
	"res://modules/fishing/data/resources/fish_ca_doi.tres",
	"res://modules/fishing/data/resources/fish_ca_den_long.tres",
	"res://modules/fishing/data/resources/fish_ca_chem.tres",
	"res://modules/fishing/data/resources/fish_ca_mu.tres",
	"res://modules/fishing/data/resources/fish_ca_thu.tres",
	"res://modules/fishing/data/resources/fish_ca_ngu_dai_duong.tres",
	"res://modules/fishing/data/resources/fish_ca_ro_dong.tres",
	"res://modules/fishing/data/resources/fish_ca_bong_suoi.tres",
	"res://modules/fishing/data/resources/fish_ca_chep_linh.tres",
	"res://modules/fishing/data/resources/fish_ca_nguyet_anh.tres",
	"res://modules/fishing/data/resources/fish_ca_loc_linh.tres",
	"res://modules/fishing/data/resources/fish_ca_tram_ngoc.tres",
]

var _records: Dictionary = {} # fish_id -> { "count": int, "max_weight_g": int }
var _specs: Array[Resource] = []
var _is_open: bool = false
var _save_path: String = SAVE_PATH
var _toggle_btn: Button
var _panel: PanelContainer
var _summary_label: Label
var _list_vbox: VBoxContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_load_fish_specs()
	load_from_disk()
	_build_ui()
	_subscribe_events()
	_refresh_view()


func set_save_path(path: String) -> void:
	_save_path = path


func toggle_open() -> void:
	set_open(not _is_open)


func set_open(open: bool) -> void:
	_is_open = open
	if _panel != null:
		_panel.visible = _is_open
	if _toggle_btn != null:
		_toggle_btn.text = "Đóng Ngư Phổ" if _is_open else "Ngư Phổ"
	if _is_open:
		_refresh_view()


func record_catch(fish_id: String, weight_g: int) -> void:
	if fish_id.is_empty():
		return
	var entry: Dictionary = _records.get(fish_id, {"count": 0, "max_weight_g": 0}) as Dictionary
	entry["count"] = int(entry.get("count", 0)) + 1
	entry["max_weight_g"] = maxi(int(entry.get("max_weight_g", 0)), weight_g)
	_records[fish_id] = entry
	save_to_disk(_save_path)
	if _is_open:
		_refresh_view()


func is_unlocked(fish_id: String) -> bool:
	return _records.has(fish_id)


func get_record(fish_id: String) -> Dictionary:
	return (_records.get(fish_id, {}) as Dictionary).duplicate()


func save_to_disk(custom_path: String = "") -> bool:
	var p: String = _save_path if custom_path.is_empty() else custom_path
	var cfg := ConfigFile.new()
	cfg.set_value("meta", "version", SAVE_VERSION)
	cfg.set_value("codex", "records", _records)
	return cfg.save(p) == OK


func load_from_disk(custom_path: String = "") -> bool:
	var p: String = _save_path if custom_path.is_empty() else custom_path
	var cfg := ConfigFile.new()
	if cfg.load(p) != OK:
		return false
	if int(cfg.get_value("meta", "version", 0)) != SAVE_VERSION:
		return false
	var loaded = cfg.get_value("codex", "records", {})
	if loaded is Dictionary:
		_records = (loaded as Dictionary).duplicate(true)
	return true


func _load_fish_specs() -> void:
	_specs.clear()
	for p in FISH_PATHS:
		if ResourceLoader.exists(p):
			var res: Resource = load(p)
			if res != null:
				_specs.append(res)


func _build_ui() -> void:
	_toggle_btn = Button.new()
	_toggle_btn.name = "BtnToggleCodex"
	_toggle_btn.text = "Ngư Phổ"
	_toggle_btn.custom_minimum_size = Vector2(96.0, 34.0)
	_toggle_btn.offset_left = 120.0
	_toggle_btn.offset_top = 96.0
	_toggle_btn.pressed.connect(toggle_open)
	add_child(_toggle_btn)

	_panel = PanelContainer.new()
	_panel.name = "CodexPanel"
	_panel.visible = false
	_panel.anchor_left = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_top = 0.5
	_panel.anchor_bottom = 0.5
	_panel.offset_left = -260.0
	_panel.offset_right = 260.0
	_panel.offset_top = -170.0
	_panel.offset_bottom = 170.0

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.10, 0.14, 0.95)
	style.border_color = Color(0.45, 0.78, 0.90, 0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(10)
	_panel.add_theme_stylebox_override("panel", style)
	add_child(_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	_panel.add_child(vbox)

	var header := HBoxContainer.new()
	vbox.add_child(header)
	_summary_label = Label.new()
	_summary_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_summary_label)

	var close_btn := Button.new()
	close_btn.text = "Đóng"
	close_btn.pressed.connect(func() -> void: set_open(false))
	header.add_child(close_btn)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	_list_vbox = VBoxContainer.new()
	_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_vbox.add_theme_constant_override("separation", 4)
	scroll.add_child(_list_vbox)


func _refresh_view() -> void:
	if _list_vbox == null:
		return
	for c in _list_vbox.get_children():
		c.queue_free()
	var unlocked_cnt: int = 0
	for spec in _specs:
		var fid: String = str(spec.get("id"))
		var hab: String = "Hồ" if str(spec.get("habitat_water_type")) == "ho" else "Biển"
		var lbl := Label.new()
		lbl.add_theme_font_size_override("font_size", 13)
		if is_unlocked(fid):
			unlocked_cnt += 1
			var rec: Dictionary = get_record(fid)
			lbl.text = "• %s [%s] — Kỷ lục: %d g (Bắt %d lần)" % [
				str(spec.get("display_name")), hab, int(rec.get("max_weight_g", 0)), int(rec.get("count", 0))
			]
		else:
			lbl.text = "• ??? (Chưa gặp) [%s]" % hab
			lbl.add_theme_color_override("font_color", Color(0.55, 0.62, 0.68))
		_list_vbox.add_child(lbl)
	if _summary_label != null:
		_summary_label.text = "NGƯ PHỔ (%d/%d loài)" % [unlocked_cnt, _specs.size()]


func _subscribe_events() -> void:
	if not is_inside_tree():
		return
	var eb: Node = get_node_or_null("/root/EventBus")
	if eb != null and eb.has_method("subscribe"):
		eb.call("subscribe", FISHING_EVENTS.FISH_CAUGHT, Callable(self, "_on_fish_caught"))


func _on_fish_caught(payload: Dictionary) -> void:
	record_catch(str(payload.get("fish_id", "")), int(payload.get("weight_g", 0)))
