extends Control
## UI Cài đặt hiệu năng Android: bộ đếm FPS và 3 mức đồ họa (Thấp / Vừa / Cao).

signal replay_tutorial_requested

const SAVE_PATH: String = "user://settings.cfg"
const SAVE_VERSION: int = 1
const FPS_LOG_PATH: String = "user://fps_debug.log"
const FPS_LOG_INTERVAL: float = 10.0

enum Quality { LOW = 0, MEDIUM = 1, HIGH = 2 }

var _quality: int = Quality.HIGH
var _show_fps: bool = false
var _fps_accum: float = 0.0
var _fps_log_accum: float = 0.0
var _fps_samples: Array[float] = []
var _target_root: Node = null
var _audio_api: Node = null
var _music_volume: float = 1.0
var _sfx_volume: float = 1.0
var _vbox: VBoxContainer
var _music_slider: HSlider
var _sfx_slider: HSlider
var _music_val_label: Label
var _sfx_val_label: Label

var _btn_toggle: Button
var _fps_label: Label
var _panel: PanelContainer
var _btn_fps: Button
var _quality_btns: Array[Button] = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	_load_settings()
	_refresh_ui()
	call_deferred("apply_quality")


func set_target_root(root_node: Node) -> void:
	_target_root = root_node
	apply_quality()


func _process(delta: float) -> void:
	if not _show_fps or _fps_label == null:
		return
	var fps_val: float = float(Engine.get_frames_per_second())
	_fps_accum += delta
	_fps_log_accum += delta
	if _fps_accum >= 0.25:
		_fps_accum = 0.0
		_fps_label.text = "FPS: %d" % int(fps_val)
		record_fps_sample(fps_val)
	if _fps_log_accum >= FPS_LOG_INTERVAL:
		_fps_log_accum = 0.0
		flush_fps_log()


func record_fps_sample(fps_val: float) -> void:
	_fps_samples.append(fps_val)


func flush_fps_log(log_path: String = FPS_LOG_PATH) -> Dictionary:
	if _fps_samples.is_empty():
		return {}
	var sorted: Array[float] = _fps_samples.duplicate()
	sorted.sort()
	var sum_val: float = 0.0
	for v in sorted:
		sum_val += v
	var avg_fps: float = sum_val / float(sorted.size())
	var low_count: int = maxi(1, int(ceilf(float(sorted.size()) * 0.01)))
	var low_sum: float = 0.0
	for i in range(low_count):
		low_sum += sorted[i]
	var min_1pct: float = low_sum / float(low_count)
	var line: String = "[quality=%d] avg_fps=%.1f min_1pct=%.1f samples=%d" % [_quality, avg_fps, min_1pct, sorted.size()]
	var existing: String = ""
	if FileAccess.file_exists(log_path):
		var rf := FileAccess.open(log_path, FileAccess.READ)
		if rf != null:
			existing = rf.get_as_text()
			rf.close()
	var wf := FileAccess.open(log_path, FileAccess.WRITE)
	if wf != null:
		wf.store_string(existing + line + "\n")
		wf.close()
	_fps_samples.clear()
	return {"avg_fps": avg_fps, "min_1pct": min_1pct, "line": line}


