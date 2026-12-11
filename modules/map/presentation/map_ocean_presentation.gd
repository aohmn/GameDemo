extends Node3D
class_name MapOceanPresentation

const WATER_SHADER: Shader = preload("res://modules/map/presentation/ocean_water.gdshader")
const EFFECTS_SCRIPT = preload("res://modules/map/presentation/map_ocean_effects.gd")


func setup(map_api: MapAPI, ship: ShipVessel) -> void:
    _build_water(map_api)
    var effects: MapOceanEffects = EFFECTS_SCRIPT.new()
    add_child(effects)
    effects.setup(map_api.get_locations(), ship)


func _build_water(map_api: MapAPI) -> void:
    var sea := MeshInstance3D.new()
    var mesh := PlaneMesh.new()
    mesh.size = map_api.get_region_size()
    mesh.subdivide_width = 64
    mesh.subdivide_depth = 64
    sea.mesh = mesh
    sea.position.y = -1.0
    var material := ShaderMaterial.new()
    material.shader = WATER_SHADER
    material.set_shader_parameter("island_radius", map_api.get_island_radius())
    for location: MapLocationSnapshot in map_api.get_locations():
        if location.id == "lagoon":
            material.set_shader_parameter(
                "lagoon_center", Vector2(location.world_position.x, location.world_position.z)
            )
        elif location.id == "abyss":
            material.set_shader_parameter(
                "abyss_center", Vector2(location.world_position.x, location.world_position.z)
            )
    sea.material_override = material
    add_child(sea)
