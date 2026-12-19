extends RefCounted
## Dựng một dòng mặt hàng trong cửa hàng; không giữ trạng thái.

static var _texture_cache: Dictionary = {}

static func build(item: Dictionary, owned_count: int, on_buy: Callable) -> PanelContainer:
	var item_id: String = str(item.get("id", ""))
	var category: String = str(item.get("category", ""))
	var is_owned_rod: bool = category == "rod" and owned_count > 0

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _row_style())
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	panel.add_child(row)

	var icon := _make_icon(item)
	if icon != null:
		row.add_child(icon)

	var info := Label.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.text = "%s · %s\n%s%s" % [
		str(item.get("display_name", "")),
		_price_text(int(item.get("price", 0))),
		_trait_text(item, category),
		_owned_text(category, owned_count),
	]
	row.add_child(info)

	var buy_btn := Button.new()
	buy_btn.custom_minimum_size = Vector2(104.0, 52.0)
	buy_btn.focus_mode = Control.FOCUS_NONE
	buy_btn.add_theme_font_size_override("font_size", 14)
	buy_btn.add_theme_color_override("font_color", Color(0.98, 0.91, 0.72))
	buy_btn.add_theme_stylebox_override("normal", _button_style(Color(0.16, 0.35, 0.31)))
	buy_btn.add_theme_stylebox_override("hover", _button_style(Color(0.20, 0.43, 0.37)))
	buy_btn.add_theme_stylebox_override("pressed", _button_style(Color(0.11, 0.27, 0.25)))
	buy_btn.add_theme_stylebox_override("disabled", _button_style(Color(0.52, 0.50, 0.42)))
	if is_owned_rod:
		buy_btn.text = "ĐÃ CÓ"
		buy_btn.disabled = true
	else:
		buy_btn.text = "MUA"
		buy_btn.pressed.connect(func() -> void: on_buy.call(item_id))
	row.add_child(buy_btn)
	return panel


static func _make_icon(item: Dictionary) -> TextureRect:
	var icon_path: String = str(item.get("icon_path", ""))
	if icon_path.is_empty() or not ResourceLoader.exists(icon_path):
		return null
	if not _texture_cache.has(icon_path):
		_texture_cache[icon_path] = load(icon_path)
	var texture := _texture_cache[icon_path] as Texture2D
	if texture == null:
		return null
	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(48.0, 48.0)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture = texture
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon


static func _price_text(price: int) -> String:
	return "Miễn phí" if price <= 0 else "%d xu" % price


static func _trait_text(item: Dictionary, category: String) -> String:
	match category:
		"rod":
			return "Sức kéo %.1f · Tầm quăng %.1f" % [
				float(item.get("pull_power", 1.0)),
				float(item.get("cast_range", 1.0)),
			]
		"bait":
			return "Tăng tỉ lệ cắn %.1f · Gói %d" % [
				float(item.get("bite_rate_bonus", 1.0)),
				int(item.get("stack_size", 1)),
			]
		_:
			return str(item.get("description", ""))


static func _owned_text(category: String, owned_count: int) -> String:
	if owned_count <= 0:
		return ""
	if category == "rod":
		return "\nĐang sở hữu"
	return "\nĐang có: %d" % owned_count


static func _row_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.93, 0.87, 0.72)
	style.border_color = Color(0.78, 0.65, 0.39)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(8.0)
	return style


static func _button_style(background: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = Color(0.88, 0.72, 0.43)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(8.0)
	return style
