class_name PlayerRigAdapter
extends Node3D

signal anim_finished(anim_name: StringName)

const PIXEL_SIZE_32PPU: float = 0.03125
const HERO_SHEET_PATH: String = "res://assets/characters/hero/fisher_hero.png"
const FRAME_COUNT: int = 4
const FRAME_HEIGHT_PX: float = 56.0
const FOOT_PADDING_PX: float = 5.0

var _sprite: Sprite3D
var _shadow: MeshInstance3D
var _current_anim: StringName = &"idle"
var _anim_timer: float = 0.0
var _frame_toggle: int = 0
var _facing_right: bool = true


func _ready() -> void:
	_build_hero_sprite()
	_build_blob_shadow()


func _process(delta: float) -> void:
	if _sprite == null:
		return
	_anim_timer += delta
	match _current_anim:
		&"walk":
			if _anim_timer >= 0.18:
				_anim_timer = 0.0
				_frame_toggle = 1 - _frame_toggle
			_sprite.frame = 2 + _frame_toggle
		&"fishing_cast":
			_sprite.frame = 1
		&"fishing_reel":
			if _anim_timer >= 0.12:
				_anim_timer = 0.0
				_frame_toggle = 1 - _frame_toggle
			_sprite.frame = _frame_toggle
		_:
			if _anim_timer >= 0.45:
				_anim_timer = 0.0
				_frame_toggle = 1 - _frame_toggle
			_sprite.frame = _frame_toggle


func attach_rig_scene(rig_scene: PackedScene) -> void:
	if rig_scene == null:
		return
	var inst: Node3D = rig_scene.instantiate() as Node3D
	if inst != null:
		add_child(inst)
		if _sprite != null:
			_sprite.visible = false


func play_anim(anim_name: StringName) -> void:
	if _current_anim == anim_name:
		return
	_current_anim = anim_name
	_anim_timer = 0.0
	if anim_name == &"fishing_cast" or anim_name == &"fishing_bite":
		anim_finished.emit(anim_name)


func set_facing_x(dir_x: float) -> void:
	if absf(dir_x) <= 0.05:
		return
	_facing_right = dir_x >= 0.0
	if _sprite != null:
		_sprite.flip_h = not _facing_right


func get_current_anim() -> StringName:
	return _current_anim


func _build_hero_sprite() -> void:
	_sprite = Sprite3D.new()
	_sprite.name = "HeroSprite"
	_sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	_sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	_sprite.alpha_scissor_threshold = 0.5
	_sprite.pixel_size = PIXEL_SIZE_32PPU
	_sprite.hframes = FRAME_COUNT
	_sprite.vframes = 1
	_sprite.frame = 0
	_sprite.centered = true
	var center_y: float = (FRAME_HEIGHT_PX * 0.5 - FOOT_PADDING_PX) * PIXEL_SIZE_32PPU
	_sprite.position = Vector3(0.0, center_y, 0.0)
	if ResourceLoader.exists(HERO_SHEET_PATH):
		_sprite.texture = load(HERO_SHEET_PATH) as Texture2D
	add_child(_sprite)


func _build_blob_shadow() -> void:
	_shadow = MeshInstance3D.new()
	_shadow.name = "BlobShadow"
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(0.95, 0.55)
	_shadow.mesh = quad
	_shadow.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	_shadow.position = Vector3(0.0, 0.025, 0.0)
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = _make_oval_shadow_tex()
	_shadow.material_override = mat
	add_child(_shadow)


func _make_oval_shadow_tex() -> ImageTexture:
	var img: Image = Image.create(32, 32, false, Image.FORMAT_RGBA8)
	for y: int in 32:
		for x: int in 32:
			var dx: float = (float(x) - 15.5) / 14.0
			var dy: float = (float(y) - 15.5) / 14.0
			var d: float = sqrt(dx * dx + dy * dy)
			var a: float = clampf(1.0 - smoothstep(0.35, 1.0, d), 0.0, 1.0) * 0.45
			img.set_pixel(x, y, Color(0.11, 0.08, 0.16, a))
	return ImageTexture.create_from_image(img)
