extends Node3D
## Public map API: the map owns scenery and map data, not the player or fishing rules.

const PRIMARY_SPOT_ID := "spot.map_tan_thu.ben_do"
const PRIMARY_SPOT_POSITION := Vector3(0.7, 0.0, -3.15)
const PROCEDURAL_MAP_SHADER: Shader = preload("res://module/maps/map_tan_thu/procedural_map.gdshader")
const BAMBOO_CLUSTER_SCENE: PackedScene = preload("res://module/maps/map_tan_thu/environment/BambooCluster.tscn")
const SURFACE_SOLID := -1
const SURFACE_GROUND := 0
const SURFACE_WATER := 1
const SURFACE_ROOF := 2
const SURFACE_WOOD := 3
const SURFACE_RIVERBED := 4
const SURFACE_RICE := 5
const TERRAIN_HALF_WIDTH := 32.0
const TERRAIN_HALF_DEPTH := 28.0
const TERRAIN_CELLS_X := 64
const TERRAIN_CELLS_Z := 56
const PLAY_MIN_X := -10.7
const PLAY_MAX_X := 10.7
const PLAY_MIN_Z := -3.85
const PLAY_MAX_Z := 9.7
const HORIZON_COLOR := Color(0.67, 0.79, 0.72)

var _materials: Dictionary = {}
var _surface_materials: Dictionary = {}
var _terrain_noise: FastNoiseLite
var _fish_marker: MeshInstance3D
var _ambient_fish_texture: Texture2D
var _boat_root: Node3D
var _animation_time := 0.0


func _ready() -> void:
	_configure_terrain_noise()
	_build_environment()
	_build_ground_and_river()
	_build_village_paths()
	_build_rice_fields()
	_build_village_gate()
	_build_communal_house()
	_build_well()
	_build_cotton_tree()
	_build_bamboo_clusters()
	_build_dock_and_boat()
	_build_lotus_pond()
	_build_small_details()
	_build_visual_landmarks()


func _process(delta: float) -> void:
	_animation_time += delta
	if _fish_marker != null:
		_fish_marker.position.y = 0.42 + sin(_animation_time * 1.8) * 0.045
	if _boat_root != null:
		_boat_root.position.y = sin(_animation_time * TAU * 1.2) * 0.03


func set_ambient_fish_texture(texture: Texture2D) -> void:
	_ambient_fish_texture = texture
	_refresh_ambient_fish_marker()


func get_map_info() -> Dictionary:
	return {
		"map_id": "map_tan_thu",
		"display_name": "Bến Đò Cây Gạo",
		"region": "Làng quê đồng bằng Bắc Bộ",
	}


func get_spawn_position() -> Vector3:
	return Vector3(-8.0, 0.02, 8.2)


func get_primary_fishing_spot() -> Dictionary:
	return {
		"id": PRIMARY_SPOT_ID,
		"display_name": "Bến Đò Cây Gạo",
		"fish_table_id": "fish_table.map_tan_thu.ben_do",
		"position": PRIMARY_SPOT_POSITION,
	}


func is_near_primary_spot(player_position: Vector3) -> bool:
	var a := Vector2(player_position.x, player_position.z)
	var b := Vector2(PRIMARY_SPOT_POSITION.x, PRIMARY_SPOT_POSITION.z)
	return a.distance_to(b) <= 1.8


func is_walkable(world_position: Vector3) -> bool:
	if absf(world_position.x) > 10.7 or world_position.z < -3.85 or world_position.z > 9.7:
		return false
	# The lotus pond, communal house, well, and tree are blocked areas.
	if absf(world_position.x - 7.0) < 2.0 and absf(world_position.z - 2.7) < 1.7:
		return false
	if absf(world_position.x) < 2.15 and world_position.z > 1.35 and world_position.z < 3.85:
		return false
	if Vector2(world_position.x + 3.0, world_position.z - 2.4).length() < 0.8:
		return false
	if Vector2(world_position.x - 4.0, world_position.z + 1.7).length() < 0.8:
		return false
	return true


func get_height(x: float, z: float) -> float:
	var inside_play_area := x >= PLAY_MIN_X and x <= PLAY_MAX_X and z >= PLAY_MIN_Z and z <= PLAY_MAX_Z
	if inside_play_area:
		var pond_radius := Vector2((x - 7.0) / 2.0, (z - 2.7) / 1.65).length()
		if pond_radius <= 0.7:
			return -0.3
		if pond_radius < 1.0:
			var pond_blend := (pond_radius - 0.7) / 0.3
			pond_blend = pond_blend * pond_blend * (3.0 - 2.0 * pond_blend)
			return lerpf(-0.3, 0.0, pond_blend)

		var bund_outer := maxf(absf(x + 7.6) - 2.6, absf(z - 1.1) - 2.55)
		var bund_inner := maxf(absf(x + 7.6) - 1.9, absf(z - 1.1) - 1.85)
		if bund_outer <= 0.0 and bund_inner >= 0.0:
			return 0.12
		return 0.0

	if z < PLAY_MIN_Z and z >= -12.0:
		if z >= -5.15:
			var bank_blend := clampf((PLAY_MIN_Z - z) / 1.3, 0.0, 1.0)
			bank_blend = bank_blend * bank_blend * (3.0 - 2.0 * bank_blend)
			return -0.8 * bank_blend
		if z >= -5.8:
			var bed_blend := clampf((-5.15 - z) / 0.65, 0.0, 1.0)
			bed_blend = bed_blend * bed_blend * (3.0 - 2.0 * bed_blend)
			return lerpf(-0.8, -1.2, bed_blend)
		if z >= -10.3:
			return -1.2
		var far_bank_blend := clampf((-10.3 - z) / 1.7, 0.0, 1.0)
		far_bank_blend = far_bank_blend * far_bank_blend * (3.0 - 2.0 * far_bank_blend)
		return lerpf(-1.2, 0.0, far_bank_blend)

	var outside_x := maxf(absf(x) - PLAY_MAX_X, 0.0)
	var outside_z := 0.0
	var outside_z_span := TERRAIN_HALF_DEPTH - PLAY_MAX_Z
	if z < -12.0:
		outside_z = -12.0 - z
		outside_z_span = TERRAIN_HALF_DEPTH - 12.0
	elif z > PLAY_MAX_Z:
		outside_z = z - PLAY_MAX_Z
	var progress_x := outside_x / (TERRAIN_HALF_WIDTH - PLAY_MAX_X)
	var progress_z := outside_z / outside_z_span
	var hill_progress := clampf(maxf(progress_x, progress_z), 0.0, 1.0)
	var hill_blend := hill_progress * hill_progress * (3.0 - 2.0 * hill_progress)
	var noise_envelope := 4.0 * hill_progress * (1.0 - hill_progress)
	var hill_noise := _terrain_noise.get_noise_2d(x, z) * 0.32 * noise_envelope
	return hill_blend * 2.5 + hill_noise


