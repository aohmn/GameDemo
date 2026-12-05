extends Area3D

const AREA_SIZE: Vector3 = Vector3(10.0, 3.0, 13.0)
const FISH_ACTION_ID: StringName = &"fish"
const FISH_ACTION_LABEL: String = "Câu cá"
const FISH_ACTION_PRIORITY: int = 10
const RIPPLE_PERIOD: float = 1.45

static var _player_overlap_count: int = 0
static var _active_player_spot: Area3D

var _ripples: Array[MeshInstance3D] = []
var _ripple_materials: Array[StandardMaterial3D] = []
var _ripple_time: float = 0.0
var _ripple_active: bool = false
var _cast_target_position: Vector3 = Vector3.ZERO
var _has_cast_target: bool = false

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	EventBus.fishing_started.connect(_on_fishing_started)
	EventBus.fishing_cast_requested.connect(_on_fishing_cast_requested)
	EventBus.fishing_state_changed.connect(_on_fishing_state_changed)
	_build_visuals()

func _process(delta: float) -> void:
	if not _ripple_active:
		return
	_ripple_time += delta
	for index: int in range(_ripples.size()):
		if _has_cast_target:
			_ripples[index].global_position = _cast_target_position + Vector3.UP * (0.035 + float(index) * 0.004)
		var progress: float = fposmod(_ripple_time + float(index) * RIPPLE_PERIOD * 0.5, RIPPLE_PERIOD) / RIPPLE_PERIOD
		var scale_value: float = lerp(0.18, 1.55, progress)
		_ripples[index].scale = Vector3(scale_value, 1.0, scale_value)
		var color: Color = _ripple_materials[index].albedo_color
		color.a = 0.72 * (1.0 - progress)
		_ripple_materials[index].albedo_color = color

func _build_visuals() -> void:
	var area_shape: BoxShape3D = BoxShape3D.new()
	area_shape.size = AREA_SIZE
	var collision: CollisionShape3D = CollisionShape3D.new()
	collision.shape = area_shape
	collision.position.y = 1.0
	add_child(collision)
	var water_mesh: PlaneMesh = PlaneMesh.new()
	water_mesh.size = Vector2(4.0, 4.0)
	var water: MeshInstance3D = MeshInstance3D.new()
	water.mesh = water_mesh
	water.position.y = 0.01
	var water_material: StandardMaterial3D = StandardMaterial3D.new()
	water_material.albedo_color = Color(0.04, 0.38, 0.68, 0.68)
	water_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	water.material_override = water_material
	add_child(water)

	for index: int in range(2):
		var ripple_mesh: TorusMesh = TorusMesh.new()
		ripple_mesh.inner_radius = 0.92
		ripple_mesh.outer_radius = 1.05
		var ripple: MeshInstance3D = MeshInstance3D.new()
		ripple.name = "FishingRipple%d" % index
		ripple.mesh = ripple_mesh
		ripple.position.y = 0.035 + float(index) * 0.004
		ripple.visible = false
		var ripple_material: StandardMaterial3D = StandardMaterial3D.new()
		ripple_material.albedo_color = Color(0.45, 0.9, 0.95, 0.0)
		ripple_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		ripple_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ripple.material_override = ripple_material
		add_child(ripple)
		_ripples.append(ripple)
		_ripple_materials.append(ripple_material)

	var marker_mesh: TorusMesh = TorusMesh.new()
	marker_mesh.inner_radius = 0.92
	marker_mesh.outer_radius = 1.05
	var marker: MeshInstance3D = MeshInstance3D.new()
	marker.mesh = marker_mesh
	marker.rotation.x = PI * 0.5
	marker.position.y = 0.04
	var marker_material: StandardMaterial3D = StandardMaterial3D.new()
	marker_material.albedo_color = Color(0.45, 0.9, 0.72, 1.0)
	marker_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	marker.material_override = marker_material
	add_child(marker)

func _on_body_entered(body: Node3D) -> void:
	if not body.is_in_group(&"player"):
		return
	_player_overlap_count += 1
	if _player_overlap_count > 1:
		return
	_active_player_spot = self
	EventBus.fishing_spot_entered.emit(self)
	EventBus.context_action_offered.emit(self, FISH_ACTION_ID, FISH_ACTION_LABEL, FISH_ACTION_PRIORITY)

func _on_body_exited(body: Node3D) -> void:
	if not body.is_in_group(&"player"):
		return
	_player_overlap_count = maxi(_player_overlap_count - 1, 0)
	if _player_overlap_count > 0:
		return
	var active_spot: Area3D = _active_player_spot
	_active_player_spot = null
	EventBus.fishing_spot_exited.emit(active_spot)
	EventBus.context_action_cleared.emit(active_spot)

func _on_fishing_started(spot: Area3D) -> void:
	_ripple_active = spot == self
	_has_cast_target = false
	if _ripple_active:
		_ripple_time = 0.0


func _on_fishing_cast_requested(target_position: Vector3) -> void:
	if not _ripple_active:
		return
	_cast_target_position = target_position
	_has_cast_target = true
	for ripple: MeshInstance3D in _ripples:
		ripple.visible = true


func _on_fishing_state_changed(state_name: StringName) -> void:
	if state_name == &"IDLE":
		_ripple_active = false
		_has_cast_target = false
		for ripple: MeshInstance3D in _ripples:
			ripple.visible = false
