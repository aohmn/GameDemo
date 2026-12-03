class_name WorldShaderLibrary
extends RefCounted
## Loads and caches shared ShaderMaterial resources by stable group/variant ID.

const SHADER_ROOT: String = "res://modules/world/shaders/"

static var _material_cache: Dictionary = {}


## Returns a shared material for an ID such as "water/water_pond".
## Returns null when the ID is invalid or its shader file does not exist.
static func get_material(shader_id: StringName) -> ShaderMaterial:
	var shader_path: String = _get_shader_path(shader_id)
	if shader_path.is_empty():
		return null

	if _material_cache.has(shader_id):
		return _material_cache[shader_id] as ShaderMaterial

	if not ResourceLoader.exists(shader_path, "Shader"):
		push_warning("WorldShaderLibrary: shader variant not found: %s" % shader_id)
		return null

	var shader: Shader = ResourceLoader.load(shader_path) as Shader
	if shader == null:
		push_warning("WorldShaderLibrary: failed to load shader: %s" % shader_path)
		return null

	var material := ShaderMaterial.new()
	material.shader = shader
	_material_cache[shader_id] = material
	return material


## Applies per-node values through a unique material copy.
## Parameter names must match regular uniforms in the selected shader.
static func apply_instance_parameters(
	instance: GeometryInstance3D,
	parameters: Dictionary
) -> void:
	if instance == null or parameters.is_empty():
		return

	var shared_material := instance.material_override as ShaderMaterial
	if shared_material == null:
		return

	var unique_material := shared_material.duplicate() as ShaderMaterial
	if unique_material == null:
		return

	for parameter_name: Variant in parameters:
		unique_material.set_shader_parameter(
			StringName(parameter_name),
			parameters[parameter_name]
		)

	instance.material_override = unique_material


## Clears cached materials, useful when explicitly reloading shader resources.
static func clear_cache() -> void:
	_material_cache.clear()


static func _get_shader_path(shader_id: StringName) -> String:
	if shader_id == &"water/spiritual_water":
		return "res://modules/world/novice_village/shaders/spiritual_water.gdshader"
	if shader_id == &"water/water_novice_village":
		return "res://modules/world/novice_village/shaders/water_novice_village.gdshader"

	var id_text: String = str(shader_id)
	var parts: PackedStringArray = id_text.split("/")
	if parts.size() != 2:
		push_warning("WorldShaderLibrary: invalid shader ID: %s" % id_text)
		return ""

	for part: String in parts:
		if part.is_empty() or part.contains("..") or part.contains("\\"):
			push_warning("WorldShaderLibrary: invalid shader ID: %s" % id_text)
			return ""

	return SHADER_ROOT + id_text + ".gdshader"
