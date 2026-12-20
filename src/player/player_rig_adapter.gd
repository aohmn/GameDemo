class_name PlayerRigAdapter
extends Node3D

signal anim_finished(anim_name: StringName)

const PIXEL_SIZE_32PPU: float = 0.03125
const DEFAULT_HERO_RIG_PATH: String = "res://assets/characters/hero/RigAssembly.tscn"

var _sprite: Sprite3D
var _shadow: MeshInstance3D
var _current_anim: StringName = &"idle"
var _rig_instance: Node3D


func _ready() -> void:
	_build_placeholder_sprite()
	_build_blob_shadow()
	if ResourceLoader.exists(DEFAULT_HERO_RIG_PATH):
		attach_rig_scene(load(DEFAULT_HERO_RIG_PATH) as PackedScene)


func attach_rig_scene(rig_scene: PackedScene) -> void:
	if rig_scene == null:
		return
	if _rig_instance != null and is_instance_valid(_rig_instance):
		_rig_instance.queue_free()
	_rig_instance = rig_scene.instantiate() as Node3D
	if _rig_instance != null:
		add_child(_rig_instance)
		if _sprite != null:
			_sprite.visible = false


func play_anim(anim_name: StringName) -> void:
	_current_anim = anim_name
	if anim_name == &"fishing_cast" or anim_name == &"fishing_bite":
		anim_finished.emit(anim_name)


func set_facing_x(dir_x: float) -> void:
	if _sprite != null and absf(dir_x) > 0.05:
		_sprite.flip_h = dir_x < 0.0


func get_current_anim() -> StringName:
	return _current_anim


func _build_placeholder_sprite() -> void:
	_sprite = Sprite3D.new()
	_sprite.name = "PlaceholderSprite"
	_sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	_sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_sprite.pixel_size = PIXEL_SIZE_32PPU
	_sprite.position = Vector3(0.0, 0.85, 0.0)
	add_child(_sprite)


func _build_blob_shadow() -> void:
	_shadow = MeshInstance3D.new()
	_shadow.name = "BlobShadow"
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(0.9, 0.55)
	_shadow.mesh = quad
	_shadow.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	_shadow.position = Vector3(0.0, 0.02, 0.0)
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.11, 0.08, 0.15, 0.45)
	_shadow.material_override = mat
	add_child(_shadow)
