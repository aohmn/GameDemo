extends RefCounted
## Danh mục mặt hàng của cửa hàng (cần câu, mồi câu).

const ITEM_SCRIPTS: Array[Script] = [
	preload("res://module/fishing/equipment/rods/rod_truc.gd"),
	preload("res://module/fishing/equipment/baits/bait_co_ban.gd"),
]


static func get_all_items() -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	for script_res in ITEM_SCRIPTS:
		if script_res and script_res.has_method("get_data"):
			items.append(script_res.get_data())
	return items


static func get_items_by_category(category: String) -> Array[Dictionary]:
	var filtered: Array[Dictionary] = []
	for item in get_all_items():
		if str(item.get("category", "")) == category:
			filtered.append(item)
	return filtered


static func find_item(item_id: String) -> Dictionary:
	for item in get_all_items():
		if str(item.get("id", "")) == item_id:
			return item
	return {}
