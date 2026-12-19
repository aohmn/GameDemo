extends Node
## Module cửa hàng: nhận danh mục trang bị qua Fishing API được inject.

signal item_purchased(item_id: String, quantity: int, remaining_gold: int)
signal purchase_failed(reason: String)

const CATALOG_SCRIPT := preload("res://module/shop/shop_catalog.gd")

var _fishing_api
var _catalog = CATALOG_SCRIPT.new()


func set_fishing_api(api: RefCounted) -> void:
	_fishing_api = api
	_refresh_catalog()


func _refresh_catalog() -> void:
	if _fishing_api == null or not _fishing_api.has_method("get_equipment_catalog"):
		_catalog.setup([])
		return
	_catalog.setup(_fishing_api.get_equipment_catalog())


func get_catalog(category: String = "") -> Array[Dictionary]:
	if category.is_empty():
		return _catalog.get_all_items()
	return _catalog.get_items_by_category(category)


func get_item(item_id: String) -> Dictionary:
	return _catalog.find_item(item_id)


func buy_item(item_id: String, quantity: int, wallet_gold: int, inventory: Dictionary) -> Dictionary:
	if quantity <= 0:
		purchase_failed.emit("Số lượng không hợp lệ.")
		return {"ok": false, "gold": wallet_gold}

	var item: Dictionary = _catalog.find_item(item_id)
	if item.is_empty():
		purchase_failed.emit("Không tìm thấy vật phẩm.")
		return {"ok": false, "gold": wallet_gold}

	if str(item.get("category", "")) == "rod" and int(inventory.get(item_id, 0)) > 0:
		purchase_failed.emit("Bạn đã sở hữu dụng cụ này.")
		return {"ok": false, "gold": wallet_gold}

	var total_cost: int = int(item.get("price", 0)) * quantity
	if wallet_gold < total_cost:
		purchase_failed.emit("Không đủ tiền.")
		return {"ok": false, "gold": wallet_gold}

	var remaining_gold: int = wallet_gold - total_cost
	var current_count: int = int(inventory.get(item_id, 0))
	inventory[item_id] = current_count + quantity
	item_purchased.emit(item_id, quantity, remaining_gold)
	return {"ok": true, "gold": remaining_gold, "item": item}
