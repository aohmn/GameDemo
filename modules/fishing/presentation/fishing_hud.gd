extends CanvasLayer
class_name FishingHUD

const FactoryScript = preload("res://modules/fishing/presentation/fishing_hud_factory.gd")
const Config = preload("res://modules/fishing/config/fishing_config.gd")

signal action_pressed
signal action_down
signal action_up
signal continue_pressed

var action_button: Button
var progress_bar: ProgressBar
var force_bar: ProgressBar
var perfect_label: Label
var bite_label: Label
var warning_label: Label
var hint_label: Label
var result_panel: PanelContainer
var result_text: Label
var _force_band: int = -1

func build() -> void:
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(root)
    _apply_safe_area(root)
    var widgets: Dictionary = FactoryScript.new().build(root)
    progress_bar = widgets["progress"]
    force_bar = widgets["force"]
    action_button = widgets["action"]
    perfect_label = widgets["perfect"]
    bite_label = widgets["bite"]
    warning_label = widgets["warning"]
    hint_label = widgets["hint"]
    result_panel = widgets["panel"]
    result_text = widgets["result"]
    action_button.pressed.connect(func() -> void: action_pressed.emit())
    action_button.button_down.connect(func() -> void: action_down.emit())
    action_button.button_up.connect(func() -> void: action_up.emit())
    (widgets["next"] as Button).pressed.connect(func() -> void: continue_pressed.emit())
    progress_bar.visible = false
    force_bar.visible = false
    perfect_label.visible = false

func _apply_safe_area(root: Control) -> void:
    var safe: Rect2i = DisplayServer.get_display_safe_area()
    var window_size: Vector2i = DisplayServer.window_get_size()
    var view_size: Vector2 = get_viewport().get_visible_rect().size
    if window_size.x <= 0 or window_size.y <= 0:
        return
    var left: float = float(safe.position.x) / float(window_size.x) * view_size.x
    var top: float = float(safe.position.y) / float(window_size.y) * view_size.y
    var right: float = float(window_size.x - safe.position.x - safe.size.x) / float(window_size.x) * view_size.x
    var bottom: float = float(window_size.y - safe.position.y - safe.size.y) / float(window_size.y) * view_size.y
    root.offset_left = maxf(24.0, left)
    root.offset_top = maxf(20.0, top)
    root.offset_right = -maxf(24.0, right)
    root.offset_bottom = -maxf(20.0, bottom)

func set_phase(phase: int, label_text: String) -> void:
    action_button.text = label_text
    action_button.disabled = phase == 1 or phase == 2 or phase == 5
    action_button.visible = phase != 0 and phase != 5
    hint_label.visible = phase == 0
    progress_bar.visible = phase == 4
    force_bar.visible = phase == 4
    perfect_label.visible = phase == 4
    result_panel.visible = phase == 5

func update_values(progress: float, force: float) -> void:
    progress_bar.value = progress
    force_bar.value = force
    var band: int = 0 if force < Config.IDEAL_FORCE_MIN or force > Config.IDEAL_FORCE_MAX else 2
    if band == _force_band:
        return
    _force_band = band
    var colors: Array[Color] = [Color(0.92, 0.22, 0.15), Color(0.98, 0.72, 0.16), Color(0.22, 0.8, 0.43)]
    var fill := StyleBoxFlat.new()
    fill.bg_color = colors[band]
    fill.set_corner_radius_all(8)
    force_bar.add_theme_stylebox_override("fill", fill)

func show_bite() -> void:
    bite_label.visible = true
    bite_label.scale = Vector2(0.35, 0.35)
    bite_label.modulate.a = 1.0
    var tween := create_tween()
    tween.tween_property(bite_label, "scale", Vector2.ONE, 0.16)
    tween.tween_interval(0.42)
    tween.tween_property(bite_label, "modulate:a", 0.0, 0.14)
    tween.tween_callback(func() -> void: bite_label.visible = false)

func set_warning(active: bool) -> void:
    warning_label.visible = active

func show_result(caught: bool, title: String, size_cm: float) -> void:
    result_text.text = title + "\n" + str(roundi(size_cm)) + " cm" if caught else title
    result_panel.visible = true
    action_button.visible = false
