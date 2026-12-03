extends Node

var _base_values: Dictionary = {}
var _modifiers: Dictionary = {}

func set_base(stat_key: StringName, value: float) -> void:
    _base_values[stat_key] = value

func add_modifier(source_id: StringName, stat_key: StringName, op: StringName, value: float) -> void:
    if op != &"add":
        push_error("Stats: unsupported modifier operation")
        return
    var entries: Array = _modifiers.get(stat_key, [])
    entries.append({"source_id": source_id, "op": op, "value": value})
    _modifiers[stat_key] = entries

func set_modifier(source_id: StringName, stat_key: StringName, value: float) -> void:
    var entries: Array = _modifiers.get(stat_key, [])
    var updated: Array = []
    var found: bool = false
    for entry: Dictionary in entries:
        if StringName(entry.get("source_id", &"")) == source_id:
            if not found:
                updated.append({"source_id": source_id, "op": &"add", "value": value})
                found = true
        else:
            updated.append(entry)
    if not found:
        updated.append({"source_id": source_id, "op": &"add", "value": value})
    _modifiers[stat_key] = updated

func get_value(stat_key: StringName) -> float:
    var result: float = float(_base_values.get(stat_key, 0.0))
    var entries: Array = _modifiers.get(stat_key, [])
    for entry: Dictionary in entries:
        result += float(entry.get("value", 0.0))
    return result
