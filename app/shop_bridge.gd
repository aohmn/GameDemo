extends Node
## Nối module Shop với Fishing API và HUD; giữ ví tạm thời cho tới khi có module inventory.

const SHOP_SCRIPT := preload("res://module/shop/shop_module.gd")
const SHOP_UI_SCENE := preload("res://module/shop/shop_ui.tscn")
const START_GOLD := 120

var _shop
var _shop_ui
var _gold := START_GOLD
var _owned_items: Dictionary = {}


func setup(fishing_api, hud) -> void:
	_shop = SHOP_SCRIPT.new()
	_shop.name = "Shop"
	add_child(_shop)
	_shop.set_fishing_api(fishing_api)

	_shop_ui = SHOP_UI_SCENE.instantiate()
	_shop_ui.visible = false
	hud.add_child(_shop_ui)
	_shop_ui.close_requested.connect(_close_shop)
	_shop_ui.buy_requested.connect(_on_buy_requested)
	_shop.item_purchased.connect(_on_item_purchased)
	_shop.purchase_failed.connect(_shop_ui.set_status)
	hud.shop_requested.connect(_open_shop)


func _open_shop() -> void:
	_shop_ui.render_catalog(_shop.get_catalog(), _gold, _owned_items)
	_shop_ui.set_status("Chọn cần câu hoặc mồi câu để mua.")
	_shop_ui.visible = true


func _close_shop() -> void:
	_shop_ui.visible = false


func _on_buy_requested(item_id: String) -> void:
	_shop.buy_item(item_id, 1, _gold, _owned_items)


func _on_item_purchased(item_id: String, _quantity: int, remaining_gold: int) -> void:
	_gold = remaining_gold
	var item: Dictionary = _shop.get_item(item_id)
	_shop_ui.render_catalog(_shop.get_catalog(), _gold, _owned_items)
	_shop_ui.set_status("Đã mua %s." % str(item.get("display_name", "vật phẩm")))
