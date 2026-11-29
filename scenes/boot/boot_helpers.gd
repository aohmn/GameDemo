extends RefCounted
## Helper khởi tạo UI đấu cá và cầu nối dây câu giữa EquipmentAPI và FishingAPI.

const BOOT_HELPERS_SELF: Script = preload("res://scenes/boot/boot_helpers.gd")


static func mount_battle_ui(hud: CanvasLayer, fishing_api: RefCounted) -> void:
	var battle_ui_script: Script = load("res://presentation/fishing_battle_ui/fishing_battle_ui.gd") as Script
	if battle_ui_script != null and hud != null:
		var battle_ui := battle_ui_script.new() as Control
		if battle_ui != null:
			hud.add_child(battle_ui)
			if fishing_api != null and battle_ui.has_method("set_fishing_api"):
				battle_ui.call("set_fishing_api", fishing_api)


static func mount_underwater_cam(hud: CanvasLayer) -> void:
	var cam_script: Script = load("res://presentation/underwater_cam/underwater_cam_panel.gd") as Script
	if cam_script != null and hud != null:
		var cam_panel := cam_script.new() as Control
		if cam_panel != null:
			hud.add_child(cam_panel)


static func mount_shared_fish(world_parent: Node3D) -> void:
	var fish_script: Script = load("res://presentation/underwater_cam/underwater_fish_scene.gd") as Script
	if fish_script != null and world_parent != null:
		var fish_node := fish_script.new() as Node3D
		if fish_node != null:
			world_parent.add_child(fish_node)


static func mount_fishing_joystick(hud: CanvasLayer, fishing_api: RefCounted) -> void:
	var joy_script: Script = load("res://presentation/fishing_joystick/fishing_joystick.gd") as Script
	if joy_script != null and hud != null:
		var joy := joy_script.new() as Control
		if joy != null:
			hud.add_child(joy)
			if fishing_api != null and joy.has_method("set_fishing_api"):
				joy.call("set_fishing_api", fishing_api)


static func mount_tutorial_ui(
	hud: CanvasLayer,
	save_manager: RefCounted,
	settings_ui: Control,
	inventory_ui: Control,
	cast_coordinator: RefCounted
) -> Control:
	var tut_script: Script = load("res://presentation/tutorial_ui/tutorial_ui.gd") as Script
	if tut_script == null or hud == null:
		return null
	var tut := tut_script.new() as Control
	if tut == null:
		return null
	hud.add_child(tut)
	if save_manager != null:
		var done: bool = bool(save_manager.call("is_tutorial_completed"))
		tut.call("set_completed_from_save", done)
		if tut.has_signal("tutorial_completed"):
			tut.connect("tutorial_completed", func() -> void:
				save_manager.call("set_tutorial_completed", true)
			)
		if not done:
			tut.call("start_tutorial", false)
	if settings_ui != null and settings_ui.has_signal("replay_tutorial_requested"):
		settings_ui.connect("replay_tutorial_requested", func() -> void:
			tut.call("start_tutorial", true)
		)
	if inventory_ui != null and inventory_ui.has_signal("fish_action_requested"):
		inventory_ui.connect("fish_action_requested", func(action: String, _fid: String, _cnt: int) -> void:
			if action == "absorb":
				tut.call("notify_inventory_absorbed")
		)
	if cast_coordinator != null and cast_coordinator.has_method("set_tutorial_ui"):
		cast_coordinator.call("set_tutorial_ui", tut)
	return tut


static func get_equipped_line(equipment_api: RefCounted) -> Resource:
	if equipment_api == null:
		return null
	var line_id: String = str(equipment_api.call("get_equipped_item_id", "line"))
	if line_id.is_empty():
		return null
	var spec: Resource = equipment_api.call("get_item_spec", line_id) as Resource
	if spec == null:
		return null
	var res: Resource = spec.duplicate()
	var cur_dur: float = float(equipment_api.call("get_item_durability", line_id))
	if "current_durability" in res:
		res.set("current_durability", cur_dur)
	elif "durability" in res:
		res.set("durability", cur_dur)
	return res


