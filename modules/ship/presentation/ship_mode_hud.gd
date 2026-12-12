class_name ShipModeHud
extends CanvasLayer
## Nút chạm chuyển đổi giữa chế độ lái thuyền (DRIVE) và đi bộ trên boong (WALK).

signal mode_toggled

var _button: Button


func _ready() -> void:
    layer = 10
    _button = Button.new()
    _button.text = "ĐI BỘ"
    _button.custom_minimum_size = Vector2(180.0, 64.0)
    _button.anchors_preset = Control.PRESET_BOTTOM_RIGHT
    _button.anchor_left = 1.0
    _button.anchor_top = 1.0
    _button.anchor_right = 1.0
    _button.anchor_bottom = 1.0
    _button.offset_left = -204.0
    _button.offset_top = -88.0
    _button.offset_right = -24.0
    _button.offset_bottom = -24.0
    _button.pressed.connect(func() -> void: mode_toggled.emit())
    add_child(_button)


func set_walk_mode(walk_mode: bool) -> void:
    if _button != null:
        _button.text = "LÁI THUYỀN" if walk_mode else "ĐI BỘ"


func set_controls_enabled(enabled: bool) -> void:
    if _button != null:
        _button.disabled = not enabled
