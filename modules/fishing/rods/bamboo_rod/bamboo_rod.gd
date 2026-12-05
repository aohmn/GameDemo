class_name BambooRod
extends FishingRod

@export var max_durability: float = 100.0

var durability: float = 100.0


func _ready() -> void:
	durability = max_durability
	super._ready()


func is_usable() -> bool:
	return durability > 0.0


func consume_durability(amount: float) -> bool:
	durability = maxf(0.0, durability - maxf(0.0, amount))
	return is_usable()


func repair(amount: float = -1.0) -> void:
	if amount < 0.0:
		durability = max_durability
	else:
		durability = minf(max_durability, durability + amount)


func get_durability_ratio() -> float:
	if max_durability <= 0.0:
		return 0.0
	return clampf(durability / max_durability, 0.0, 1.0)


func cast_to(target_position: Vector3) -> void:
	if not is_usable():
		return
	super.cast_to(target_position)


func _build_rod_mesh() -> void:
	_rod_material = StandardMaterial3D.new()
	_rod_material.vertex_color_use_as_albedo = true
	_rod_material.roughness = 0.72
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var grip_color := Color(0.22, 0.14, 0.09)
	var bamboo_light := Color(0.56, 0.48, 0.24)
	var bamboo_node := Color(0.36, 0.29, 0.14)
	var metal := Color(0.68, 0.70, 0.72)
	_add_segment(tool, -0.50, -0.28, 0.028, 0.026, grip_color)
	_add_segment(tool, -0.28, -0.02, 0.024, 0.021, bamboo_light)
	_add_segment(tool, -0.02, 0.01, 0.023, 0.023, bamboo_node)
	_add_segment(tool, 0.01, 0.26, 0.020, 0.016, bamboo_light)
	_add_segment(tool, 0.26, 0.28, 0.018, 0.018, bamboo_node)
	_add_segment(tool, 0.28, 0.52, 0.015, 0.009, bamboo_light)
	_add_segment(tool, 0.52, 0.55, 0.011, 0.011, metal)
	tool.generate_normals()
	_rod_mesh = MeshInstance3D.new()
	_rod_mesh.name = "BambooRodMesh"
	_rod_mesh.mesh = tool.commit()
	_rod_mesh.material_override = _rod_material
	_rod_mesh.position = Vector3(0.34, 0.9, 0.16)
	_rod_mesh.rotation.z = -0.58
	add_child(_rod_mesh)
	_rod_tip = Node3D.new()
	_rod_tip.name = "RodTip"
	_rod_tip.position = Vector3(0.0, 0.55, 0.0)
	_rod_mesh.add_child(_rod_tip)


func _build_animations() -> void:
	super._build_animations()
	var library := AnimationLibrary.new()
	library.add_animation(&"idle", _make_rot_anim(0.5, Vector3(0.0, 0.0, -0.58), Vector3(0.02, 0.0, -0.56), true))
	library.add_animation(&"cast", _make_rot_anim(0.35, Vector3(-0.35, 0.0, -0.58), Vector3(0.28, 0.0, -0.58), false))
	library.add_animation(&"pull", _make_rot_anim(0.25, Vector3(0.15, 0.0, -0.58), Vector3(-0.18, 0.0, -0.58), true))
	library.add_animation(&"catch", _make_rot_anim(0.4, Vector3(-0.25, 0.0, -0.58), Vector3(-0.05, 0.0, -0.45), false))
	_anim_player.add_animation_library(&"", library)


func _make_rot_anim(duration: float, from_rot: Vector3, to_rot: Vector3, loop: bool) -> Animation:
	var anim := Animation.new()
	anim.length = duration
	anim.loop_mode = Animation.LOOP_PINGPONG if loop else Animation.LOOP_NONE
	var track: int = anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(track, NodePath("BambooRodMesh:rotation"))
	anim.track_insert_key(track, 0.0, from_rot)
	anim.track_insert_key(track, duration, to_rot)
	return anim


func _add_segment(tool: SurfaceTool, y0: float, y1: float, r0: float, r1: float, color: Color) -> void:
	var segs: int = 8
	for i: int in range(segs):
		var a0: float = TAU * float(i) / float(segs)
		var a1: float = TAU * float(i + 1) / float(segs)
		var b0 := Vector3(cos(a0) * r0, y0, sin(a0) * r0)
		var b1 := Vector3(cos(a1) * r0, y0, sin(a1) * r0)
		var t0 := Vector3(cos(a0) * r1, y1, sin(a0) * r1)
		var t1 := Vector3(cos(a1) * r1, y1, sin(a1) * r1)
		for v: Vector3 in [b0, b1, t1, b0, t1, t0]:
			tool.set_color(color)
			tool.add_vertex(v)