func _build_ui() -> void:
	_btn_toggle = Button.new()
	_btn_toggle.name = "BtnToggleSettings"
	_btn_toggle.text = "Cài Đặt"
	_btn_toggle.position = Vector2(280.0, 12.0)
	_btn_toggle.custom_minimum_size = Vector2(92.0, 38.0)
	_btn_toggle.pressed.connect(_on_toggle_panel)
	add_child(_btn_toggle)

	_fps_label = Label.new()
	_fps_label.position = Vector2(382.0, 18.0)
	_fps_label.add_theme_font_size_override("font_size", 16)
	_fps_label.add_theme_color_override("font_color", Color(0.95, 0.95, 0.45))
	_fps_label.visible = false
	add_child(_fps_label)

	_panel = PanelContainer.new()
	_panel.position = Vector2(280.0, 56.0)
	_panel.custom_minimum_size = Vector2(260.0, 0.0)
	_panel.visible = false
	add_child(_panel)

	_vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	_panel.add_child(_vbox)

	var title := Label.new()
	title.text = "Cài Đặt"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_vbox.add_child(title)

	# Graphics quality section
	var q_label := Label.new()
	q_label.text = "Mức đồ họa:"
	_vbox.add_child(q_label)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 6)
	_vbox.add_child(hbox)

	var names: Array[String] = ["Thấp", "Vừa", "Cao"]
	for i in range(3):
		var b := Button.new()
		b.text = names[i]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var q_idx: int = i
		b.pressed.connect(func(): _set_quality(q_idx))
		hbox.add_child(b)
		_quality_btns.append(b)

	# Audio volume section
	var audio_label := Label.new()
	audio_label.text = "Âm thanh:"
	_vbox.add_child(audio_label)

	var music_hbox := HBoxContainer.new()
	music_hbox.add_theme_constant_override("separation", 6)
	_vbox.add_child(music_hbox)

	var music_label := Label.new()
	music_label.text = "Nhạc: "
	music_label.custom_minimum_size = Vector2(40.0, 0.0)
	music_hbox.add_child(music_label)

	_music_slider = HSlider.new()
	_music_slider.min_value = 0.0
	_music_slider.max_value = 1.0
	_music_slider.value = 1.0
	_music_slider.custom_minimum_size = Vector2(150.0, 30.0)
	_music_slider.value_changed.connect(_on_music_volume_changed)
	music_hbox.add_child(_music_slider)

	_music_val_label = Label.new()
	_music_val_label.text = "100%"
	_music_val_label.custom_minimum_size = Vector2(40.0, 0.0)
	music_hbox.add_child(_music_val_label)

	var sfx_hbox := HBoxContainer.new()
	sfx_hbox.add_theme_constant_override("separation", 6)
	_vbox.add_child(sfx_hbox)

	var sfx_label := Label.new()
	sfx_label.text = "Hiệu ứng: "
	sfx_label.custom_minimum_size = Vector2(40.0, 0.0)
	sfx_hbox.add_child(sfx_label)

	_sfx_slider = HSlider.new()
	_sfx_slider.min_value = 0.0
	_sfx_slider.max_value = 1.0
	_sfx_slider.value = 1.0
	_sfx_slider.custom_minimum_size = Vector2(150.0, 30.0)
	_sfx_slider.value_changed.connect(_on_sfx_volume_changed)
	sfx_hbox.add_child(_sfx_slider)

	_sfx_val_label = Label.new()
	_sfx_val_label.text = "100%"
	_sfx_val_label.custom_minimum_size = Vector2(40.0, 0.0)
	sfx_hbox.add_child(_sfx_val_label)


	_btn_fps = Button.new()
	_btn_fps.pressed.connect(_on_toggle_fps)
	_vbox.add_child(_btn_fps)

	var btn_replay := Button.new()
	btn_replay.name = "BtnReplayTutorial"
	btn_replay.text = "Xem lại hướng dẫn"
	btn_replay.pressed.connect(func() -> void:
		if _panel != null:
			_panel.visible = false
		replay_tutorial_requested.emit()
	)
	_vbox.add_child(btn_replay)


func _on_toggle_panel() -> void:
	if _panel != null:
		_panel.visible = not _panel.visible


func _on_toggle_fps() -> void:
	_show_fps = not _show_fps
	_save_settings()
	_refresh_ui()


func _set_quality(q: int) -> void:
	_quality = clampi(q, Quality.LOW, Quality.HIGH)
	_save_settings()
	_refresh_ui()
	apply_quality()


func _refresh_ui() -> void:
	if _fps_label != null:
		_fps_label.visible = _show_fps
		if _show_fps:
			_fps_label.text = "FPS: %d" % int(Engine.get_frames_per_second())
	if _btn_fps != null:
		_btn_fps.text = "Hiện FPS: %s" % ("Bật" if _show_fps else "Tắt")
	for i in range(_quality_btns.size()):
		_quality_btns[i].disabled = (i == _quality)


