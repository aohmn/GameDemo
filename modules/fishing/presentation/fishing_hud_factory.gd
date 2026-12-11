extends RefCounted
class_name FishingHUDFactory

func build(root: Control) -> Dictionary:
    var widgets: Dictionary = {}
    var progress := ProgressBar.new()
    progress.anchor_left = 0.5
    progress.anchor_right = 0.5
    progress.offset_left = -190.0
    progress.offset_right = 190.0
    progress.offset_top = 30.0
    progress.offset_bottom = 54.0
    progress.max_value = 100.0
    progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
    progress.show_percentage = false
    progress.add_theme_stylebox_override("background", _style(Color(0.025, 0.07, 0.1, 0.9), Color(0.7, 0.84, 0.82), 8))
    progress.add_theme_stylebox_override("fill", _style(Color(0.22, 0.8, 0.43), Color(0.0, 0.0, 0.0, 0.0), 8))
    root.add_child(progress)
    widgets["progress"] = progress
    var force := ProgressBar.new()
    force.anchor_left = 1.0
    force.anchor_right = 1.0
    force.anchor_top = 1.0
    force.anchor_bottom = 1.0
    force.offset_left = -248.0
    force.offset_right = -218.0
    force.offset_top = -276.0
    force.offset_bottom = -52.0
    force.max_value = 100.0
    force.mouse_filter = Control.MOUSE_FILTER_IGNORE
    force.fill_mode = ProgressBar.FILL_BOTTOM_TO_TOP
    force.show_percentage = false
    force.add_theme_stylebox_override("background", _style(Color(0.025, 0.07, 0.1, 0.82), Color(0.75, 0.85, 0.84), 8))
    force.add_theme_stylebox_override("fill", _style(Color(0.22, 0.8, 0.43), Color(0.0, 0.0, 0.0, 0.0), 8))
    root.add_child(force)
    widgets["force"] = force
    var perfect := _label(root, "LỰC TỐT\n40–75", 17, Color(0.42, 1.0, 0.66))
    perfect.anchor_left = 1.0
    perfect.anchor_right = 1.0
    perfect.anchor_top = 1.0
    perfect.anchor_bottom = 1.0
    perfect.offset_left = -286.0
    perfect.offset_right = -178.0
    perfect.offset_top = -330.0
    perfect.offset_bottom = -278.0
    perfect.visible = false
    widgets["perfect"] = perfect
    var action := Button.new()
    action.anchor_left = 1.0
    action.anchor_right = 1.0
    action.anchor_top = 1.0
    action.anchor_bottom = 1.0
    action.offset_left = -214.0
    action.offset_right = -34.0
    action.offset_top = -214.0
    action.offset_bottom = -34.0
    action.text = "GIỮ ĐỂ NÉM"
    action.add_theme_font_size_override("font_size", 23)
    action.add_theme_color_override("font_color", Color(1.0, 0.96, 0.84))
    action.add_theme_stylebox_override("normal", _style(Color(0.91, 0.34, 0.12), Color(1.0, 0.72, 0.35), 90))
    action.add_theme_stylebox_override("pressed", _style(Color(0.68, 0.22, 0.08), Color(1.0, 0.84, 0.52), 90))
    action.add_theme_stylebox_override("hover", _style(Color(0.98, 0.43, 0.16), Color(1.0, 0.82, 0.5), 90))
    root.add_child(action)
    widgets["action"] = action
    var hint := _label(root, "CHẠM MẶT NƯỚC ĐỂ THẢ CÂU", 24, Color(0.94, 0.91, 0.8))
    hint.anchor_left = 0.5
    hint.anchor_right = 0.5
    hint.offset_left = -250.0
    hint.offset_right = 250.0
    hint.offset_top = 28.0
    hint.offset_bottom = 72.0
    widgets["hint"] = hint
    var bite := _label(root, "GIẬT CÂU!", 48, Color(1.0, 0.88, 0.52))
    bite.anchor_left = 0.5
    bite.anchor_right = 0.5
    bite.anchor_top = 0.5
    bite.anchor_bottom = 0.5
    bite.offset_left = -160.0
    bite.offset_right = 160.0
    bite.offset_top = -150.0
    bite.offset_bottom = 10.0
    bite.visible = false
    widgets["bite"] = bite
    var warning := _label(root, "CÁ ĐANG LAO!", 28, Color(1.0, 0.7, 0.24))
    warning.anchor_left = 0.5
    warning.anchor_right = 0.5
    warning.offset_left = -180.0
    warning.offset_right = 180.0
    warning.offset_top = 82.0
    warning.offset_bottom = 124.0
    warning.visible = false
    widgets["warning"] = warning
    var panel := PanelContainer.new()
    panel.visible = false
    panel.anchor_left = 0.5
    panel.anchor_right = 0.5
    panel.anchor_top = 0.5
    panel.anchor_bottom = 0.5
    panel.offset_left = -220.0
    panel.offset_right = 220.0
    panel.offset_top = -135.0
    panel.offset_bottom = 135.0
    panel.add_theme_stylebox_override("panel", _style(Color(0.025, 0.09, 0.14, 0.96), Color(0.82, 0.66, 0.42), 22))
    root.add_child(panel)
    var column := VBoxContainer.new()
    column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    column.add_theme_constant_override("separation", 18)
    panel.add_child(column)
    var result := _label(column, "", 30, Color(0.94, 0.91, 0.8))
    result.custom_minimum_size = Vector2(380.0, 120.0)
    result.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    var next := Button.new()
    next.text = "Tiếp tục"
    next.custom_minimum_size = Vector2(220.0, 64.0)
    next.add_theme_font_size_override("font_size", 22)
    next.add_theme_stylebox_override("normal", _style(Color(0.82, 0.38, 0.14), Color(1.0, 0.75, 0.4), 14))
    column.add_child(next)
    widgets["panel"] = panel
    widgets["result"] = result
    widgets["next"] = next
    return widgets

func _label(parent: Control, value: String, size: int, color: Color) -> Label:
    var label := Label.new()
    label.text = value
    label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    label.add_theme_font_size_override("font_size", size)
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
