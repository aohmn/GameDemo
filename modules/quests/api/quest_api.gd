extends RefCounted
## API công khai của modules/quests (chỉ nghe EventBus, không phụ thuộc module khác).

const LOGIC_SCRIPT: Script = preload("res://modules/quests/logic/quest_logic.gd")
const FISHING_EVENTS: Script = preload("res://core/contracts/fishing_events.gd")
const CULTIVATION_EVENTS: Script = preload("res://core/contracts/cultivation_events.gd")

const QUEST_PATHS: Array[String] = [
	"res://modules/quests/data/resources/quest_cau_3_ca_001.tres",
	"res://modules/quests/data/resources/quest_linh_ngu_002.tres",
	"res://modules/quests/data/resources/quest_hap_thu_003.tres",
	"res://modules/quests/data/resources/quest_tang_tu_vi_004.tres",
	"res://modules/quests/data/resources/quest_dot_pha_005.tres",
	"res://modules/quests/data/resources/quest_yeu_ngu_006.tres",
]

var _logic: RefCounted
var _save_path: String = "user://quests.cfg"


func _init() -> void:
	_logic = LOGIC_SCRIPT.new()
	for p in QUEST_PATHS:
		if ResourceLoader.exists(p):
			_logic.call("register_spec", load(p))
	_subscribe_events()


func set_save_path(path: String) -> void:
	_save_path = path


func load_save(custom_path: String = "") -> bool:
	var p: String = _save_path if custom_path.is_empty() else custom_path
	return bool(_logic.call("load_from_disk", p))


func save(custom_path: String = "") -> bool:
	var p: String = _save_path if custom_path.is_empty() else custom_path
	return bool(_logic.call("save_to_disk", p))


func get_all_status() -> Array[Dictionary]:
	return _logic.call("get_all_status") as Array[Dictionary]


func can_claim(quest_id: String) -> Dictionary:
	return _logic.call("can_claim", quest_id) as Dictionary


func mark_claimed(quest_id: String) -> void:
	_logic.call("mark_claimed", quest_id)
	save()
	_emit_updated()


func on_fish_caught(payload: Dictionary) -> void:
	if bool(_logic.call("record_event", "catch_fish", int(payload.get("tier", 0)))):
		save()
		_emit_updated()


func on_exp_gained(payload: Dictionary) -> void:
	var reason: String = str(payload.get("reason", ""))
	if reason.begins_with("absorb") or reason == "test":
		if bool(_logic.call("record_event", "absorb_exp", 0)):
			save()
			_emit_updated()


func on_layer_upgraded(_payload: Dictionary) -> void:
	if bool(_logic.call("record_event", "layer_up", 0)):
		save()
		_emit_updated()


func on_breakthrough_success(_payload: Dictionary) -> void:
	if bool(_logic.call("record_event", "breakthrough", 0)):
		save()
		_emit_updated()


func _subscribe_events() -> void:
	var ml: MainLoop = Engine.get_main_loop()
	if not (ml is SceneTree) or (ml as SceneTree).root == null:
		return
	var eb: Node = (ml as SceneTree).root.get_node_or_null("EventBus")
	if eb == null or not eb.has_method("subscribe"):
		return
	eb.call("subscribe", FISHING_EVENTS.FISH_CAUGHT, Callable(self, "on_fish_caught"))
	eb.call("subscribe", CULTIVATION_EVENTS.EXP_GAINED, Callable(self, "on_exp_gained"))
	eb.call("subscribe", CULTIVATION_EVENTS.LAYER_UPGRADED, Callable(self, "on_layer_upgraded"))
	eb.call("subscribe", CULTIVATION_EVENTS.BREAKTHROUGH_SUCCESS, Callable(self, "on_breakthrough_success"))


func _emit_updated() -> void:
	var ml: MainLoop = Engine.get_main_loop()
	if not (ml is SceneTree) or (ml as SceneTree).root == null:
		return
	var eb: Node = (ml as SceneTree).root.get_node_or_null("EventBus")
	if eb != null and eb.has_method("emit_event"):
		eb.call("emit_event", "quests_updated", {})
