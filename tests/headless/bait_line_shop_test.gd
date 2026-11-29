extends SceneTree
## Kiểm thử VIỆC 10: Mua Mồi Vạn Linh & Dây Tơ Linh (atomic), trang bị, tiêu hao, HUD lượt còn lại.

const BootHelpers: Script = preload("res://scenes/boot/boot_helpers.gd")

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
	print("=== BAIT & LINE SHOP TEST ===")
	var inv := preload("res://modules/inventory/api/inventory_api.gd").new()
	var econ := preload("res://modules/economy/api/economy_api.gd").new()
	var shop := preload("res://modules/shop/api/shop_api.gd").new()
	var fish_api := preload("res://modules/fishing/api/fishing_api.gd").new()
	var cult := preload("res://modules/cultivation/api/cultivation_api.gd").new()
	var eq := preload("res://modules/equipment/api/equipment_api.gd").new()

	var coord := preload("res://scenes/boot/service_coordinator.gd").new()
	coord.setup(inv, econ, shop, fish_api, cult, eq, null)
	fish_api.set_equipment_stats_provider(Callable(eq, "calculate_total_stats"))
	fish_api.set_equipped_line_provider(Callable(BootHelpers, "get_equipped_line").bind(eq))
	fish_api.set_equipped_bait_provider(Callable(BootHelpers, "get_equipped_bait").bind(eq))
	fish_api.set_bait_consumer(Callable(BootHelpers, "consume_bait_use").bind(eq))

	# 1. Mua thiếu tiền -> không trừ tiền, không thêm vật phẩm
	econ.add_funds(20, "init")
	var fail_buy: bool = coord.buy_shop_item("shop_bait_van_linh")
	_assert("Mua thiếu tiền trả về false", not fail_buy)
	_assert("Mua thiếu tiền không trừ tiền (vẫn 20 LT)", int(econ.get_balance()) == 20)
	_assert("Mua thiếu tiền không thêm vật phẩm vào túi", int(inv.get_item_count("bait_van_linh")) == 0)

	# 2. Đủ tiền -> mua Mồi Vạn Linh (60) + Dây Tơ Linh (180), trang bị & kiểm tra HUD
	econ.add_funds(300, "topup")
	_assert("Mua Mồi Vạn Linh thành công", coord.buy_shop_item("shop_bait_van_linh"))
	_assert("Mua Dây Tơ Linh thành công", coord.buy_shop_item("shop_line_to_linh"))
	_assert("Số dư còn đúng 80 LT (320 - 60 - 180)", int(econ.get_balance()) == 80)
	_assert("Trang bị Mồi Vạn Linh qua Equipment", coord.equip_item_from_inventory("bait", "bait_van_linh", 0))
	_assert("Trang bị Dây Tơ Linh qua Equipment", coord.equip_item_from_inventory("line", "line_to_linh", 0))

	var hud_node := preload("res://presentation/fishing_ui/gear_status_hud.gd").new()
	get_root().add_child(hud_node)
	hud_node.call("_ready")
	hud_node.call("setup", eq)
	var lbl := hud_node.get("_label") as Label
	_assert("HUD hiện đúng lượt mồi và độ bền dây", lbl != null and lbl.text.contains("10 lượt") and lbl.text.contains("100%"))

	# 3. Dây tốt hơn thì ngưỡng đứt cao hơn (125 vs 100 mặc định)
	var line_res: Resource = BootHelpers.get_equipped_line(eq)
	_assert("Dây Tơ Linh có max_tension_bonus = 25", line_res != null and is_equal_approx(float(line_res.get("max_tension_bonus")), 25.0))
	var ts_default := preload("res://modules/fishing/gameplay/battle/tension_system.gd").new()
	ts_default.setup(null, 0.0, 0.0)
	var ts_to_linh := preload("res://modules/fishing/gameplay/battle/tension_system.gd").new()
	ts_to_linh.setup(null, float(line_res.get("max_tension_bonus")), 0.0)
	_assert("Ngưỡng đứt Dây Tơ Linh cao hơn mặc định", ts_to_linh.max_tension > ts_default.max_tension)

	# 4. Mồi còn lượt có bonus; hết lượt không còn bonus
	_assert("Cast với Mồi Vạn Linh thành công", fish_api.cast("spot_cau_tau_ben_cang"))
	var bs: RefCounted = fish_api.get_bait_system()
	_assert("Mồi còn lượt -> remaining_uses = 10, preferred_tier = 1", int(bs.get("remaining_uses")) == 10 and int(bs.get("preferred_tier")) == 1)

	# Tiêu hao hết 10 lượt mồi
	fish_api.cancel()
	eq.consume_durability("bait", 10.0)
	hud_node.call("refresh")
	_assert("HUD cập nhật 0 lượt khi mồi hết", lbl.text.contains("0 lượt"))
	_assert("Cast lại khi hết mồi", fish_api.cast("spot_cau_tau_ben_cang"))
	_assert("Mồi hết lượt -> remaining_uses = 0, preferred_tier = 0", int(bs.get("remaining_uses")) == 0 and int(bs.get("preferred_tier")) == 0)

	hud_node.free()
	print("=== KẾT QUẢ: %d passed, %d failed ===" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)
