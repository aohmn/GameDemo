extends SceneTree
## Kiểm thử VIỆC 13: MỘT script NPC chung đọc .tres, đúng vị trí theo giờ, chạm mở đúng hội thoại.

const NpcManager: Script = preload("res://modules/npc/api/npc_manager.gd")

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
	print("=== NPC DATA TEST ===")
	var world := Node3D.new()
	get_root().add_child(world)
	var hud := Control.new()
	get_root().add_child(hud)

	var dlg := preload("res://presentation/dialog_ui/dialog_ui.gd").new()
	hud.add_child(dlg)
	dlg.call("_ready")

	var npcs: Array[Node3D] = NpcManager.spawn_all(world)
	_assert("Sinh đủ 4 NPC từ .tres (3 chính + 1 NPC thử)", npcs.size() == 4)

	# Tìm NPC thử (Tiểu Đồng Bến Cảng) được thêm hoàn toàn bằng .tres
	var test_npc: Node3D = null
	var merchant_npc: Node3D = null
	for n in npcs:
		if n.name == "NPC_npc_thu_nghiem":
			test_npc = n
		elif n.name == "NPC_npc_chu_thuong_hoi":
			merchant_npc = n
	_assert("Tìm thấy NPC thử thêm bằng .tres", test_npc != null)

	if test_npc != null:
		test_npc.call("sync_schedule", 10)
		_assert("NPC thử đúng vị trí ban ngày (10h -> -0.5, 0, 5.0)", test_npc.position.is_equal_approx(Vector3(-0.5, 0.0, 5.0)))
		test_npc.call("sync_schedule", 21)
		_assert("NPC thử đúng vị trí ban đêm (21h -> 3.0, 0, 2.0)", test_npc.position.is_equal_approx(Vector3(3.0, 0.0, 2.0)))

		var payload: Dictionary = test_npc.call("interact") as Dictionary
		dlg.call("show_dialog", payload)
		var name_lbl := dlg.get("_name_label") as Label
		_assert("Chạm NPC thử mở đúng tên hội thoại", dlg.visible and name_lbl.text.contains("Tiểu Đồng Bến Cảng"))

	if merchant_npc != null:
		merchant_npc.call("sync_schedule", 12)
		_assert("Chủ Thương Hội đứng đúng trước Thương Hội lúc 12h", merchant_npc.position.is_equal_approx(Vector3(9.8, 0.0, -8.2)))
		var p2: Dictionary = merchant_npc.call("interact") as Dictionary
		dlg.call("show_dialog", p2)
		var shop_opened: Array[bool] = [false]
		dlg.connect("shop_open_requested", func() -> void: shop_opened[0] = true)
		var btn_act := dlg.find_child("BtnDialogAction", true, false) as Button
		_assert("Hội thoại Chủ Thương Hội có nút Mở Thương Hội", btn_act != null and btn_act.visible and btn_act.text == "Mở Thương Hội")
		if btn_act != null:
			btn_act.pressed.emit()
		_assert("Bấm nút hành động phát signal mở Shop", shop_opened[0])

	world.free()
	hud.free()
	print("=== KẾT QUẢ: %d passed, %d failed ===" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)
