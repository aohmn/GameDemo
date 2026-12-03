class_name ItemData
extends Resource

@export var display_name: String = ""
@export var category: StringName = &"misc"
@export var stackable: bool = true
@export_range(1, 999, 1) var max_stack: int = 99
@export_range(0, 1000000, 1) var sell_price: int = 0
