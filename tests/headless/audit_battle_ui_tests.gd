extends RefCounted
## Các ca kiểm thử chiến đấu, UI chạm và chu kỳ ngày/đêm tách từ audit_fixes_test.gd.


static func run(assert_cb: Callable, root: Window) -> void:
	_test_battle_hp_stamina_qi(assert_cb)
	_test_battle_vertical_steering(assert_cb)
	_test_battle_skill_integration(assert_cb)
	_test_battle_ui_touch_isolation(assert_cb, root)
	_test_battle_menu_buttons_hidden_and_touch(assert_cb, root)
	_test_day_night_cycle(assert_cb, root)


static func _test_battle_hp_stamina_qi(assert_cb: Callable) -> void:
	var FishDataScript: Script = preload("res://modules/fishing/gameplay/fish/fish_data.gd")
	var BattleScript: Script = preload("res://modules/fishing/gameplay/battle/fishing_battle.gd")
	var LineScript: Script = preload("res://modules/fishing/gameplay/equipment/fishing_line.gd")
	var fd: RefCounted = FishDataScript.new()
	fd.strength = 30.0
	fd.stamina = 100.0
	fd.max_hp = 80.0
	fd.max_qi = 60.0
	var bat: RefCounted = BattleScript.new()
	var rod := Resource.new()
	rod.set_script(preload("res://modules/fishing/data/rod_spec.gd"))
	rod.set("id", "rod_test")
	rod.set("max_tension", 120.0)
	rod.set("current_durability", 100)
	var line: RefCounted = LineScript.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	bat.start_battle(rod, line, fd, 0.0, 1.0, rng, {})
	assert_cb.call("Battle HP khởi tạo đúng max_hp", is_equal_approx(bat.fish_hp, 80.0))
	assert_cb.call("Battle Sức khởi tạo đúng stamina", is_equal_approx(bat.fish_stamina, 100.0))
	assert_cb.call("Battle Nội năng khởi tạo đúng max_qi", is_equal_approx(bat.fish_qi, 60.0))
	var center_t: float = (bat.tension_system.safe_min + bat.tension_system.safe_max) * 0.5
	for i in range(60):
		bat.tension_system.current_tension = center_t
		var res: String = bat.update(fd, true, false, 1.0, 0.5)
		if res == "CAUGHT":
			break
	assert_cb.call("Sức giảm sau nhiều frame chiến đấu", bat.fish_stamina < 100.0)
	var stam_low: bool = bat.fish_stamina < fd.stamina * 0.25
	if not stam_low:
		bat.fish_stamina = 5.0
	for i in range(30):
		bat.update(fd, true, false, 1.0, 0.5)
	assert_cb.call("HP giảm khi sức thấp", bat.fish_hp < 80.0)


