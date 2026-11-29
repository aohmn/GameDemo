extends SceneTree
## Kiểm thử VIỆC 15: Giao diện Lò Luyện (chế mồi, sửa cần, atomic, lưu/tiếp tục đúng giờ khi thoát app).

const SaveBackupHelper: Script = preload("res://tests/headless/save_backup_helper.gd")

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
	print("=== CRAFTING UI FLOW TEST ===")
	SaveBackupHelper.backup_user_saves()

	var inv := preload("res://modules/inventory/api/inventory_api.gd").new()
	var econ := preload("res://modules/economy/api/economy_api.gd").new()
	var craft := preload("res://modules/crafting/api/crafting_api.gd").new()
	var eq := preload("res://modules/equipment/api/equipment_api.gd").new()
	var coord := preload("res://scenes/boot/service_coordinator.gd").new()
	coord.setup(inv, econ, null, null, null, eq, craft)

	var c_ui := preload("res://presentation/crafting_ui/crafting_ui.gd").new()
	get_root().add_child(c_ui)
	c_ui.call("_ready")
	c_ui.call("setup", craft)
	c_ui.connect("craft_requested", func(rid: String) -> void:
		coord.execute_craft(rid)
		c_ui.call("_refresh_view")
	)
	c_ui.connect("repair_requested", func(slot: String) -> void:
		coord.repair_gear(slot)
		c_ui.call("_refresh_view")
	)

	# 1. Thiếu nguyên liệu -> không trừ gì
	inv.add_item("fish_ca_com", 1, 0, 0, 0, true, 99)
	var btn_bait := c_ui.find_child("BtnCraft_recipe_bait_van_linh", true, false) as Button
	_assert("Có nút chế Mồi Vạn Linh trong UI", btn_bait != null)
	if btn_bait != null:
		btn_bait.pressed.emit()
	_assert("Thiếu Cá Đối -> không trừ Cá Cơm (còn 1)", int(inv.get_item_count("fish_ca_com")) == 1)

	# 2. Đủ nguyên liệu -> chế Mồi Vạn Linh (5.0s), lưu & thoát app rồi vào lại
	inv.add_item("fish_ca_com", 1, 0, 0, 0, true, 99)
	inv.add_item("fish_ca_doi", 1, 0, 0, 0, true, 99)
	if btn_bait != null:
		btn_bait.pressed.emit()
	_assert("Đủ nguyên liệu -> đã trừ Cá Cơm & Cá Đối", int(inv.get_item_count("fish_ca_com")) == 0 and int(inv.get_item_count("fish_ca_doi")) == 0)

	var tmp_craft: String = "user://_test_crafting_resume.cfg"
	_assert("Lưu tiến trình đang chế", craft.save(tmp_craft))

	# Tải lại sang instance mới (giả lập mở lại app)
	var craft2 := preload("res://modules/crafting/api/crafting_api.gd").new()
	_assert("Tải lại tiến trình chế thành công", craft2.load_save(tmp_craft))
	var info2: Dictionary = craft2.get_active_craft_info()
	_assert("Vào lại app vẫn còn đúng thời gian chế 5.0s", not info2.is_empty() and is_equal_approx(float(info2.get("remaining_time", 0.0)), 5.0))

	var proc: Dictionary = craft2.process_craft(5.1)
	_assert("Hoàn tất chế tạo sau 5.1s", bool(proc.get("finished", false)))
	coord.on_craft_completed({"output_item_id": "bait_van_linh", "output_count": 1})
	_assert("Nhận thành phẩm Mồi Vạn Linh vào Túi", int(inv.get_item_count("bait_van_linh")) == 1)

	# 3. Sửa cần atomic
	var rod_spec := Resource.new()
	rod_spec.set_script(preload("res://modules/equipment/data/equipment_item_spec.gd"))
	rod_spec.set("id", "rod_test_rep")
	rod_spec.set("slot_type", "rod")
	rod_spec.set("durability", 100.0)
	eq.register_item_spec(rod_spec)
	eq.equip_item("rod", "rod_test_rep", 0)
	eq.consume_durability("rod", 40.0)
	var btn_rep := c_ui.find_child("BtnRepairRod", true, false) as Button
	if btn_rep != null:
		btn_rep.pressed.emit()
	_assert("Sửa cần thiếu tiền/nguyên liệu không phục hồi", is_equal_approx(float(eq.get_item_durability("rod_test_rep")), 60.0))

	econ.add_funds(20, "test_rep")
	inv.add_item("fish_ca_com", 1, 0, 0, 0, true, 99)
	if btn_rep != null:
		btn_rep.pressed.emit()
	_assert("Đủ 15 LT + 1 Cá Cơm -> sửa cần lên 100%", is_equal_approx(float(eq.get_item_durability("rod_test_rep")), 100.0) and int(econ.get_balance()) == 5)

	c_ui.free()
	if FileAccess.file_exists(tmp_craft):
		DirAccess.remove_absolute(tmp_craft)
	SaveBackupHelper.restore_user_saves()
	print("=== KẾT QUẢ: %d passed, %d failed ===" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)
