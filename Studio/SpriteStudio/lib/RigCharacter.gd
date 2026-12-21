extends Node3D
class_name RigCharacter
## Dựng bộ xương 2.5D từ rig.json (rig-build.mjs, format "sprite-studio-rig" 2.0).
## Mỗi xương = 1 Node3D xoay quanh khớp; mỗi mảnh = 1 Sprite3D lấy region_rect từ atlas.png.
## Tự chọn 1 trong 8 góc theo camera (mảnh W/SW/NW lật từ E/SE/NE), chạy clip pose (idle/walk/...).
##
## Cách dùng: tạo Node3D, gắn script này, đặt rig_json_path (atlas.png để cùng thư mục với rig.json).
## Hướng mặt logic của nhân vật = -Z của node này (xoay node để quay mặt). play("walk") để đổi clip.
## Export game: thêm *.json vào Export > Resources > Filters to export non-resource files.

signal clip_finished(clip_name: String)

@export_file("*.json") var rig_json_path: String = "res://rig.json"
@export var atlas_texture: Texture2D
## 1 pixel sprite = bao nhiêu mét (chiều cao nhân vật ≈ canvas_h * pixel_size).
@export var pixel_size: float = 0.03125
## Khoảng cách z giữa các lớp (m) để mảnh trước/sau không z-fight.
@export var z_step: float = 0.004
@export var current_clip: String = "idle"
@export var playing: bool = true
@export var speed_scale: float = 1.0
## Nội suy mượt giữa các frame pose (tắt = giữ nét pixel từng frame).
@export var smooth: bool = false
@export var shaded: bool = false
## Bật nếu thấy trái/phải bị ngược (E <-> W).
@export var swap_sides: bool = false

const ANGLE_ORDER: Array[String] = ["S", "SE", "E", "NE", "N", "NW", "W", "SW"]

var _rig: Dictionary = {}
var _clips: Dictionary = {}
var _tex: Texture2D
var _visual: Node3D
var _bones: Dictionary = {}       # id -> Node3D
var _sprites: Dictionary = {}     # id -> Sprite3D
var _rest_local: Dictionary = {}  # id -> Vector2 (px, y xuống): khớp so với khớp cha (gốc: so với anchor), tính lại theo góc
var _parent_of: Dictionary = {}   # id -> id xương cha
var _sprite_xy: Dictionary = {}   # id -> Vector2 (m): vị trí tâm sprite so với khớp
var _has_region: Dictionary = {}  # id -> bool
var _angle: String = ""
var _src: String = "S"
var _flip: bool = false
var _t: float = 0.0
var _finished_emitted: bool = false


func _ready() -> void:
	if not FileAccess.file_exists(rig_json_path):
		push_warning("RigCharacter: không thấy %s" % rig_json_path)
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(rig_json_path))
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("RigCharacter: rig.json hỏng")
		return
	_rig = parsed
	_clips = _rig.get("clips", {})
	_tex = atlas_texture
	if _tex == null:
		var atlas_path: String = rig_json_path.get_base_dir().path_join(str(_rig.get("atlas", "atlas.png")))
		_tex = load(atlas_path) as Texture2D
	if _tex == null:
		push_warning("RigCharacter: không nạp được atlas")
		return
	_build()
	_set_angle("S")
	_refresh()


func play(clip_name: String, restart: bool = false) -> void:
	if clip_name == current_clip and not restart:
		return
	current_clip = clip_name
	_t = 0.0
	_finished_emitted = false


func _anchor() -> Vector2:
	var canvas: Dictionary = _rig.get("canvas", {})
	return _vec(canvas.get("anchor", [32, 58]))


func _vec(v: Variant) -> Vector2:
	if typeof(v) == TYPE_ARRAY and (v as Array).size() >= 2:
		var arr: Array = v
		return Vector2(float(arr[0]), float(arr[1]))
	return Vector2.ZERO


