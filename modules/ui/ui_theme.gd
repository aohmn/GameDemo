class_name UITheme
extends RefCounted

const INK_COLOR: Color = Color("#122329")
const JADE_COLOR: Color = Color("#3FB68B")
const GOLD_COLOR: Color = Color("#E8C45A")
const TEXT_COLOR: Color = Color("#F1F5F2")
const MUTED_TEXT_COLOR: Color = Color("#A8BCB5")
const DISABLED_COLOR: Color = Color("#61736F")

static func build_theme() -> Theme:
	var theme: Theme = Theme.new()
	theme.default_font_size = 22
	theme.set_color("font_color", "Label", TEXT_COLOR)
	theme.set_color("font_hover_color", "Label", GOLD_COLOR)
	theme.set_color("font_color", "Button", TEXT_COLOR)
	theme.set_color("font_hover_color", "Button", GOLD_COLOR)
	theme.set_color("font_pressed_color", "Button", GOLD_COLOR)
	theme.set_color("font_disabled_color", "Button", DISABLED_COLOR)
	theme.set_color("font_color", "LineEdit", TEXT_COLOR)
	theme.set_color("font_placeholder_color", "LineEdit", MUTED_TEXT_COLOR)

	var panel: StyleBoxFlat = _make_box(INK_COLOR, JADE_COLOR, 2, 20, 16)
	panel.shadow_color = Color(GOLD_COLOR, 0.12)
	panel.shadow_size = 10
	panel.shadow_offset = Vector2(0.0, 4.0)
	theme.set_stylebox("panel", "PanelContainer", panel)

	var button_normal: StyleBoxFlat = _make_box(INK_COLOR.lightened(0.12), JADE_COLOR, 2, 16, 12)
	button_normal.shadow_color = Color(JADE_COLOR, 0.12)
	button_normal.shadow_size = 4
	var button_hover: StyleBoxFlat = button_normal.duplicate() as StyleBoxFlat
	button_hover.bg_color = INK_COLOR.lightened(0.22)
	button_hover.border_color = GOLD_COLOR
	button_hover.shadow_color = Color(GOLD_COLOR, 0.28)
	button_hover.shadow_size = 8
	var button_pressed: StyleBoxFlat = _make_box(JADE_COLOR.darkened(0.34), GOLD_COLOR, 2, 16, 12)
	var button_disabled: StyleBoxFlat = _make_box(INK_COLOR.lightened(0.04), DISABLED_COLOR, 1, 16, 12)
	theme.set_stylebox("normal", "Button", button_normal)
	theme.set_stylebox("hover", "Button", button_hover)
	theme.set_stylebox("pressed", "Button", button_pressed)
	theme.set_stylebox("disabled", "Button", button_disabled)
	theme.set_stylebox("focus", "Button", button_hover)

	var progress_background: StyleBoxFlat = _make_box(INK_COLOR.darkened(0.12), JADE_COLOR.darkened(0.45), 1, 9, 4)
	var progress_fill: StyleBoxFlat = _make_box(JADE_COLOR, GOLD_COLOR, 1, 9, 4)
	progress_fill.shadow_color = Color(JADE_COLOR, 0.3)
	progress_fill.shadow_size = 4
	theme.set_stylebox("background", "ProgressBar", progress_background)
	theme.set_stylebox("fill", "ProgressBar", progress_fill)

	var slider_track: StyleBoxFlat = _make_box(INK_COLOR.lightened(0.12), JADE_COLOR.darkened(0.35), 1, 6, 2)
	var slider_grabber: StyleBoxFlat = _make_box(JADE_COLOR, GOLD_COLOR, 2, 12, 2)
	slider_grabber.shadow_color = Color(GOLD_COLOR, 0.28)
	slider_grabber.shadow_size = 5
	theme.set_stylebox("slider", "HSlider", slider_track)
	theme.set_stylebox("grabber_area", "HSlider", progress_fill)
	theme.set_stylebox("grabber_area_highlight", "HSlider", progress_fill)
	theme.set_stylebox("grabber", "HSlider", slider_grabber)
	theme.set_stylebox("grabber_highlight", "HSlider", slider_grabber)
	theme.set_stylebox("grabber_disabled", "HSlider", button_disabled)

	var toggle_normal: StyleBoxFlat = _make_box(INK_COLOR.lightened(0.08), JADE_COLOR.darkened(0.25), 1, 14, 6)
	var toggle_hover: StyleBoxFlat = toggle_normal.duplicate() as StyleBoxFlat
	toggle_hover.border_color = GOLD_COLOR
	toggle_hover.shadow_color = Color(GOLD_COLOR, 0.2)
	toggle_hover.shadow_size = 6
	theme.set_stylebox("normal", "CheckButton", toggle_normal)
	theme.set_stylebox("hover", "CheckButton", toggle_hover)
	theme.set_stylebox("pressed", "CheckButton", button_pressed)
	theme.set_stylebox("disabled", "CheckButton", button_disabled)
	theme.set_stylebox("focus", "CheckButton", toggle_hover)

	theme.set_stylebox("panel", "ScrollContainer", panel)
	theme.set_stylebox("panel", "TabContainer", panel)
	theme.set_stylebox("tab_selected", "TabContainer", button_pressed)
	theme.set_stylebox("tab_unselected", "TabContainer", button_normal)
	theme.set_stylebox("tab_hovered", "TabContainer", button_hover)
	theme.set_stylebox("tab_disabled", "TabContainer", button_disabled)
	theme.set_stylebox("tab_focus", "TabContainer", button_hover)

	var line_normal: StyleBoxFlat = _make_box(INK_COLOR.darkened(0.08), JADE_COLOR.darkened(0.3), 1, 12, 10)
	var line_focus: StyleBoxFlat = _make_box(INK_COLOR, GOLD_COLOR, 2, 12, 10)
	theme.set_stylebox("normal", "LineEdit", line_normal)
	theme.set_stylebox("focus", "LineEdit", line_focus)
	theme.set_stylebox("read_only", "LineEdit", button_disabled)
	return theme

