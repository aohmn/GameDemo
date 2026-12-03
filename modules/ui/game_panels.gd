# gdlint: disable=max-file-lines
class_name GamePanels
extends Control

const INVENTORY_ID: StringName = &"inventory"
const SHOP_ID: StringName = &"shop"
const SKILLS_ID: StringName = &"skills"
const CLOCK_REFRESH_SECONDS: float = 1.0

var _lists: Dictionary = {}
var _wallet_label: Label
var _game_clock_label: Label
var _clock_elapsed: float = 0.0
var _skill_states: Dictionary = {}

func _ready() -> void:
	EventBus.inventory_changed.connect(_on_inventory_changed)
	EventBus.wallet_changed.connect(_on_wallet_changed)
	EventBus.skill_state_changed.connect(_on_skill_state_changed)

func _process(delta: float) -> void:
	_clock_elapsed += delta
	if _clock_elapsed >= CLOCK_REFRESH_SECONDS:
		_clock_elapsed = 0.0
		_refresh_game_clock()

func create_hud_wallet_label() -> Control:
	var status: VBoxContainer = VBoxContainer.new()
	status.add_theme_constant_override("separation", 2)
	_wallet_label = Label.new()
	_wallet_label.add_theme_color_override("font_color", UITheme.GOLD_COLOR)
	_wallet_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status.add_child(_wallet_label)
	_game_clock_label = Label.new()
	_game_clock_label.add_theme_font_size_override("font_size", 15)
	_game_clock_label.add_theme_color_override("font_color", UITheme.MUTED_TEXT_COLOR)
	_game_clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status.add_child(_game_clock_label)
	_refresh_wallet()
	_refresh_game_clock()
	return status

func _refresh_game_clock() -> void:
	if _game_clock_label == null:
		return
	var world: Object = Registry.service(&"world") as Object
	if world == null or not world.has_method("get_game_state"):
		_game_clock_label.text = "Đang tải thời tiết..."
		return
	var state: Dictionary = world.call("get_game_state")
	var weather: String = _get_weather_name(str(state.get("weather", "")))
	_game_clock_label.text = "Ngày %d · %02d:%02d · %s" % [
		int(state.get("day", 1)),
		int(state.get("hour", 8)),
		int(state.get("minute", 0)),
		weather
	]

func _get_weather_name(weather_id: String) -> String:
	match weather_id:
		"sunny":
			return "Nắng"
		"cloudy":
			return "Nhiều mây"
		"rainy":
			return "Mưa"
		"windy":
			return "Gió"
		_:
			return "—"

func build_panel(panel_id: StringName) -> Control:
	var root: VBoxContainer = VBoxContainer.new()
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var list: VBoxContainer = VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	root.add_child(scroll)
	_lists[panel_id] = list
	refresh(panel_id)
	return root

func refresh(panel_id: StringName) -> void:
	var list: VBoxContainer = _lists.get(panel_id) as VBoxContainer
	if list == null:
		return
	for child: Node in list.get_children():
		list.remove_child(child)
		child.queue_free()
	if panel_id == INVENTORY_ID or panel_id == SHOP_ID:
		_refresh_items(panel_id, list)
	elif panel_id == SKILLS_ID:
		_refresh_skills(list)
	if panel_id == SHOP_ID:
		_refresh_wallet()

func _refresh_items(panel_id: StringName, list: VBoxContainer) -> void:
	var inventory: Node = Registry.service(&"inventory") as Node
	if inventory == null or not inventory.has_method("list"):
		return
	var entries: Array = inventory.call("list")
	for entry: Dictionary in entries:
		var item_id: StringName = StringName(entry.get("item_id", &""))
		var amount: int = int(entry.get("count", 0))
		if item_id == &"" or amount <= 0:
			continue
		var item_data: Resource = Registry.get_data(&"items", item_id) as Resource
		var item_name: String = str(item_data.get("display_name")) if item_data != null else str(item_id)
		var row: HBoxContainer = HBoxContainer.new()
		var name_label: Label = Label.new()
		name_label.text = "%s  ×%d" % [item_name, amount]
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name_label)
		if panel_id == SHOP_ID:
			var price: int = int(item_data.get("sell_price")) if item_data != null else 0
			var price_label: Label = Label.new()
			price_label.text = "%d linh thạch" % price
			row.add_child(price_label)
			var sell_one: Button = UITheme.make_gold_accent_button("Bán 1")
			sell_one.custom_minimum_size = Vector2(88.0, 64.0)
			sell_one.pressed.connect(_on_sell_pressed.bind(item_id, 1))
			row.add_child(sell_one)
			var sell_all: Button = UITheme.make_gold_accent_button("Bán hết")
			sell_all.custom_minimum_size = Vector2(104.0, 64.0)
			sell_all.pressed.connect(_on_sell_pressed.bind(item_id, amount))
			row.add_child(sell_all)
		list.add_child(row)

func _refresh_skills(list: VBoxContainer) -> void:
	for skill_id: StringName in Registry.list_ids(&"skills"):
		var skill_data: Resource = Registry.get_data(&"skills", skill_id) as Resource
		if skill_data == null:
			continue
		var display_name: String = str(skill_data.get("display_name"))
		var state_data: Dictionary = _skill_states.get(skill_id, {"state": &"ready", "remaining": 0.0})
		var state: StringName = StringName(state_data.get("state", &"ready"))
		var remaining: float = float(state_data.get("remaining", 0.0))
		var button_text: String = display_name
		if state == &"locked":
			button_text += " · Chưa mở khóa"
		elif state == &"active":
			button_text += " · Đang dùng %.0fs" % remaining
		elif state == &"cooldown":
			button_text += " · Hồi chiêu %.0fs" % remaining
		else:
			button_text += " · Kích hoạt"
		var button: Button = UITheme.make_gold_accent_button(button_text)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.disabled = state != &"ready"
		button.pressed.connect(_on_skill_pressed.bind(skill_id))
		list.add_child(button)

func _refresh_wallet() -> void:
	if _wallet_label == null:
		return
	var economy: Node = Registry.service(&"economy") as Node
	var balance: int = int(economy.call("balance")) if economy != null and economy.has_method("balance") else 0
	_wallet_label.text = "Ví: %d linh thạch" % balance

func _on_sell_pressed(item_id: StringName, amount: int) -> void:
	EventBus.shop_sell_requested.emit(item_id, amount)

func _on_skill_pressed(skill_id: StringName) -> void:
	EventBus.skill_requested.emit(skill_id)

func _on_inventory_changed(_item_id: StringName, _count: int) -> void:
	refresh(INVENTORY_ID)
	refresh(SHOP_ID)

func _on_wallet_changed(_balance: int) -> void:
	_refresh_wallet()

func _on_skill_state_changed(skill_id: StringName, state: StringName, remaining: float) -> void:
	_skill_states[skill_id] = {"state": state, "remaining": remaining}
	refresh(SKILLS_ID)
