extends RefCounted
## Khung hình camera orthographic: theo nhân vật nhưng không lộ ra ngoài map.

const CAMERA_OFFSET := Vector3(0.0, 16.0, 16.0)
const VIEW_SIZE := 11.0
const MAP_HALF_EXTENT := Vector2(32.0, 28.0)
const TERRAIN_HEADROOM := 3.0
const EDGE_MARGIN := 1.0


static func configure(camera: Camera3D) -> void:
	camera.keep_aspect = Camera3D.KEEP_HEIGHT
	camera.size = VIEW_SIZE


static func update(camera: Camera3D, player_position: Vector3, viewport_size: Vector2) -> void:
	var focus := player_position + Vector3(0.0, 0.45, 0.0)
	var aspect_ratio := viewport_size.x / maxf(viewport_size.y, 1.0)
	var view_width := VIEW_SIZE * aspect_ratio
	var elevation_sine := CAMERA_OFFSET.y / CAMERA_OFFSET.length()
	var half_view_x := view_width * 0.5 + EDGE_MARGIN
	# Project the landscape orthographic footprint onto the terrain and leave room for 2.5 m hills.
	var half_view_z := VIEW_SIZE / (2.0 * elevation_sine) + TERRAIN_HEADROOM
	var ground_focus_offset_z := focus.y * CAMERA_OFFSET.z / CAMERA_OFFSET.y
	focus.x = clampf(focus.x, -MAP_HALF_EXTENT.x + half_view_x, MAP_HALF_EXTENT.x - half_view_x)
	var ground_focus_z := clampf(
		focus.z - ground_focus_offset_z,
		-MAP_HALF_EXTENT.y + half_view_z,
		MAP_HALF_EXTENT.y - half_view_z
	)
	focus.z = ground_focus_z + ground_focus_offset_z
	camera.global_position = focus + CAMERA_OFFSET
	camera.look_at(focus, Vector3.UP)
