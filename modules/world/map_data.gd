class_name MapData
extends Resource

@export var id: StringName = &""
@export var display_name: String = ""
@export var kind: StringName = &"hub"
@export var required_rank: int = 0
@export var element: StringName = &"tho"
@export var spirit_density: float = 1.0
@export var sky_color: Color = Color(0.35, 0.4, 0.5)
@export var fog_color: Color = Color(0.5, 0.6, 0.65)
@export var fog_density: float = 0.004
@export var light_color: Color = Color.WHITE
@export var light_energy: float = 1.0
@export var ground_size: Vector2 = Vector2(64.0, 64.0)
@export var ground_color: Color = Color(0.2, 0.3, 0.2)
@export var water_color: Color = Color(0.1, 0.4, 0.6)
@export var ponds: Array[Rect2] = []
@export var spawn: Vector3 = Vector3(0.0, 1.0, 0.0)
@export var fishing_spots: PackedVector3Array = PackedVector3Array()
@export var portal_targets: Array[StringName] = []
@export var portal_positions: PackedVector3Array = PackedVector3Array()
@export var interact_ids: Array[StringName] = []
@export var interact_positions: PackedVector3Array = PackedVector3Array()
@export var interact_labels: PackedStringArray = PackedStringArray()
@export var prop_seed: int = 1
@export var prop_count: int = 12
@export var prop_kinds: Array[StringName] = []
@export var fish_pool: Array[StringName] = []
@export var scene_override: String = ""
