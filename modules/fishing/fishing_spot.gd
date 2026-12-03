extends Area3D

const AREA_RADIUS: float = 3.5
const FISH_ACTION_ID: StringName = &"fish"
const FISH_ACTION_LABEL: String = "Câu cá"
const FISH_ACTION_PRIORITY: int = 10

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	EventBus.fishing_started.connect(_on_fishing_started)
	_build_visuals()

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
	if spot == self:
		print("Fishing started at: %s" % name)
