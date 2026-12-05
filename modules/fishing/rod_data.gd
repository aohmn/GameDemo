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
@export var compatible_lines: Array[StringName] = [&"line_hemp"]
@export var compatible_hooks: Array[StringName] = [&"hook_iron"]
@export var compatible_bobbers: Array[StringName] = [&"bobber_cork"]


func is_line_compatible(line_id: StringName) -> bool:
	return compatible_lines.is_empty() or line_id in compatible_lines


func is_hook_compatible(hook_id: StringName) -> bool:
	return compatible_hooks.is_empty() or hook_id in compatible_hooks


func is_bobber_compatible(bobber_id: StringName) -> bool:
	return compatible_bobbers.is_empty() or bobber_id in compatible_bobbers
