extends SceneTree
## Kiểm thử VIỆC 7: Tự động lưu vòng đời Android, chống ghi liên tục, sao lưu & phục hồi save hỏng.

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
	print("=== AUTOSAVE & BACKUP TEST ===")
	_test_corrupt_save_restore()
	_test_debounce_and_periodic_autosave()
	_test_pause_save_preserves_progress()
	print("=== KẾT QUẢ: %d passed, %d failed ===" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)


func _test_corrupt_save_restore() -> void:
	var save_dir: String = "user://_test_autosave_dir/"
	var bak_dir: String = "user://_test_autosave_bak/"
	DirAccess.make_dir_recursive_absolute(save_dir)
	DirAccess.make_dir_recursive_absolute(bak_dir)

	var cfg := ConfigFile.new()
	cfg.set_value("economy", "balance", 777)
	cfg.save(save_dir + "economy.cfg")

	var sm := preload("res://scenes/boot/save_manager.gd").new()
	sm.set_dirs(save_dir, bak_dir)
	sm.backup_valid_saves()

	# Ghi đè dữ liệu hỏng cố ý (cú pháp INI lỗi)
	var f := FileAccess.open(save_dir + "economy.cfg", FileAccess.WRITE)
	f.store_string("[broken_section\n=invalid_line\n")
	f.close()

	var restored: Array[String] = sm.verify_and_restore_corrupt_saves()
	_assert("Phát hiện và khôi phục economy.cfg hỏng từ backup", restored.has("economy.cfg"))

	var check_cfg := ConfigFile.new()
	var err: int = check_cfg.load(save_dir + "economy.cfg")
	_assert("File sau khôi phục đọc hợp lệ và giữ đúng số dư 777", err == OK and int(check_cfg.get_value("economy", "balance", 0)) == 777)

	DirAccess.remove_absolute(save_dir + "economy.cfg")
	DirAccess.remove_absolute(bak_dir + "economy.cfg")


func _test_debounce_and_periodic_autosave() -> void:
	var save_dir: String = "user://_test_autosave_debounce/"
	var bak_dir: String = "user://_test_autosave_debounce_bak/"
	DirAccess.make_dir_recursive_absolute(save_dir)
	var sm := preload("res://scenes/boot/save_manager.gd").new()
	sm.set_dirs(save_dir, bak_dir)

	_assert("Tick khi chưa dirty không ghi liên tục", not sm.tick(20.0))
	sm.mark_dirty()
	_assert("Tick chưa đủ 15s chưa tự lưu", not sm.tick(5.0))
	_assert("Tick đủ 15s khi dirty tự động lưu", sm.tick(10.5))
	_assert("Gọi save_all(false) ngay lập tức bị debounce", not sm.save_all(false))


func _test_pause_save_preserves_progress() -> void:
	var pause_dir: String = "user://_test_pause_dir/"
	var pause_bak: String = "user://_test_pause_bak/"
	DirAccess.make_dir_recursive_absolute(pause_dir)

	var econ := preload("res://modules/economy/api/economy_api.gd").new()
	var inv := preload("res://modules/inventory/api/inventory_api.gd").new()
	var cult := preload("res://modules/cultivation/api/cultivation_api.gd").new()

	econ.add_funds(250, "test_pause")
	inv.add_fish("fish_ca_com", 100)
	cult.add_exp(120, "test_pause")

	var econ_path: String = pause_dir + "economy.cfg"
	var inv_path: String = pause_dir + "inventory.cfg"
	var cult_path: String = pause_dir + "cultivation.cfg"

	# Giả lập lưu khi nhận NOTIFICATION_APPLICATION_PAUSED vào thư mục user riêng
	_assert("Lưu tiền khi pause", econ.save(econ_path))
	_assert("Lưu túi cá khi pause", inv.save(inv_path))
	_assert("Lưu tu vi khi pause", cult.save(cult_path))

	var sm := preload("res://scenes/boot/save_manager.gd").new()
	sm.set_dirs(pause_dir, pause_bak)
	sm.backup_valid_saves()

	# Tải lại các API mới từ thư mục user riêng
	var econ2 := preload("res://modules/economy/api/economy_api.gd").new()
	var inv2 := preload("res://modules/inventory/api/inventory_api.gd").new()
	var cult2 := preload("res://modules/cultivation/api/cultivation_api.gd").new()
	econ2.load_data(econ_path)
	inv2.load_data(inv_path)
	cult2.load_save(cult_path)

	_assert("Tiền còn nguyên sau pause", int(econ2.get_balance()) == 250)
	_assert("Túi cá còn nguyên sau pause", int(inv2.get_item_count("fish_ca_com")) == 1)
	_assert("Tu vi còn nguyên sau pause", int(cult2.get_total_exp()) == 120)

	for fn in ["economy.cfg", "inventory.cfg", "cultivation.cfg"]:
		DirAccess.remove_absolute(pause_dir + fn)
		DirAccess.remove_absolute(pause_bak + fn)
