extends RefCounted
## Public fish API used by the fishing module and UI.

var _fish_by_spot: Dictionary = {
	"spot.map_tan_thu.ben_do": [
		{"id": "fish.ro_dong", "display_name": "Cá rô đồng", "rarity": "Phổ biến"},
		{"id": "fish.diec", "display_name": "Cá diếc", "rarity": "Phổ biến"},
	],
	"spot.map_tan_thu.ao_sen": [
		{"id": "fish.diec", "display_name": "Cá diếc", "rarity": "Phổ biến"},
		{"id": "fish.chep_nho", "display_name": "Cá chép nhỏ", "rarity": "Ít gặp"},
	],
}


func choose_fish(spot_id: String) -> Dictionary:
	var options: Array = _fish_by_spot.get(spot_id, _fish_by_spot["spot.map_tan_thu.ben_do"])
	var selected: Dictionary = options[randi_range(0, options.size() - 1)]
	return selected.duplicate(true)


func get_fish_for_spot(spot_id: String) -> Array:
	var fish: Array = _fish_by_spot.get(spot_id, [])
	return fish.duplicate(true)
