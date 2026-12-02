extends Node3D

func _ready() -> void:
	_build_ground()
	_build_ridges()
	_build_shoreline()
	_build_waterfall()
	_build_mist()

func _build_ground() -> void:
	var ground := PlaneMesh.new()
	ground.size = Vector2(110.0, 110.0)
	_add_mesh(ground, _material(Color(0.16, 0.27, 0.17)), Vector3(0.0, -0.35, -10.0))
	var mound := SphereMesh.new()
	_add_mesh(mound, _material(Color(0.19, 0.30, 0.19)), Vector3(-35.0, -0.3, -12.0), Vector3(17.0, 2.2, 18.0))
	_add_mesh(mound, _material(Color(0.18, 0.28, 0.18)), Vector3(36.0, -0.3, -15.0), Vector3(16.0, 2.0, 20.0))

func _build_ridges() -> void:
	_add_ridge(PackedVector2Array([
		Vector2(-57.0, -0.4), Vector2(-48.0, 11.0), Vector2(-40.0, 7.0),
		Vector2(-30.0, 22.0), Vector2(-19.0, 12.0), Vector2(-8.0, 28.0),
		Vector2(3.0, 13.0), Vector2(15.0, 25.0), Vector2(27.0, 9.0),
		Vector2(39.0, 20.0), Vector2(49.0, 8.0), Vector2(57.0, -0.4)
	]), -45.0, 15.0, Color(0.12, 0.20, 0.24))
	_add_ridge(PackedVector2Array([
		Vector2(-55.0, -0.4), Vector2(-44.0, 8.0), Vector2(-34.0, 16.0),
		Vector2(-23.0, 6.0), Vector2(-12.0, 18.0), Vector2(0.0, 8.0),
		Vector2(12.0, 17.0), Vector2(23.0, 7.0), Vector2(34.0, 15.0),
		Vector2(45.0, 5.0), Vector2(56.0, -0.4)
	]), -37.0, 12.0, Color(0.16, 0.27, 0.27))
	_add_ridge(PackedVector2Array([
		Vector2(-48.0, -0.4), Vector2(-38.0, 7.0), Vector2(-28.0, 3.0),
		Vector2(-17.0, 12.0), Vector2(-5.0, 4.0), Vector2(7.0, 11.0),
		Vector2(19.0, 3.0), Vector2(31.0, 10.0), Vector2(42.0, 4.0),
		Vector2(51.0, -0.4)
	]), -29.0, 9.0, Color(0.21, 0.32, 0.27))

func _add_ridge(points: PackedVector2Array, z: float, depth: float, color: Color) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var front_center := Vector3(0.0, -0.5, z)
	var back_center := Vector3(0.0, -0.5, z - depth)
	for index: int in range(points.size() - 1):
		var a := Vector3(points[index].x, points[index].y, z)
		var b := Vector3(points[index + 1].x, points[index + 1].y, z)
		var back_a := Vector3(a.x, a.y, z - depth)
		var back_b := Vector3(b.x, b.y, z - depth)
		_add_triangle(surface, front_center, b, a)
		_add_triangle(surface, back_center, back_a, back_b)
		_add_triangle(surface, a, back_a, back_b)
		_add_triangle(surface, a, back_b, b)
	surface.generate_normals()
	var ridge := MeshInstance3D.new()
	ridge.mesh = surface.commit()
	ridge.material_override = _material(color)
	add_child(ridge)

func _add_triangle(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	surface.add_vertex(a)
	surface.add_vertex(b)
	surface.add_vertex(c)

func _build_shoreline() -> void:
	var rock_material := _material(Color(0.32, 0.39, 0.36))
	var rock := SphereMesh.new()
	var stones: Array[Vector3] = [
		Vector3(-18.0, -0.02, -3.0), Vector3(-20.0, -0.02, -9.0),
		Vector3(-17.0, -0.02, -17.0), Vector3(-12.0, -0.02, -26.0),
		Vector3(-4.0, -0.02, -28.0), Vector3(7.0, -0.02, -28.0),
		Vector3(15.0, -0.02, -23.0), Vector3(19.0, -0.02, -14.0),
		Vector3(19.0, -0.02, -5.0), Vector3(13.0, -0.02, 0.0)
	]
	for index: int in range(stones.size()):
		_add_mesh(rock, rock_material, stones[index], Vector3(1.3, 0.55, 1.0))
	var grass := CylinderMesh.new()
	grass.height = 0.72
	grass.top_radius = 0.015
	grass.bottom_radius = 0.12
	grass.radial_segments = 5
	var grass_material := _material(Color(0.27, 0.42, 0.22))
	for point: Vector3 in [Vector3(-19.0, -0.35, -4.0), Vector3(-15.0, -0.35, -25.0), Vector3(12.0, -0.35, -26.0), Vector3(20.0, -0.35, -7.0)]:
		_add_mesh(grass, grass_material, point + Vector3(0.0, 0.36, 0.0), Vector3(0.8, 1.0, 0.8))
	_add_tree(Vector3(-24.0, -0.3, -5.0), 1.15)
	_add_tree(Vector3(-27.0, -0.3, -15.0), 1.35)
	_add_tree(Vector3(27.0, -0.3, -8.0), 1.2)
	_add_tree(Vector3(25.0, -0.3, -19.0), 1.0)
	_add_tree(Vector3(-17.0, -0.3, -33.0), 0.9)
	_add_tree(Vector3(17.0, -0.3, -34.0), 1.05)

func _add_tree(at: Vector3, size: float) -> void:
	var trunk := CylinderMesh.new()
	trunk.height = 2.4 * size
	trunk.top_radius = 0.13 * size
	trunk.bottom_radius = 0.25 * size
	var canopy := SphereMesh.new()
	_add_mesh(trunk, _material(Color(0.24, 0.16, 0.10)), at + Vector3(0.0, 1.2 * size, 0.0))
	_add_mesh(canopy, _material(Color(0.12, 0.27, 0.19)), at + Vector3(0.0, 2.7 * size, 0.0), Vector3(1.25, 1.7, 1.25) * size)

func _build_waterfall() -> void:
	var cascade := PlaneMesh.new()
	cascade.size = Vector2(3.4, 7.5)
	var water := StandardMaterial3D.new()
	water.albedo_color = Color(0.22, 0.62, 0.68, 0.72)
	water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water.roughness = 0.2
	_add_mesh(cascade, water, Vector3(0.0, 4.6, -40.0), Vector3.ONE, Vector3(90.0, 0.0, 0.0))
	var basin_rocks := SphereMesh.new()
	_add_mesh(basin_rocks, _material(Color(0.25, 0.34, 0.31)), Vector3(0.0, 0.0, -29.0), Vector3(3.2, 0.8, 1.4))

func _build_mist() -> void:
	var mist_material := StandardMaterial3D.new()
	mist_material.albedo_color = Color(0.72, 0.86, 0.84, 0.075)
	mist_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mist_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var mist := SphereMesh.new()
	_add_mesh(mist, mist_material, Vector3(0.0, 2.0, -32.0), Vector3(23.0, 0.22, 2.0))
	_add_mesh(mist, mist_material, Vector3(-12.0, 1.0, -20.0), Vector3(9.0, 0.12, 1.0))

func _add_mesh(mesh: Mesh, material: Material, at: Vector3, scale: Vector3 = Vector3.ONE, rotation: Vector3 = Vector3.ZERO) -> void:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	instance.scale = scale
	instance.rotation_degrees = rotation
	add_child(instance)

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.92
	return material
