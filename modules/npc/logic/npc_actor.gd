extends Node3D
## Script NPC dùng chung đọc 100% từ NpcSpec (.tres), không if/else theo tên NPC.

signal interacted(payload: Dictionary)

var spec: Resource
var _current_hour: int = -1
var _name_label: Label3D


func setup(npc_spec: Resource) -> void:
	spec = npc_spec
	if spec == null:
		return
	name = "NPC_" + str(spec.get("id"))
	_build_visual()
	_connect_clock()


func get_position_for_hour(hour: int) -> Vector3:
	if spec == null:
		return Vector3.ZERO
	var sched: Array = spec.get("schedule") as Array
	if sched.is_empty():
		return Vector3.ZERO
	for slot in sched:
		var f_h: int = int(slot.get("from_hour", 0))
		var t_h: int = int(slot.get("to_hour", 24))
		var in_range: bool = false
		if f_h <= t_h:
			in_range = (hour >= f_h and hour < t_h)
		else:
			in_range = (hour >= f_h or hour < t_h)
		if in_range:
			return slot.get("position", Vector3.ZERO) as Vector3
	return sched[0].get("position", Vector3.ZERO) as Vector3


func sync_schedule(hour: int) -> void:
	if hour == _current_hour or spec == null:
		return
	_current_hour = hour
	position = get_position_for_hour(hour)


func interact() -> Dictionary:
	if spec == null:
		return {}
	var payload: Dictionary = {
		"npc_id": str(spec.get("id")),
		"display_name": str(spec.get("display_name")),
		"role_title": str(spec.get("role_title")),
		"dialog_lines": spec.get("dialog_lines"),
		"action_type": str(spec.get("action_type")),
		"action_label": str(spec.get("action_label")),
		"quest_text": str(spec.get("quest_text")),
	}
	interacted.emit(payload)
	if is_inside_tree():
		var eb: Node = get_node_or_null("/root/EventBus")
		if eb != null and eb.has_method("emit_event"):
			eb.call("emit_event", "npc_interacted", payload)
	return payload


func _build_visual() -> void:
	for c in get_children():
		c.queue_free()
	var robe_col: Color = spec.get("robe_color") if "robe_color" in spec else Color(0.25, 0.55, 0.72)
	var hair_col: Color = spec.get("hair_color") if "hair_color" in spec else Color(0.15, 0.12, 0.10)

	# Thân NPC cao ~1.75m, chân tại y=0 (không dùng texture ảnh)
	var body_inst := MeshInstance3D.new()
	var body_mesh := CylinderMesh.new()
	body_mesh.top_radius = 0.22
	body_mesh.bottom_radius = 0.30
	body_mesh.height = 1.25
	body_inst.mesh = body_mesh
	body_inst.position = Vector3(0.0, 0.625, 0.0)
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = robe_col
	body_inst.material_override = body_mat
	add_child(body_inst)

	var head_inst := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.20
	head_mesh.height = 0.40
	head_inst.mesh = head_mesh
	head_inst.position = Vector3(0.0, 1.48, 0.0)
	var head_mat := StandardMaterial3D.new()
	head_mat.albedo_color = hair_col.lerp(Color(0.95, 0.82, 0.70), 0.75)
	head_inst.material_override = head_mat
	add_child(head_inst)

	_name_label = Label3D.new()
	_name_label.text = str(spec.get("display_name"))
	_name_label.position = Vector3(0.0, 1.92, 0.0)
	_name_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_name_label.font_size = 28
	add_child(_name_label)

	var col_body := StaticBody3D.new()
	var col_shape := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.45
	cap.height = 1.8
	col_shape.shape = cap
	col_shape.position = Vector3(0.0, 0.9, 0.0)
	col_body.add_child(col_shape)
	col_body.input_event.connect(func(_cam, event: InputEvent, _pos, _norm, _idx) -> void:
		if (event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed) or (event is InputEventMouseButton and (event as InputEventMouseButton).pressed):
			interact()
	)
	add_child(col_body)


func _connect_clock() -> void:
	if not is_inside_tree():
		return
	var gc: Node = get_node_or_null("/root/GameClock")
	if gc == null:
		return
	if gc.has_signal("hour_changed"):
		gc.connect("hour_changed", Callable(self, "sync_schedule"))
	if gc.has_method("get_hour"):
		sync_schedule(int(gc.call("get_hour")))