func _configure_terrain_noise() -> void:
	_terrain_noise = FastNoiseLite.new()
	_terrain_noise.seed = 428561
	_terrain_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_terrain_noise.frequency = 0.055
	_terrain_noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	_terrain_noise.fractal_octaves = 3
	_terrain_noise.fractal_lacunarity = 2.0
	_terrain_noise.fractal_gain = 0.45


func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.34, 0.55, 0.68)
	sky_material.sky_horizon_color = HORIZON_COLOR
	sky_material.ground_bottom_color = Color(0.39, 0.53, 0.47)
	sky_material.ground_horizon_color = HORIZON_COLOR
	sky_material.sky_curve = 0.45
	sky_material.ground_curve = 0.25
	var sky := Sky.new()
	sky.sky_material = sky_material
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = 0.55
	environment.fog_enabled = true
	environment.fog_mode = Environment.FOG_MODE_DEPTH
	environment.fog_depth_begin = 40.0
	environment.fog_depth_end = 90.0
	environment.fog_depth_curve = 1.0
	environment.fog_light_color = HORIZON_COLOR
	environment.fog_sky_affect = 0.35
	world.environment = environment
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.name = "NắngSớm"
	sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sun.light_color = Color(1.0, 0.85, 0.62)
	sun.light_energy = 1.15
	sun.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	sun.shadow_enabled = true
	# One split boundary creates two directional shadow ranges.
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_split_1 = 0.25
	sun.directional_shadow_max_distance = 35.0
	add_child(sun)


func _build_ground_and_river() -> void:
	# Sample one fixed 1 m grid and derive every terrain vertex from get_height().
	var vertex_count := (TERRAIN_CELLS_X + 1) * (TERRAIN_CELLS_Z + 1)
	var heights := PackedFloat32Array()
	var normals := PackedVector3Array()
	heights.resize(vertex_count)
	normals.resize(vertex_count)
	for grid_z in range(TERRAIN_CELLS_Z + 1):
		var world_z := float(grid_z) - TERRAIN_HALF_DEPTH
		for grid_x in range(TERRAIN_CELLS_X + 1):
			var world_x := float(grid_x) - TERRAIN_HALF_WIDTH
			var vertex_index := grid_z * (TERRAIN_CELLS_X + 1) + grid_x
			heights[vertex_index] = get_height(world_x, world_z)

	for grid_z in range(TERRAIN_CELLS_Z + 1):
		var z_before := maxi(grid_z - 1, 0)
		var z_after := mini(grid_z + 1, TERRAIN_CELLS_Z)
		for grid_x in range(TERRAIN_CELLS_X + 1):
			var x_before := maxi(grid_x - 1, 0)
			var x_after := mini(grid_x + 1, TERRAIN_CELLS_X)
			var vertex_index := grid_z * (TERRAIN_CELLS_X + 1) + grid_x
			var left_index := grid_z * (TERRAIN_CELLS_X + 1) + x_before
			var right_index := grid_z * (TERRAIN_CELLS_X + 1) + x_after
			var near_index := z_before * (TERRAIN_CELLS_X + 1) + grid_x
			var far_index := z_after * (TERRAIN_CELLS_X + 1) + grid_x
			var slope_x := (heights[right_index] - heights[left_index]) / float(maxi(x_after - x_before, 1))
			var slope_z := (heights[far_index] - heights[near_index]) / float(maxi(z_after - z_before, 1))
			normals[vertex_index] = Vector3(-slope_x, 1.0, -slope_z).normalized()

	var ground_tool := SurfaceTool.new()
	ground_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	ground_tool.set_material(_surface_material(SURFACE_GROUND, Vector2(0.75, 0.75)))
	var river_bed_tool := SurfaceTool.new()
	river_bed_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	river_bed_tool.set_material(_surface_material(SURFACE_RIVERBED, Vector2(0.85, 0.85)))
	for grid_z in range(TERRAIN_CELLS_Z):
		var z0 := float(grid_z) - TERRAIN_HALF_DEPTH
		var z1 := z0 + 1.0
		var cell_center_z := (z0 + z1) * 0.5
		var river_cell := cell_center_z < PLAY_MIN_Z and cell_center_z > -12.0
		var surface_tool: SurfaceTool = river_bed_tool if river_cell else ground_tool
		for grid_x in range(TERRAIN_CELLS_X):
			var x0 := float(grid_x) - TERRAIN_HALF_WIDTH
			var x1 := x0 + 1.0
			var index00 := grid_z * (TERRAIN_CELLS_X + 1) + grid_x
			var index10 := index00 + 1
			var index01 := index00 + TERRAIN_CELLS_X + 1
			var index11 := index01 + 1
			var point00 := Vector3(x0, heights[index00], z0)
			var point10 := Vector3(x1, heights[index10], z0)
			var point01 := Vector3(x0, heights[index01], z1)
			var point11 := Vector3(x1, heights[index11], z1)
			# Godot treats clockwise triangles as front faces; reverse the grid winding.
			_add_terrain_vertex(surface_tool, point00, normals[index00])
			_add_terrain_vertex(surface_tool, point11, normals[index11])
			_add_terrain_vertex(surface_tool, point01, normals[index01])
			_add_terrain_vertex(surface_tool, point00, normals[index00])
			_add_terrain_vertex(surface_tool, point10, normals[index10])
			_add_terrain_vertex(surface_tool, point11, normals[index11])

	# Append the river-bed material surface to the same ArrayMesh.
	var terrain_mesh := ground_tool.commit()
	river_bed_tool.commit(terrain_mesh)
	var terrain := MeshInstance3D.new()
	terrain.name = "Terrain"
	terrain.mesh = terrain_mesh
	add_child(terrain)

	var water_surface := MeshInstance3D.new()
	water_surface.name = "RiverSurface"
	var water_plane := PlaneMesh.new()
	water_plane.size = Vector2(64.0, 8.0)
	water_surface.mesh = water_plane
	water_surface.position = Vector3(0.0, 0.005, -8.0)
	water_surface.material_override = _surface_material(SURFACE_WATER, Vector2(1.0, 1.0))
	add_child(water_surface)

	for i in range(12):
		var x := -10.2 + float(i) * 1.85
		_add_box("GợnSông", Vector3(x, 0.035, -7.0 - float(i % 3) * 1.1), Vector3(0.75 + float(i % 4) * 0.2, 0.012, 0.055), Color(0.49, 0.69, 0.60))


func _add_terrain_vertex(surface_tool: SurfaceTool, point: Vector3, normal: Vector3) -> void:
	var uv := Vector2((point.x + TERRAIN_HALF_WIDTH) / 64.0, (point.z + TERRAIN_HALF_DEPTH) / 56.0)
	surface_tool.set_uv(uv)
	surface_tool.set_normal(normal)
	surface_tool.add_vertex(point)


func _build_village_paths() -> void:
	_add_path(Vector2(-8.0, 8.0), Vector2(-4.0, 4.0), 1.55)
	_add_path(Vector2(-4.0, 4.0), Vector2(-2.6, 1.0), 1.35)
	_add_path(Vector2(-2.6, 1.0), Vector2(0.6, -2.9), 1.35)
	_add_path(Vector2(-1.4, 1.7), Vector2(4.4, -0.2), 1.05)
	_add_path(Vector2(4.4, -0.2), Vector2(6.0, 1.3), 1.05)
	_add_path(Vector2(4.5, -0.1), Vector2(7.7, -1.0), 0.95)


