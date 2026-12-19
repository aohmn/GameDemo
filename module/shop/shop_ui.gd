extends Control
## Giao diện cửa hàng: hiển thị cần câu và mồi câu thân thiện với cảm ứng mobile.

signal close_requested
signal buy_requested(item_id: String)

const ITEM_ROW_SCRIPT: Script = preload("res://module/shop/shop_item_row.gd")
const CATEGORIES := [
	{"id": "rod", "title": "CẦN CÂU"},
	{"id": "bait", "title": "MỒI CÂU"},
]
const PANEL_MAX_SIZE := Vector2(620.0, 420.0)
const EDGE_MARGIN := 16.0

@onready var _panel: PanelContainer = %Panel
@onready var _items_box: VBoxContainer = %ItemsBox
@onready var _gold_label: Label = %GoldLabel
@onready var _status_label: Label = %StatusLabel
@onready var _close_btn: Button = %CloseButton


func _ready() -> void:
	_close_btn.pressed.connect(func() -> void: close_requested.emit())
	_close_btn.add_theme_stylebox_override("normal", _close_style(Color(0.16, 0.35, 0.31)))
	_close_btn.add_theme_stylebox_override("hover", _close_style(Color(0.20, 0.43, 0.37)))
	_close_btn.add_theme_stylebox_override("pressed", _close_style(Color(0.11, 0.27, 0.25)))
	get_viewport().size_changed.connect(_layout)
	_layout()


func _layout() -> void:
	var safe_rect := _get_safe_viewport_rect(get_viewport_rect())
	var content_rect := safe_rect.grow(-EDGE_MARGIN)
	if content_rect.size.x <= 0.0 or content_rect.size.y <= 0.0:
		content_rect = safe_rect
	var panel_size := Vector2(
		minf(PANEL_MAX_SIZE.x, content_rect.size.x),
		minf(PANEL_MAX_SIZE.y, content_rect.size.y)
	)
	_panel.size = panel_size
	_panel.position = content_rect.position + (content_rect.size - panel_size) * 0.5


func _get_safe_viewport_rect(viewport_rect: Rect2) -> Rect2:
	var window_size := DisplayServer.window_get_size()
	if window_size.x <= 0 or window_size.y <= 0:
		return viewport_rect
	var window_rect := Rect2i(DisplayServer.window_get_position(), window_size)
	var safe_window_rect := DisplayServer.get_display_safe_area().intersection(window_rect)
	if safe_window_rect.size.x <= 0 or safe_window_rect.size.y <= 0:
		return viewport_rect
	var viewport_scale := viewport_rect.size / Vector2(window_size)
	var safe_position := viewport_rect.position + Vector2(safe_window_rect.position - window_rect.position) * viewport_scale
	var safe_rect := Rect2(safe_position, Vector2(safe_window_rect.size) * viewport_scale).intersection(viewport_rect)
	if safe_rect.size.x <= 0.0 or safe_rect.size.y <= 0.0:
		return viewport_rect
	return safe_rect


func render_catalog(items: Array[Dictionary], gold: int, owned: Dictionary = {}) -> void:
	_gold_label.text = "Túi: %d xu" % gold
	for child in _items_box.get_children():
		_items_box.remove_child(child)
		child.queue_free()

	var has_item := false
	for category_value in CATEGORIES:
		var category: Dictionary = category_value
		var group := _filter_category(items, str(category["id"]))
		if group.is_empty():
			continue
		has_item = true
		_items_box.add_child(_make_heading(str(category["title"])))
		for item in group:
			var item_id: String = str(item.get("id", ""))
			var owned_count: int = int(owned.get(item_id, 0))
			_items_box.add_child(ITEM_ROW_SCRIPT.build(item, owned_count, _on_buy_pressed))
	if not has_item:
		_items_box.add_child(_make_heading("Cửa hàng chưa có dụng cụ nào."))


func set_status(message: String) -> void:
	_status_label.text = message


func _on_buy_pressed(item_id: String) -> void:
	buy_requested.emit(item_id)


func _filter_category(items: Array[Dictionary], category: String) -> Array[Dictionary]:
	var filtered: Array[Dictionary] = []
	for item in items:
		if str(item.get("category", "")) == category:
			filtered.append(item)
	return filtered


func _close_style(background: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = Color(0.88, 0.72, 0.43)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(8.0)
	return style


func _make_heading(title_text: String) -> Label:
	var label := Label.new()
	label.text = title_text
	label.add_theme_font_size_override("font_size", 15)
	label.add_theme_color_override("font_color", Color(0.42, 0.28, 0.16))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label
