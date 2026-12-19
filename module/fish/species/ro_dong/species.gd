extends RefCounted
## Dữ liệu loài Cá rô đồng (Anabas testudineus) với các biến thể, tính cách, trí tuệ, độ quý hiếm và Boss.

const SPECIES_ID := "fish.ro_dong"
const DISPLAY_NAME := "Cá rô đồng"
const HABITATS: Array[String] = [
	"spot.map_tan_thu.ben_do",
	"spot.map_tan_thu.ao_sen",
]
const SPRITE_FRAMES_PATH := "res://module/fish/species/ro_dong/assets/fish_ro_dong.tres"
const SPRITE_SHEET_PATH := "res://module/fish/species/ro_dong/assets/fish_ro_dong_sheet.png"


static func get_species_data() -> Dictionary:
	return {
		"id": SPECIES_ID,
		"display_name": DISPLAY_NAME,
		"habitats": HABITATS.duplicate(),
		"sprite_frames_path": SPRITE_FRAMES_PATH,
		"sprite_sheet_path": SPRITE_SHEET_PATH,
		"variants": [
			{
				"variant_id": "ro_dong_thuong",
				"display_name": "Cá rô đồng",
				"rarity": "Phổ biến",
				"is_boss": false,
				"temperament": "Ôn hòa",
				"intelligence": 1,
				"intelligence_label": "Thấp",
				"pull_strength": 1.0,
				"bite_patience": 1.0,
				"spawn_weight": 68.0,
				"size_cm": [10, 16],
				"skin": "default",
			},
			{
				"variant_id": "ro_dong_den",
				"display_name": "Cá rô đồng mun",
				"rarity": "Ít gặp",
				"is_boss": false,
				"temperament": "Lì lợm",
				"intelligence": 2,
				"intelligence_label": "Trung bình",
				"pull_strength": 1.25,
				"bite_patience": 0.9,
				"spawn_weight": 22.0,
				"size_cm": [15, 21],
				"skin": "dark",
			},
			{
				"variant_id": "ro_dong_vang",
				"display_name": "Cá rô đồng vàng",
				"rarity": "Hiếm",
				"is_boss": false,
				"temperament": "Nhanh nhẹn",
				"intelligence": 3,
				"intelligence_label": "Khá",
				"pull_strength": 1.45,
				"bite_patience": 0.75,
				"spawn_weight": 8.0,
				"size_cm": [17, 23],
				"skin": "golden",
			},
			{
				"variant_id": "boss_ro_dong_co",
				"display_name": "Boss: Cá Rô Đồng Cổ",
				"rarity": "Huyền thoại",
				"is_boss": true,
				"temperament": "Hung dữ",
				"intelligence": 4,
				"intelligence_label": "Cao",
				"pull_strength": 2.1,
				"bite_patience": 0.6,
				"spawn_weight": 2.0,
				"size_cm": [28, 36],
				"skin": "boss",
				"sprite_frames_path": "res://module/fish/species/ro_dong/assets/boss_ro_dong_co.tres",
				"sprite_sheet_path": "res://module/fish/species/ro_dong/assets/boss_ro_dong_co_sheet.png",
			},
		],
	}
