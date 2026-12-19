extends Node3D
## Bụi tre chuẩn cho map làng quê Bắc Bộ.
## - Thân tre: CylinderMesh + shader gió (vertex animation), gốc đứng yên, đỉnh dao động.
## - Tán lá: 4 khung pixel art (từ Sprite Studio) được animate bằng _process,
##   mỗi khung là 1 MeshInstance3D billboard cùng vị trí, chỉ hiển thị 1 khung mỗi lúc.
## Dùng lại cho nhiều bụi tre bằng cách đặt position/scale khác nhau.

@export var stem_count: int = 5
@export var stem_radius: float = 0.07
@export var stem_height: float = 3.4
@export var leaf_size: Vector2 = Vector2(1.6, 1.2)
@export var wind_speed: float = 1.5
@export var wind_amp: float = 0.05
@export var wind_frequency: float = 1.0

const BAMBOO_WIND_SHADER: Shader = preload("res://module/maps/map_tan_thu/environment/bamboo_wind.gdshader")
const BAMBOO_FRAMES: Array[Texture2D] = [
	preload("res://module/maps/map_tan_thu/environment/bamboo_frame_1.png"),
	preload("res://module/maps/map_tan_thu/environment/bamboo_frame_2.png"),
	preload("res://module/maps/map_tan_thu/environment/bamboo_frame_3.png"),
	preload("res://module/maps/map_tan_thu/environment/bamboo_frame_4.png"),
]

const FRAME_DURATION := 0.12  # 8 fps -> 0.125s, dùng 0.12 cho mượt

var _stems: Array[MeshInstance3D] = []
# Mỗi phần tử là một nhóm lá tại 1 vị trí: {position, frames: Array[MeshInstance3D]}
var _leaf_groups: Array[Dictionary] = []
var _animation_time := 0.0


func _ready() -> void:
	_build_stems()
	_build_leaves()


func _process(delta: float) -> void:
	_animation_time += delta
	# Cập nhật uniform gió cho toàn bộ thân tre (vertex shader dùng TIME, nhưng cập nhật uniform
	# giữ amplitude/tốc độ đồng bộ với các tham số xuất từ editor).
	var wind_mat: ShaderMaterial
	for stem in _stems:
		wind_mat = stem.material_override as ShaderMaterial
		if wind_mat != null:
			wind_mat.set_shader_parameter("wind_speed", wind_speed)
			wind_mat.set_shader_parameter("wind_amp", wind_amp)
			wind_mat.set_shader_parameter("wind_frequency", wind_frequency)

	# Animate lá: tính khung hiện tại, chỉ hiển thị 1 khung trong 4 tại mỗi nhóm lá.
	var frame_index := int(floor(_animation_time / FRAME_DURATION)) % BAMBOO_FRAMES.size()
	for group in _leaf_groups:
		var frames := group["frames"] as Array[MeshInstance3D]
		for f in range(frames.size()):
			frames[f].visible = (f == frame_index)


func _build_stems() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	for i in range(stem_count):
		var stem := MeshInstance3D.new()
		stem.name = "ThanhTre_%d" % [i]
		var mesh := CylinderMesh.new()
		mesh.top_radius = stem_radius
		mesh.bottom_radius = stem_radius
		mesh.height = stem_height
		mesh.radial_segments = 8
		stem.mesh = mesh
		# Vị trí ngẫu nhiên trong một khuôn bụi nhỏ, gốc chạm mặt đất (y = 0).
		var rx := rng.randf_range(-0.45, 0.45)
		var rz := rng.randf_range(-0.45, 0.45)
		var ry := stem_height * 0.5
		stem.position = Vector3(rx, ry, rz)
		# Mỗi thân nghiêng nhẹ khác hướng để bụi tre tự nhiên.
		stem.rotation_degrees = Vector3(rng.randf_range(-6, 6), 0.0, rng.randf_range(-10, 10))
		var mat := ShaderMaterial.new()
		mat.shader = BAMBOO_WIND_SHADER
		mat.set_shader_parameter("base_color", Color(0.24, 0.42, 0.27, 1.0))
		mat.set_shader_parameter("wind_speed", wind_speed)
		mat.set_shader_parameter("wind_amp", wind_amp)
		mat.set_shader_parameter("wind_frequency", wind_frequency)
		stem.material_override = mat
		add_child(stem)
		_stems.append(stem)


func _build_leaves() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 998877
	var leaf_count := 6
	for i in range(leaf_count):
		# Vị trí tán lá cao trên đỉnh thân, rải đều quanh.
		var angle := float(i) / float(leaf_count) * TAU
		var radius := rng.randf_range(0.55, 0.95)
		var lx := cos(angle) * radius + rng.randf_range(-0.15, 0.15)
		var lz := sin(angle) * radius + rng.randf_range(-0.15, 0.15)
		var ly := stem_height + rng.randf_range(0.2, 0.8)
		var pos := Vector3(lx, ly, lz)

		var group := {
			"position": pos,
			"frames": []
		}
		# Tạo 4 mesh (mỗi khung animation 1 texture), cùng vị trí & billboard.
		for f in range(BAMBOO_FRAMES.size()):
			var leaf := MeshInstance3D.new()
			leaf.name = "TanTre_%d_Frame%d" % [i, f + 1]
			var quad := QuadMesh.new()
			quad.size = leaf_size
			leaf.mesh = quad
			var mat := StandardMaterial3D.new()
			mat.albedo_texture = BAMBOO_FRAMES[f]
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
			mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			leaf.material_override = mat
			leaf.position = pos
			# billboard_mode = BILLBOARD_ENABLED tự xoay quad về phía camera nên không cần look_at.
			# Chỉ hiển thị khung đầu tiên lúc khởi tạo.
			leaf.visible = (f == 0)
			add_child(leaf)
			group["frames"].append(leaf)

		_leaf_groups.append(group)
