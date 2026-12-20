extends Node

signal gold_changed(new_gold: int)
signal bag_changed(total_count: int)
signal equipment_changed(slot: StringName, item_id: StringName)
signal fish_record_updated(fish_id: StringName, weight_g: int)

const SAVE_SECTION: StringName = &"inventory"
const FISH_DIR: String = "res://data/fish"

var _fish_db: Dictionary = {}
var _gold: int = 0
var _bag: Array[Dictionary] = []
var _records: Dictionary = {}
var _equipped_rod_id: StringName = &"bamboo_rod"
var _equipped_bait_id: StringName = &"worm_bait"


func _ready() -> void:
	_load_fish_resources()
	_load_save_data()
	GameState.register_save_provider(SAVE_SECTION, _persist_save_data)


func get_fish_pool(biome_id: StringName) -> Array[StringName]:
	var pool: Array[StringName] = []
	for key: Variant in _fish_db.keys():
		var fish: FishData = _fish_db[key] as FishData
		if fish != null and (biome_id == &"" or fish.biomes.has(biome_id) or fish.spots.has(biome_id)):
			pool.append(fish.fish_id)
	return pool


func get_fish_stats(fish_id: StringName) -> Dictionary:
	var fish: FishData = _fish_db.get(fish_id) as FishData
	if fish == null:
		return {}
	return {
		"fish_id": fish.fish_id, "display_name": fish.display_name, "rarity": fish.rarity,
		"min_weight_g": fish.min_weight_g, "max_weight_g": fish.max_weight_g,
		"stamina": fish.stamina, "pull_force": fish.pull_force,
		"base_price": fish.base_price, "icon_path": fish.icon_path,
	}


func get_equipped_rod_id() -> StringName:
	return _equipped_rod_id


func get_equipped_bait_id() -> StringName:
	return _equipped_bait_id


func equip_rod(rod_id: StringName) -> bool:
	if rod_id == &"" or _equipped_rod_id == rod_id:
		return false
	_equipped_rod_id = rod_id
	_persist_save_data()
	equipment_changed.emit(&"rod", rod_id)
	return true


func equip_bait(bait_id: StringName) -> bool:
	if bait_id == &"" or _equipped_bait_id == bait_id:
		return false
	_equipped_bait_id = bait_id
	_persist_save_data()
	equipment_changed.emit(&"bait", bait_id)
	return true


func record_catch(fish_id: StringName, weight_g: int) -> Dictionary:
	var stats: Dictionary = get_fish_stats(fish_id)
	if stats.is_empty():
		return {"is_new": false, "is_record": false, "price": 0}
	var clamped_weight: int = maxi(weight_g, 1)
	var prev_record: int = int(_records.get(String(fish_id), 0))
	var is_new: bool = prev_record == 0
	var is_record: bool = clamped_weight > prev_record
	if is_record:
		_records[String(fish_id)] = clamped_weight
		fish_record_updated.emit(fish_id, clamped_weight)
	var ratio: float = maxf(float(clamped_weight) / float(maxi(int(stats["min_weight_g"]), 1)), 1.0)
	var price: int = int(roundf(float(stats["base_price"]) * minf(ratio, 2.5)))
	_bag.append({"fish_id": String(fish_id), "weight_g": clamped_weight, "price": price})
	_persist_save_data()
	bag_changed.emit(_bag.size())
	return {"is_new": is_new, "is_record": is_record, "price": price}


func sell_all_fish() -> int:
	if _bag.is_empty():
		return 0
	var total: int = 0
	for item: Dictionary in _bag:
		total += int(item.get("price", 0))
	_bag.clear()
	_gold += total
	_persist_save_data()
	bag_changed.emit(0)
	gold_changed.emit(_gold)
	return total


func get_gold() -> int:
	return _gold


func get_bag_summary() -> Array[Dictionary]:
	var copy: Array[Dictionary] = []
	for item: Dictionary in _bag:
		copy.append(item.duplicate(true))
	return copy


func _load_fish_resources() -> void:
	var dir: DirAccess = DirAccess.open(FISH_DIR)
	if dir == null:
		return
	for file_name: String in dir.get_files():
		if file_name.ends_with(".tres"):
			var fish: FishData = load("%s/%s" % [FISH_DIR, file_name]) as FishData
			if fish != null and fish.fish_id != &"":
				_fish_db[fish.fish_id] = fish


func _load_save_data() -> void:
	var data: Dictionary = SaveManager.load_section(SAVE_SECTION, {
		"gold": 0, "bag": [], "records": {},
		"equipped_rod": String(_equipped_rod_id), "equipped_bait": String(_equipped_bait_id),
	})
	_gold = int(data["gold"])
	_records = (data["records"] as Dictionary).duplicate(true)
	_equipped_rod_id = StringName(String(data["equipped_rod"]))
	_equipped_bait_id = StringName(String(data["equipped_bait"]))
	_bag.clear()
	for entry: Variant in data["bag"]:
		if entry is Dictionary:
			_bag.append((entry as Dictionary).duplicate(true))


func _persist_save_data() -> void:
	SaveManager.save_section(SAVE_SECTION, {
		"gold": _gold, "bag": get_bag_summary(), "records": _records.duplicate(true),
		"equipped_rod": String(_equipped_rod_id), "equipped_bait": String(_equipped_bait_id),
	})
