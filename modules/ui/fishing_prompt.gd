extends Control

var _active_spot: Area3D
var _button: Button

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    _button = Button.new()
    _button.text = "Câu cá"
    _button.visible = false
    _button.anchor_left = 1.0
    _button.anchor_top = 1.0
    _button.anchor_right = 1.0
    _button.anchor_bottom = 1.0
    _button.offset_left = -184.0
    _button.offset_top = -84.0
    _button.offset_right = -24.0
    _button.offset_bottom = -24.0
    _button.pressed.connect(_on_button_pressed)
    add_child(_button)
    EventBus.fishing_spot_entered.connect(_on_spot_entered)
    EventBus.fishing_spot_exited.connect(_on_spot_exited)

func _on_spot_entered(spot: Area3D) -> void:
    _active_spot = spot
    _button.visible = true

func _on_spot_exited(spot: Area3D) -> void:
    if _active_spot == spot:
        _active_spot = null
        _button.visible = false

func _on_button_pressed() -> void:
    if is_instance_valid(_active_spot):
        EventBus.fishing_started.emit(_active_spot)
