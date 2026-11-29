extends SceneTree
## Kiểm thử VIỆC 16: Map 2 (Bí Cảnh Hồ Sương), khóa cảnh giới, truyền tống đi/về giữ nguyên tiến trình, thả cần.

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
	print("=== TELEPORT & MAP 2 TEST ===")
	var root := Node3D.new()
	get_root().add_child(root)

	var mm := preload("res://scenes/boot/map_manager.gd").new()
	root.add_child(mm)

	var econ := preload("res://modules/economy/api/economy_api.gd").new()
	var inv := preload("res://modules/inventory/api/inventory_api.gd").new()
	var cult := preload("res://modules/cultivation/api/cultivation_api.gd").new()
	var fish_api := preload("res://modules/fishing/api/fishing_api.gd").new()

	econ.add_funds(500, "init")
	inv.add_fish("fish_ca_com", 50)
	inv.add_fish("fish_ca_com", 55)
	cult.add_exp(350, "init")

	# 1. Nạp map 1
	_assert("Nạp map 1 (harbor_island) thành công", mm.load_map("harbor_island", 0))

	# 2. Chưa đủ cảnh giới -> bị chặn ở MapManager & UI hiển thị Khóa
	_assert("Map 2 khóa khi cảnh giới = 0", not mm.load_map("mist_lake", 0))
	var t_ui := preload("res://presentation/teleport_ui/teleport_ui.gd").new()
	root.add_child(t_ui)
	t_ui.call("_ready")
	t_ui.call("setup", mm, cult)
	var btn_m2 := t_ui.find_child("BtnTravel_mist_lake", true, false) as Button
	_assert("UI hiển thị Khóa (Cần CG 2) khi thiếu cảnh giới", btn_m2 != null and btn_m2.disabled and btn_m2.text.contains("CG 2"))

	# 3. Đủ cảnh giới (realm >= 1) -> sang Map 2 thành công và thả cần được
	_assert("Đủ cảnh giới (1) -> sang map 2 (mist_lake) thành công", mm.load_map("mist_lake", 1))
	var map2: Node3D = mm.get_current_map()
	_assert("Map 2 có mặt nước tại hồ (is_water_at = true)", map2 != null and bool(map2.call("is_water_at", Vector3(0.0, 0.0, -4.0))))
	var spot_id: String = str(map2.call("get_fishing_spot_at", Vector3(0.0, 0.0, -4.0)))
	_assert("Map 2 trả đúng spot_ho_linh_ngu và thả cần được", spot_id == "spot_ho_linh_ngu" and fish_api.cast(spot_id))
	fish_api.cancel()

	# 4. Quay lại Map 1 -> tiền, túi, tu vi giữ nguyên
	_assert("Quay về map 1 (harbor_island) thành công", mm.load_map("harbor_island", 1))
	_assert("Tiền/Túi/Tu vi giữ nguyên sau truyền tống đi & về", int(econ.get_balance()) == 500 and int(inv.get_item_count("fish_ca_com")) == 2 and int(cult.get_total_exp()) == 350)

	root.free()
	print("=== KẾT QUẢ: %d passed, %d failed ===" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)
