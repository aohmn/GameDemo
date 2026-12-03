class_name EconomyModule
extends Node

const SAVE_MODULE_ID: StringName = &"economy"
const ITEM_KIND: StringName = &"items"
const CURRENCY_NAME: String = "linh thach"

var _balance: int = 0


func _ready() -> void:
	Registry.register_service(&"economy", self)
	load_data(Save.load_module(SAVE_MODULE_ID))
	EventBus.shop_sell_requested.connect(_on_shop_sell_requested)
	EventBus.wallet_changed.emit(_balance)


func balance() -> int:
	return _balance


func add(amount: int) -> void:
	if amount <= 0:
		return
	_balance += amount
	save_data()
	EventBus.wallet_changed.emit(_balance)


func spend(amount: int) -> bool:
	if amount < 0 or amount > _balance:
		return false
	if amount == 0:
		return true
	_balance -= amount
	save_data()
	EventBus.wallet_changed.emit(_balance)
	return true


func save_data() -> void:
	Save.save_module(SAVE_MODULE_ID, {"balance": _balance})


func load_data(data: Dictionary) -> void:
	var saved_balance: Variant = data.get("balance", 0)
	if saved_balance is int or saved_balance is float:
		_balance = maxi(int(saved_balance), 0)
	else:
		_balance = 0


func _on_shop_sell_requested(item_id: StringName, amount: int) -> void:
	if amount <= 0:
		return
	var inventory: InventoryModule = Registry.service(&"inventory") as InventoryModule
	if inventory == null or inventory.count(item_id) < amount:
		return
	var item_data: ItemData = Registry.get_data(ITEM_KIND, item_id) as ItemData
	if item_data == null or item_data.category != &"fish":
		return
	var removed: int = inventory.remove(item_id, amount)
	if removed <= 0:
		return
	var earned: int = item_data.sell_price * removed
	add(earned)
	EventBus.toast_requested.emit("Bán được %d linh thạch" % earned)