func _build_rice_fields() -> void:
	_add_box("BờRuộng", Vector3(-7.6, 0.018, 1.1), Vector3(5.2, 0.06, 5.1), Color(0.49, 0.57, 0.35))
	var field := _add_box("ThửaLúa", Vector3(-7.6, 0.055, 1.1), Vector3(4.8, 0.035, 4.7), Color.WHITE)
	field.material_override = _surface_material(SURFACE_RICE, Vector2(1.2, 1.2))
	for row in range(5):
		var z := -0.8 + float(row) * 0.85
		_add_box("BờChỉRuộng", Vector3(-7.6, 0.081, z), Vector3(4.5, 0.025, 0.07), Color(0.77, 0.70, 0.44))
		for col in range(6):
			var x := -9.35 + float(col) * 0.7
			_add_box("MạLúa", Vector3(x, 0.13, z + 0.22), Vector3(0.08, 0.12, 0.08), Color(0.34, 0.57, 0.31))


func _build_village_gate() -> void:
	var ground_y := get_height(-8.0, 8.15)
	var brick_materials: Array[Material] = [
		_material(Color(0.58, 0.30, 0.22)),
		_material(Color(0.67, 0.35, 0.25)),
		_material(Color(0.49, 0.25, 0.20)),
	]
	var brick_tools: Array = []
	for brick_material in brick_materials:
		brick_tools.append(_new_surface_tool(brick_material))
	var dark_brick_tool := _new_surface_tool(_material(Color(0.34, 0.22, 0.19)))
	var wood_tool := _new_surface_tool(_material(Color(0.35, 0.24, 0.16)))
	var gable_tool := _new_surface_tool(_material(Color(0.72, 0.63, 0.46)))
	var roof_tool := _new_surface_tool(_surface_material(SURFACE_ROOF, Vector2(1.0, 1.0)))

	var pillar_centers := [-9.21, -6.79]
	for pillar_index in range(pillar_centers.size()):
		var pillar_x: float = pillar_centers[pillar_index]
		for row in range(6):
			var row_y := ground_y + 0.135 + float(row) * 0.27
			for brick_index in range(2):
				var color_index := posmod(row + brick_index + pillar_index, brick_tools.size())
				var brick_x := pillar_x + (float(brick_index) - 0.5) * 0.238
				_append_box(brick_tools[color_index], Vector3(brick_x, row_y, 8.15), Vector3(0.232, 0.262, 0.50))
		_append_box(dark_brick_tool, Vector3(pillar_x, ground_y + 1.70, 8.15), Vector3(0.60, 0.16, 0.62))

	var ridge_y := ground_y + 2.38
	var eave_y := ground_y + 2.06
	var roof_half_x := 1.70
	var roof_front_z := 8.82
	var roof_back_z := 7.48
	var roof_center_x := -8.0
	_append_roof_quad(
		roof_tool,
		Vector3(roof_center_x - roof_half_x, ridge_y, 8.15),
		Vector3(roof_center_x + roof_half_x, ridge_y, 8.15),
		Vector3(roof_center_x + roof_half_x, eave_y + 0.08, roof_front_z),
		Vector3(roof_center_x - roof_half_x, eave_y + 0.08, roof_front_z)
	)
	_append_roof_quad(
		roof_tool,
		Vector3(roof_center_x + roof_half_x, ridge_y, 8.15),
		Vector3(roof_center_x - roof_half_x, ridge_y, 8.15),
		Vector3(roof_center_x - roof_half_x, eave_y + 0.08, roof_back_z),
		Vector3(roof_center_x + roof_half_x, eave_y + 0.08, roof_back_z)
	)
	_append_triangle(gable_tool, Vector3(-9.70, ridge_y, 8.15), Vector3(-9.70, eave_y + 0.08, roof_front_z), Vector3(-9.70, eave_y + 0.08, roof_back_z), Vector3.LEFT)
	_append_triangle(gable_tool, Vector3(-6.30, ridge_y, 8.15), Vector3(-6.30, eave_y + 0.08, roof_back_z), Vector3(-6.30, eave_y + 0.08, roof_front_z), Vector3.RIGHT)
	_append_box(wood_tool, Vector3(-8.0, ground_y + 1.78, 8.15), Vector3(3.20, 0.13, 0.60))

	# The hanging board faces the village approach and is supported by two short cords.
	_append_box(wood_tool, Vector3(-8.0, ground_y + 1.72, 8.61), Vector3(1.18, 0.30, 0.075))
	_append_rod_between(wood_tool, Vector3(-8.38, ground_y + 2.00, 8.57), Vector3(-8.38, ground_y + 1.88, 8.57), 0.018)
	_append_rod_between(wood_tool, Vector3(-7.62, ground_y + 2.00, 8.57), Vector3(-7.62, ground_y + 1.88, 8.57), 0.018)

	var tools: Array = brick_tools
	tools.append(dark_brick_tool)
	tools.append(wood_tool)
	tools.append(gable_tool)
	tools.append(roof_tool)
	_commit_structure_mesh("CổngLàng", tools)
	var gate_name := Label3D.new()
	gate_name.name = "TênCổngLàng"
	gate_name.text = "THÔN CÂY GẠO"
	gate_name.position = Vector3(-8.0, ground_y + 1.67, 8.66)
	gate_name.font_size = 32
	gate_name.pixel_size = 0.003
	gate_name.modulate = Color(0.18, 0.12, 0.08)
	gate_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(gate_name)