func _build() -> void:
	_visual = Node3D.new()
	_visual.name = "Visual"
	add_child(_visual)
	var parts: Dictionary = _rig.get("parts", {})
	var order: Array = _rig.get("order", parts.keys())
	for id_v in order:
		var id: String = str(id_v)
		if not parts.has(id):
			continue
		var p: Dictionary = parts[id]
		var parent_node: Node3D = _visual
		var parent_v: Variant = p.get("parent", null)
		if parent_v != null and _bones.has(str(parent_v)):
			parent_node = _bones[str(parent_v)]
			_parent_of[id] = str(parent_v)
		var bone := Node3D.new()
		bone.name = id
		parent_node.add_child(bone)
		_bones[id] = bone
		var spr := Sprite3D.new()
		spr.name = id + "_sprite"
		spr.texture = _tex
		spr.region_enabled = true
		spr.centered = true
		spr.shaded = shaded
		spr.pixel_size = pixel_size
		spr.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		spr.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		bone.add_child(spr)
		_sprites[id] = spr


func _set_angle(ang: String) -> void:
	_angle = ang
	var amap: Dictionary = _rig.get("angleMap", {})
	var info: Dictionary = amap.get(ang, {"source": "S", "flipX": false})
	_src = str(info.get("source", "S"))
	_flip = bool(info.get("flipX", false))
	var parts: Dictionary = _rig.get("parts", {})
	var sx: float = -1.0 if _flip else 1.0
	for id in _sprites.keys():
		var spr: Sprite3D = _sprites[id]
		var p: Dictionary = parts[id]
		var parent_joint: Vector2 = _anchor()
		if _parent_of.has(id):
			parent_joint = _joint(str(_parent_of[id]), _src)
		_rest_local[id] = _joint(str(id), _src) - parent_joint
		var regions: Dictionary = p.get("regions", {})
		if not regions.has(_src):
			_has_region[id] = false
			continue
		_has_region[id] = true
		var reg: Dictionary = regions[_src]
		var r: Array = reg.get("rect", [0, 0, 1, 1])
		spr.region_rect = Rect2(float(r[0]), float(r[1]), float(r[2]), float(r[3]))
		spr.flip_h = _flip
		# auto-trim: region chỉ là phần có pixel, pivot phải tính theo gốc vùng đã cắt
		var trim: Vector2 = _vec(reg.get("trimOffset", [0, 0]))
		var piv: Vector2 = _vec(reg.get("pivot", p.get("pivot", [0, 0]))) - trim
		var c := Vector2(float(r[2]) * 0.5 - piv.x, float(r[3]) * 0.5 - piv.y)
		_sprite_xy[id] = Vector2(c.x * sx * pixel_size, -c.y * pixel_size)


# Khớp (tọa độ canvas) của xương ở 1 góc nguồn: ưu tiên regions[góc].joint, không có thì joint chung.
func _joint(id: String, src: String) -> Vector2:
	var parts: Dictionary = _rig.get("parts", {})
	if not parts.has(id):
		return Vector2.ZERO
	var p: Dictionary = parts[id]
	var regions: Dictionary = p.get("regions", {})
	if regions.has(src):
		var reg: Dictionary = regions[src]
		if reg.has("joint"):
			return _vec(reg["joint"])
	return _vec(p.get("joint", [0, 0]))


func _face_camera() -> void:
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		return
	var to_cam: Vector3 = cam.global_position - global_position
	to_cam.y = 0.0
	if to_cam.length_squared() < 0.0001:
		return
	to_cam = to_cam.normalized()
	# Visual luôn quay mặt phẳng sprite về camera (billboard trục Y thủ công để xương xoay Z đúng).
	_visual.global_rotation = Vector3(0.0, atan2(to_cam.x, to_cam.z), 0.0)
	var fwd: Vector3 = -global_transform.basis.z
	fwd.y = 0.0
	if fwd.length_squared() < 0.0001:
		return
	fwd = fwd.normalized()
	var ang: float = fwd.signed_angle_to(to_cam, Vector3.UP)
	var sgn: float = 1.0 if swap_sides else -1.0
	var idx: int = int(round(sgn * ang / (PI * 0.25))) & 7
	var ang_name: String = ANGLE_ORDER[idx]
	if ang_name != _angle:
		_set_angle(ang_name)


