extends Node3D
class_name MapOceanPresentation

const WATER_SCENE: PackedScene = preload("res://modules/map/api/ocean_water.tscn")
const EFFECTS_SCRIPT = preload("res://modules/map/presentation/map_ocean_effects.gd")


func setup(map_api: MapAPI, ship: ShipVessel) -> void:
    _build_water(map_api)
    var effects: MapOceanEffects = EFFECTS_SCRIPT.new()
    add_child(effects)
    effects.setup(map_api.get_locations(), ship)


func _build_water(map_api: MapAPI) -> void:
    var water := WATER_SCENE.instantiate() as OceanWater
    add_child(water)
    water.configure(map_api.get_region_size(), map_api.get_island_radius())
    var lagoon := Vector2(145.0, 0.0)
    var abyss := Vector2(-125.0, -125.0)
    for location: MapLocationSnapshot in map_api.get_locations():
        if location.id == "lagoon":
            lagoon = Vector2(location.world_position.x, location.world_position.z)
        elif location.id == "abyss":
            abyss = Vector2(location.world_position.x, location.world_position.z)
    water.set_zone_centers(lagoon, abyss)