func apply_quality() -> void:
	var root_node: Node = _target_root if _target_root != null else get_tree().current_scene
	if root_node == null:
		return
	for node in root_node.find_children("*", "", true, false):
		if node is DirectionalLight3D:
			var light := node as DirectionalLight3D
			light.shadow_enabled = (_quality != Quality.LOW)
			if _quality == Quality.MEDIUM:
				light.directional_shadow_max_distance = 35.0
			elif _quality == Quality.HIGH:
				light.directional_shadow_max_distance = 70.0
		elif node is WorldEnvironment:
			var env := (node as WorldEnvironment).environment
			if env != null:
				env.fog_enabled = (_quality != Quality.LOW)
				if _quality == Quality.MEDIUM:
					env.fog_density = 0.0018
				elif _quality == Quality.HIGH:
					env.fog_density = 0.0035
		elif node is MeshInstance3D and node.name.begins_with("MistLayer_"):
			var idx: int = int(node.name.trim_prefix("MistLayer_"))
			if _quality == Quality.LOW:
				(node as MeshInstance3D).visible = false
			elif _quality == Quality.MEDIUM:
				(node as MeshInstance3D).visible = (idx % 2 == 0)
			else:
				(node as MeshInstance3D).visible = true
		elif node is MultiMeshInstance3D:
			var mm_node := node as MultiMeshInstance3D
			if mm_node.multimesh != null:
				var total: int = mm_node.multimesh.instance_count
				if _quality == Quality.LOW:
					mm_node.multimesh.visible_instance_count = maxi(1, int(total * 0.35))
				elif _quality == Quality.MEDIUM:
					mm_node.multimesh.visible_instance_count = maxi(1, int(total * 0.65))
				else:
					mm_node.multimesh.visible_instance_count = -1
		elif node.has_method("set_low_quality_mode"):
			node.call("set_low_quality_mode", _quality == Quality.LOW)


func set_audio_api(api: Node) -> void:
    _audio_api = api
    if is_instance_valid(_audio_api):
        _audio_api.call("set_music_volume", _music_volume)
        _audio_api.call("set_sfx_volume", _sfx_volume)


func _on_music_volume_changed(value: float) -> void:
    _music_volume = clampf(value, 0.0, 1.0)
    if _music_val_label != null:
        _music_val_label.text = "%d%%" % int(_music_volume * 100.0)
    if is_instance_valid(_audio_api):
        _audio_api.call("set_music_volume", _music_volume)
    _save_settings()


func _on_sfx_volume_changed(value: float) -> void:
    _sfx_volume = clampf(value, 0.0, 1.0)
    if _sfx_val_label != null:
        _sfx_val_label.text = "%d%%" % int(_sfx_volume * 100.0)
    if is_instance_valid(_audio_api):
        _audio_api.call("set_sfx_volume", _sfx_volume)
    _save_settings()


func _save_settings() -> void:
    var cfg := ConfigFile.new()
    cfg.load(SAVE_PATH)
    cfg.set_value("meta", "version", SAVE_VERSION)
    cfg.set_value("graphics", "quality", _quality)
    cfg.set_value("graphics", "show_fps", _show_fps)
    cfg.set_value("audio", "music_volume", _music_volume)
    cfg.set_value("audio", "sfx_volume", _sfx_volume)
    cfg.save(SAVE_PATH)


func _load_settings() -> void:
    var cfg := ConfigFile.new()
    if cfg.load(SAVE_PATH) != OK:
        return
    if int(cfg.get_value("meta", "version", 0)) != SAVE_VERSION:
        return
    _quality = clampi(int(cfg.get_value("graphics", "quality", Quality.HIGH)), Quality.LOW, Quality.HIGH)
    _show_fps = bool(cfg.get_value("graphics", "show_fps", false))
    _music_volume = clampf(float(cfg.get_value("audio", "music_volume", 1.0)), 0.0, 1.0)
    _sfx_volume = clampf(float(cfg.get_value("audio", "sfx_volume", 1.0)), 0.0, 1.0)
    if _music_slider != null:
        _music_slider.set_value_no_signal(_music_volume)
    if _sfx_slider != null:
        _sfx_slider.set_value_no_signal(_sfx_volume)
    if _music_val_label != null:
        _music_val_label.text = "%d%%" % int(_music_volume * 100.0)
    if _sfx_val_label != null:
        _sfx_val_label.text = "%d%%" % int(_sfx_volume * 100.0)