func _process(delta: float) -> void:
	if _bones.is_empty():
		return
	_face_camera()
	var clip: Dictionary = _get_clip()
	var frames: Array = clip.get("frames", [])
	if playing and not frames.is_empty():
		_t += delta * speed_scale * float(clip.get("fps", 8))
		var loop_on: bool = bool(clip.get("loop", true))
		if not loop_on and _t >= float(frames.size() - 1):
			_t = float(frames.size() - 1)
			if not _finished_emitted:
				_finished_emitted = true
				clip_finished.emit(current_clip)
	_refresh()


func _get_clip() -> Dictionary:
	var key: String = current_clip + "@" + _src
	if _clips.has(key):
		return _clips[key]
	if _clips.has(current_clip):
		return _clips[current_clip]
	return {}


func _refresh() -> void:
	var clip: Dictionary = _get_clip()
	var frames: Array = clip.get("frames", [])
	var pa: Dictionary = {}
	var pb: Dictionary = {}
	var k: float = 0.0
	var n: int = frames.size()
	if n > 0:
		var loop_on: bool = bool(clip.get("loop", true))
		var fi: int = int(floor(_t))
		k = _t - floorf(_t)
		var i0: int = posmod(fi, n) if loop_on else mini(fi, n - 1)
		var i1: int = posmod(fi + 1, n) if loop_on else mini(fi + 1, n - 1)
		pa = frames[i0]
		pb = frames[i1]
		if not smooth:
			k = 0.0
	_apply_pose(pa, pb, k)


func _norm(v: Variant) -> Dictionary:
	if typeof(v) == TYPE_DICTIONARY:
		return v
	if typeof(v) == TYPE_FLOAT or typeof(v) == TYPE_INT:
		return {"rotate": float(v)}
	return {}


func _num(d: Dictionary, key: String, fallback: float) -> float:
	var v: Variant = d.get(key, fallback)
	if typeof(v) == TYPE_FLOAT or typeof(v) == TYPE_INT:
		return float(v)
	return fallback


func _translate_of(d: Dictionary) -> Vector2:
	return _vec(d.get("translate", null))


func _scale_of(d: Dictionary) -> Vector2:
	var v: Variant = d.get("scale", null)
	if typeof(v) == TYPE_ARRAY and (v as Array).size() >= 2:
		return _vec(v)
	if typeof(v) == TYPE_FLOAT or typeof(v) == TYPE_INT:
		return Vector2(float(v), float(v))
	return Vector2.ONE


func _apply_pose(pose_a: Dictionary, pose_b: Dictionary, k: float) -> void:
	var parts: Dictionary = _rig.get("parts", {})
	var sx: float = -1.0 if _flip else 1.0
	for id in _bones.keys():
		var bone: Node3D = _bones[id]
		var spr: Sprite3D = _sprites[id]
		var a: Dictionary = _norm(pose_a.get(id, {}))
		var b: Dictionary = _norm(pose_b.get(id, {}))
		var rest: Vector2 = _rest_local[id]
		var tra: Vector2 = _translate_of(a).lerp(_translate_of(b), k)
		var rot: float = lerpf(_num(a, "rotate", 0.0), _num(b, "rotate", 0.0), k)
		var sc: Vector2 = _scale_of(a).lerp(_scale_of(b), k)
		var kx: float = -sc.x if bool(a.get("flipX", false)) else sc.x
		bone.position = Vector3((rest.x + tra.x) * sx * pixel_size, -(rest.y + tra.y) * pixel_size, 0.0)
		# engine: rotate dương = chiều kim đồng hồ trên màn hình; Godot +Z hướng ra người xem nên dấu ngược (lật gương thì đảo lại).
		var rad: float = deg_to_rad(rot)
		bone.rotation = Vector3(0.0, 0.0, rad if _flip else -rad)
		bone.scale = Vector3(kx, sc.y, 1.0)
		var p: Dictionary = parts[id]
		var zb: Dictionary = p.get("zByAngle", {})
		var z: float = _num(p, "z", 0.0)
		if zb.has(_angle):
			z = _num(zb, _angle, z)
		elif zb.has(_src):
			z = _num(zb, _src, z)
		z = _num(a, "z", z)
		var xy: Vector2 = _sprite_xy.get(id, Vector2.ZERO)
		spr.position = Vector3(xy.x, xy.y, z * z_step)
		spr.visible = bool(_has_region.get(id, false)) and bool(a.get("visible", true))
		spr.modulate.a = _num(a, "opacity", 1.0)
