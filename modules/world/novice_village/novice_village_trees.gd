class_name NoviceVillageTrees
extends RefCounted

const GEOMETRY_SCRIPT: Script = preload("res://modules/world/novice_village/novice_village_tree_geometry.gd")
const VARIANT_COUNT: int = 4
const VARIANT_BROADLEAF: int = 0
const VARIANT_WILLOW: int = 1
const VARIANT_CYPRESS: int = 2
const VARIANT_BLOSSOM: int = 3
const NEAR_END: float = 40.0
const FAR_BEGIN: float = 36.0
const FADE_MARGIN: float = 4.0
const MAX_NEAR_TRIANGLES: int = 3000
const MAX_FAR_TRIANGLES: int = 400

var _geometry: NoviceVillageTreeGeometry

func add_near_far(root: Node3D, entries: Array[Dictionary], cache: Dictionary) -> void:
    _geometry = GEOMETRY_SCRIPT.new()
    for variant: int in range(VARIANT_COUNT):
        var selected := _select_variant(entries, variant)
        if selected.is_empty():
            continue
        _add_lod(root, variant, selected, cache, false, true)
        _add_lod(root, variant, selected, cache, true, true)

func add_far_instances(root: Node3D, entries: Array[Dictionary], cache: Dictionary) -> void:
    _geometry = GEOMETRY_SCRIPT.new()
    for variant: int in range(VARIANT_COUNT):
        var selected := _select_variant(entries, variant)
        if not selected.is_empty():
            _add_lod(root, variant, selected, cache, true, true)

func _select_variant(entries: Array[Dictionary], variant: int) -> Array[Dictionary]:
    var selected: Array[Dictionary] = []
    for entry: Dictionary in entries:
        if int(entry["variant"]) == variant:
            selected.append(entry)
    return selected

func _add_lod(root: Node3D, variant: int, entries: Array[Dictionary], cache: Dictionary, far: bool, use_range: bool) -> void:
    var bark := WorldShaderLibrary.get_material(&"novice_village", &"tree_bark")
    var leaves := WorldShaderLibrary.get_material(&"novice_village", &"tree_leaves")
    _add_batch(root, _geometry.trunk_mesh(variant, far, cache), bark, entries, far, use_range)
    _add_batch(root, _geometry.leaf_mesh(variant, far, cache), leaves, entries, far, use_range)

func _add_batch(root: Node3D, mesh: Mesh, material: Material, entries: Array[Dictionary], far: bool, use_range: bool) -> void:
    var multi := MultiMesh.new()
    multi.transform_format = MultiMesh.TRANSFORM_3D
    multi.use_custom_data = true
    multi.use_colors = true
    multi.mesh = mesh
    multi.instance_count = entries.size()
    for index: int in range(entries.size()):
        var entry: Dictionary = entries[index]
        var transform: Transform3D = entry["transform"]
        var custom: Color = entry["custom"]
        multi.set_instance_transform(index, transform)
        multi.set_instance_color(index, Color.WHITE)
        multi.set_instance_custom_data(index, custom)
    var instance := MultiMeshInstance3D.new()
    instance.multimesh = multi
    instance.material_override = material
    instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    if use_range:
        if far:
            instance.visibility_range_begin = FAR_BEGIN
            instance.visibility_range_begin_margin = FADE_MARGIN
        else:
            instance.visibility_range_end = NEAR_END
            instance.visibility_range_end_margin = FADE_MARGIN
        instance.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
    root.add_child(instance)