func _build_communal_house() -> void:
	var center_z := 2.25
	var ground_y := get_height(0.0, center_z)
	var plaster_tool := _new_surface_tool(_material(Color(0.78, 0.70, 0.52)))
	var wood_tool := _new_surface_tool(_material(Color(0.30, 0.22, 0.16)))
	var dark_tool := _new_surface_tool(_material(Color(0.20, 0.16, 0.13)))
	var window_tool := _new_surface_tool(_material(Color(0.28, 0.46, 0.42)))
	var roof_tool := _new_surface_tool(_surface_material(SURFACE_ROOF, Vector2(1.0, 1.0)))

	# The plinth fills the footprint; three lower treads descend toward the front.
	_append_box(plaster_tool, Vector3(0.0, ground_y + 0.14, 1.70), Vector3(4.7, 0.28, 2.60))
	_append_box(plaster_tool, Vector3(0.0, ground_y + 0.23, 3.06), Vector3(2.9, 0.10, 0.50))
	_append_box(plaster_tool, Vector3(0.0, ground_y + 0.14, 3.43), Vector3(2.9, 0.10, 0.50))
	_append_box(plaster_tool, Vector3(0.0, ground_y + 0.05, 3.85), Vector3(2.9, 0.10, 0.50))

	# Rear and side walls leave the timber frame visible around the front facade.
	_append_box(plaster_tool, Vector3(0.0, ground_y + 1.14, 0.94), Vector3(3.8, 1.72, 0.14))
	_append_box(plaster_tool, Vector3(-1.83, ground_y + 1.14, 2.25), Vector3(0.14, 1.72, 2.48))
	_append_box(plaster_tool, Vector3(1.83, ground_y + 1.14, 2.25), Vector3(0.14, 1.72, 2.48))

	var front_z := 3.60
	_append_box(plaster_tool, Vector3(0.0, ground_y + 0.64, front_z), Vector3(3.8, 0.72, 0.14))
	_append_box(plaster_tool, Vector3(0.0, ground_y + 1.78, front_z), Vector3(3.8, 0.44, 0.14))
	for section in [Vector2(-1.675, 0.45), Vector2(-0.65, 0.35), Vector2(0.65, 0.35), Vector2(1.675, 0.45)]:
		_append_box(plaster_tool, Vector3(section.x, ground_y + 1.20, front_z), Vector3(section.y, 0.40, 0.14))

	# Six posts stand in three paired rows without blocking the door or windows.
	for z_offset in [-1.30, 0.0, 1.50]:
		for x in [-1.55, 1.55]:
			_append_box(wood_tool, Vector3(x, ground_y + 1.31, center_z + z_offset), Vector3(0.18, 2.02, 0.18))
	_append_box(wood_tool, Vector3(0.0, ground_y + 2.30, center_z), Vector3(4.15, 0.16, 3.05))

	# Door, frame and two lattice windows face the approach from positive Z.
	_append_box(dark_tool, Vector3(0.0, ground_y + 0.94, front_z + 0.09), Vector3(0.86, 1.30, 0.045))
	for x in [-0.50, 0.50]:
		_append_box(wood_tool, Vector3(x, ground_y + 0.96, front_z + 0.12), Vector3(0.10, 1.36, 0.10))
	_append_box(wood_tool, Vector3(0.0, ground_y + 1.63, front_z + 0.12), Vector3(1.08, 0.10, 0.10))
	for window_x in [-1.18, 1.18]:
		_append_box(window_tool, Vector3(window_x, ground_y + 1.28, front_z + 0.09), Vector3(0.58, 0.52, 0.045))
		for bar_x in [-0.18, 0.0, 0.18]:
			_append_box(wood_tool, Vector3(window_x + bar_x, ground_y + 1.28, front_z + 0.15), Vector3(0.045, 0.58, 0.07))
		for bar_y in [-0.17, 0.0, 0.17]:
			_append_box(wood_tool, Vector3(window_x, ground_y + 1.28 + bar_y, front_z + 0.15), Vector3(0.62, 0.045, 0.07))

	# Four roof facets form a hip roof with a short ridge and raised eave corners.
	var ridge_left := Vector3(-1.20, ground_y + 3.15, center_z)
	var ridge_right := Vector3(1.20, ground_y + 3.15, center_z)
	var eave_left_front := Vector3(-2.95, ground_y + 2.48, center_z + 2.45)
	var eave_right_front := Vector3(2.95, ground_y + 2.48, center_z + 2.45)
	var eave_left_back := Vector3(-2.95, ground_y + 2.48, center_z - 2.45)
	var eave_right_back := Vector3(2.95, ground_y + 2.48, center_z - 2.45)
	var raised_left_front := eave_left_front + Vector3(0.0, 0.18, 0.0)
	var raised_right_front := eave_right_front + Vector3(0.0, 0.18, 0.0)
	var raised_left_back := eave_left_back + Vector3(0.0, 0.18, 0.0)
	var raised_right_back := eave_right_back + Vector3(0.0, 0.18, 0.0)
	_append_roof_quad(roof_tool, ridge_left, ridge_right, raised_right_back, raised_left_back)
	_append_roof_quad(roof_tool, ridge_right, ridge_left, raised_left_front, raised_right_front)
	_append_roof_triangle(roof_tool, ridge_left, raised_left_back, raised_left_front)
	_append_roof_triangle(roof_tool, ridge_right, raised_right_front, raised_right_back)
	_append_rod_between(roof_tool, Vector3(-1.35, ground_y + 3.20, center_z), Vector3(1.35, ground_y + 3.20, center_z), 0.11, 8)
	_append_box(wood_tool, Vector3(0.0, ground_y + 2.40, center_z + 1.48), Vector3(4.05, 0.16, 0.16))
	_append_box(wood_tool, Vector3(0.0, ground_y + 2.40, center_z - 1.48), Vector3(4.05, 0.16, 0.16))
	_append_box(wood_tool, Vector3(-1.55, ground_y + 2.40, center_z), Vector3(0.16, 0.16, 3.05))
	_append_box(wood_tool, Vector3(1.55, ground_y + 2.40, center_z), Vector3(0.16, 0.16, 3.05))

	_commit_structure_mesh("ĐìnhLàng", [plaster_tool, wood_tool, dark_tool, window_tool, roof_tool])
	_add_static_box("VaChạmĐình", Vector3(0.0, 0.94, 2.2), Vector3(3.9, 1.85, 2.8))


func _build_well() -> void:
	var center := Vector3(-3.0, 0.0, 2.4)
	var ground_y := get_height(center.x, center.z)
	var brick_tools: Array = [
		_new_surface_tool(_material(Color(0.58, 0.38, 0.29))),
		_new_surface_tool(_material(Color(0.67, 0.44, 0.31))),
		_new_surface_tool(_material(Color(0.49, 0.32, 0.26))),
	]
	var wood_tool := _new_surface_tool(_material(Color(0.34, 0.24, 0.16)))
	var rope_tool := _new_surface_tool(_material(Color(0.21, 0.17, 0.13)))
	var water_tool := _new_surface_tool(_material(Color(0.18, 0.36, 0.36)))
	for course in range(2):
		var bottom_y := ground_y + float(course) * 0.27
		var top_y := bottom_y + 0.26
		for segment in range(12):
			var start_angle := float(segment) * TAU / 12.0 + 0.006
			var end_angle := float(segment + 1) * TAU / 12.0 - 0.006
			var tool: SurfaceTool = brick_tools[posmod(segment + course, brick_tools.size())]
			_append_ring_wedge(tool, center, 0.50, 0.72, bottom_y, top_y, start_angle, end_angle)
	_append_cylinder(water_tool, Vector3(center.x, ground_y + 0.34, center.z), 0.48, 0.025, 12)

	# A wooden windlass sits across the well; the rope reaches the bucket inside the ring.
	for x in [-3.82, -2.18]:
		_append_box(wood_tool, Vector3(x, ground_y + 1.00, center.z), Vector3(0.13, 1.46, 0.14))
	_append_rod_between(wood_tool, Vector3(-3.88, ground_y + 1.67, center.z), Vector3(-2.12, ground_y + 1.67, center.z), 0.075)
	_append_rod_between(rope_tool, Vector3(-3.0, ground_y + 1.62, center.z), Vector3(-3.0, ground_y + 0.60, center.z), 0.018)
	_append_frustum(wood_tool, Vector3(-3.0, ground_y + 0.49, center.z), 0.14, 0.20, 0.24, 8)

	var tools: Array = brick_tools
	tools.append(wood_tool)
	tools.append(rope_tool)
	tools.append(water_tool)
	_commit_structure_mesh("GiếngLàng", tools)


