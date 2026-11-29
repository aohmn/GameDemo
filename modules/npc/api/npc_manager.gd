extends RefCounted
## Quản lý nạp và sinh các NPC từ danh sách đường dẫn .tres.

const NPC_ACTOR_SCRIPT: Script = preload("res://modules/npc/logic/npc_actor.gd")

const DEFAULT_NPC_PATHS: Array[String] = [
	"res://modules/npc/data/resources/npc_chu_thuong_hoi.tres",
	"res://modules/npc/data/resources/npc_dan_su.tres",
	"res://modules/npc/data/resources/npc_lao_ngu.tres",
	"res://modules/npc/data/resources/npc_thu_nghiem.tres",
]


static func spawn_all(parent: Node3D, paths: Array[String] = DEFAULT_NPC_PATHS) -> Array[Node3D]:
	var spawned: Array[Node3D] = []
	if parent == null:
		return spawned
	for p in paths:
		if not ResourceLoader.exists(p):
			continue
		var spec: Resource = load(p)
		if spec == null:
			continue
		var actor := NPC_ACTOR_SCRIPT.new() as Node3D
		parent.add_child(actor)
		actor.call("setup", spec)
		spawned.append(actor)
	return spawned
