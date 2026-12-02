extends Node

var _data: Dictionary = {}
var _services: Dictionary = {}

func _ready() -> void:
    _scan_data()

func _scan_data() -> void:
    for kind_entry: String in ResourceLoader.list_directory("res://data"):
        if not kind_entry.ends_with("/"):
            continue
        var kind: String = kind_entry.trim_suffix("/")
        var directory: String = "res://data/%s" % kind
        var entries: Dictionary = {}
        for file_name: String in ResourceLoader.list_directory(directory):
            if file_name.ends_with("/"):
                continue
            var resource: Resource = ResourceLoader.load("%s/%s" % [directory, file_name])
            if resource != null:
                entries[StringName(file_name.get_basename())] = resource
        _data[StringName(kind)] = entries

func get_data(kind: StringName, data_id: StringName) -> Resource:
    var entries: Dictionary = _data.get(kind, {})
    return entries.get(data_id) as Resource

func list_ids(kind: StringName) -> Array[StringName]:
    var result: Array[StringName] = []
    var entries: Dictionary = _data.get(kind, {})
    for data_id: Variant in entries.keys():
        result.append(data_id as StringName)
    result.sort()
    return result

func register(name: StringName, node: Node) -> void:
    if name == &"" or node == null:
        push_error("Registry: invalid service registration")
        return
    _services[name] = node

# Object.get() calls this hook, exposing Registry.get(name) without shadowing its native method.
func _get(property: StringName) -> Variant:
    return _services.get(property)

func register_service(service_id: StringName, instance: Object) -> void:
    if service_id == &"" or instance == null:
        push_error("Registry: invalid service registration")
        return
    _services[service_id] = instance

func service(service_id: StringName) -> Object:
    return _services.get(service_id) as Object