static func make_header_label(text: String) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_color_override("font_color", GOLD_COLOR)
	label.add_theme_font_size_override("font_size", 28)
	label.add_theme_color_override("font_shadow_color", Color(GOLD_COLOR, 0.24))
	label.add_theme_constant_override("shadow_offset_x", 0)
	label.add_theme_constant_override("shadow_offset_y", 2)
	return label

static func make_gold_accent_button(text: String) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(72.0, 64.0)
	var normal: StyleBoxFlat = _make_box(INK_COLOR.lightened(0.16), GOLD_COLOR, 2, 16, 12)
	normal.shadow_color = Color(GOLD_COLOR, 0.2)
	normal.shadow_size = 6
	var hover: StyleBoxFlat = normal.duplicate() as StyleBoxFlat
	hover.bg_color = INK_COLOR.lightened(0.28)
	hover.shadow_size = 9
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", _make_box(JADE_COLOR.darkened(0.3), GOLD_COLOR, 2, 16, 12))
	button.add_theme_stylebox_override("disabled", _make_box(INK_COLOR, DISABLED_COLOR, 1, 16, 12))
	return button

static func _make_box(
	background_color: Color,
	border_color: Color,
	border_width: int,
	corner_radius: int,
	content_margin: int
) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = background_color
	style.border_color = border_color
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(corner_radius)
	style.set_content_margin_all(content_margin)
	return style

static func safe_area_rect(viewport_size: Vector2) -> Rect2:
	var window_size: Vector2 = Vector2(DisplayServer.window_get_size())
	if window_size.x <= 0.0 or window_size.y <= 0.0:
		return Rect2(Vector2.ZERO, viewport_size)
	var safe_area: Rect2 = Rect2(DisplayServer.get_display_safe_area())
	var scale: Vector2 = viewport_size / window_size
	safe_area.position *= scale
	safe_area.size *= scale
	if safe_area.size.x <= 0.0 or safe_area.size.y <= 0.0:
		return Rect2(Vector2.ZERO, viewport_size)
	return safe_area.intersection(Rect2(Vector2.ZERO, viewport_size))
