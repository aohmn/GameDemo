class_name MapBuilderWater
extends RefCounted

const POND_GEOMETRY_SCRIPT: Script = preload("res://modules/world/map_builder_pond_geometry.gd")
const POND_BANK_SCRIPT: Script = preload("res://modules/world/map_builder_pond_bank.gd")
const POND_PLANTS_SCRIPT: Script = preload("res://modules/world/map_builder_pond_plants.gd")
const PIER_SCRIPT: Script = preload("res://modules/world/map_builder_pier.gd")

var _data: MapData
var _root: Node3D
var _meshes: Dictionary
var _materials: Dictionary
var _geometry: MapBuilderPondGeometry
var _bank: MapBuilderPondBank
var _plants: MapBuilderPondPlants
var _pier: MapBuilderPondPier

func build(data: MapData, root: Node3D, meshes: Dictionary, materials: Dictionary) -> void:
    _data = data
    _root = root
    _meshes = meshes
    _materials = materials
    _geometry = POND_GEOMETRY_SCRIPT.new()
    _bank = POND_BANK_SCRIPT.new()
    _plants = POND_PLANTS_SCRIPT.new()
    _pier = PIER_SCRIPT.new()
    _add_stone_paths()
    _add_ponds()

func _add_stone_paths() -> void:
    var material := MapBuilderTerrain._material(_materials, &"stone_path", Color(0.39, 0.37, 0.32))
    var mesh := MapBuilderTerrain._box_mesh(_meshes, &"stone_path_tile", Vector3(1.15, 0.12, 0.82))
    _add_path_segment(Vector3(0.0, 0.0, 8.0), Vector3(0.0, 0.0, 17.0), 1.9, 12, mesh, material, 11)
    _add_path_segment(Vector3(0.0, 0.0, 17.0), Vector3(-14.0, 0.0, 18.0), 1.65, 14, mesh, material, 23)
    _add_path_segment(Vector3(0.0, 0.0, 17.0), Vector3(14.0, 0.0, 18.0), 1.65, 14, mesh, material, 37)
    _add_path_segment(Vector3(0.0, 0.0, 8.0), Vector3(0.0, 0.0, 3.0), 1.8, 7, mesh, material, 49)
    _add_path_segment(Vector3(0.0, 0.0, 3.0), Vector3(-8.0, 0.0, 2.2), 1.5, 9, mesh, material, 61)
    _add_path_segment(Vector3(0.0, 0.0, 3.0), Vector3(8.0, 0.0, 2.2), 1.5, 9, mesh, material, 73)
    if not _data.ponds.is_empty():
        var pond: Rect2 = _data.ponds[0]
        var shore := Vector3(pond.get_center().x - 4.0, 0.0, pond.position.y + pond.size.y + 0.3)
        _add_path_segment(Vector3(0.0, 0.0, 3.0), shore, 1.45, 9, mesh, material, 89)

func _add_path_segment(start: Vector3, finish: Vector3, width: float, steps: int, mesh: Mesh, material: Material, seed: int) -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = seed
    var direction := start.direction_to(finish)
    for index: int in range(steps):
        var point := start.lerp(finish, (float(index) + 0.5) / float(steps))
        point.x += rng.randf_range(-0.16, 0.16)
        point.z += rng.randf_range(-0.16, 0.16)
        var tile := MapBuilderTerrain._mesh_node(mesh, material, Vector3(point.x, 0.06, point.z))
        tile.scale = Vector3(width * rng.randf_range(0.82, 1.08), 1.0, rng.randf_range(0.78, 1.12))
        tile.rotation.y = atan2(direction.x, direction.z)
        _root.add_child(tile)

