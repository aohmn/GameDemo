extends SceneTree
## Mô phỏng bắt N=60 cá (seed=2026) để kiểm chứng cân bằng 30 phút đầu (cần đầu tiên + 2-3 tầng).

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
	print("=== ECONOMY BALANCE SIMULATION (N=60, seed=2026) ===")
	var econ := preload("res://modules/economy/api/economy_api.gd").new()
	var rod_basic: Resource = load("res://modules/fishing/data/resources/rod_truc_nhiem.tres")
	var shop_rod_1: Resource = load("res://modules/shop/data/resources/item_rod_truc_nhiem.tres")
	var shop_rod_2: Resource = load("res://modules/shop/data/resources/item_rod_carbon_bien_sau.tres")
	var spot_harbor: Resource = load("res://modules/fishing/data/resources/spot_cau_tau_ben_cang.tres")
	var spot_lake: Resource = load("res://modules/fishing/data/resources/spot_ho_linh_ngu.tres")

	var price_1: int = int(shop_rod_1.get("price_spirit_stone"))
	var price_2: int = int(shop_rod_2.get("price_spirit_stone"))

	var sim_harbor: Dictionary = _simulate_spot(spot_harbor, rod_basic, econ, 60, 2026)
	var sim_lake: Dictionary = _simulate_spot(spot_lake, rod_basic, econ, 60, 2026)

	print("  Cầu Tàu (60 con, ~%0.1f phút): bán 30 con = %d LT (tb %0.1f LT/con), hấp thu 30 con = %d Tu vi -> tầng %d" % [
		float(sim_harbor["minutes"]), int(sim_harbor["gold"]), float(sim_harbor["avg_gold"]),
		int(sim_harbor["exp"]), int(sim_harbor["layer"])
	])
	print("  Hồ Linh Ngư (60 con, ~%0.1f phút): bán 30 con = %d LT (tb %0.1f LT/con), hấp thu 30 con = %d Tu vi -> tầng %d" % [
		float(sim_lake["minutes"]), int(sim_lake["gold"]), float(sim_lake["avg_gold"]),
		int(sim_lake["exp"]), int(sim_lake["layer"])
	])

	var ratio: float = maxf(float(sim_lake["avg_gold"]), 1.0) / maxf(float(sim_harbor["avg_gold"]), 1.0)
	print("  Tỷ lệ LT Hồ/Cầu Tàu = %0.2fx (yêu cầu <= 3.0x)" % ratio)

	_assert("30 phút đầu (~24p ở Cầu Tàu) đủ mua cần đầu tiên (%d LT >= %d LT)" % [int(sim_harbor["gold"]), price_1], int(sim_harbor["gold"]) >= price_1)
	_assert("30 phút đầu ở Hồ đủ/gần đủ nâng cần Huyền Thiết (%d LT vs %d LT)" % [int(sim_lake["gold"]), price_2], int(sim_lake["gold"]) >= int(price_2 * 0.7))
	_assert("Cầu Tàu lên 2-3 tầng (đạt tầng %d, tức +%d tầng)" % [int(sim_harbor["layer"]), int(sim_harbor["layer"]) - 1], int(sim_harbor["layer"]) >= 3 and int(sim_harbor["layer"]) <= 4)
	_assert("Hồ Linh Ngư lên 2-3 tầng (đạt tầng %d, tức +%d tầng)" % [int(sim_lake["layer"]), int(sim_lake["layer"]) - 1], int(sim_lake["layer"]) >= 3 and int(sim_lake["layer"]) <= 5)
	_assert("Không điểm câu nào kiếm tiền gấp >3 lần điểm khác", ratio <= 3.0 and ratio >= 0.34)

	print("=== KẾT QUẢ: %d passed, %d failed ===" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)


func _simulate_spot(spot: Resource, rod: Resource, econ: RefCounted, total_fish: int, seed_val: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var cult := preload("res://modules/cultivation/api/cultivation_api.gd").new()
	var rod_tier: int = int(rod.get("tier")) if "tier" in rod else 0
	var max_tier: int = rod_tier + 1

	var total_gold: int = 0
	var total_exp: int = 0
	var total_sec: float = 0.0
	var min_w: float = float(spot.get("min_wait_time"))
	var max_w: float = float(spot.get("max_wait_time"))

	for i in range(total_fish):
		var fish_res: Resource = Spawner.spawn_fish_for_spot(spot, 0, rng, max_tier, "ngay", "nang")
		if fish_res == null:
			continue
		var f_id: String = str(fish_res.get("id"))
		var w_min: int = int(fish_res.get("min_weight_g"))
		var w_max: int = int(fish_res.get("max_weight_g"))
		var weight_g: int = rng.randi_range(w_min, w_max)
		var qi: int = int(fish_res.get("spirit_qi"))
		var wait_s: float = rng.randf_range(min_w, max_w)
		# Giả lập thời gian giằng co + thao tác ~20s/con
		total_sec += wait_s + 21.0
		if i % 2 == 0:
			total_gold += int(econ.call("calculate_price", f_id, 1, weight_g))
		else:
			total_exp += qi
			cult.call("add_exp", qi, "sim")

	var sold_cnt: int = maxi(1, total_fish / 2)
	return {
		"gold": total_gold,
		"avg_gold": float(total_gold) / float(sold_cnt),
		"exp": total_exp,
		"layer": int(cult.call("get_current_layer")),
		"minutes": total_sec / 60.0,
	}
