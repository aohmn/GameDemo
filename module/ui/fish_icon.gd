extends RefCounted
## Lấy ảnh pixel-art của cá từ dữ liệu Fish API để hiển thị trong HUD/Sổ cá.

static func get_texture(fish: Dictionary) -> Texture2D:
	var sheet_path: String = str(fish.get("sprite_sheet_path", ""))
	if not sheet_path.is_empty() and ResourceLoader.exists(sheet_path):
		var sheet: Texture2D = load(sheet_path) as Texture2D
		if sheet != null:
			var frame_size := Vector2(float(sheet.get_width()) / 4.0, float(sheet.get_height()) / 3.0)
			var atlas := AtlasTexture.new()
			atlas.atlas = sheet
			atlas.region = Rect2(Vector2.ZERO, frame_size)
			atlas.filter_clip = true
			return atlas
	var frames_path: String = str(fish.get("sprite_frames_path", ""))
	if not frames_path.is_empty() and ResourceLoader.exists(frames_path):
		var frames: SpriteFrames = load(frames_path) as SpriteFrames
		if frames != null and frames.has_animation(&"swim") and frames.get_frame_count(&"swim") > 0:
			return frames.get_frame_texture(&"swim", 0)
	return null


static func get_skin_tint(fish: Dictionary) -> Color:
	match str(fish.get("skin", "default")):
		"dark":
			return Color(0.58, 0.66, 0.80, 1.0)
		"golden":
			return Color(1.0, 0.82, 0.36, 1.0)
		_:
			return Color.WHITE
