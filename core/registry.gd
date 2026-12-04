extends Node

var _data: Dictionary = {}
var _services: Dictionary = {}


func _ready() -> void:
    _scan_data()


func _scan_data() -> void:
    var root_entries: Dictionary = {}
    for entry: String in ResourceLoader.list_directory("res://data"):
        if entry.ends_with("/"):
            var kind: String = entry.trim_suffix("/")
            var directory: String = "res://data/%s" % kind
            var entries: Dictionary = {}
            _scan_category_directory(directory, kind, entries)
            _data[StringName(kind)] = entries
        elif entry.ends_with(".tres"):
            _load_data_resource("res://data/%s" % entry, &"default", root_entries)
    if not root_entries.is_empty():
        _data[&"default"] = root_entries


func _scan_category_directory(
    directory: String,
    kind: String,
    entries: Dictionary
) -> void:
    for entry: String in ResourceLoader.list_directory(directory):
        if entry.ends_with("/"):
            if entry.trim_suffix("/") == "ranks":
                continue
            _scan_category_directory(
                "%s/%s" % [directory, entry.trim_suffix("/")],
                kind,
                entries
            )
        elif entry.ends_with(".tres"):
            _load_data_resource("%s/%s" % [directory, entry], StringName(kind), entries)


func _load_data_resource(
    resource_path: String,
    kind: StringName,
    entries: Dictionary
) -> void:
    var data_id: StringName = StringName(resource_path.get_file().get_basename())
    if entries.has(data_id):
        if OS.is_debug_build():
            push_warning(
                "Registry: duplicate id '%s' in category '%s' (%s)" %
                [String(data_id), String(kind), resource_path]
            )
        return

    var resource: Resource = ResourceLoader.load(resource_path)
    if resource == null:
        if OS.is_debug_build():
            push_warning("Registry: could not load data resource %s" % resource_path)
        return

    if OS.is_debug_build():
        _validate_data_resource(resource, kind, resource_path)
    entries[data_id] = resource


func _validate_data_resource(
    resource: Resource,
    kind: StringName,
    resource_path: String
) -> void:
    var has_display_name: bool = false
    for property_info: Dictionary in resource.get_property_list():
        if StringName(property_info.get("name", "")) == &"display_name":
            has_display_name = true
            break

    if not has_display_name:
        push_warning(
            "Registry: %s (%s) is missing required field 'display_name'" %
            [resource_path, String(kind)]
        )
        return

    var display_name: Variant = resource.get("display_name")
    if display_name == null or String(display_name).strip_edges().is_empty():
        push_warning(
            "Registry: %s (%s) has an empty display_name" %
            [resource_path, String(kind)]
        )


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
