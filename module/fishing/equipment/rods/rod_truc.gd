extends RefCounted
## Dữ liệu Cần câu trúc — cần khởi đầu cho người chơi.

static func get_data() -> Dictionary:
	return {
		"id": "rod.truc",
		"category": "rod",
		"display_name": "Cần câu trúc",
		"price": 0,
		"cast_range": 1.0,
		"pull_power": 1.0,
		"durability": 100,
		"icon_path": "res://module/fishing/equipment/rods/assets/rod_truc_sheet.png",
		"description": "Cần câu làm từ thân trúc dẻo dai, thích hợp cho người mới tập câu.",
	}
