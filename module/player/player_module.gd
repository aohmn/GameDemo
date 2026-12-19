extends CharacterBody3D
## Public player API for movement, facing, animation, and appearance.

signal position_changed(world_position: Vector3)

const PLAYER_SPRITESHEET: Texture2D = preload("res://module/player/assets/player_farmer_sheet.png")
const SPRITE_FRAME_SIZE := Vector2i(128, 160)
const SPRITE_SHEET_COLUMNS := 8
const SPRITE_SHEET_PADDING := 1
const SPRITE_PIXEL_SIZE := 0.0068
const SPRITE_DIRECTIONS: Array[String] = ["south", "east", "north", "west"]

@export var move_speed := 3.4

var _move_target := Vector3.ZERO
var _has_move_target := false
var _move_input := Vector2.ZERO
var _last_emitted_position := Vector3(999999.0, 999999.0, 999999.0)
var _appearance_id := "appearance.villager_default"
var _facing_direction := "south"
var _is_fishing := false

@onready var _visual: AnimatedSprite3D = $Visual


func _ready() -> void:
	_build_pixel_visual()


func set_move_target(world_position: Vector3) -> void:
	_move_target = Vector3(world_position.x, global_position.y, world_position.z)
	_has_move_target = true


func set_move_input(input_vector: Vector2) -> void:
	_move_input = input_vector.limit_length(1.0)


func set_fishing_state(state: String) -> void:
	_is_fishing = state == "waiting" or state == "bite"


func set_appearance(appearance_id: String) -> void:
	_appearance_id = appearance_id


func get_public_state() -> Dictionary:
	return {
		"position": global_position,
		"appearance_id": _appearance_id,
		"moving": _move_input.length_squared() > 0.01 or _has_move_target,
		"fishing": _is_fishing,
	}


func _physics_process(_delta: float) -> void:
	var direction := Vector3(_move_input.x, 0.0, _move_input.y)
	if direction.length_squared() > 0.01:
		direction = direction.normalized()
		_has_move_target = false
	elif _has_move_target:
		var difference := _move_target - global_position
		difference.y = 0.0
		if difference.length() < 0.16:
			_has_move_target = false
			direction = Vector3.ZERO
		else:
			direction = difference.normalized()
	else:
		direction = Vector3.ZERO

	velocity = Vector3(direction.x * move_speed, 0.0, direction.z * move_speed)
	move_and_slide()
	_update_visual_animation(direction)
	if _has_move_target and get_slide_collision_count() > 0:
		_has_move_target = false
	if global_position.distance_squared_to(_last_emitted_position) > 0.015:
		_last_emitted_position = global_position
		position_changed.emit(global_position)


func _build_pixel_visual() -> void:
	_visual.pixel_size = SPRITE_PIXEL_SIZE
	_visual.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_visual.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_visual.sprite_frames = _create_sprite_frames()
	_visual.play("idle_south")


func _create_sprite_frames() -> SpriteFrames:
	var sprite_frames := SpriteFrames.new()
	var animations := [
		{"name": "idle", "frames": 4, "speed": 1.6},
		{"name": "walk", "frames": 6, "speed": 8.0},
		{"name": "fishing", "frames": 6, "speed": 3.0},
	]
	var frame_index := 0

	for animation_data in animations:
		for direction in SPRITE_DIRECTIONS:
			var animation_name := StringName("%s_%s" % [animation_data["name"], direction])
			sprite_frames.add_animation(animation_name)
			sprite_frames.set_animation_speed(animation_name, float(animation_data["speed"]))
			sprite_frames.set_animation_loop_mode(animation_name, SpriteFrames.LOOP_LINEAR)
			for _frame in range(int(animation_data["frames"])):
				sprite_frames.add_frame(animation_name, _create_frame_texture(frame_index))
				frame_index += 1

	return sprite_frames


func _create_frame_texture(frame_index: int) -> AtlasTexture:
	var texture := AtlasTexture.new()
	texture.atlas = PLAYER_SPRITESHEET
	var cell_width := SPRITE_FRAME_SIZE.x + SPRITE_SHEET_PADDING * 2
	var cell_height := SPRITE_FRAME_SIZE.y + SPRITE_SHEET_PADDING * 2
	var frame_x := (frame_index % SPRITE_SHEET_COLUMNS) * cell_width + SPRITE_SHEET_PADDING
	var frame_y := floori(float(frame_index) / float(SPRITE_SHEET_COLUMNS)) * cell_height + SPRITE_SHEET_PADDING
	texture.region = Rect2(
		Vector2(frame_x, frame_y),
		Vector2(SPRITE_FRAME_SIZE)
	)
	texture.filter_clip = true
	return texture


func _update_visual_animation(direction: Vector3) -> void:
	var is_moving := direction.length_squared() > 0.01
	if is_moving:
		if absf(direction.x) > absf(direction.z):
			_facing_direction = "east" if direction.x > 0.0 else "west"
		else:
			_facing_direction = "south" if direction.z > 0.0 else "north"

	var animation_type := "walk" if is_moving else ("fishing" if _is_fishing else "idle")
	var animation_name := StringName("%s_%s" % [animation_type, _facing_direction])
	if _visual.animation != animation_name or not _visual.is_playing():
		_visual.play(animation_name)
