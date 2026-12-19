extends RefCounted
## Public Fishing API: exposes equipment owned by the fishing module.

const EQUIPMENT_SCRIPTS: Array[Script] = [
	preload("res://module/fishing/equipment/rods/rod_truc.gd"),
	preload("res://module/fishing/equipment/baits/bait_co_ban.gd"),
]

var _equipment_by_id: Dictionary = {}


func _init() -> void:
	for script_res in EQUIPMENT_SCRIPTS:
		if script_res and script_res.has_method("get_data"):
			var data: Dictionary = script_res.get_data()
			var item_id: String = str(data.get("id", ""))
			if not item_id.is_empty():
				_equipment_by_id[item_id] = data


func get_equipment_catalog(category: String = "") -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	for item_value in _equipment_by_id.values():
		var item: Dictionary = item_value
		if category.is_empty() or str(item.get("category", "")) == category:
			items.append(item.duplicate(true))
	return items


func find_equipment(item_id: String) -> Dictionary:
	if not _equipment_by_id.has(item_id):
		return {}
	return (_equipment_by_id[item_id] as Dictionary).duplicate(true)
