extends Control
## Giao diện cửa hàng đơn giản thân thiện với cảm ứng mobile.

signal close_requested
signal buy_requested(item_id: String)

@onready var _items_box: VBoxContainer = %ItemsBox
@onready var _gold_label: Label = %GoldLabel
@onready var _status_label: Label = %StatusLabel
@onready var _close_btn: Button = %CloseButton


func _ready() -> void:
	_close_btn.pressed.connect(func() -> void: close_requested.emit())


func render_catalog(items: Array[Dictionary], gold: int) -> void:
	_gold_label.text = "Tiền: %d xu" % gold
	for child in _items_box.get_children():
		child.queue_free()

	for item in items:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)

		var info := Label.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var price: int = int(item.get("price", 0))
		var price_text: String = "Miễn phí" if price <= 0 else "%d xu" % price
		info.text = "%s (%s)\n%s" % [item.get("display_name", ""), price_text, item.get("description", "")]
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(info)

		var buy_btn := Button.new()
		buy_btn.custom_minimum_size = Vector2(96, 48)
		buy_btn.text = "Mua"
		var item_id: String = str(item.get("id", ""))
		buy_btn.pressed.connect(func() -> void: buy_requested.emit(item_id))
		row.add_child(buy_btn)

		_items_box.add_child(row)


func set_status(message: String) -> void:
	_status_label.text = message