func _build_cotton_tree() -> void:
	_add_cylinder("ThânCâyGạo", Vector3(4.0, 1.55, -1.7), 0.38, 3.1, Color(0.34, 0.25, 0.17))
	var branch_a := _add_box("CànhGạo", Vector3(3.4, 2.45, -1.7), Vector3(1.7, 0.16, 0.18), Color(0.34, 0.25, 0.17))
	branch_a.rotation_degrees.z = -25.0
	var branch_b := _add_box("CànhGạo", Vector3(4.55, 2.75, -1.7), Vector3(1.65, 0.16, 0.18), Color(0.34, 0.25, 0.17))
	branch_b.rotation_degrees.z = 26.0
	_add_sphere("TánGạo", Vector3(3.2, 3.5, -1.7), Vector3(1.35, 0.92, 1.15), Color(0.27, 0.48, 0.29))
	_add_sphere("TánGạo", Vector3(4.45, 3.72, -1.75), Vector3(1.45, 1.02, 1.18), Color(0.31, 0.53, 0.31))
	_add_sphere("TánGạo", Vector3(5.45, 3.35, -1.7), Vector3(1.05, 0.85, 1.1), Color(0.27, 0.46, 0.28))
	for blossom in [Vector3(3.1, 4.12, -1.2), Vector3(3.75, 4.45, -1.65), Vector3(4.5, 4.35, -1.1), Vector3(5.15, 4.0, -1.55), Vector3(5.65, 3.56, -1.2), Vector3(3.82, 3.72, -0.82)]:
		_add_sphere("HoaGạo", blossom, Vector3(0.19, 0.19, 0.19), Color(0.73, 0.26, 0.19))
	_add_static_box("VaChạmThânCâyGạo", Vector3(4.0, 1.35, -1.7), Vector3(0.65, 2.7, 0.65))


func _build_bamboo_clusters() -> void:
	# Nhóm tre ven suối (trái bến) và ven ao sen (phải đường đi), mỗi nhóm là 1 BambooCluster
	# instancia từ scene, giữ pixel art lá + shader gió cho thân tre.
	var bamboo_spots := [
		# Bụi lớn ven suối (trái bến đò).
		Vector3(-10.0, 0.0, -1.6),
		# Bụi lớn ven ao sen (phải đường đi vào đình).
		Vector3(8.5, 0.0, 2.5),
	]
	var spot_index := 0
	for spot in bamboo_spots:
		var ground_y := get_height(spot.x, spot.z)
		var cluster := BAMBOO_CLUSTER_SCENE.instantiate()
		cluster.name = "BụiTre_%d" % [spot_index]
		cluster.position = Vector3(spot.x, ground_y, spot.z)
		# Mỗi bụi lớn đủ thân để tạo hình khối rõ, lá to để nhận ra ngay trên điện thoại.
		cluster.stem_count = 7
		cluster.stem_radius = 0.08
		cluster.stem_height = 3.5
		cluster.leaf_size = Vector2(1.8, 1.3)
		cluster.wind_speed = 1.5
		cluster.wind_amp = 0.055
		cluster.wind_frequency = 1.0
		add_child(cluster)
		spot_index += 1


func _build_dock_and_boat() -> void:
	var dock_x := 0.7
	var dock_z_start := -3.25
	var deck_tool := _new_surface_tool(_surface_material(SURFACE_WOOD, Vector2(1.0, 1.0)))
	var support_tool := _new_surface_tool(_material(Color(0.34, 0.25, 0.17)))
	var rope_tool := _new_surface_tool(_material(Color(0.25, 0.20, 0.14)))
	var ladder_tool := _new_surface_tool(_material(Color(0.42, 0.29, 0.18)))
	var plank_offsets := [-0.008, 0.004, 0.010, -0.004, 0.007, -0.010, 0.003, 0.009, -0.005]

	# Nine planks and their small gaps span the original 2.65 by 4.8 m footprint.
	for row in range(plank_offsets.size()):
		var z := dock_z_start - 0.24 - float(row) * 0.54
		var plank_y: float = maxf(get_height(dock_x, z), 0.0) + 0.135 + float(plank_offsets[row])
		_append_box(deck_tool, Vector3(dock_x, plank_y, z), Vector3(2.65, 0.09, 0.48))

	var post_zs := [-3.50, -4.95, -6.45, -7.85]
	var deck_top := 0.18
	for z in post_zs:
		for x in [dock_x - 1.18, dock_x + 1.18]:
			var bed_y := get_height(x, z)
			var post_top := deck_top - 0.04
			_append_cylinder(support_tool, Vector3(x, (bed_y + post_top) * 0.5, z), 0.105, post_top - bed_y, 8)
	for x in [dock_x - 1.10, dock_x + 1.10]:
		_append_box(support_tool, Vector3(x, 0.075, -5.65), Vector3(0.14, 0.12, 4.52))

	# A short ladder drops from the downstream edge into the river.
	for x in [1.72, 1.94]:
		_append_rod_between(ladder_tool, Vector3(x, 0.16, -7.70), Vector3(x, -0.48, -7.95), 0.045)
	for rung in range(4):
		var y := 0.04 - float(rung) * 0.15
		var z := -7.74 - float(rung) * 0.06
		_append_rod_between(ladder_tool, Vector3(1.70, y, z), Vector3(1.96, y, z), 0.028)

	# Build the woven boat as a floating subassembly; its waterline is y=0.
	_boat_root = Node3D.new()
	_boat_root.name = "ThuyềnNan"
	_boat_root.position = Vector3(-3.0, 0.0, -7.4)
	add_child(_boat_root)
	var hull_tool := _new_surface_tool(_surface_material(SURFACE_WOOD, Vector2(1.0, 1.0)))
	var interior_tool := _new_surface_tool(_material(Color(0.25, 0.19, 0.14)))
	var oar_tool := _new_surface_tool(_material(Color(0.72, 0.55, 0.32)))
	_append_boat_hull(hull_tool, interior_tool)
	# Two transverse thwarts and one oar sit above the gunwale.
	for z_offset in [-0.70, 0.70]:
		_append_box(hull_tool, Vector3(0.0, 0.105, z_offset), Vector3(1.02, 0.07, 0.12))
	_append_rod_between(oar_tool, Vector3(-0.72, 0.17, 0.95), Vector3(0.72, 0.17, 0.10), 0.035)
	_append_box(oar_tool, Vector3(0.78, 0.17, 0.04), Vector3(0.22, 0.045, 0.12))
	_commit_child_mesh(_boat_root, "ThânThuyền", [hull_tool, interior_tool, oar_tool])

	# The mooring line joins the west-side dock post to the boat's near gunwale.
	_append_rod_between(rope_tool, Vector3(-0.48, 0.14, -7.85), Vector3(-2.42, 0.13, -7.05), 0.018)
	_commit_structure_mesh("BếnĐò", [deck_tool, support_tool, rope_tool, ladder_tool])
	_add_static_box("VaChạmBến", Vector3(dock_x, 0.16, -5.6), Vector3(2.6, 0.3, 4.7))


