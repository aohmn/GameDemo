extends RefCounted
class_name FishingHUDFactory
const BarScript = preload("res://modules/fishing/presentation/fishing_hud_bar.gd")
const CardFactory = preload("res://modules/fishing/presentation/fishing_catch_card_factory.gd")
func build(root: Control) -> Dictionary:
    var widgets: Dictionary = {}
    var hint := _label(root, "CHẠM MẶT NƯỚC ĐỂ THẢ CÂU", 22, Color(0.94, 0.91, 0.8))
    hint.anchor_left = 0.5
    hint.anchor_right = 0.5
    hint.offset_left = -280.0
    hint.offset_right = 280.0
    hint.offset_top = 24.0
    hint.offset_bottom = 68.0
    widgets["hint"] = hint
    var bite := _label(root, "!", 78, Color(1.0, 0.88, 0.3))
    bite.anchor_left = 0.5
    bite.anchor_right = 0.5
    bite.anchor_top = 0.5
    bite.anchor_bottom = 0.5
    bite.custom_minimum_size = Vector2(100.0, 100.0)
    bite.visible = false
    widgets["bite"] = bite
    var warning := _label(root, "", 18, Color(1.0, 0.3, 0.2))
    warning.visible = false
    widgets["warning"] = warning
    var bar: FishingHUDBar = BarScript.new() as FishingHUDBar
    bar.anchor_left = 0.2
    bar.anchor_right = 0.8
    bar.anchor_top = 1.0
    bar.anchor_bottom = 1.0
    bar.offset_top = -112.0
    bar.offset_bottom = -42.0
    bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(bar)
    widgets["bar"] = bar
    var action := Button.new()
    action.anchor_left = 1.0
    action.anchor_right = 1.0
    action.anchor_top = 1.0
    action.anchor_bottom = 1.0
    action.offset_left = -184.0
    action.offset_right = -24.0
    action.offset_top = -184.0
    action.offset_bottom = -24.0
    action.custom_minimum_size = Vector2(160.0, 160.0)
    action.text = "GIỮ"
    action.add_theme_font_size_override("font_size", 25)
    action.add_theme_color_override("font_color", Color(1.0, 0.96, 0.84))
    action.add_theme_stylebox_override("normal", _style(Color(0.91, 0.34, 0.12), Color(1.0, 0.72, 0.35), 90))
    action.add_theme_stylebox_override("pressed", _style(Color(0.68, 0.22, 0.08), Color(1.0, 0.84, 0.52), 90))
    action.add_theme_stylebox_override("hover", _style(Color(0.98, 0.43, 0.16), Color(1.0, 0.82, 0.5), 90))
    root.add_child(action)
    widgets["action"] = action
    var card: Dictionary = CardFactory.new().build(root)
    for key in card: widgets[key] = card[key]
    return widgets
func _label(parent: Control, value: String, font_size: int, color: Color) -> Label:
    var label := Label.new()
    label.text = value
    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    label.add_theme_font_size_override("font_size", font_size)
    label.add_theme_color_override("font_color", color)
    parent.add_child(label)
    return label
func _style(bg: Color, border: Color, radius: int) -> StyleBoxFlat:
    var box := StyleBoxFlat.new()
    box.bg_color = bg
    box.border_color = border
    box.set_border_width_all(2)
    box.set_corner_radius_all(radius)
    box.content_margin_left = 16.0
    box.content_margin_right = 16.0
    box.content_margin_top = 10.0
    box.content_margin_bottom = 10.0
    return box
