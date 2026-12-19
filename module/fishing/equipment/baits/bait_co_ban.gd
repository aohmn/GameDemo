extends RefCounted
## Dữ liệu Mồi câu cơ bản — mồi giun đất và cám gạo cho người mới.

static func get_data() -> Dictionary:
	return {
		"id": "bait.co_ban",
		"category": "bait",
		"display_name": "Mồi câu cơ bản",
		"price": 10,
		"bite_rate_bonus": 1.0,
		"rarity_bonus": 0.0,
		"stack_size": 10,
		"description": "Mồi giun đất và cám gạo quen thuộc, thu hút các loài cá đồng phổ biến.",
	}
