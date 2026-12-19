extends Node
## Module cửa hàng: xử lý danh mục và giao dịch mua cần/mồi.

signal item_purchased(item_id: String, quantity: int, remaining_gold: int)
signal purchase_failed(reason: String)

const CATALOG_SCRIPT := preload("res://module/shop/shop_catalog.gd")


func get_catalog(category: String = "") -> Array[Dictionary]:
	if category.is_empty():
		return CATALOG_SCRIPT.get_all_items()
	return CATALOG_SCRIPT.get_items_by_category(category)


func buy_item(item_id: String, quantity: int, wallet_gold: int, inventory: Dictionary) -> Dictionary:
	if quantity <= 0:
		purchase_failed.emit("Số lượng không hợp lệ.")
		return {"ok": false, "gold": wallet_gold}

	var item: Dictionary = CATALOG_SCRIPT.find_item(item_id)
	if item.is_empty():
		purchase_failed.emit("Không tìm thấy vật phẩm.")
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
