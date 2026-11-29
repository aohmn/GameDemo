extends SceneTree
## Kiểm thử VIỆC 14: 6 nhiệm vụ ngắn cập nhật qua EventBus, nhận thưởng 1 lần qua ServiceCoordinator, lưu/tải.

var _passed: int = 0
var _failed: int = 0


func _assert(label: String, cond: bool) -> void:
	if cond:
		_passed += 1
		print("  PASS: ", label)
	else:
		_failed += 1
		print("  FAIL: ", label)


func _find_quest(items: Array[Dictionary], qid: String) -> Dictionary:
	for q in items:
		if str(q.get("id")) == qid:
			return q
	return {}


func _initialize() -> void:
	print("=== QUESTS FLOW TEST ===")
	var tmp_save: String = "user://_test_quests.cfg"
	if FileAccess.file_exists(tmp_save):
		DirAccess.remove_absolute(tmp_save)

	var q_api := preload("res://modules/quests/api/quest_api.gd").new()
	q_api.set_save_path(tmp_save)
	var status0: Array[Dictionary] = q_api.get_all_status()
	_assert("Có 5-8 nhiệm vụ (%d nhiệm vụ)" % status0.size(), status0.size() >= 5 and status0.size() <= 8)

	# Bắt 3 con cá (2 con tier 1, 1 con tier 0)
	q_api.on_fish_caught({"tier": 1})
	q_api.on_fish_caught({"tier": 0})
	q_api.on_fish_caught({"tier": 1})

	var st1: Dictionary = _find_quest(q_api.get_all_status(), "quest_cau_3_ca_001")
	var st2: Dictionary = _find_quest(q_api.get_all_status(), "quest_linh_ngu_002")
	_assert("Bắt 3 cá hoàn thành quest_cau_3_ca_001 (3/3)", bool(st1.get("completed", false)) and int(st1.get("count", 0)) == 3)
	_assert("Bắt 2 cá tier 1 hoàn thành quest_linh_ngu_002 (2/2)", bool(st2.get("completed", false)) and int(st2.get("count", 0)) == 2)

	# Đột phá
	q_api.on_breakthrough_success({})
	var st5: Dictionary = _find_quest(q_api.get_all_status(), "quest_dot_pha_005")
	_assert("Đột phá hoàn thành quest_dot_pha_005", bool(st5.get("completed", false)))

	# Nhận thưởng qua ServiceCoordinator (đúng 1 lần)
	var inv := preload("res://modules/inventory/api/inventory_api.gd").new()
	var econ := preload("res://modules/economy/api/economy_api.gd").new()
	var coord := preload("res://scenes/boot/service_coordinator.gd").new()
	coord.setup(inv, econ, null, null, null, null, null)

	var claim1: bool = coord.claim_quest_reward(q_api, "quest_dot_pha_005")
	_assert("Nhận thưởng lần 1 thành công", claim1)
	_assert("Cộng đúng 250 LT và 1 Mồi Vạn Linh", int(econ.get_balance()) == 250 and int(inv.get_item_count("bait_van_linh")) == 1)

	var claim2: bool = coord.claim_quest_reward(q_api, "quest_dot_pha_005")
	_assert("Nhận thưởng lần 2 bị chặn (chỉ thưởng 1 lần)", not claim2 and int(econ.get_balance()) == 250)

	# Tải lại save -> tiến độ và claimed còn nguyên
	var q_api2 := preload("res://modules/quests/api/quest_api.gd").new()
	q_api2.set_save_path(tmp_save)
	_assert("Tải lại save quests thành công", q_api2.load_save())
	var r1: Dictionary = _find_quest(q_api2.get_all_status(), "quest_cau_3_ca_001")
	var r5: Dictionary = _find_quest(q_api2.get_all_status(), "quest_dot_pha_005")
	_assert("Save giữ đúng tiến độ bắt cá (3/3) và đã nhận thưởng", int(r1.get("count", 0)) == 3 and bool(r5.get("claimed", false)))

	if FileAccess.file_exists(tmp_save):
		DirAccess.remove_absolute(tmp_save)
	print("=== KẾT QUẢ: %d passed, %d failed ===" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)
