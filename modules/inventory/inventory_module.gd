class_name InventoryModule
extends Node

const SAVE_MODULE_ID: StringName = &"inventory"
const ITEM_KIND: StringName = &"items"

var _items: Dictionary = {}


func _ready() -> void:
	Registry.register_service(&"inventory", self)
	load_data(Save.load_module(SAVE_MODULE_ID))
	EventBus.fish_caught.connect(_on_fish_caught)


func add(item_id: StringName, amount: int = 1) -> int:
	if amount <= 0 or _get_item_data(item_id) == null:
		return 0
	var added: int = _add_to_stacks(item_id, amount)
	if added > 0:
		save_data()
		EventBus.inventory_changed.emit(item_id, count(item_id))
	return added


func remove(item_id: StringName, amount: int = 1) -> int:
	if amount <= 0 or not _items.has(String(item_id)):
		return 0
	var stacks: Array = _items.get(String(item_id), [])
	var remaining: int = mini(amount, count(item_id))
	var removed: int = remaining
	while remaining > 0 and not stacks.is_empty():
		var last_index: int = stacks.size() - 1
		var stack_count: int = int(stacks[last_index])
		var taken: int = mini(stack_count, remaining)
		remaining -= taken
		if taken == stack_count:
			stacks.remove_at(last_index)
		else:
			stacks[last_index] = stack_count - taken
	if stacks.is_empty():
		_items.erase(String(item_id))
	else:
		_items[String(item_id)] = stacks
	save_data()
	EventBus.inventory_changed.emit(item_id, count(item_id))
	return removed


func count(item_id: StringName) -> int:
	var stacks: Array = _items.get(String(item_id), [])
	var total: int = 0
	for stack_count: Variant in stacks:
		if stack_count is int or stack_count is float:
			total += maxi(int(stack_count), 0)
	return total


func list() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var item_ids: Array = _items.keys()
	item_ids.sort()
	for raw_id: Variant in item_ids:
		var item_id: StringName = StringName(String(raw_id))
		var stacks: Array = _items.get(String(raw_id), [])
		result.append({
			"item_id": item_id,
			"count": count(item_id),
			"stacks": stacks.duplicate()
		})
	return result


func save_data() -> void:
	Save.save_module(SAVE_MODULE_ID, {"items": _items.duplicate(true)})


func load_data(data: Dictionary) -> void:
	_items.clear()
	var saved_items: Variant = data.get("items", {})
	if not saved_items is Dictionary:
		return
	for raw_id: Variant in (saved_items as Dictionary).keys():
		var item_id: StringName = StringName(String(raw_id))
		if _get_item_data(item_id) == null:
			continue
		var saved_stacks: Variant = (saved_items as Dictionary).get(raw_id, [])
		if not saved_stacks is Array:
			continue
		for raw_count: Variant in saved_stacks:
			if raw_count is int or raw_count is float:
				_add_to_stacks(item_id, maxi(int(raw_count), 0))


func _add_to_stacks(item_id: StringName, amount: int) -> int:
	var item_data: ItemData = _get_item_data(item_id)
	if item_data == null or amount <= 0:
		return 0
	var key: String = String(item_id)
	var stacks: Array = _items.get(key, [])
	var stack_limit: int = maxi(item_data.max_stack, 1) if item_data.stackable else 1
	var remaining: int = amount
	while remaining > 0:
		if item_data.stackable and not stacks.is_empty():
			var last_index: int = stacks.size() - 1
			var last_count: int = int(stacks[last_index])
			var space: int = stack_limit - last_count
			if space > 0:
				var moved: int = mini(space, remaining)
				stacks[last_index] = last_count + moved
				remaining -= moved
				continue
		var moved_to_new_stack: int = mini(stack_limit, remaining)
		stacks.append(moved_to_new_stack)
		remaining -= moved_to_new_stack
	_items[key] = stacks
	return amount - remaining


func _get_item_data(item_id: StringName) -> ItemData:
	return Registry.get_data(ITEM_KIND, item_id) as ItemData


func _on_fish_caught(fish_data: FishData) -> void:
	if fish_data == null or fish_data.resource_path.is_empty():
		return
	var item_id: StringName = StringName(
		fish_data.resource_path.get_file().get_basename()
	)
	add(item_id, 1)
