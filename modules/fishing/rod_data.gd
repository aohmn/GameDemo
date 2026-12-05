class_name RodData
extends Resource

@export var display_name: String = ""
@export_range(0.0, 0.25, 0.01) var zone_width_bonus: float = 0.0
@export_range(0.5, 1.5, 0.01) var bite_time_mult: float = 1.0
@export var rod_scene: PackedScene
@export var rod_color: Color = Color(0.34, 0.19, 0.09, 1.0)
@export var default_line_id: StringName = &"line_hemp"
@export var default_hook_id: StringName = &"hook_iron"
@export var default_bobber_id: StringName = &"bobber_cork"
