extends Node3D
class_name MapOceanPresentation

const WATER_SCENE: PackedScene = preload("res://modules/map/api/ocean_water.tscn")
const EFFECTS_SCRIPT = preload("res://modules/map/presentation/map_ocean_effects.gd")

var _water: OceanWater
var _ship: ShipVessel


func setup(map_api: MapAPI, ship: ShipVessel) -> void:
    _ship = ship
    _build_water(map_api)
    var effects: MapOceanEffects = EFFECTS_SCRIPT.new()
    add_child(effects)
    effects.setup(map_api.get_locations(), ship)


func _process(_delta: float) -> void:
    if _water == null or not is_instance_valid(_ship):
        return
    var fwd3: Vector3 = _ship.global_basis.z
    var fwd2 := Vector2(fwd3.x, fwd3.z)
    fwd2 = fwd2.normalized() if fwd2.length_squared() > 0.0001 else Vector2(0.0, 1.0)
    var pos3: Vector3 = _ship.global_position
    var center := Vector2(pos3.x, pos3.z) + fwd2 * 0.5
    _water.set_boat_pose(center, fwd2)


func _build_water(map_api: MapAPI) -> void:
    _water = WATER_SCENE.instantiate() as OceanWater
    add_child(_water)
    _water.configure(map_api.get_region_size(), map_api.get_island_radius())
    var lagoon := Vector2(145.0, 0.0)
    var abyss := Vector2(-125.0, -125.0)
    for location: MapLocationSnapshot in map_api.get_locations():
        if location.id == "lagoon":
            lagoon = Vector2(location.world_position.x, location.world_position.z)
        elif location.id == "abyss":
            abyss = Vector2(location.world_position.x, location.world_position.z)
    _water.set_zone_centers(lagoon, abyss)
