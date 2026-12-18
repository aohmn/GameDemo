extends Control
## Loads GameRoot asynchronously and shows the real ResourceLoader progress.

const GAME_SCENE_PATH := "res://app/game_root.tscn"
const BACKGROUND_TEXTURE: Texture2D = preload("res://module/ui/loading/loading_background.png")
const MINIMUM_DISPLAY_SECONDS := 0.65
const SAFE_AREA_MARGIN := 16.0
const PANEL_MAX_WIDTH := 520.0

var _background: TextureRect
var _panel: PanelContainer
var _progress: ProgressBar
var _status: Label
var _retry_button: Button
var _elapsed := 0.0
var _loading_started := false
var _finished := false


func _ready() -> void:
	_build_screen()
	get_viewport().size_changed.connect(_layout_screen)
	DisplayServer.orientation_changed.connect(_on_orientation_changed)
	_layout_screen()
	_start_loading()


func _process(delta: float) -> void:
	_elapsed += delta
	if not _loading_started or _finished:
		return
	var progress_values: Array = []
	var load_status := ResourceLoader.load_threaded_get_status(GAME_SCENE_PATH, progress_values)
	if not progress_values.is_empty():
		_progress.value = clampf(float(progress_values[0]) * 100.0, 0.0, 100.0)
	match load_status:
		ResourceLoader.THREAD_LOAD_LOADED:
			_progress.value = 100.0
			_status.text = "Bến đò đã sẵn sàng."
			if _elapsed >= MINIMUM_DISPLAY_SECONDS:
				_finish_loading()
		ResourceLoader.THREAD_LOAD_FAILED, ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			_show_error("Không tải được map. Hãy thử lại.")


func _build_screen() -> void:
	_background = TextureRect.new()
	_background.name = "LoadingArtwork"
	_background.texture = BACKGROUND_TEXTURE
	_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_background)
	_background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_panel = PanelContainer.new()
	_panel.name = "LoadingPanel"
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.07, 0.18, 0.19, 0.92)
	panel_style.border_color = Color(0.80, 0.68, 0.42)
	panel_style.set_border_width_all(2)
	panel_style.set_content_margin_all(14.0)
	_panel.add_theme_stylebox_override("panel", panel_style)
	add_child(_panel)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 6)
	_panel.add_child(content)

	var badge := Label.new()
	badge.text = "ĐỊA ĐIỂM 01"
	badge.add_theme_color_override("font_color", Color(0.83, 0.75, 0.52))
	badge.add_theme_font_size_override("font_size", 14)
	content.add_child(badge)

	var title := Label.new()
	title.text = "BẾN ĐÒ CÂY GẠO"
	title.add_theme_color_override("font_color", Color(1.0, 0.92, 0.72))
	title.add_theme_font_size_override("font_size", 26)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Một sớm yên bình bên dòng sông quê."
	subtitle.add_theme_color_override("font_color", Color(0.76, 0.82, 0.70))
	subtitle.add_theme_font_size_override("font_size", 16)
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(subtitle)

	_status = Label.new()
	_status.text = "Đang chuẩn bị bến câu…"
	_status.add_theme_color_override("font_color", Color(0.96, 0.88, 0.66))
	_status.add_theme_font_size_override("font_size", 15)
	content.add_child(_status)

	_progress = ProgressBar.new()
	_progress.min_value = 0.0
	_progress.max_value = 100.0
	_progress.value = 0.0
	_progress.show_percentage = true
	_progress.custom_minimum_size = Vector2(0.0, 21.0)
	content.add_child(_progress)

	var tip := Label.new()
	tip.text = "Mẹo: Khi phao chìm, chạm nút kéo cần."
	tip.add_theme_color_override("font_color", Color(0.74, 0.82, 0.72))
	tip.add_theme_font_size_override("font_size", 14)
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(tip)

	_retry_button = Button.new()
	_retry_button.text = "THỬ TẢI LẠI"
	_retry_button.focus_mode = Control.FOCUS_NONE
	_retry_button.custom_minimum_size = Vector2(64.0, 64.0)
	_retry_button.visible = false
	_retry_button.pressed.connect(_retry_loading)
	content.add_child(_retry_button)


func _on_orientation_changed(_orientation: int) -> void:
	_layout_screen()


func _layout_screen() -> void:
	if _panel == null:
		return
	var viewport_rect := get_viewport().get_visible_rect()
	_background.position = viewport_rect.position
	_background.size = viewport_rect.size
	var safe_rect := _get_safe_viewport_rect(viewport_rect)
	var content_rect := safe_rect.grow(-SAFE_AREA_MARGIN).intersection(viewport_rect)
	if content_rect.size.x <= 0.0 or content_rect.size.y <= 0.0:
		content_rect = safe_rect

	var panel_width := minf(PANEL_MAX_WIDTH, content_rect.size.x)
	var panel_height := minf(maxf(_panel.get_combined_minimum_size().y, 220.0), content_rect.size.y)
	_panel.size = Vector2(panel_width, panel_height)
	_panel.position = Vector2(content_rect.position.x, content_rect.end.y - panel_height)


func _get_safe_viewport_rect(viewport_rect: Rect2) -> Rect2:
	var window_size_px := DisplayServer.window_get_size()
	if window_size_px.x <= 0 or window_size_px.y <= 0:
		return viewport_rect
	var window_rect := Rect2i(DisplayServer.window_get_position(), window_size_px)
	var safe_screen_rect := DisplayServer.get_display_safe_area()
	var safe_window_rect := safe_screen_rect.intersection(window_rect)
	if safe_window_rect.size.x <= 0 or safe_window_rect.size.y <= 0:
		return viewport_rect

	var viewport_scale := viewport_rect.size / Vector2(window_size_px)
	var safe_position := viewport_rect.position + Vector2(safe_window_rect.position - window_rect.position) * viewport_scale
	var safe_size := Vector2(safe_window_rect.size) * viewport_scale
	var safe_viewport_rect := Rect2(safe_position, safe_size).intersection(viewport_rect)
	if safe_viewport_rect.size.x <= 0.0 or safe_viewport_rect.size.y <= 0.0:
		return viewport_rect
	return safe_viewport_rect


func _start_loading() -> void:
	_elapsed = 0.0
	_finished = false
	_retry_button.visible = false
	_status.text = "Đang chuẩn bị bến câu…"
	_progress.value = 0.0
	var error := ResourceLoader.load_threaded_request(GAME_SCENE_PATH)
	if error != OK:
		_show_error("Không thể bắt đầu tải map (%s)." % error)
		return
	_loading_started = true


func _retry_loading() -> void:
	_loading_started = false
	_start_loading()


func _show_error(message: String) -> void:
	_loading_started = false
	_status.text = message
	_retry_button.visible = true
	_layout_screen()


func _finish_loading() -> void:
	_finished = true
	_loading_started = false
	var packed_scene := ResourceLoader.load_threaded_get(GAME_SCENE_PATH) as PackedScene
	if packed_scene == null:
		_show_error("Map chưa sẵn sàng. Hãy thử tải lại.")
		return
	get_tree().change_scene_to_packed(packed_scene)
