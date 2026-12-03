extends Area3D

const ACTION_ID: StringName = &"enter_portal"
const ACTION_PRIORITY: int = 20

@export var target_map_id: StringName = &""
@export var required_rank: int = 0
var unlocked_material: Material
var locked_material: Material

func _ready() -> void:
    collision_layer = 0
    collision_mask = 1
    var shape := BoxShape3D.new()
    shape.size = Vector3(3.2, 3.0, 2.0)
    var collision := CollisionShape3D.new()
    collision.shape = shape
    collision.position.y = 1.5
    add_child(collision)
    body_entered.connect(_on_body_entered)
    body_exited.connect(_on_body_exited)
    EventBus.context_action_pressed.connect(_on_context_action_pressed)
    EventBus.map_unlocked.connect(_on_map_unlocked)
    _refresh_gate()

func _on_body_entered(body: Node3D) -> void:
    if not body.is_in_group(&"player"):
        return
    var world: WorldService = Registry.service(&"world") as WorldService
    if world == null:
        return
    if not world.is_unlocked(target_map_id):
        EventBus.map_locked.emit(target_map_id, required_rank)
        return
    var target: MapData = world.get_map(target_map_id)
    if target != null:
        EventBus.context_action_offered.emit(
            self, ACTION_ID, "Vào: " + target.display_name, ACTION_PRIORITY
        )

func _on_body_exited(body: Node3D) -> void:
    if body.is_in_group(&"player"):
        EventBus.context_action_cleared.emit(self)

func _on_context_action_pressed(action_id: StringName, source: Node) -> void:
    if action_id == ACTION_ID and source == self:
        EventBus.map_change_requested.emit(target_map_id)

func _on_map_unlocked(_map_id: StringName) -> void:
    _refresh_gate()

func _refresh_gate() -> void:
    var world: WorldService = Registry.service(&"world") as WorldService
    if world == null:
        return
    var material: Material = unlocked_material if world.is_unlocked(target_map_id) else locked_material
    for child: Node in get_children():
        if child is MeshInstance3D:
            (child as MeshInstance3D).material_override = material
