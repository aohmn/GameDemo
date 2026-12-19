extends RefCounted
## Danh mục mặt hàng của cửa hàng; dữ liệu do Fishing API truyền vào.

var _items: Array[Dictionary] = []


func setup(items: Array) -> void:
	_items.clear()
	for item_value in items:
		if item_value is Dictionary:
			_items.append((item_value as Dictionary).duplicate(true))


func get_all_items() -> Array[Dictionary]:
	return _items.duplicate(true)


func get_items_by_category(category: String) -> Array[Dictionary]:
	var filtered: Array[Dictionary] = []
	for item in _items:
		if str(item.get("category", "")) == category:
			filtered.append(item.duplicate(true))
	return filtered


func find_item(item_id: String) -> Dictionary:
	for item in _items:
		if str(item.get("id", "")) == item_id:
			return item.duplicate(true)
	return {}
