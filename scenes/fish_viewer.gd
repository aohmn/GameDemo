extends Node3D

const BossFish = preload("res://modules/fish/presentation/den_ma/den_ma.gd")
const MackerelFish = preload("res://modules/fish/presentation/mackerel/mackerel.gd")
const ViewerWorld = preload("res://scenes/viewer_world.gd")
var _fish: Node3D
var _camera: Camera3D
var _radius: float = 17.5
var _yaw: float = 0.35
var _pitch: float = 0.18
var _touches: Dictionary = {}
var _pinch_distance: float = 0.0
var _species_button: Button
var _mode_button: Button
var _is_mackerel: bool = false
var _struggling: bool = false

func _ready() -> void:
    _camera = ViewerWorld.build(self)
    _spawn_fish()
    _build_ui()
    _update_camera()

func _build_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := PanelContainer.new()
    panel.anchor_left = 1.0
    panel.anchor_top = 1.0
    panel.anchor_right = 1.0
    panel.anchor_bottom = 1.0
    panel.offset_left = -300.0
    panel.offset_top = -204.0
    panel.offset_right = -28.0
    panel.offset_bottom = -28.0
    layer.add_child(panel)
    var margin := MarginContainer.new()
    for side in ["left", "right", "top", "bottom"]:
        margin.add_theme_constant_override("margin_" + side, 14 if side == "left" or side == "right" else 10)
    panel.add_child(margin)
    var vbox := VBoxContainer.new()
    vbox.add_theme_constant_override("separation", 12)
    margin.add_child(vbox)
    _species_button = Button.new()
    _species_button.custom_minimum_size = Vector2(244.0, 68.0)
    _species_button.text = "CÁ: ĐÈN MA"
    _species_button.add_theme_font_size_override("font_size", 22)
    _species_button.pressed.connect(_cycle_species)
    vbox.add_child(_species_button)
    _mode_button = Button.new()
    _mode_button.custom_minimum_size = Vector2(244.0, 68.0)
    _mode_button.text = "ĐÁNH THỨC ĐÈN MA"
    _mode_button.add_theme_font_size_override("font_size", 22)
    _mode_button.pressed.connect(_toggle_mode)
    vbox.add_child(_mode_button)
    var hint := Label.new()
    hint.text = "KÉO ĐỂ XOAY  •  CHỤM ĐỂ PHÓNG TO"
    hint.offset_left = 28.0
    hint.offset_top = 28.0
    hint.add_theme_font_size_override("font_size", 16)
    hint.add_theme_color_override("font_color", Color("#B7D8CF"))
    layer.add_child(hint)

func _spawn_fish() -> void:
    if is_instance_valid(_fish):
        _fish.queue_free()
    _struggling = false
    if _is_mackerel:
        _fish = MackerelFish.new()
        _fish.name = "Mackerel"
        _radius = 4.2
    else:
        _fish = BossFish.new()
        _fish.name = "DenMa"
        _radius = 17.5
    add_child(_fish)

func _cycle_species() -> void:
    _is_mackerel = not _is_mackerel
    _spawn_fish()
    _update_camera()
    _species_button.text = "CÁ: CÁ THU" if _is_mackerel else "CÁ: ĐÈN MA"
    _mode_button.text = "VÙNG VẪY" if _is_mackerel else "ĐÁNH THỨC ĐÈN MA"

func _toggle_mode() -> void:
    if _is_mackerel:
        _struggling = not _struggling
        _fish.call("set_struggling", _struggling)
        _mode_button.text = "BƠI THƯỜNG" if _struggling else "VÙNG VẪY"
    else:
        var active: bool = not bool(_fish.call("is_attacking"))
        _fish.call("set_attack", active)
        _mode_button.text = "RU NGỦ" if active else "ĐÁNH THỨC ĐÈN MA"

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        var touch := event as InputEventScreenTouch
        if touch.pressed:
            _touches[touch.index] = touch.position
            if _touches.size() == 2:
                var points: Array = _touches.values()
                _pinch_distance = points[0].distance_to(points[1])
        else:
            _touches.erase(touch.index)
            _pinch_distance = 0.0
    elif event is InputEventScreenDrag:
        var drag := event as InputEventScreenDrag
        _touches[drag.index] = drag.position
        if _touches.size() >= 2:
            var points: Array = _touches.values()
            var distance: float = points[0].distance_to(points[1])
            if _pinch_distance > 0.0:
                _radius = clampf(_radius + (_pinch_distance - distance) * 0.025, 9.0, 32.0)
            _pinch_distance = distance
        else:
            _yaw -= drag.relative.x * 0.006
            _pitch = clampf(_pitch - drag.relative.y * 0.004, -0.25, 0.72)
        _update_camera()

func _update_camera() -> void:
    if not is_instance_valid(_camera):
        return
    var target := Vector3(0.0, 0.35, 0.0)
    var offset := Vector3(cos(_pitch) * sin(_yaw), sin(_pitch), cos(_pitch) * cos(_yaw)) * _radius
    _camera.position = target + offset
    _camera.look_at(target, Vector3.UP)
