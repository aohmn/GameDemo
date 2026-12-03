extends Area3D

const AREA_RADIUS: float = 3.5
const FISH_ACTION_ID: StringName = &"fish"
const FISH_ACTION_LABEL: String = "Câu cá"
const FISH_ACTION_PRIORITY: int = 10
const RIPPLE_PERIOD: float = 1.45

var _ripples: Array[MeshInstance3D] = []
var _ripple_materials: Array[StandardMaterial3D] = []
var _ripple_time: float = 0.0
var _ripple_active: bool = false
var _splash: CPUParticles3D

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	EventBus.fishing_started.connect(_on_fishing_started)
	EventBus.fishing_state_changed.connect(_on_fishing_state_changed)
	_build_visuals()

func _process(delta: float) -> void:
	if not _ripple_active:
		return
	_ripple_time += delta
	for index: int in range(_ripples.size()):
		var progress: float = fposmod(_ripple_time + float(index) * RIPPLE_PERIOD * 0.5, RIPPLE_PERIOD) / RIPPLE_PERIOD
		var scale_value: float = lerp(0.18, 1.55, progress)
		_ripples[index].scale = Vector3(scale_value, 1.0, scale_value)
		var color: Color = _ripple_materials[index].albedo_color
		color.a = 0.72 * (1.0 - progress)
		_ripple_materials[index].albedo_color = color

func _build_visuals() -> void:
	var area_shape: SphereShape3D = SphereShape3D.new()
	area_shape.radius = AREA_RADIUS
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
		ripple.rotation.x = PI * 0.5
		ripple.position.y = 0.035 + float(index) * 0.004
		var ripple_material: StandardMaterial3D = StandardMaterial3D.new()
		ripple_material.albedo_color = Color(0.45, 0.9, 0.95, 0.0)
		ripple_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		ripple_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ripple.material_override = ripple_material
		add_child(ripple)
		_ripples.append(ripple)
		_ripple_materials.append(ripple_material)

	_splash = CPUParticles3D.new()
	_splash.name = "SpotSplash"
	_splash.position = Vector3(0.0, 0.12, 0.0)
	_splash.amount = 24
	_splash.lifetime = 0.65
	_splash.one_shot = true
	_splash.explosiveness = 1.0
	_splash.emitting = false
	var splash_process: ParticleProcessMaterial = ParticleProcessMaterial.new()
	splash_process.direction = Vector3.UP
	splash_process.spread = 55.0
	splash_process.initial_velocity_min = 0.8
	splash_process.initial_velocity_max = 2.1
	splash_process.gravity = Vector3(0.0, -4.8, 0.0)
	_splash.process_material = splash_process
	var splash_mesh: SphereMesh = SphereMesh.new()
	splash_mesh.radius = 0.025
	splash_mesh.height = 0.05
	_splash.mesh = splash_mesh
	var splash_material: StandardMaterial3D = StandardMaterial3D.new()
	splash_material.albedo_color = Color(0.55, 0.86, 1.0, 0.9)
	splash_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_splash.material_override = splash_material
	add_child(_splash)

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
	EventBus.fishing_spot_entered.emit(self)
	EventBus.context_action_offered.emit(self, FISH_ACTION_ID, FISH_ACTION_LABEL, FISH_ACTION_PRIORITY)

func _on_body_exited(body: Node3D) -> void:
	if not body.is_in_group(&"player"):
		return
	EventBus.fishing_spot_exited.emit(self)
	EventBus.context_action_cleared.emit(self)

func _on_fishing_started(spot: Area3D) -> void:
	_ripple_active = spot == self
	if _ripple_active:
		_ripple_time = 0.0

func _on_fishing_state_changed(state_name: StringName) -> void:
	if not _ripple_active:
		return
	match state_name:
		&"CASTING":
			var tween: Tween = create_tween()
			tween.tween_interval(0.35)
			tween.tween_callback(_play_splash)
		&"BITE":
			_play_splash()
		&"IDLE":
			_ripple_active = false

func _play_splash() -> void:
	if _splash == null:
		return
	_splash.restart()
	_splash.emitting = true
