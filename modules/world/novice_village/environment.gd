extends Node3D


const TERRAIN_SCRIPT: Script = preload("res://modules/world/novice_village/terrain.gd")
const STRUCTURES_SCRIPT: Script = preload("res://modules/world/novice_village/structures.gd")

func _ready() -> void:
	_add_builder(TERRAIN_SCRIPT, "Terrain")
	_add_water()
	_add_builder(STRUCTURES_SCRIPT, "Structures")

func _add_builder(builder_script: Script, node_name: String) -> void:
	var builder := Node3D.new()
	builder.name = node_name
	builder.set_script(builder_script)
	add_child(builder)

func _add_water() -> void:
	var lake := PlaneMesh.new()
	lake.size = Vector2(38.0, 29.0)
	lake.subdivide_width = 96
	lake.subdivide_depth = 72
	var water: ShaderMaterial = WorldShaderLibrary.get_material(&"novice_village", &"spiritual_water")
	if water == null:
		push_warning("NoviceVillage: spiritual water shader is unavailable")
		return
	var surface := MeshInstance3D.new()
	surface.name = "SpiritualLake"
	surface.mesh = lake
	surface.material_override = water
	surface.position = Vector3(0.0, 0.04, -13.0)
	add_child(surface)
