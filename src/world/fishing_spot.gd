class_name FishingSpot
extends Area3D

@export var spot_id: StringName = &""
@export var water_level_y: float = -0.25
@export var biome_id: StringName = &"pond_morning"
@export var radius: float = 2.0
@export var active: bool = true


func contains_point(world_pos: Vector3) -> bool:
	if not active:
		return false
	var dx: float = world_pos.x - global_position.x
	var dz: float = world_pos.z - global_position.z
	return (dx * dx + dz * dz) <= (radius * radius)


func get_info() -> Dictionary:
	return {
		"water_y": water_level_y,
		"biome_id": biome_id,
		"center": global_position,
		"radius": radius,
		"active": active,
	}