func _add_ponds() -> void:
    for pond: Rect2 in _data.ponds:
        var center := Vector3(pond.get_center().x, 0.0, pond.get_center().y)
        _bank.build(pond, center, _root)
        var basin := _geometry.make_oval_mesh(pond, true)
        var bed_material := StandardMaterial3D.new()
        bed_material.vertex_color_use_as_albedo = true
        bed_material.roughness = 0.96
        MapBuilderTerrain._add_mesh(_root, basin, bed_material, center)
        var water := _geometry.make_oval_mesh(pond, false)
        var water_name := &"water_pond" if _data.id == &"novice_village" else StringName("water_%s" % _data.id)
        var water_material := WorldShaderLibrary.get_material(_data.id, water_name)
        if water_material != null:
            MapBuilderTerrain._add_shader_mesh(
                _root, _materials, water, _data.id, water_name, center,
                &"water", _data.water_color, {&"wave_phase": 0.0}
            )
        else:
            MapBuilderTerrain._add_mesh(
                _root, water, MapBuilderTerrain._material(_materials, &"water", _data.water_color), center
            )
        _add_pond_cast_surface(water, center)
        _plants.build(pond, center, _root, _data.id)
        _add_pond_collision(pond, center)
        if _data.id == &"novice_village":
            _pier.build(pond, center, _root)
            _add_pier_water_barrier(pond, center)

func _add_pond_cast_surface(water_mesh: ArrayMesh, center: Vector3) -> void:
    var shape := ConcavePolygonShape3D.new()
    shape.backface_collision = true
    shape.set_faces(water_mesh.get_faces())
    var collision := CollisionShape3D.new()
    collision.shape = shape
    var surface := StaticBody3D.new()
    surface.name = "PondCastSurface"
    surface.position = center
    surface.collision_layer = 2
    surface.collision_mask = 0
    surface.add_child(collision)
    _root.add_child(surface)


func _add_pond_collision(pond: Rect2, center: Vector3) -> void:
    var body := StaticBody3D.new()
    body.position = center
    var radii: Vector2 = pond.size * 0.5
    var segment_count := 32
    for index: int in range(segment_count):
        var angle: float = TAU * float(index) / float(segment_count)
        if _data.id == &"novice_village" and absf(wrapf(angle - 2.03, -PI, PI)) < 0.20:
            continue
        var tangent := Vector3(-sin(angle) * radii.x, 0.0, cos(angle) * radii.y)
        var shape := BoxShape3D.new()
        shape.size = Vector3(1.1, 0.8, tangent.length() * TAU / float(segment_count) + 0.3)
        var collision := CollisionShape3D.new()
        collision.shape = shape
        var edge := _geometry.edge_wobble(angle)
        collision.position = Vector3(cos(angle) * (radii.x * edge + 0.12), 0.4, sin(angle) * (radii.y * edge + 0.12))
        collision.rotation.y = atan2(tangent.x, tangent.z)
        body.add_child(collision)
    _root.add_child(body)


func _add_pier_water_barrier(pond: Rect2, center: Vector3) -> void:
    var body := StaticBody3D.new()
    body.name = "PondPierWaterBarrier"
    body.collision_layer = 1
    body.collision_mask = 0
    var pier_x: float = center.x - 4.0
    var shore_z: float = pond.position.y + pond.size.y + 0.12
    var end_z: float = shore_z - 7.0
    var deck_shape := BoxShape3D.new()
    deck_shape.size = Vector3(2.75, 0.15, 7.4)
    var deck_collision := CollisionShape3D.new()
    deck_collision.shape = deck_shape
    deck_collision.position = Vector3(pier_x, 0.62, (shore_z + end_z) * 0.5)
    body.add_child(deck_collision)
    for side: float in [-1.0, 1.0]:
        var side_shape := BoxShape3D.new()
        side_shape.size = Vector3(0.18, 1.9, 7.4)
        var side_collision := CollisionShape3D.new()
        side_collision.shape = side_shape
        side_collision.position = Vector3(pier_x + side * 1.48, 0.95, (shore_z + end_z) * 0.5)
        body.add_child(side_collision)
    var end_shape := BoxShape3D.new()
    end_shape.size = Vector3(3.15, 1.9, 0.18)
    var end_collision := CollisionShape3D.new()
    end_collision.shape = end_shape
    end_collision.position = Vector3(pier_x, 0.95, end_z - 0.25)
    body.add_child(end_collision)
    _root.add_child(body)