static func consume_line_durability(equipment_api: RefCounted, used: float) -> void:
	if equipment_api != null and used > 0.0:
		equipment_api.call("consume_durability", "line", used)


static func get_equipped_bait(equipment_api: RefCounted) -> Dictionary:
	if equipment_api == null:
		return {}
	var bait_id: String = str(equipment_api.call("get_equipped_item_id", "bait"))
	if bait_id.is_empty():
		return {}
	var spec: Resource = equipment_api.call("get_item_spec", bait_id) as Resource
	if spec == null:
		return {}
	var uses: int = int(equipment_api.call("get_item_durability", bait_id))
	var tier_val: int = int(spec.get("tier")) if "tier" in spec else 0
	var rare_bonus: float = float(spec.get("rare_fish_rate_bonus")) if "rare_fish_rate_bonus" in spec else 0.0
	return {"id": bait_id, "tier": tier_val, "uses": uses, "attraction": 1.0 + rare_bonus * 0.05}


static func consume_bait_use(amount: float, equipment_api: RefCounted) -> void:
	if equipment_api != null and amount > 0.0:
		equipment_api.call("consume_durability", "bait", amount)


static func wire_fishing_equipment(fishing_api: RefCounted, equipment_api: RefCounted, host: Node) -> void:
	if fishing_api == null or equipment_api == null:
		return
	if fishing_api.has_method("get_all_rods"):
		for rod in (fishing_api.call("get_all_rods") as Array):
			equipment_api.call("register_item_spec", rod)
	fishing_api.call("set_equipment_stats_provider", Callable(equipment_api, "calculate_total_stats"))
	fishing_api.call("set_equipped_line_provider", Callable(host, "_get_equipped_line_resource"))
	fishing_api.call("set_line_durability_consumer", Callable(host, "_consume_equipped_line_durability"))
	fishing_api.call("set_equipped_bait_provider", Callable(BOOT_HELPERS_SELF, "get_equipped_bait").bind(equipment_api))
	fishing_api.call("set_bait_consumer", Callable(BOOT_HELPERS_SELF, "consume_bait_use").bind(equipment_api))


static func mount_gear_status_hud(hud: CanvasLayer, equipment_api: RefCounted) -> Control:
	var hud_script: Script = load("res://presentation/fishing_ui/gear_status_hud.gd") as Script
	if hud_script == null or hud == null:
		return null
	var node := hud_script.new() as Control
	if node != null:
		hud.add_child(node)
		if equipment_api != null and node.has_method("setup"):
			node.call("setup", equipment_api)
	var codex_script: Script = load("res://presentation/fish_codex_ui/fish_codex_ui.gd") as Script
	if codex_script != null:
		var codex := codex_script.new() as Control
		if codex != null:
			hud.add_child(codex)
	var weather_script: Script = load("res://presentation/weather_hud/weather_hud.gd") as Script
	if weather_script != null:
		var w_hud := weather_script.new() as Control
		if w_hud != null:
			hud.add_child(w_hud)
	return node


static func mount_npcs_and_dialog(world_parent: Node3D, hud: CanvasLayer, shop_ui: Control) -> void:
	var npc_mgr: Script = load("res://modules/npc/api/npc_manager.gd") as Script
	if npc_mgr != null and world_parent != null:
		npc_mgr.call("spawn_all", world_parent)
	var dlg_script: Script = load("res://presentation/dialog_ui/dialog_ui.gd") as Script
	if dlg_script != null and hud != null:
		var dlg := dlg_script.new() as Control
		if dlg != null:
			hud.add_child(dlg)
			if shop_ui != null and dlg.has_signal("shop_open_requested"):
				dlg.connect("shop_open_requested", func() -> void:
					if shop_ui.has_method("set_open"):
						shop_ui.call("set_open", true)
				)


