class_name FishBiteResolver
extends RefCounted


func pick_fish(biome_id: StringName, bait: BaitData) -> Dictionary:
	var pool: Array[StringName] = InventoryAPI.get_fish_pool(biome_id)
	if pool.is_empty():
		return {}
	var weighted: Array[Dictionary] = []
	var total_weight: float = 0.0
	for fish_id: StringName in pool:
		var stats: Dictionary = InventoryAPI.get_fish_stats(fish_id)
		if stats.is_empty():
			continue
		var w: float = 1.0
		var rarity: StringName = StringName(stats.get("rarity", &"common"))
		if bait != null and bait.preferred_rarities.has(rarity):
			w = 2.0
		weighted.append({"stats": stats, "weight": w})
		total_weight += w
	if weighted.is_empty():
		return {}
	var roll: float = randf() * total_weight
	var acc: float = 0.0
	for entry: Dictionary in weighted:
		acc += float(entry["weight"])
		if roll <= acc:
			return entry["stats"] as Dictionary
	return weighted[0]["stats"] as Dictionary


func roll_weight_g(stats: Dictionary) -> int:
	var min_w: int = int(stats.get("min_weight_g", 100))
	var max_w: int = maxi(int(stats.get("max_weight_g", min_w)), min_w)
	return randi_range(min_w, max_w)
