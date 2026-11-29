extends SceneTree
## Kiểm thử VIỆC 12: Thời tiết theo ngày (seed), lưu/tải, đổi bảng cá (Linh Triều/Mưa), đổi fog & sky shader.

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
	print("=== WEATHER SYSTEM TEST ===")
	var spot_lake: Resource = load("res://modules/fishing/data/resources/spot_ho_linh_ngu.tres")

	# 1. Đổi thời tiết -> bảng cá thay đổi (Cá Lóc Linh chỉ xuất hiện khi mưa)
	var rng := RandomNumberGenerator.new()
	rng.seed = 101
	var saw_loc_sun: bool = false
	for i in range(60):
		var f: Resource = Spawner.spawn_fish_for_spot(spot_lake, 0, rng, 5, "ngay", "nang")
		if f != null and str(f.get("id")) == "fish_ca_loc_linh":
			saw_loc_sun = true
	_assert("Trời nắng không spawn Cá Lóc Linh", not saw_loc_sun)

	rng.seed = 101
	var saw_loc_rain: bool = false
	for i in range(60):
		var f: Resource = Spawner.spawn_fish_for_spot(spot_lake, 0, rng, 5, "ngay", "mua")
		if f != null and str(f.get("id")) == "fish_ca_loc_linh":
			saw_loc_rain = true
	_assert("Trời mưa spawn được Cá Lóc Linh", saw_loc_rain)

	# 2. Linh triều tăng tỷ lệ cá hiếm (tier >= 1)
	var rare_sun: int = _count_rare_spawns(spot_lake, "nang", 200, 77)
	var rare_tide: int = _count_rare_spawns(spot_lake, "linh_trieu", 200, 77)
	_assert("Linh triều tăng tỷ lệ cá hiếm (%d > %d)" % [rare_tide, rare_sun], rare_tide > rare_sun)

	# 3. Thuộc tính hình ảnh đổi (fog_density & sky shader cloud_coverage)
	var sky := preload("res://modules/sky_dome/logic/sky_dome.gd").new() as Node3D
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.fog_enabled = true
	world_env.environment = env
	get_root().add_child(sky)
	get_root().add_child(world_env)
	sky.call("_ready")
	var mat := sky.call("get_shader_material") as ShaderMaterial

	sky.call("set_weather_visual", "nang", world_env)
	var fog_sun: float = env.fog_density
	var cov_sun: float = float(mat.get_shader_parameter("cloud_coverage"))
	sky.call("set_weather_visual", "suong", world_env)
	var fog_mist: float = env.fog_density
	sky.call("set_weather_visual", "mua", world_env)
	var cov_rain: float = float(mat.get_shader_parameter("cloud_coverage"))
	_assert("Sương dày tăng fog_density rõ rệt", fog_mist > fog_sun * 3.0)
	_assert("Mưa tăng cloud_coverage trên sky shader", cov_rain > cov_sun + 0.2)

	# 4. Lưu và tải lại thời tiết + HUD icon
	var tmp_clock: String = "user://_test_weather_clock.cfg"
	if FileAccess.file_exists(tmp_clock):
		DirAccess.remove_absolute(tmp_clock)
	var gc := preload("res://core/clock/game_clock.gd").new()
	gc.set_weather("linh_trieu")
	_assert("Lưu thời tiết thành công", gc.save(tmp_clock))

	var gc2 := preload("res://core/clock/game_clock.gd").new()
	_assert("Tải lại thời tiết thành công", gc2.load_save(tmp_clock))
	_assert("Thời tiết sau tải lại đúng linh_trieu", gc2.get_weather() == "linh_trieu")

	var hud_icon := preload("res://presentation/weather_hud/weather_hud.gd").new()
	get_root().add_child(hud_icon)
	hud_icon.call("_ready")
	hud_icon.call("apply_weather", "linh_trieu")
	var lbl := hud_icon.get("_label") as Label
	_assert("HUD icon hiển thị đúng Linh Triều", lbl != null and lbl.text.contains("Linh Triều"))

	hud_icon.free()
	gc.free()
	gc2.free()
	sky.free()
	world_env.free()
	if FileAccess.file_exists(tmp_clock):
		DirAccess.remove_absolute(tmp_clock)
	print("=== KẾT QUẢ: %d passed, %d failed ===" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)


func _count_rare_spawns(spot: Resource, weather: String, n: int, seed_val: int) -> int:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var rare_cnt: int = 0
	for i in range(n):
		var f: Resource = Spawner.spawn_fish_for_spot(spot, 0, rng, 5, "ngay", weather)
		if f != null and int(f.get("tier")) >= 1:
			rare_cnt += 1
	return rare_cnt
