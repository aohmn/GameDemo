class_name MapBuilder
extends RefCounted

const FISHING_SPOT_SCENE: PackedScene = preload("res://modules/fishing/fishing_spot.tscn")
const PORTAL_SCRIPT: Script = preload("res://modules/world/portal.gd")
const INTERACTABLE_SCRIPT: Script = preload("res://modules/world/interactable.gd")
const PROPS_SCRIPT: Script = preload("res://modules/world/map_builder_props.gd")
const TERRAIN_SCRIPT: Script = preload("res://modules/world/map_builder_terrain.gd")
const WATER_SCRIPT: Script = preload("res://modules/world/map_builder_water.gd")

var _data: MapData
var _root: Node3D
var _meshes: Dictionary = {}
var _materials: Dictionary = {}

func build(map_data: MapData) -> Node3D:
    _data = map_data
    _root = Node3D.new()
    _root.name = String(map_data.id)
    _meshes.clear()
    _materials.clear()
    var terrain: MapBuilderTerrain = TERRAIN_SCRIPT.new()
    terrain.build(_data, _root, _meshes, _materials)
    var water: MapBuilderWater = WATER_SCRIPT.new()
    water.build(_data, _root, _meshes, _materials)
    _add_fishing_spots()
    _add_portals()
    _add_interactables()
    var props: MapBuilderProps = PROPS_SCRIPT.new()
    props.scatter(_data, _root, _meshes, _materials)
    return _root

func _add_fishing_spots() -> void:
    var positions: PackedVector3Array = _data.fishing_spots.duplicate()
    if positions.is_empty():
        for pond: Rect2 in _data.ponds:
            positions.append(Vector3(pond.get_center().x, 0.0, pond.get_center().y))
    for index: int in range(positions.size()):
        var spot := FISHING_SPOT_SCENE.instantiate() as Area3D
        spot.name = "PondFishingArea_%02d" % index
        spot.position = positions[index]
        spot.visible = false
        _root.add_child(spot)

func _add_portals() -> void:
    var world: WorldService = Registry.service(&"world") as WorldService
    var count: int = mini(_data.portal_targets.size(), _data.portal_positions.size())
    for index: int in range(count):
        var target_id: StringName = _data.portal_targets[index]
        var target: MapData = Registry.get_data(&"maps", target_id) as MapData
        var unlocked: bool = world != null and world.is_unlocked(target_id)
        var jade := MapBuilderTerrain._material(_materials, &"portal_open", Color(0.18, 0.82, 0.52))
        var red := MapBuilderTerrain._material(_materials, &"portal_locked", Color(0.82, 0.16, 0.12))
        var gate_material: Material = jade if unlocked else red
        var at: Vector3 = _data.portal_positions[index]
        var post := MapBuilderTerrain._box_mesh(_meshes, &"gate_post", Vector3(0.28, 3.0, 0.3))
        var top := MapBuilderTerrain._box_mesh(_meshes, &"gate_top", Vector3(2.5, 0.3, 0.4))
        var portal := Area3D.new()
        portal.set_script(PORTAL_SCRIPT)
        portal.set("target_map_id", target_id)
        portal.set("required_rank", target.required_rank if target != null else 0)
        portal.set("unlocked_material", jade)
        portal.set("locked_material", red)
        portal.position = at
        portal.add_child(MapBuilderTerrain._mesh_node(post, gate_material, Vector3(-1.1, 1.5, 0.0)))
        portal.add_child(MapBuilderTerrain._mesh_node(post, gate_material, Vector3(1.1, 1.5, 0.0)))
        portal.add_child(MapBuilderTerrain._mesh_node(top, gate_material, Vector3(0.0, 3.0, 0.0)))
        _root.add_child(portal)

func _add_interactables() -> void:
    var count: int = mini(_data.interact_ids.size(), _data.interact_positions.size())
    for index: int in range(count):
        var interactable := Area3D.new()
        interactable.set_script(INTERACTABLE_SCRIPT)
        interactable.set("interact_id", _data.interact_ids[index])
        var label: String = _data.interact_labels[index] if index < _data.interact_labels.size() else String(_data.interact_ids[index])
        interactable.set("action_label", label)
        interactable.position = _data.interact_positions[index]
        MapBuilderArchitecture.build_pavilion(_data.id, interactable, Vector3.ZERO, _meshes, _materials)
        _root.add_child(interactable)
