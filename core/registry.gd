extends Node

var _data: Dictionary = {}
var _services: Dictionary = {}

func _ready() -> void:
    _scan_data()

func _scan_data() -> void:
    var root: DirAccess = DirAccess.open("res://data")
    if root == null:
        return
    for kind: String in root.get_directories():
        var directory: String = "res://data/%s" % kind
        var files: PackedStringArray = DirAccess.get_files_at(directory)
        var entries: Dictionary = {}
        for file_name: String in files:
            if file_name.get_extension() != "tres":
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

func register_service(service_id: StringName, instance: Object) -> void:
    if service_id == &"" or instance == null:
        push_error("Registry: invalid service registration")
        return
    _services[service_id] = instance

func service(service_id: StringName) -> Object:
    return _services.get(service_id) as Object
