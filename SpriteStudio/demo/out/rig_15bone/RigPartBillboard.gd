extends Sprite3D
class_name RigPartBillboard
## RigPartBillboard v1.1 — Tự động tráo 8 hướng (S, SE, E, NE, N, NW, W, SW)
## Cập nhật region_rect, flip_h, pivot/trim offset và sorting_offset (zByAngle)
## để bộ phận trước/sau tự đổi chiều sâu theo camera như mô hình 3D thật.

@export var rig_json_path: String = "res://rig.json"
@export var part_id: String = "head"
@export var character_root: Node3D
@export var z_step: float = 0.01

const ANGLE_ORDER: Array[String] = ["S", "SE", "E", "NE", "N", "NW", "W", "SW"]

var _rig_data: Dictionary = {}
var _last_angle: String = ""

func _ready() -> void:
	billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	region_enabled = true
	centered = false
	texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_load_rig()
	_apply_angle("S")

func _load_rig() -> void:
	if not FileAccess.file_exists(rig_json_path):
		push_warning("RigPartBillboard: Không tìm thấy %s" % rig_json_path)
		return
	var txt := FileAccess.get_file_as_string(rig_json_path)
	var parsed = JSON.parse_string(txt)
	if typeof(parsed) == TYPE_DICTIONARY:
		_rig_data = parsed

func _process(_delta: float) -> void:
	if _rig_data.is_empty():
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var root: Node3D = character_root if character_root != null else self
	var to_cam := cam.global_position - root.global_position
	to_cam.y = 0.0
	if to_cam.length_squared() < 0.0001:
		return
	to_cam = to_cam.normalized()
	var fwd := -root.global_basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var angle_rad := fwd.signed_angle_to(to_cam, Vector3.UP)
	var idx := int(round(angle_rad / (PI * 0.25))) & 7
	var ang_name := ANGLE_ORDER[idx]
	if ang_name == _last_angle:
		return
	_last_angle = ang_name
	_apply_angle(ang_name)

func _apply_angle(ang_name: String) -> void:
	var angle_map: Dictionary = _rig_data.get("angleMap", {})
	var info: Dictionary = angle_map.get(ang_name, {"source": "S", "flipX": false})
	var src_ang: String = info.get("source", "S")
	var is_flip := bool(info.get("flipX", false))
	var parts: Dictionary = _rig_data.get("parts", {})
	if not parts.has(part_id):
		return
	var pdata: Dictionary = parts[part_id]
	var regions: Dictionary = pdata.get("regions", {})
	if not regions.has(src_ang):
		return
	var reg: Dictionary = regions[src_ang]
	var r: Array = reg.get("rect", [0, 0, 16, 16])
	var orig: Array = reg.get("origSize", pdata.get("size", [r[2], r[3]]))
	var trim: Array = reg.get("trimOffset", [0, 0])
	var piv: Array = pdata.get("pivot", [orig[0] * 0.5, 0])

	region_rect = Rect2(float(r[0]), float(r[1]), float(r[2]), float(r[3]))
	flip_h = is_flip

	# Giữ khớp luôn xoay quanh pivot kể cả khi auto-trim & flip ngang
	var local_px := float(piv[0]) - float(trim[0])
	var local_py := float(piv[1]) - float(trim[1])
	if is_flip:
		local_px = float(r[2]) - local_px
	offset = Vector2(-local_px, local_py - float(r[3]))

	# Cập nhật chiều sâu động theo góc camera (zByAngle)
	var z_by_ang: Dictionary = pdata.get("zByAngle", {})
	var z_val := float(z_by_ang.get(ang_name, z_by_ang.get(src_ang, pdata.get("z", 0))))
	sorting_offset = z_val * z_step
