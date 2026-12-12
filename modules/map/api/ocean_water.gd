extends Node3D
class_name OceanWater

const WATER_SHADER: Shader = preload("res://modules/map/presentation/ocean_water.gdshader")

var _sea: MeshInstance3D
var _material: ShaderMaterial


func _ensure_nodes() -> void:
    if _sea != null:
        return
    _sea = MeshInstance3D.new()
    _sea.position.y = -1.0
    var mesh := PlaneMesh.new()
    mesh.subdivide_width = 64
    mesh.subdivide_depth = 64
    _sea.mesh = mesh
    _material = ShaderMaterial.new()
    _material.shader = WATER_SHADER
    _sea.material_override = _material
    add_child(_sea)


func configure(size: Vector2, island_radius: float, island_center: Vector2 = Vector2.ZERO) -> void:
    _ensure_nodes()
    var mesh := _sea.mesh as PlaneMesh
    mesh.size = size
    _material.set_shader_parameter("island_radius", island_radius)
    _material.set_shader_parameter("island_center", island_center)


func set_zone_centers(lagoon_center: Vector2, abyss_center: Vector2) -> void:
    _ensure_nodes()
    _material.set_shader_parameter("lagoon_center", lagoon_center)
    _material.set_shader_parameter("abyss_center", abyss_center)


func set_boat_pose(center: Vector2, forward: Vector2) -> void:
    _ensure_nodes()
    _material.set_shader_parameter("boat_center", center)
    _material.set_shader_parameter("boat_forward", forward)
