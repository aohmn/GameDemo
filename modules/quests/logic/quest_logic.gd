extends RefCounted
## Logic theo dõi tiến độ 6 nhiệm vụ ngắn, đánh dấu hoàn thành & lưu trữ.

const SAVE_PATH: String = "user://quests.cfg"
const SAVE_VERSION: int = 1

var _specs: Array[Resource] = []
var _progress: Dictionary = {} # id -> { "count": int, "claimed": bool }


func register_spec(spec: Resource) -> void:
	if spec != null and not str(spec.get("id")).is_empty():
		_specs.append(spec)


func get_all_status() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for s in _specs:
		var qid: String = str(s.get("id"))
		var target: int = maxi(1, int(s.get("target_count")))
		var st: Dictionary = _progress.get(qid, {"count": 0, "claimed": false}) as Dictionary
		var cnt: int = mini(target, int(st.get("count", 0)))
		var claimed: bool = bool(st.get("claimed", false))
		out.append({
			"id": qid,
			"title": str(s.get("title")),
			"description": str(s.get("description")),
			"count": cnt,
			"target": target,
			"completed": cnt >= target,
			"claimed": claimed,
			"reward_spirit_stone": int(s.get("reward_spirit_stone")),
			"reward_item_id": str(s.get("reward_item_id")),
			"reward_item_count": int(s.get("reward_item_count")),
		})
	return out


func record_event(event_type: String, tier: int = 0) -> bool:
	var changed: bool = false
	for s in _specs:
		if str(s.get("event_type")) != event_type:
			continue
		if tier < int(s.get("min_tier")):
			continue
		var qid: String = str(s.get("id"))
		var target: int = maxi(1, int(s.get("target_count")))
		var st: Dictionary = _progress.get(qid, {"count": 0, "claimed": false}) as Dictionary
		var cur: int = int(st.get("count", 0))
		if cur < target:
			st["count"] = cur + 1
			_progress[qid] = st
			changed = true
	return changed


func can_claim(quest_id: String) -> Dictionary:
	for s in _specs:
		if str(s.get("id")) != quest_id:
			continue
		var target: int = maxi(1, int(s.get("target_count")))
		var st: Dictionary = _progress.get(quest_id, {"count": 0, "claimed": false}) as Dictionary
		var cnt: int = int(st.get("count", 0))
		var claimed: bool = bool(st.get("claimed", false))
		if cnt < target or claimed:
			return {}
		return {
			"id": quest_id,
			"reward_spirit_stone": int(s.get("reward_spirit_stone")),
			"reward_item_id": str(s.get("reward_item_id")),
			"reward_item_count": int(s.get("reward_item_count")),
		}
	return {}


func mark_claimed(quest_id: String) -> void:
	var st: Dictionary = _progress.get(quest_id, {"count": 0, "claimed": false}) as Dictionary
	st["claimed"] = true
	_progress[quest_id] = st


func save_to_disk(custom_path: String = SAVE_PATH) -> bool:
	var cfg := ConfigFile.new()
	cfg.set_value("meta", "version", SAVE_VERSION)
	cfg.set_value("quests", "progress", _progress)
	return cfg.save(custom_path) == OK


func load_from_disk(custom_path: String = SAVE_PATH) -> bool:
	var cfg := ConfigFile.new()
	if cfg.load(custom_path) != OK:
		return false
	if int(cfg.get_value("meta", "version", 0)) != SAVE_VERSION:
		return false
	var loaded = cfg.get_value("quests", "progress", {})
	if loaded is Dictionary:
		_progress = (loaded as Dictionary).duplicate(true)
	return true
