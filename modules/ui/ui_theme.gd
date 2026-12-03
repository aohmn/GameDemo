class_name UITheme
extends RefCounted

const INK_COLOR: Color = Color("#122329")
const JADE_COLOR: Color = Color("#3FB68B")
const GOLD_COLOR: Color = Color("#E8C45A")
const TEXT_COLOR: Color = Color("#F1F5F2")

static func build_theme() -> Theme:
	var theme: Theme = Theme.new()
	theme.default_font_size = 22
	theme.set_color("font_color", "Label", TEXT_COLOR)
	theme.set_color("font_color", "Button", TEXT_COLOR)
	theme.set_color("font_hover_color", "Button", GOLD_COLOR)
	theme.set_color("font_pressed_color", "Button", GOLD_COLOR)
	var panel: StyleBoxFlat = StyleBoxFlat.new()
	panel.bg_color = INK_COLOR
	panel.border_color = JADE_COLOR
	panel.set_border_width_all(1)
	panel.set_corner_radius_all(14)
	panel.set_content_margin_all(16)
	theme.set_stylebox("panel", "PanelContainer", panel)
	var normal: StyleBoxFlat = StyleBoxFlat.new()
	normal.bg_color = INK_COLOR.lightened(0.12)
	normal.border_color = JADE_COLOR
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(14)
	normal.set_content_margin_all(12)
	var hover: StyleBoxFlat = normal.duplicate() as StyleBoxFlat
	hover.bg_color = INK_COLOR.lightened(0.24)
	hover.border_color = GOLD_COLOR
	var pressed: StyleBoxFlat = normal.duplicate() as StyleBoxFlat
	pressed.bg_color = JADE_COLOR.darkened(0.35)
	theme.set_stylebox("normal", "Button", normal)
	theme.set_stylebox("hover", "Button", hover)
	theme.set_stylebox("pressed", "Button", pressed)
	return theme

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
