extends Resource
class_name PlayerConfig

@export var default_display_name: String = "Angler"
@export var starting_currency_id: StringName = &"gold"
@export_range(0, 2147483647) var starting_currency_amount: int = 0