static func _test_battle_skill_integration(assert_cb: Callable) -> void:
	var FishDataScript: Script = preload("res://modules/fishing/gameplay/fish/fish_data.gd")
	var BattleScript: Script = preload("res://modules/fishing/gameplay/battle/fishing_battle.gd")
	var LineScript: Script = preload("res://modules/fishing/gameplay/equipment/fishing_line.gd")
	var SpecScript: Script = preload("res://modules/fishing/gameplay/skills/battle_skill_spec.gd")
	var fd: RefCounted = FishDataScript.new()
	fd.strength = 40.0
	fd.stamina = 200.0
	fd.max_hp = 150.0
	fd.max_qi = 80.0
	var bat: RefCounted = BattleScript.new()
	var rod := Resource.new()
	rod.set_script(preload("res://modules/fishing/data/rod_spec.gd"))
	rod.set("id", "rod_test2")
	rod.set("max_tension", 150.0)
	rod.set("current_durability", 100)
	var line: RefCounted = LineScript.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	bat.start_battle(rod, line, fd, 0.0, 1.0, rng, {})

	var p_skill: Resource = SpecScript.new()
	p_skill.id = "skill_toa_ngu"
	p_skill.owner_type = "player"
	p_skill.qi_cost = 25.0
	p_skill.cooldown = 5.0
	p_skill.duration = 2.0
	p_skill.effect_type = "pull_reduce"
	p_skill.effect_power = 0.4
	var r1: Dictionary = bat.use_player_skill(p_skill)
	assert_cb.call("Skill người chơi tiêu hao linh lực trong battle", bool(r1.get("ok", false)) and is_equal_approx(bat.player_qi, 75.0))
	var r2: Dictionary = bat.use_player_skill(p_skill)
	assert_cb.call("Skill người chơi bị cooldown trong battle", not bool(r2.get("ok", true)) and str(r2.get("reason", "")) == "cooldown")

	var center_t: float = (bat.tension_system.safe_min + bat.tension_system.safe_max) * 0.5
	bat.tension_system.current_tension = center_t
	bat.update(fd, false, false, 1.0, 0.1)
	var pull_eff: float = bat.player_skills.get_effect_multiplier("pull_reduce")
	assert_cb.call("Hiệu ứng pull_reduce đang hoạt động", pull_eff > 0.0)

	var f_skill: Resource = SpecScript.new()
	f_skill.id = "skill_vay_duoi"
	f_skill.owner_type = "fish"
	f_skill.qi_cost = 20.0
	f_skill.cooldown = 10.0
	f_skill.telegraph_time = 0.3
	f_skill.duration = 2.0
	f_skill.effect_type = "fish_surge"
	f_skill.effect_power = 0.5
	var fish_specs: Array[Resource] = [f_skill]
	bat.set_fish_skills(fish_specs)
	bat.tension_system.current_tension = center_t
	bat.update(fd, false, false, 1.0, 0.1)
	assert_cb.call("Cá AI dùng kỹ năng tiêu hao nội năng", bat.fish_qi < 80.0 or bat.fish_skills.is_telegraphing())

	bat.player_qi = 5.0
	var r3: Dictionary = bat.use_player_skill(p_skill)
	var reason: String = str(r3.get("reason", ""))
	assert_cb.call("Skill bị từ chối khi thiếu linh lực hoặc cooldown", not bool(r3.get("ok", true)) and (reason == "no_qi" or reason == "cooldown"))


static func _test_battle_ui_touch_isolation(assert_cb: Callable, root: Window) -> void:
	var hud := Control.new()
	hud.size = Vector2(1280.0, 720.0)
	root.add_child(hud)

	var old_btn := Button.new()
	old_btn.position = Vector2(900.0, 100.0)
	old_btn.size = Vector2(200.0, 80.0)
	hud.add_child(old_btn)

	var helper := preload("res://presentation/fishing_ui/touch_button_helper.gd").new()
	hud.add_child(helper)
	var called: Array[bool] = [false]
	helper.bind_hold(old_btn, func() -> void: called[0] = true, func() -> void: pass)

	var overlay := ColorRect.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.size = Vector2(1280.0, 720.0)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	hud.add_child(overlay)

	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	touch.index = 0
	touch.position = Vector2(950.0, 130.0)
	helper._input(touch)
	assert_cb.call("Nút bị lớp khác phủ lên KHÔNG gọi reel/release", not called[0])
	hud.free()


static func _test_battle_menu_buttons_hidden_and_touch(assert_cb: Callable, root: Window) -> void:
	var hud := Control.new()
	hud.size = Vector2(1280.0, 720.0)
	root.add_child(hud)

	const NAMES: Array[String] = ["BtnToggleInventory", "BtnToggleEquipment", "BtnToggleSkills", "BtnToggleSettings"]
	var btns: Array[Button] = []
	var tapped: Array[bool] = [false]
	var helper := preload("res://presentation/fishing_ui/touch_button_helper.gd").new()
	hud.add_child(helper)
	for i in range(NAMES.size()):
		var b := Button.new()
		b.name = NAMES[i]
		b.position = Vector2(20.0 + float(i) * 110.0, 16.0)
		b.size = Vector2(96.0, 38.0)
		hud.add_child(b)
		helper.bind_tap(b, func() -> void: tapped[0] = true)
		btns.append(b)

	var battle_ui := preload("res://presentation/fishing_battle_ui/fishing_battle_ui.gd").new()
	hud.add_child(battle_ui)
	battle_ui.call("_ready")
	battle_ui.call("_on_state_changed", {"to_state": "FIGHT"})

	var all_hidden := true
	for b in btns:
		if b.visible:
			all_hidden = false
	assert_cb.call("Khi FIGHT cả 4 nút menu đều bị ẩn", all_hidden)

	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	touch.index = 0
	touch.position = Vector2(50.0, 30.0)
	helper._input(touch)
	assert_cb.call("Chạm vào vùng nút menu khi đang FIGHT không kích hoạt", not tapped[0])

	battle_ui.call("_on_state_changed", {"to_state": "IDLE"})
	var all_shown := true
	for b in btns:
		if not b.visible:
			all_shown = false
	assert_cb.call("Thoát FIGHT các nút menu hiện lại", all_shown)

	var skill_box := battle_ui.get("_skill_container") as HBoxContainer
	var skill_ok := skill_box != null and skill_box.get_child_count() >= 2
	if skill_ok:
		var first_btn := skill_box.get_child(0) as Button
		var box_h: float = skill_box.offset_bottom - skill_box.offset_top
		skill_ok = (
			is_equal_approx(skill_box.anchor_top, 1.0)
			and is_equal_approx(skill_box.anchor_bottom, 1.0)
			and skill_box.offset_bottom <= -12.0
			and box_h >= 44.0
			and first_btn.custom_minimum_size.y >= 44.0
		)
	assert_cb.call("Nút kỹ năng cao ≥44px và cách mép dưới ≥12px", skill_ok)
	hud.free()