static func mount_quests_ui(hud: CanvasLayer, coordinator: RefCounted) -> RefCounted:
	var q_api_script: Script = load("res://modules/quests/api/quest_api.gd") as Script
	var q_ui_script: Script = load("res://presentation/quests_ui/quests_ui.gd") as Script
	if q_api_script == null or q_ui_script == null or hud == null:
		return null
	var q_api := q_api_script.new() as RefCounted
	q_api.call("load_save")
	var q_ui := q_ui_script.new() as Control
	hud.add_child(q_ui)
	q_ui.call("setup", q_api)
	if coordinator != null and q_ui.has_signal("claim_requested"):
		q_ui.connect("claim_requested", func(qid: String) -> void:
			coordinator.call("claim_quest_reward", q_api, qid)
			q_ui.call("_refresh_view")
		)
	return q_api


static func mount_crafting_ui(hud: CanvasLayer, crafting_api: RefCounted, coordinator: RefCounted) -> Control:
	var c_script: Script = load("res://presentation/crafting_ui/crafting_ui.gd") as Script
	if c_script == null or hud == null or crafting_api == null:
		return null
	var c_ui := c_script.new() as Control
	hud.add_child(c_ui)
	c_ui.call("setup", crafting_api)
	if coordinator != null:
		var eb: Node = hud.get_node_or_null("/root/EventBus")
		if eb != null and eb.has_method("subscribe"):
			eb.call("subscribe", "crafting_craft_completed", Callable(coordinator, "on_craft_completed"))
		if c_ui.has_signal("craft_requested"):
			c_ui.connect("craft_requested", func(rid: String) -> void:
				coordinator.call("craft_item", rid)
				c_ui.call("_refresh_view")
			)
		if c_ui.has_signal("repair_requested"):
			c_ui.connect("repair_requested", func(slot: String) -> void:
				coordinator.call("repair_gear", slot)
				c_ui.call("_refresh_view")
			)
	return c_ui


static func mount_teleport_ui(hud: CanvasLayer, map_manager: Node3D, cultivation_api: RefCounted) -> Control:
	var t_script: Script = load("res://presentation/teleport_ui/teleport_ui.gd") as Script
	if t_script == null or hud == null or map_manager == null:
		return null
	var t_ui := t_script.new() as Control
	hud.add_child(t_ui)
	t_ui.call("setup", map_manager, cultivation_api)
	return t_ui


static func setup_sky_and_sun(parent: Node, sky_script: Script, map_manager: Node3D) -> Node:
	var sky: Node = sky_script.new()
	parent.add_child(sky)
	sync_sun_direction(sky, map_manager)
	return sky


static func sync_sun_direction(sky_dome: Node, map_manager: Node3D) -> void:
	if map_manager == null:
		return
	var current_map: Node = map_manager.call("get_current_map") as Node
	if current_map == null or not current_map.has_method("get_sun_direction"):
		return
	var sun_dir: Vector3 = current_map.call("get_sun_direction")
	if sky_dome != null and sky_dome.has_method("set_sun_direction"):
		sky_dome.call("set_sun_direction", sun_dir)
	var sun_node: DirectionalLight3D = current_map.get_node_or_null("SunLight") as DirectionalLight3D
	if sun_node != null and sky_dome != null and sky_dome.has_method("set_sun_light"):
		sky_dome.call("set_sun_light", sun_node)
	if current_map.has_method("get_water_material"):
		var water_mat: ShaderMaterial = current_map.call("get_water_material") as ShaderMaterial
		if water_mat != null:
			water_mat.set_shader_parameter("sun_dir", sun_dir)


static func instantiate_ui(hud: CanvasLayer, path: String) -> Control:
	if not ResourceLoader.exists(path):
		return null
	var scene := load(path) as PackedScene
	if scene == null:
		return null
	var ui := scene.instantiate() as Control
	if ui != null and hud != null:
		hud.add_child(ui)
	return ui


static func instantiate_scene(parent: Node, path: String) -> Node:
	if not ResourceLoader.exists(path):
		return null
	var scene := load(path) as PackedScene
	if scene == null:
		return null
	var node := scene.instantiate()
	if node != null and parent != null:
		parent.add_child(node)
	return node
