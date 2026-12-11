extends CanvasLayer
class_name FishingHUD
const FactoryScript = preload("res://modules/fishing/presentation/fishing_hud_factory.gd")
signal action_pressed
signal action_down
signal action_up
signal continue_pressed
var action_button: Button
var bite_label: Label
var hint_label: Label
var warning_label: Label
var fight_bar: FishingHUDBar
var result_panel: ColorRect
var result_name: Label
var result_rarity: Label
var result_stars: Label
var result_weight: Label
var result_fail: Label
var fish_root: Node3D
var _root: Control
var _fish_api: FishAPI
var _fish_id: String = ""
var _warning_active: bool = false
var _phase: int = 0
var _bite_tween: Tween
func build() -> void:
    _root = Control.new()
    _root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(_root)
    _apply_safe_area(_root)
    var widgets: Dictionary = FactoryScript.new().build(_root)
    action_button = widgets["action"] as Button
    bite_label = widgets["bite"] as Label
    hint_label = widgets["hint"] as Label
    warning_label = widgets["warning"] as Label
    fight_bar = widgets["bar"] as FishingHUDBar
    result_panel = widgets["overlay"] as ColorRect
    result_name = widgets["name"] as Label
    result_rarity = widgets["rarity"] as Label
    result_stars = widgets["stars"] as Label
    result_weight = widgets["weight"] as Label
    result_fail = widgets["fail"] as Label
    fish_root = widgets["fish_root"] as Node3D
    action_button.pressed.connect(func() -> void: action_pressed.emit())
    action_button.button_down.connect(func() -> void:
        fight_bar.holding = _phase == 4
        action_down.emit()
    )
    action_button.button_up.connect(func() -> void:
        fight_bar.holding = false
        action_up.emit()
    )
    (widgets["next"] as Button).pressed.connect(func() -> void: continue_pressed.emit())
    result_panel.visible = false
    fight_bar.visible = false
func set_fish_api(api: FishAPI) -> void:
    _fish_api = api
func _apply_safe_area(root: Control) -> void:
    var safe: Rect2i = DisplayServer.get_display_safe_area()
    var window_size: Vector2i = DisplayServer.window_get_size()
    var view_size: Vector2 = get_viewport().get_visible_rect().size
    if window_size.x <= 0 or window_size.y <= 0: return
    var left: float = float(safe.position.x) / float(window_size.x) * view_size.x
    var top: float = float(safe.position.y) / float(window_size.y) * view_size.y
    var right: float = float(window_size.x - safe.position.x - safe.size.x) / float(window_size.x) * view_size.x
    var bottom: float = float(window_size.y - safe.position.y - safe.size.y) / float(window_size.y) * view_size.y
    root.offset_left = maxf(24.0, left)
    root.offset_top = maxf(20.0, top)
    root.offset_right = -maxf(24.0, right)
    root.offset_bottom = -maxf(20.0, bottom)
func set_phase(phase: int, label_text: String) -> void:
    _phase = phase
    action_button.text = "GIỮ" if phase == 4 else label_text
    action_button.visible = phase == 0 or phase == 3 or phase == 4
    action_button.disabled = phase == 1 or phase == 2 or phase == 5
    hint_label.visible = phase == 0
    fight_bar.visible = phase == 4
    bite_label.visible = phase == 3
    if phase != 3 and _bite_tween != null and _bite_tween.is_running(): _bite_tween.kill()
    if phase != 4: fight_bar.holding = false
    result_panel.visible = phase == 5
    if phase == 0 and _fish_api != null:
        _fish_api.clear_visual()
        _fish_id = ""
func set_fish_species(fish_id: String) -> void:
    _fish_id = fish_id
func update_values(progress: float, force: float) -> void:
    fight_bar.set_values(progress, force)
    var near_snap: bool = force >= 85.0
    if near_snap != _warning_active:
        _warning_active = near_snap
        fight_bar.warning = near_snap
        if near_snap: Input.vibrate_handheld(45)
        warning_label.visible = false
func show_bite() -> void:
    bite_label.visible = true
    bite_label.scale = Vector2.ONE
    _bite_tween = create_tween().set_loops()
    _bite_tween.tween_property(bite_label, "scale", Vector2(1.22, 1.22), 0.28).set_trans(Tween.TRANS_BACK)
    _bite_tween.tween_property(bite_label, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK)
func update_bobber_marker(camera: Camera3D, bobber: Node3D) -> void:
    if not is_instance_valid(camera) or not is_instance_valid(bobber) or not bite_label.visible: return
    var marker_world: Vector3 = bobber.global_position + Vector3.UP * 0.85
    if camera.is_position_behind(marker_world):
        bite_label.visible = false
        return
    bite_label.visible = true
    var screen_pos: Vector2 = camera.unproject_position(marker_world)
    var root_transform: Transform2D = _root.get_global_transform_with_canvas()
    var local_pos: Vector2 = root_transform.affine_inverse() * screen_pos
    bite_label.position = local_pos - bite_label.size * 0.5
func set_warning(active: bool) -> void:
    if not active:
        _warning_active = false
        fight_bar.warning = false
func show_result(caught: bool, title: String, size_cm: float) -> void:
    result_panel.visible = true
    result_fail.visible = not caught
    result_fail.text = title
    result_name.visible = caught
    result_rarity.visible = caught
    result_stars.visible = caught
    result_weight.visible = caught
    if not caught: return
    var profile: Dictionary = _fish_api.get_profile(_fish_id) if _fish_api != null else {}
    var fish_name: String = str(profile.get("name", title))
    var min_size: float = float(profile.get("min_cm", 5.0))
    var max_size: float = float(profile.get("max_cm", 15.0))
    var size_ratio: float = clampf((size_cm - min_size) / maxf(0.01, max_size - min_size), 0.0, 0.999)
    var stars: int = clampi(1 + int(floor(size_ratio * 5.0)), 1, 5)
    var weight_kg: float = 0.000012 * size_cm * size_cm * size_cm
    result_name.text = fish_name
    result_rarity.text = "COMMON" if _fish_id == "anchovy" else ("RARE" if _fish_id == "mackerel" else "EPIC")
    result_stars.text = "★".repeat(stars)
    result_weight.text = "%.3f kg" % weight_kg
    if _fish_api != null and not _fish_id.is_empty():
        _fish_api.mount_visual(fish_root, _fish_id)
        _fish_api.set_struggling(false)
        if fish_root.get_child_count() > 0:
            var fish_visual: Node3D = fish_root.get_child(0) as Node3D
            if fish_visual != null: fish_visual.scale = Vector3.ONE * 0.88
func _process(delta: float) -> void:
    if fish_root != null and fish_root.get_child_count() > 0:
        var fish_visual: Node3D = fish_root.get_child(0) as Node3D
        fish_visual.rotation.y += delta * 0.7
