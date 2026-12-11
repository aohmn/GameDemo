extends RefCounted
class_name FishingCatchCardFactory
func build(root: Control) -> Dictionary:
    var widgets: Dictionary = {}
    var overlay := ColorRect.new()
    overlay.color = Color(0.0, 0.025, 0.04, 0.78)
    overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    overlay.visible = false
    root.add_child(overlay)
    var card := PanelContainer.new()
    card.anchor_left = 0.5
    card.anchor_right = 0.5
    card.anchor_top = 0.5
    card.anchor_bottom = 0.5
    card.offset_left = -460.0
    card.offset_right = 460.0
    card.offset_top = -205.0
    card.offset_bottom = 205.0
    card.add_theme_stylebox_override("panel", _style(Color(0.018, 0.105, 0.13, 0.98), Color(0.08, 0.68, 0.7), 24))
    overlay.add_child(card)
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 22)
    card.add_child(row)
    var view := _build_fish_view()
    row.add_child(view["container"])
    var details := PanelContainer.new()
    details.custom_minimum_size = Vector2(420.0, 350.0)
    details.add_theme_stylebox_override("panel", _style(Color(0.025, 0.16, 0.18), Color(0.0, 0.0, 0.0, 0.0), 18))
    row.add_child(details)
    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 10)
    details.add_child(column)
    widgets["name"] = _label(column, "Cá", 32, Color(0.94, 0.98, 0.94))
    var badge := PanelContainer.new()
    badge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    badge.add_theme_stylebox_override("panel", _style(Color(0.03, 0.3, 0.31), Color(0.14, 0.76, 0.72), 14))
    column.add_child(badge)
    widgets["rarity"] = _label(badge, "COMMON", 18, Color(0.58, 1.0, 0.88))
    widgets["stars"] = _label(column, "★", 28, Color(1.0, 0.79, 0.25))
    widgets["weight"] = _label(column, "0.000 kg", 24, Color(0.94, 0.98, 0.94))
    var next := Button.new()
    next.text = "✓"
    next.custom_minimum_size = Vector2(112.0, 76.0)
    next.add_theme_font_size_override("font_size", 42)
    next.add_theme_stylebox_override("normal", _style(Color(0.05, 0.68, 0.64), Color(0.48, 0.98, 0.84), 22))
    column.add_child(next)
    widgets["fail"] = _label(column, "", 26, Color(1.0, 0.72, 0.55))
    widgets["fail"].visible = false
    widgets["overlay"] = overlay
    widgets["next"] = next
    widgets["fish_root"] = view["fish_root"]
    return widgets
func _build_fish_view() -> Dictionary:
    var result: Dictionary = {}
    var container := SubViewportContainer.new()
    container.custom_minimum_size = Vector2(400.0, 350.0)
    container.stretch = true
    var viewport := SubViewport.new()
    viewport.size = Vector2i(480, 420)
    viewport.transparent_bg = true
    viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
    container.add_child(viewport)
    var scene := Node3D.new()
    viewport.add_child(scene)
    var glow := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 1.5
    glow.mesh = sphere
    glow.position = Vector3(0.0, 0.0, -1.2)
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.0, 0.8, 0.95, 0.18)
    material.emission_enabled = true
    material.emission = Color(0.0, 0.75, 1.0)
    material.emission_energy_multiplier = 1.4
    material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    glow.material_override = material
    scene.add_child(glow)
    var fish_root := Node3D.new()
    scene.add_child(fish_root)
    var camera := Camera3D.new()
    camera.position = Vector3(0.0, 0.0, 5.8)
    camera.current = true
    scene.add_child(camera)
    camera.look_at(Vector3.ZERO, Vector3.UP)
    var light := OmniLight3D.new()
    light.light_color = Color(0.15, 0.88, 1.0)
    light.light_energy = 2.0
    light.omni_range = 8.0
    scene.add_child(light)
    result["container"] = container
    result["fish_root"] = fish_root
    return result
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
    box.content_margin_left = 18.0
    box.content_margin_right = 18.0
    box.content_margin_top = 12.0
    box.content_margin_bottom = 12.0
    return box