func _new_surface_tool(material: Material) -> SurfaceTool:
	var surface_tool := SurfaceTool.new()
	surface_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface_tool.set_material(material)
	return surface_tool


func _commit_structure_mesh(node_name: String, surface_tools: Array) -> MeshInstance3D:
	return _commit_child_mesh(self, node_name, surface_tools)


func _commit_child_mesh(parent: Node3D, node_name: String, surface_tools: Array) -> MeshInstance3D:
	if surface_tools.is_empty():
		return null
	var mesh: ArrayMesh = (surface_tools[0] as SurfaceTool).commit()
	for index in range(1, surface_tools.size()):
		(surface_tools[index] as SurfaceTool).commit(mesh)
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	parent.add_child(instance)
	return instance


func _append_triangle(surface_tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, normal: Vector3) -> void:
	var adjusted_b := b
	var adjusted_c := c
	# Keep vertex winding clockwise from the face so Godot renders the front side.
	if (adjusted_b - a).cross(adjusted_c - a).dot(normal) > 0.0:
		adjusted_b = c
		adjusted_c = b
	var safe_normal := normal.normalized()
	surface_tool.set_normal(safe_normal)
	surface_tool.set_uv(Vector2(0.0, 0.0))
	surface_tool.add_vertex(a)
	surface_tool.set_normal(safe_normal)
	surface_tool.set_uv(Vector2(1.0, 0.0))
	surface_tool.add_vertex(adjusted_b)
	surface_tool.set_normal(safe_normal)
	surface_tool.set_uv(Vector2(0.5, 1.0))
	surface_tool.add_vertex(adjusted_c)


func _append_quad(surface_tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, normal: Vector3) -> void:
	var safe_normal := normal.normalized()
	_append_triangle(surface_tool, a, b, c, safe_normal)
	_append_triangle(surface_tool, a, c, d, safe_normal)


func _append_box(surface_tool: SurfaceTool, center: Vector3, size: Vector3) -> void:
	var half := size * 0.5
	var left := center.x - half.x
	var right := center.x + half.x
	var bottom := center.y - half.y
	var top := center.y + half.y
	var back := center.z - half.z
	var front := center.z + half.z
	_append_quad(surface_tool, Vector3(left, top, back), Vector3(left, top, front), Vector3(right, top, front), Vector3(right, top, back), Vector3.UP)
	_append_quad(surface_tool, Vector3(left, bottom, front), Vector3(left, bottom, back), Vector3(right, bottom, back), Vector3(right, bottom, front), Vector3.DOWN)
	_append_quad(surface_tool, Vector3(left, bottom, front), Vector3(right, bottom, front), Vector3(right, top, front), Vector3(left, top, front), Vector3.BACK)
	_append_quad(surface_tool, Vector3(right, bottom, back), Vector3(left, bottom, back), Vector3(left, top, back), Vector3(right, top, back), Vector3.FORWARD)
	_append_quad(surface_tool, Vector3(right, bottom, front), Vector3(right, bottom, back), Vector3(right, top, back), Vector3(right, top, front), Vector3.RIGHT)
	_append_quad(surface_tool, Vector3(left, bottom, back), Vector3(left, bottom, front), Vector3(left, top, front), Vector3(left, top, back), Vector3.LEFT)


