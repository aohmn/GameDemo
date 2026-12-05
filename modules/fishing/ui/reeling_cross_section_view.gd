class_name ReelingCrossSectionView
extends Control

signal reel_held(is_held: bool)

const HOLD_BUTTON_TEXT: String = "Giữ để Kéo"
const TOUCH_BUTTON_SIZE := Vector2(180.0, 96.0)

var _top_container: Control
var _bottom_viewport_container: SubViewportContainer
var _underwater_viewport: SubViewport
var _underwater_camera: Camera3D
var _tension_bar: ProgressBar
var _tension_fill: StyleBoxFlat
var _skill_warning_label: Label
var _hold_button: Button
var _fish_anchor: Node3D
var _tension_ratio: float = 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_split_view()
	_build_ui()
	visible = false


func set_active(active: bool) -> void:
	visible = active
	if not active:
		_skill_warning_label.text = ""
		set_tension(0.0)


func set_tension(ratio: float) -> void:
	_tension_ratio = clampf(ratio, 0.0, 1.0)
	if _tension_bar != null:
		_tension_bar.value = _tension_ratio * 100.0
	if _tension_fill != null:
		if _tension_ratio < 0.5:
			_tension_fill.bg_color = Color(0.20, 0.78, 0.32).lerp(Color(0.95, 0.82, 0.18), _tension_ratio * 2.0)
		else:
			_tension_fill.bg_color = Color(0.95, 0.82, 0.18).lerp(Color(0.92, 0.18, 0.18), (_tension_ratio - 0.5) * 2.0)
	_apply_rod_bend(_tension_ratio)


func show_skill_warning(text: String) -> void:
	if _skill_warning_label != null:
		_skill_warning_label.text = text


func get_underwater_fish_anchor() -> Node3D:
	return _fish_anchor


func update_line_to_fish(rod: FishingRod, fish_mouth_world: Vector3) -> void:
	if rod == null:
		return
	var line_node: FishingLine = rod.get_line()
	if line_node != null:
		line_node.update_endpoints(rod.get_tip_position(), fish_mouth_world)


func _apply_rod_bend(ratio: float) -> void:
	var fishing_service: Object = Registry.service(&"fishing") as Object
	if fishing_service == null or not fishing_service.has_method("get_rod"):
		return
	var rod: FishingRod = fishing_service.call("get_rod") as FishingRod
	if rod != null:
		rod.rotation.x = lerpf(0.0, -0.45, ratio)


func _build_split_view() -> void:
	_top_container = Control.new()
	_top_container.name = "TopRodView"
	_top_container.anchor_left = 0.0
	_top_container.anchor_top = 0.0
	_top_container.anchor_right = 1.0
	_top_container.anchor_bottom = 0.33
	_top_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_top_container)

	_bottom_viewport_container = SubViewportContainer.new()
	_bottom_viewport_container.name = "BottomUnderwaterView"
	_bottom_viewport_container.anchor_left = 0.0
	_bottom_viewport_container.anchor_top = 0.33
	_bottom_viewport_container.anchor_right = 1.0
	_bottom_viewport_container.anchor_bottom = 1.0
	_bottom_viewport_container.stretch = true
	_bottom_viewport_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bottom_viewport_container)

	_underwater_viewport = SubViewport.new()
	_underwater_viewport.own_world_3d = true
	_underwater_viewport.transparent_bg = false
	_bottom_viewport_container.add_child(_underwater_viewport)

	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.06, 0.22, 0.34, 1.0)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.32, 0.58, 0.72, 1.0)
	env.environment = environment
	_underwater_viewport.add_child(env)

	_underwater_camera = Camera3D.new()
	_underwater_camera.position = Vector3(0.0, 0.4, 3.2)
	_underwater_viewport.add_child(_underwater_camera)

	_fish_anchor = Node3D.new()
	_fish_anchor.name = "UnderwaterFishAnchor"
	_underwater_viewport.add_child(_fish_anchor)


func _build_ui() -> void:
	_tension_bar = ProgressBar.new()
	_tension_bar.name = "TensionBar"
	_tension_bar.min_value = 0.0
	_tension_bar.max_value = 100.0
	_tension_bar.show_percentage = false
	_tension_bar.custom_minimum_size = Vector2(220.0, 22.0)
	_tension_bar.anchor_left = 0.04
	_tension_bar.anchor_top = 0.14
	_tension_fill = StyleBoxFlat.new()
	_tension_fill.bg_color = Color(0.20, 0.78, 0.32)
	_tension_bar.add_theme_stylebox_override("fill", _tension_fill)
	_top_container.add_child(_tension_bar)

	_skill_warning_label = Label.new()
	_skill_warning_label.name = "SkillWarningLabel"
	_skill_warning_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_skill_warning_label.anchor_left = 0.3
	_skill_warning_label.anchor_right = 0.7
	_skill_warning_label.anchor_top = 0.04
	_skill_warning_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
	_bottom_viewport_container.add_child(_skill_warning_label)

	_hold_button = Button.new()
	_hold_button.name = "HoldToReelButton"
	_hold_button.text = HOLD_BUTTON_TEXT
	_hold_button.custom_minimum_size = TOUCH_BUTTON_SIZE
	_hold_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_hold_button.offset_left = -204.0
	_hold_button.offset_top = -120.0
	_hold_button.offset_right = -24.0
	_hold_button.offset_bottom = -24.0
	_hold_button.button_down.connect(func() -> void: reel_held.emit(true))
	_hold_button.button_up.connect(func() -> void: reel_held.emit(false))
	add_child(_hold_button)
