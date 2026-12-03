class_name MapBuilderTerrain
extends RefCounted

var _data: MapData
var _root: Node3D
var _meshes: Dictionary
var _materials: Dictionary

func build(data: MapData, root: Node3D, meshes: Dictionary, materials: Dictionary) -> void:
    _data = data
    _root = root
    _meshes = meshes
    _materials = materials
    _add_ground()
    _add_terrain_ridges()

func _add_ground() -> void:
    var size := Vector3(_data.ground_size.x, 0.5, _data.ground_size.y)
    var body := StaticBody3D.new()
    body.position.y = -0.25
    var shape := BoxShape3D.new()
    shape.size = size
    var collision := CollisionShape3D.new()
    collision.shape = shape
    body.add_child(collision)
    _root.add_child(body)
    if MapBuilder._is_novice_village(_data):
        MapBuilder._add_shader_mesh(_root, _meshes, _materials, 
            MapBuilder._box_mesh(_meshes, &"ground", size),
            &"ground/ground_grass_dirt_rock",
            Vector3(0.0, -0.25, 0.0),
            &"ground",
            _data.ground_color,
            {&"terrain_variation": 0.12}
        )
    else:
        MapBuilder._add_mesh(_root, 
            MapBuilder._box_mesh(_meshes, &"ground", size),
            MapBuilder._material(_materials, &"ground", _data.ground_color),
            Vector3(0.0, -0.25, 0.0)
        )

func _add_terrain_ridges() -> void:
    var hill_mesh := MapBuilder._sphere_mesh(_meshes, &"terrain_ridge")
    var hill_material := MapBuilder._material(_materials, &"terrain_ridge", _data.ground_color.darkened(0.16))
    var half_width: float = _data.ground_size.x * 0.5
    var half_depth: float = _data.ground_size.y * 0.5
    var placements: Array[Vector3] = [
        Vector3(-half_width * 0.78, 1.15, -half_depth * 0.82),
        Vector3(-half_width * 0.34, 0.75, -half_depth * 0.91),
        Vector3(half_width * 0.28, 0.9, -half_depth * 0.88),
        Vector3(half_width * 0.8, 1.35, -half_depth * 0.72),
        Vector3(-half_width * 0.88, 1.0, half_depth * 0.38),
        Vector3(half_width * 0.9, 1.1, half_depth * 0.3),
        Vector3(-half_width * 0.72, 0.85, half_depth * 0.86),
        Vector3(half_width * 0.68, 1.0, half_depth * 0.88)
    ]
    var scales: Array[Vector3] = [
        Vector3(8.0, 2.8, 5.5),
        Vector3(7.0, 2.1, 4.2),
        Vector3(8.5, 2.5, 4.8),
        Vector3(9.0, 3.2, 5.6),
        Vector3(5.5, 2.4, 7.0),
        Vector3(5.8, 2.6, 7.5),
        Vector3(8.0, 2.3, 5.0),
        Vector3(8.5, 2.7, 5.2)
    ]
    for index: int in range(placements.size()):
        var ridge_position: Vector3 = placements[index]
        if MapBuilder._is_novice_village(_data):
            MapBuilder._add_shader_mesh(_root, _meshes, _materials, 
                hill_mesh,
                &"rock/rock_stone",
                ridge_position,
                &"terrain_ridge",
                _data.ground_color.darkened(0.16),
                {&"instance_variation": float(index) * 0.035}
            )
        else:
            var ridge := MapBuilder._mesh_node(hill_mesh, hill_material, ridge_position)
            _root.add_child(ridge)
        var ridge_node := _root.get_child(_root.get_child_count() - 1) as MeshInstance3D
        ridge_node.scale = scales[index]