func _append_roof_triangle(surface_tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	var normal := (b - a).cross(c - a).normalized()
	if normal.y < 0.0:
		normal = -normal
	_append_triangle(surface_tool, a, b, c, normal)
	_append_triangle(surface_tool, c, b, a, -normal)


func _append_roof_quad(surface_tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	_append_roof_triangle(surface_tool, a, b, c)
	_append_roof_triangle(surface_tool, a, c, d)


func _append_cylinder(surface_tool: SurfaceTool, center: Vector3, radius: float, height: float, segments: int, top_radius: float = -1.0) -> void:
	var upper_radius := radius if top_radius < 0.0 else top_radius
	var bottom_y := center.y - height * 0.5
	var top_y := center.y + height * 0.5
	for segment in range(segments):
		var angle_a := float(segment) * TAU / float(segments)
		var angle_b := float(segment + 1) * TAU / float(segments)
		var radial_a := Vector2(cos(angle_a), sin(angle_a))
		var radial_b := Vector2(cos(angle_b), sin(angle_b))
		var bottom_a := Vector3(center.x + radial_a.x * radius, bottom_y, center.z + radial_a.y * radius)
		var bottom_b := Vector3(center.x + radial_b.x * radius, bottom_y, center.z + radial_b.y * radius)
		var top_a := Vector3(center.x + radial_a.x * upper_radius, top_y, center.z + radial_a.y * upper_radius)
		var top_b := Vector3(center.x + radial_b.x * upper_radius, top_y, center.z + radial_b.y * upper_radius)
		var side_normal := Vector3(radial_a.x + radial_b.x, 0.0, radial_a.y + radial_b.y).normalized()
		_append_quad(surface_tool, bottom_a, bottom_b, top_b, top_a, side_normal)
		_append_triangle(surface_tool, Vector3(center.x, top_y, center.z), top_a, top_b, Vector3.UP)
		_append_triangle(surface_tool, Vector3(center.x, bottom_y, center.z), bottom_b, bottom_a, Vector3.DOWN)


func _append_frustum(surface_tool: SurfaceTool, center: Vector3, bottom_radius: float, top_radius: float, height: float, segments: int) -> void:
	_append_cylinder(surface_tool, center, bottom_radius, height, segments, top_radius)


func _append_rod_between(surface_tool: SurfaceTool, start: Vector3, finish: Vector3, radius: float, segments: int = 6) -> void:
	var axis := (finish - start).normalized()
	var side := axis.cross(Vector3.UP)
	if side.length_squared() < 0.001:
		side = axis.cross(Vector3.RIGHT)
	side = side.normalized()
	var forward := axis.cross(side).normalized()
	for segment in range(segments):
		var angle_a := float(segment) * TAU / float(segments)
		var angle_b := float(segment + 1) * TAU / float(segments)
		var radial_a := side * cos(angle_a) + forward * sin(angle_a)
		var radial_b := side * cos(angle_b) + forward * sin(angle_b)
		_append_quad(
			surface_tool,
			start + radial_a * radius,
			start + radial_b * radius,
			finish + radial_b * radius,
			finish + radial_a * radius,
			(radial_a + radial_b).normalized()
		)
	_append_triangle(surface_tool, start, start + side * radius, start + forward * radius, -axis)
	_append_triangle(surface_tool, finish, finish + forward * radius, finish + side * radius, axis)


func _append_ring_wedge(surface_tool: SurfaceTool, center: Vector3, inner_radius: float, outer_radius: float, bottom_y: float, top_y: float, start_angle: float, end_angle: float) -> void:
	var out_a := Vector2(cos(start_angle), sin(start_angle))
	var out_b := Vector2(cos(end_angle), sin(end_angle))
	var outer_bottom_a := Vector3(center.x + out_a.x * outer_radius, bottom_y, center.z + out_a.y * outer_radius)
	var outer_bottom_b := Vector3(center.x + out_b.x * outer_radius, bottom_y, center.z + out_b.y * outer_radius)
	var outer_top_a := Vector3(center.x + out_a.x * outer_radius, top_y, center.z + out_a.y * outer_radius)
	var outer_top_b := Vector3(center.x + out_b.x * outer_radius, top_y, center.z + out_b.y * outer_radius)
	var inner_bottom_a := Vector3(center.x + out_a.x * inner_radius, bottom_y, center.z + out_a.y * inner_radius)
	var inner_bottom_b := Vector3(center.x + out_b.x * inner_radius, bottom_y, center.z + out_b.y * inner_radius)
	var inner_top_a := Vector3(center.x + out_a.x * inner_radius, top_y, center.z + out_a.y * inner_radius)
	var inner_top_b := Vector3(center.x + out_b.x * inner_radius, top_y, center.z + out_b.y * inner_radius)
	_append_quad(surface_tool, outer_top_a, outer_top_b, inner_top_b, inner_top_a, Vector3.UP)
	_append_quad(surface_tool, outer_bottom_a, outer_bottom_b, outer_top_b, outer_top_a, Vector3(out_a.x + out_b.x, 0.0, out_a.y + out_b.y))
	_append_quad(surface_tool, inner_bottom_b, inner_bottom_a, inner_top_a, inner_top_b, Vector3(-out_a.x - out_b.x, 0.0, -out_a.y - out_b.y))
	_append_quad(surface_tool, inner_bottom_a, outer_bottom_a, outer_top_a, inner_top_a, Vector3(-out_a.y, 0.0, out_a.x))
	_append_quad(surface_tool, outer_bottom_b, inner_bottom_b, inner_top_b, outer_top_b, Vector3(out_b.y, 0.0, -out_b.x))


func _append_boat_hull(hull_tool: SurfaceTool, interior_tool: SurfaceTool) -> void:
	var stations := [
		Vector2(-2.10, 0.015), Vector2(-1.78, 0.34), Vector2(-1.15, 0.53),
		Vector2(0.0, 0.60), Vector2(1.15, 0.53), Vector2(1.78, 0.34), Vector2(2.10, 0.015),
	]
	for index in range(stations.size() - 1):
		var z_a: float = stations[index].x
		var z_b: float = stations[index + 1].x
		var width_a: float = stations[index].y
		var width_b: float = stations[index + 1].y
		for side in [-1.0, 1.0]:
			var keel_a := Vector3(side * width_a * 0.32, -0.30, z_a)
			var keel_b := Vector3(side * width_b * 0.32, -0.30, z_b)
			var chine_a := Vector3(side * width_a * 0.78, -0.17, z_a)
			var chine_b := Vector3(side * width_b * 0.78, -0.17, z_b)
			var rim_a := Vector3(side * width_a, 0.12, z_a)
			var rim_b := Vector3(side * width_b, 0.12, z_b)
			var side_normal := Vector3(side, 0.22, 0.0).normalized()
			_append_quad(hull_tool, keel_a, keel_b, chine_b, chine_a, side_normal)
			_append_quad(hull_tool, chine_a, chine_b, rim_b, rim_a, side_normal)
			_append_quad(interior_tool, chine_a + Vector3(0.0, 0.025, 0.0), rim_a - Vector3(side * 0.05, 0.025, 0.0), rim_b - Vector3(side * 0.05, 0.025, 0.0), chine_b + Vector3(0.0, 0.025, 0.0), -side_normal)
			var rim_inner_a := Vector3(side * (width_a - 0.08), 0.12, z_a)
			var rim_inner_b := Vector3(side * (width_b - 0.08), 0.12, z_b)
			_append_quad(hull_tool, rim_a, rim_b, rim_inner_b, rim_inner_a, Vector3.UP)
		var bottom_a := Vector3(-width_a * 0.32, -0.30, z_a)
		var bottom_b := Vector3(width_a * 0.32, -0.30, z_a)
		var next_bottom_a := Vector3(-width_b * 0.32, -0.30, z_b)
		var next_bottom_b := Vector3(width_b * 0.32, -0.30, z_b)
		_append_quad(hull_tool, bottom_a, next_bottom_a, next_bottom_b, bottom_b, Vector3.DOWN)
	_append_box(interior_tool, Vector3(0.0, -0.12, 0.0), Vector3(0.62, 0.06, 3.20))


func _build_lotus_pond() -> void:
	_add_box("BờAoSen", Vector3(7.0, 0.035, 2.7), Vector3(4.5, 0.12, 3.8), Color(0.70, 0.62, 0.41))
	var pond := _add_box("AoSen", Vector3(7.0, 0.11, 2.7), Vector3(3.95, 0.045, 3.25), Color.WHITE)
	pond.material_override = _surface_material(SURFACE_WATER, Vector2(1.0, 1.0))
	for pad in [Vector3(5.7, 0.2, 1.8), Vector3(6.7, 0.2, 2.2), Vector3(7.8, 0.2, 1.7), Vector3(6.0, 0.2, 3.2), Vector3(7.7, 0.2, 3.45), Vector3(8.2, 0.2, 2.7)]:
		_add_cylinder("LáSen", pad, 0.38, 0.055, Color(0.33, 0.55, 0.31))
	_add_sphere("HoaSen", Vector3(6.7, 0.42, 2.2), Vector3(0.16, 0.2, 0.16), Color(0.82, 0.48, 0.54))
	_add_sphere("HoaSen", Vector3(7.8, 0.42, 3.45), Vector3(0.16, 0.2, 0.16), Color(0.84, 0.55, 0.58))


func _build_small_details() -> void:
	_add_box("BảngTin", Vector3(-1.95, 0.95, 4.65), Vector3(1.05, 1.2, 0.14), Color(0.42, 0.29, 0.18))
	_add_box("MặtBảng", Vector3(-1.95, 1.0, 4.55), Vector3(0.83, 0.74, 0.035), Color(0.79, 0.69, 0.47))
	_add_cylinder("ChumSành", Vector3(-5.0, 0.43, 3.8), 0.36, 0.82, Color(0.55, 0.34, 0.24))
	_add_cylinder("GiỏTre", Vector3(2.8, 0.32, -2.7), 0.31, 0.48, Color(0.69, 0.50, 0.29))
	_add_box("BóRơm", Vector3(-8.4, 0.34, 3.4), Vector3(0.95, 0.58, 0.75), Color(0.72, 0.59, 0.32))
	for i in range(6):
		var x := -8.6 + float(i) * 0.62
		_add_box("CọcHàngRào", Vector3(x, 0.43, -0.7), Vector3(0.11, 0.86, 0.11), Color(0.43, 0.32, 0.21))
	_add_box("ThanhHàngRào", Vector3(-7.05, 0.68, -0.7), Vector3(3.8, 0.11, 0.11), Color(0.49, 0.37, 0.24))
	_add_box("BànNướcChè", Vector3(2.5, 0.44, 4.35), Vector3(0.95, 0.12, 0.75), Color(0.48, 0.33, 0.21))
	_add_cylinder("ẤmTrà", Vector3(2.55, 0.68, 4.35), 0.2, 0.34, Color(0.47, 0.30, 0.22))


func _build_visual_landmarks() -> void:
	_build_fisher_npc()
	_refresh_ambient_fish_marker()


func _refresh_ambient_fish_marker() -> void:
	if _ambient_fish_texture == null:
		return
	if _fish_marker == null:
		_fish_marker = _add_animal_billboard("CáRôDướiBến", _ambient_fish_texture, Vector3(0.7, 0.42, -6.45), Vector2(0.92, 0.46))
		var fish_material := _fish_marker.material_override as StandardMaterial3D
		fish_material.albedo_color = Color(0.72, 0.84, 0.74, 0.8)
		fish_material.uv1_scale = Vector3(0.25, 1.0 / 3.0, 1.0)
		fish_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	else:
		var fish_material := _fish_marker.material_override as StandardMaterial3D
		fish_material.albedo_texture = _ambient_fish_texture


func _build_fisher_npc() -> void:
	var center := Vector3(3.15, 0.0, 4.2)
	_add_box("BácTư_ÁoNâu", center + Vector3(0.0, 0.73, 0.0), Vector3(0.42, 0.62, 0.30), Color(0.42, 0.30, 0.20))
	_add_sphere("BácTư_Đầu", center + Vector3(0.0, 1.18, 0.0), Vector3(0.30, 0.34, 0.28), Color(0.79, 0.59, 0.42))
	_add_cylinder("BácTư_Nón", center + Vector3(0.0, 1.39, 0.0), 0.24, 0.10, Color(0.67, 0.52, 0.31))
	_add_box("BácTư_TayTrái", center + Vector3(-0.28, 0.74, 0.0), Vector3(0.14, 0.48, 0.15), Color(0.42, 0.30, 0.20))
	_add_box("BácTư_TayPhải", center + Vector3(0.28, 0.74, 0.0), Vector3(0.14, 0.48, 0.15), Color(0.42, 0.30, 0.20))
	_add_box("BácTư_Quần", center + Vector3(0.0, 0.25, 0.0), Vector3(0.34, 0.30, 0.24), Color(0.29, 0.30, 0.24))
	_add_cylinder("BácTư_GiàyTrái", center + Vector3(-0.11, 0.07, 0.02), 0.09, 0.12, Color(0.25, 0.20, 0.16))
	_add_cylinder("BácTư_GiàyPhải", center + Vector3(0.11, 0.07, 0.02), 0.09, 0.12, Color(0.25, 0.20, 0.16))
	var name_label := Label3D.new()
	name_label.name = "TênBácTư"
	name_label.text = "BÁC TƯ"
	name_label.position = center + Vector3(0.0, 1.72, 0.0)
	name_label.font_size = 24
	name_label.pixel_size = 0.004
	name_label.modulate = Color(0.22, 0.18, 0.12)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(name_label)


func _add_animal_billboard(node_name: String, texture: Texture2D, world_position: Vector3, size: Vector2) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var quad := QuadMesh.new()
	quad.size = size
	instance.mesh = quad
	instance.position = world_position
	var material := StandardMaterial3D.new()
	material.albedo_texture = texture
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	instance.material_override = material
	add_child(instance)
	return instance


func _add_path(start: Vector2, finish: Vector2, width: float) -> void:
	var direction := finish - start
	var length := direction.length()
	var angle := atan2(direction.x, direction.y)
	var center := (start + finish) * 0.5
	var foundation := _add_box("ĐườngĐất", Vector3(center.x, 0.035, center.y), Vector3(width + 0.22, 0.08, length), Color(0.42, 0.33, 0.23))
	foundation.rotation.y = angle
	var path := _add_box("LốiĐi", Vector3(center.x, 0.085, center.y), Vector3(width, 0.055, length), Color(0.69, 0.55, 0.36))
	path.rotation.y = angle


func _add_box(node_name: String, world_position: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var box := BoxMesh.new()
	box.size = size
	instance.mesh = box
	instance.position = world_position
	instance.material_override = _material(color)
	add_child(instance)
	return instance


func _add_static_box(node_name: String, world_position: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = world_position
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)


func _add_cylinder(node_name: String, world_position: Vector3, radius: float, height: float, color: Color) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = radius
	cylinder.bottom_radius = radius
	cylinder.height = height
	cylinder.radial_segments = 8
	instance.mesh = cylinder
	instance.position = world_position
	instance.material_override = _material(color)
	add_child(instance)
	return instance


func _add_sphere(node_name: String, world_position: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var sphere := SphereMesh.new()
	sphere.radius = 0.5
	sphere.height = 1.0
	sphere.radial_segments = 8
	sphere.rings = 4
	instance.mesh = sphere
	instance.position = world_position
	instance.scale = size
	instance.material_override = _material(color)
	add_child(instance)
	return instance


func _material(color: Color) -> ShaderMaterial:
	var key := color.to_html()
	if _materials.has(key):
		return _materials[key] as ShaderMaterial
	var material := ShaderMaterial.new()
	material.shader = PROCEDURAL_MAP_SHADER
	material.set_shader_parameter("surface_style", SURFACE_SOLID)
	material.set_shader_parameter("base_color", color)
	material.set_shader_parameter("accent_color", color)
	material.set_shader_parameter("pattern_scale", Vector2.ONE)
	_materials[key] = material
	return material


func _surface_material(surface_type: int, pattern_scale: Vector2) -> ShaderMaterial:
	var cache_key := "%d:%s" % [surface_type, pattern_scale]
	if _surface_materials.has(cache_key):
		return _surface_materials[cache_key] as ShaderMaterial
	var material := ShaderMaterial.new()
	material.shader = PROCEDURAL_MAP_SHADER
	var base_color := Color(0.31, 0.39, 0.26)
	var accent_color := Color(0.48, 0.54, 0.34)
	match surface_type:
		SURFACE_GROUND:
			base_color = Color(0.31, 0.39, 0.26)
			accent_color = Color(0.48, 0.54, 0.34)
		SURFACE_WATER:
			base_color = Color(0.12, 0.34, 0.37)
			accent_color = Color(0.31, 0.56, 0.52)
		SURFACE_ROOF:
			base_color = Color(0.48, 0.20, 0.16)
			accent_color = Color(0.69, 0.34, 0.24)
		SURFACE_WOOD:
			base_color = Color(0.31, 0.21, 0.14)
			accent_color = Color(0.52, 0.36, 0.22)
		SURFACE_RIVERBED:
			base_color = Color(0.35, 0.38, 0.31)
			accent_color = Color(0.50, 0.47, 0.36)
		SURFACE_RICE:
			base_color = Color(0.32, 0.47, 0.24)
			accent_color = Color(0.60, 0.68, 0.35)
	material.set_shader_parameter("surface_style", surface_type)
	material.set_shader_parameter("base_color", base_color)
	material.set_shader_parameter("accent_color", accent_color)
	material.set_shader_parameter("pattern_scale", pattern_scale)
	_surface_materials[cache_key] = material
	return material
