extends RefCounted
class_name FishingHUDFactory

func build(root: Control) -> Dictionary:
    var widgets: Dictionary = {}
    var hp := ProgressBar.new()
    hp.anchor_left = 0.5
    hp.anchor_right = 0.5
    hp.offset_left = -190.0
    hp.offset_right = 190.0
    hp.offset_top = 30.0
    hp.offset_bottom = 54.0
    hp.max_value = 1.0
    hp.show_percentage = false
    hp.add_theme_stylebox_override("background", _style(Color(0.025, 0.07, 0.1, 0.9), Color(0.7, 0.84, 0.82), 8))
    hp.add_theme_stylebox_override("fill", _style(Color(0.88, 0.47, 0.22), Color(0.0, 0.0, 0.0, 0.0), 8))
    root.add_child(hp)
    widgets["hp"] = hp
    var tension := ProgressBar.new()
    tension.anchor_left = 1.0
    tension.anchor_right = 1.0
    tension.anchor_top = 1.0
    tension.anchor_bottom = 1.0
    tension.offset_left = -248.0
    tension.offset_right = -218.0
    tension.offset_top = -276.0
    tension.offset_bottom = -52.0
    tension.max_value = 100.0
    tension.fill_mode = ProgressBar.FILL_BOTTOM_TO_TOP
    tension.show_percentage = false
    tension.add_theme_stylebox_override("background", _style(Color(0.025, 0.07, 0.1, 0.82), Color(0.75, 0.85, 0.84), 8))
    tension.add_theme_stylebox_override("fill", _style(Color(0.22, 0.8, 0.43), Color(0.0, 0.0, 0.0, 0.0), 8))
    root.add_child(tension)
    widgets["tension"] = tension
    var action := Button.new()
    action.anchor_left = 1.0
    action.anchor_right = 1.0
    action.anchor_top = 1.0
    action.anchor_bottom = 1.0
    action.offset_left = -214.0
    action.offset_right = -34.0
    action.offset_top = -214.0
    action.offset_bottom = -34.0
    action.text = "Thả câu"
    action.add_theme_font_size_override("font_size", 23)
    action.add_theme_color_override("font_color", Color(1.0, 0.96, 0.84))
    action.add_theme_stylebox_override("normal", _style(Color(0.91, 0.34, 0.12), Color(1.0, 0.72, 0.35), 90))
    action.add_theme_stylebox_override("pressed", _style(Color(0.68, 0.22, 0.08), Color(1.0, 0.84, 0.52), 90))
    action.add_theme_stylebox_override("hover", _style(Color(0.98, 0.43, 0.16), Color(1.0, 0.82, 0.5), 90))
    root.add_child(action)
    widgets["action"] = action
    var bite := _label(root, "!", 112, Color(1.0, 0.88, 0.52))
    bite.anchor_left = 0.5
    bite.anchor_right = 0.5
    bite.anchor_top = 0.5
    bite.anchor_bottom = 0.5
    bite.offset_left = -80.0
    bite.offset_right = 80.0
    bite.offset_top = -150.0
    bite.offset_bottom = 10.0
    bite.visible = false
    widgets["bite"] = bite
    var warning := _label(root, "CÁ SẮP LAO!", 28, Color(1.0, 0.7, 0.24))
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
