extends SceneTree
## Kiểm thử VIỆC 8: Đổi 3 mức đồ họa (Thấp/Vừa/Cao), tắt camera dưới nước ở mức Thấp, ghi FPS log.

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
	print("=== GRAPHICS QUALITY TEST ===")
	var root_node := Node3D.new()
	get_root().add_child(root_node)

	var sun := DirectionalLight3D.new()
	sun.shadow_enabled = true
	root_node.add_child(sun)

	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.fog_enabled = true
	world_env.environment = env
	root_node.add_child(world_env)

	var mist0 := MeshInstance3D.new()
	mist0.name = "MistLayer_0"
	root_node.add_child(mist0)
	var mist1 := MeshInstance3D.new()
	mist1.name = "MistLayer_1"
	root_node.add_child(mist1)

	var mm_inst := MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.instance_count = 100
	mm_inst.multimesh = mm
	root_node.add_child(mm_inst)

	var cam_panel := preload("res://presentation/underwater_cam/underwater_cam_panel.gd").new()
	root_node.add_child(cam_panel)
	cam_panel.call("_ready")

	var settings := preload("res://presentation/settings_ui/settings_ui.gd").new()
	root_node.add_child(settings)
	settings.call("_ready")
	settings.call("set_target_root", root_node)

	# Mức THẤP (0)
	settings.call("_set_quality", 0)
	var vp_cont := cam_panel.get("_viewport_container") as SubViewportContainer
	var fb_lbl := cam_panel.get("_fallback_label") as Label
	var vp := cam_panel.get("_viewport") as SubViewport
	_assert("LOW: tắt shadow_enabled", not sun.shadow_enabled)
	_assert("LOW: tắt fog_enabled", not env.fog_enabled)
	_assert("LOW: ẩn MistLayer_0 và MistLayer_1", not mist0.visible and not mist1.visible)
	_assert("LOW: MultiMesh giảm còn 35%", mm.visible_instance_count == 35)
	_assert("LOW: tắt SubViewport camera dưới nước và hiện chữ thay thế", vp_cont != null and not vp_cont.visible and fb_lbl != null and fb_lbl.visible and vp.render_target_update_mode == SubViewport.UPDATE_DISABLED)

	# Mức VỪA (1)
	settings.call("_set_quality", 1)
	_assert("MEDIUM: bật shadow_enabled (35m)", sun.shadow_enabled and is_equal_approx(sun.directional_shadow_max_distance, 35.0))
	_assert("MEDIUM: bật fog density 0.0018", env.fog_enabled and is_equal_approx(env.fog_density, 0.0018))
	_assert("MEDIUM: MistLayer_0 hiện, MistLayer_1 ẩn", mist0.visible and not mist1.visible)
	_assert("MEDIUM: MultiMesh 65%", mm.visible_instance_count == 65)
	_assert("MEDIUM: bật lại camera dưới nước", vp_cont.visible and not fb_lbl.visible)

	# Mức CAO (2)
	settings.call("_set_quality", 2)
	_assert("HIGH: bật shadow_enabled (70m)", sun.shadow_enabled and is_equal_approx(sun.directional_shadow_max_distance, 70.0))
	_assert("HIGH: fog density 0.0035", is_equal_approx(env.fog_density, 0.0035))
	_assert("HIGH: hiện tất cả MistLayer", mist0.visible and mist1.visible)
	_assert("HIGH: MultiMesh 100% (-1)", mm.visible_instance_count == -1)

	# Kiểm tra ghi log FPS trung bình và min 1%
	var log_path: String = "user://_test_fps_debug.log"
	if FileAccess.file_exists(log_path):
		DirAccess.remove_absolute(log_path)
	for i in range(99):
		settings.call("record_fps_sample", 60.0)
	settings.call("record_fps_sample", 12.0)
	var log_res: Dictionary = settings.call("flush_fps_log", log_path)
	_assert("FPS log tính đúng min 1% = 12.0", is_equal_approx(float(log_res.get("min_1pct", 0.0)), 12.0))
	_assert("FPS log ghi ra file thành công", FileAccess.file_exists(log_path))
	if FileAccess.file_exists(log_path):
		DirAccess.remove_absolute(log_path)

	root_node.free()
	print("=== KẾT QUẢ: %d passed, %d failed ===" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)
