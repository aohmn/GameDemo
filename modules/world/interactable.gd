extends Area3D

const ACTION_ID: StringName = &"interact"
const ACTION_PRIORITY: int = 15

@export var interact_id: StringName = &""
@export var action_label: String = ""

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	var shape := SphereShape3D.new()
	shape.radius = 2.6
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = 1.0
	add_child(collision)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	EventBus.context_action_pressed.connect(_on_context_action_pressed)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group(&"player"):
		EventBus.context_action_offered.emit(
			self, ACTION_ID, action_label, ACTION_PRIORITY
		)

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group(&"player"):
		EventBus.context_action_cleared.emit(self)

func _on_context_action_pressed(action_id: StringName, source: Node) -> void:
	if action_id == ACTION_ID and source == self:
		EventBus.interact_requested.emit(interact_id)