static func _test_day_night_cycle(assert_cb: Callable, root: Window) -> void:
	var sky := preload("res://modules/sky_dome/logic/sky_dome.gd").new() as Node3D
	var sun := DirectionalLight3D.new()
	root.add_child(sky)
	root.add_child(sun)
	sky.call("_ready")
	sky.call("set_sun_light", sun)

	sky.call("set_time_of_day", 12.0)
	var day_energy: float = sun.light_energy
	var day_col: Color = (sky.call("get_shader_material") as ShaderMaterial).get_shader_parameter("sky_top_color")
	sky.call("set_time_of_day", 23.0)
	var night_energy: float = sun.light_energy
	var night_col: Color = (sky.call("get_shader_material") as ShaderMaterial).get_shader_parameter("sky_top_color")
	assert_cb.call("Đổi giờ ngày/đêm làm đổi light_energy", day_energy > night_energy + 0.5)
	assert_cb.call("Đổi giờ ngày/đêm làm đổi màu trời", day_col != night_col)

	var gc := root.get_node_or_null("GameClock")
	if gc != null:
		gc.call("set_time", 12.0)
		sky.call("_sync_from_clock")
		var e1: float = sun.light_energy
		gc.set("time_speed", 11.0)
		gc.call("_process", 1.0)
		sky.call("_sync_from_clock")
		var e2: float = sun.light_energy
		assert_cb.call("Tick tự nhiên của GameClock làm đổi light_energy", e1 > e2 + 0.5)
	sky.free()
	sun.free()



static func _test_battle_vertical_steering(assert_cb: Callable) -> void:
	var FishDataScript: Script = preload("res://modules/fishing/gameplay/fish/fish_data.gd")
	var BattleScript: Script = preload("res://modules/fishing/gameplay/battle/fishing_battle.gd")
	var LineScript: Script = preload("res://modules/fishing/gameplay/equipment/fishing_line.gd")
	var fd: RefCounted = FishDataScript.new()
	fd.strength = 30.0
	fd.stamina = 1000.0
	fd.max_hp = 800.0
	fd.max_qi = 60.0
	var rod := Resource.new()
	rod.set_script(preload("res://modules/fishing/data/rod_spec.gd"))
	rod.set("id", "rod_vertical_test")
	rod.set("max_tension", 120.0)
	rod.set("current_durability", 100)
	var line_a: RefCounted = LineScript.new()
	var line_b: RefCounted = LineScript.new()
	var a: RefCounted = BattleScript.new()
	var b: RefCounted = BattleScript.new()
	var rng_a := RandomNumberGenerator.new()
	var rng_b := RandomNumberGenerator.new()
	rng_a.seed = 913
	rng_b.seed = 913
	a.start_battle(rod, line_a, fd, 0.0, 1.0, rng_a, {})
	b.start_battle(rod, line_b, fd, 0.0, 1.0, rng_b, {})
	var center_a: float = (a.tension_system.safe_min + a.tension_system.safe_max) * 0.5
	var center_b: float = (b.tension_system.safe_min + b.tension_system.safe_max) * 0.5
	a.tension_system.current_tension = center_a
	b.tension_system.current_tension = center_b
	b.rod_steer_y = 1.0
	a.update(fd, false, false, 1.0, 0.1)
	b.update(fd, false, false, 1.0, 0.1)
	assert_cb.call("Joystick trục dọc tác động riêng lên lực căng", not is_equal_approx(a.tension_system.current_tension, b.tension_system.current_tension))
