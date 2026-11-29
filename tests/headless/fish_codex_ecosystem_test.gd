extends SceneTree
## Kiểm thử VIỆC 11: Hệ sinh thái cá riêng mỗi vùng nước (6-8 loài) và Ngư Phổ (mở khóa + save/load).

const Spawner: Script = preload("res://modules/fishing/gameplay/fish/fish_spawner.gd")

var _passed: int = 0
var _failed: int = 0


func _assert(label: String, cond: bool) -> void:
	if cond:
		_passed += 1
		print("  PASS: ", label)
	else:
		_failed += 1
		print("  FAIL: ", label)


func _initialize() -> void:
	print("=== FISH CODEX & ECOSYSTEM TEST ===")
	var spot_harbor: Resource = load("res://modules/fishing/data/resources/spot_cau_tau_ben_cang.tres")
	var spot_lake: Resource = load("res://modules/fishing/data/resources/spot_ho_linh_ngu.tres")

	var harbor_tbl: Array = spot_harbor.get("fish_table") as Array
	var lake_tbl: Array = spot_lake.get("fish_table") as Array
	_assert("Cầu Tàu có 6-8 loài (%d loài)" % harbor_tbl.size(), harbor_tbl.size() >= 6 and harbor_tbl.size() <= 8)
	_assert("Hồ Linh Ngư có 6-8 loài (%d loài)" % lake_tbl.size(), lake_tbl.size() >= 6 and lake_tbl.size() <= 8)

	var harbor_ids: Array[String] = []
	for e in harbor_tbl:
		harbor_ids.append(str((e["fish"] as Resource).get("id")))
	var lake_ids: Array[String] = []
	for e in lake_tbl:
		lake_ids.append(str((e["fish"] as Resource).get("id")))

	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	var harbor_only_ok: bool = true
	for i in range(50):
		var f: Resource = Spawner.spawn_fish_for_spot(spot_harbor, 0, rng, 5, "ngay", "nang")
		if f == null or not harbor_ids.has(str(f.get("id"))) or str(f.get("habitat_water_type")) != "bien":
			harbor_only_ok = false
	_assert("Spawn ở Cầu Tàu chỉ ra đúng cá Biển trong bảng cá Cầu Tàu", harbor_only_ok)

	var lake_only_ok: bool = true
	var saw_loc_in_rain: bool = false
	for i in range(50):
		var f: Resource = Spawner.spawn_fish_for_spot(spot_lake, 0, rng, 5, "ngay", "mua")
		if f == null or not lake_ids.has(str(f.get("id"))) or str(f.get("habitat_water_type")) != "ho":
			lake_only_ok = false
		if f != null and str(f.get("id")) == "fish_ca_loc_linh":
			saw_loc_in_rain = true
	_assert("Spawn ở Hồ Linh Ngư chỉ ra đúng cá Hồ trong bảng cá Hồ", lake_only_ok)
	_assert("Cá Lóc Linh xuất hiện khi trời mưa", saw_loc_in_rain)

	# Kiểm tra Ngư Phổ mở khóa và lưu/tải
	var tmp_codex: String = "user://_test_fish_codex.cfg"
	if FileAccess.file_exists(tmp_codex):
		DirAccess.remove_absolute(tmp_codex)

	var codex := preload("res://presentation/fish_codex_ui/fish_codex_ui.gd").new()
	codex.set_save_path(tmp_codex)
	get_root().add_child(codex)
	codex.call("_ready")
	_assert("Ban đầu Cá Rô Đồng chưa mở khóa", not bool(codex.call("is_unlocked", "fish_ca_ro_dong")))

	codex.call("_on_fish_caught", {"fish_id": "fish_ca_ro_dong", "weight_g": 210})
	_assert("Sau khi bắt -> mở khóa Cá Rô Đồng", bool(codex.call("is_unlocked", "fish_ca_ro_dong")))

	# Tải lại từ save vào instance mới
	var codex2 := preload("res://presentation/fish_codex_ui/fish_codex_ui.gd").new()
	codex2.set_save_path(tmp_codex)
	get_root().add_child(codex2)
	codex2.call("_ready")
	var rec: Dictionary = codex2.call("get_record", "fish_ca_ro_dong") as Dictionary
	_assert("Tải lại save giữ đúng mở khóa và kỷ lục 210g", bool(codex2.call("is_unlocked", "fish_ca_ro_dong")) and int(rec.get("max_weight_g", 0)) == 210)

	codex.free()
	codex2.free()
	if FileAccess.file_exists(tmp_codex):
		DirAccess.remove_absolute(tmp_codex)
	print("=== KẾT QUẢ: %d passed, %d failed ===" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)
