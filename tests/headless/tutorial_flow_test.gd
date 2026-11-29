extends SceneTree
## Kiểm thử headless luồng 6 bước Tutorial, lưu cờ vào save, nút Bỏ qua và Xem lại.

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
	print("=== TUTORIAL FLOW TEST ===")
	var tmp_save: String = "user://test_tutorial_flow.cfg"
	if FileAccess.file_exists(tmp_save):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_save))

	var save_mgr := preload("res://scenes/boot/save_manager.gd").new()
	_assert("Ban đầu chưa hoàn thành tutorial", not save_mgr.is_tutorial_completed(tmp_save))

	var hud := Control.new()
	hud.size = Vector2(1280.0, 720.0)
	get_root().add_child(hud)

	var settings_ui := preload("res://presentation/settings_ui/settings_ui.gd").new()
	hud.add_child(settings_ui)
	settings_ui.call("_ready")

	var tut := preload("res://presentation/tutorial_ui/tutorial_ui.gd").new()
	hud.add_child(tut)
	tut.call("_ready")
	tut.connect("tutorial_completed", func() -> void: save_mgr.set_tutorial_completed(true, tmp_save))
	settings_ui.connect("replay_tutorial_requested", func() -> void: tut.call("start_tutorial", true))

	tut.call("start_tutorial", false)
	_assert("Bước 1/6 hiển thị ban đầu", tut.visible and int(tut.call("get_current_step")) == 0)

	# Bước 1 -> 2: ra cuối cầu
	tut.call("notify_near_spot", true)
	_assert("Bước 1 -> 2 khi ra cuối cầu", int(tut.call("get_current_step")) == 1)

	# Bước 2 -> 3: thả cần
	tut.call("_on_state_changed", {"to_state": "WAITING"})
	_assert("Bước 2 -> 3 khi thả cần", int(tut.call("get_current_step")) == 2)

	# Bước 3 -> 4: giật trúng vào FIGHT
	tut.call("_on_state_changed", {"to_state": "FIGHT"})
	_assert("Bước 3 -> 4 khi giật vào giằng co", int(tut.call("get_current_step")) == 3)

	# Bước 4 -> 5: thu phục cá xong
	tut.call("_on_fish_caught", {})
	_assert("Bước 4 -> 5 khi bắt được cá", int(tut.call("get_current_step")) == 4)

	# Bước 5 -> 6: mở Túi Hấp thu
	tut.call("notify_inventory_absorbed")
	_assert("Bước 5 -> 6 khi hấp thu linh khí", int(tut.call("get_current_step")) == 5)

	# Bước 6 -> hoàn tất bằng chạm nút Hoàn tất
	var btn_done := tut.find_child("BtnDoneTutorial", true, false) as Button
	_assert("Nút Hoàn tất hiện ở bước 6", btn_done != null and btn_done.visible)
	if btn_done != null:
		btn_done.pressed.emit()
	_assert("Hoàn tất bước 6 ẩn tutorial và lưu cờ", not tut.visible and bool(tut.call("is_completed")))
	_assert("Cờ hoàn thành đã lưu vào save", save_mgr.is_tutorial_completed(tmp_save))

	# Tải lại save: tạo instance mới -> không hiện lại
	var tut2 := preload("res://presentation/tutorial_ui/tutorial_ui.gd").new()
	hud.add_child(tut2)
	tut2.call("_ready")
	var loaded_done: bool = save_mgr.is_tutorial_completed(tmp_save)
	tut2.call("set_completed_from_save", loaded_done)
	tut2.call("start_tutorial", false)
	_assert("Tải lại save thì tutorial không hiện lại", not tut2.visible)

	# Bấm Xem lại hướng dẫn trong Cài Đặt -> mở lại bước 1/6
	var btn_replay := settings_ui.find_child("BtnReplayTutorial", true, false) as Button
	_assert("Có nút Xem lại hướng dẫn trong Cài Đặt", btn_replay != null)
	if btn_replay != null:
		btn_replay.pressed.emit()
	_assert("Bấm Xem lại mở lại tutorial ở bước 1/6", tut.visible and int(tut.call("get_current_step")) == 0)

	# Bấm nút Bỏ qua -> ẩn ngay
	var btn_skip := tut.find_child("BtnSkipTutorial", true, false) as Button
	if btn_skip != null:
		btn_skip.pressed.emit()
	_assert("Bấm Bỏ qua ẩn tutorial", not tut.visible and bool(tut.call("is_completed")))

	hud.free()
	print("=== KẾT QUẢ: %d passed, %d failed ===" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)
