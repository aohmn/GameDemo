class_name WorldShaderLibrary
extends RefCounted
## Loads map-owned ShaderMaterial resources and caches them per map and shader.

static var _material_cache: Dictionary = {}
static var _shader_cache: Dictionary = {}

## Loads a shader from res://modules/world/<map_id>/shaders/<shader_name>.gdshader.
static func get_material(map_id: StringName, shader_name: StringName) -> ShaderMaterial:
	var map_text: String = str(map_id)
	var shader_text: String = str(shader_name)
	if map_text.is_empty() or shader_text.is_empty():
		return null
	if map_text.contains("/") or map_text.contains("..") or map_text.contains("\\"):
		push_warning("WorldShaderLibrary: invalid map ID: %s" % map_text)
		return null
	if shader_text.contains("/") or shader_text.contains("..") or shader_text.contains("\\"):
		push_warning("WorldShaderLibrary: invalid shader name: %s" % shader_text)
		return null

	var cache_key: StringName = StringName("%s/%s" % [map_text, shader_text])
	if _material_cache.has(cache_key):
		return _material_cache[cache_key] as ShaderMaterial

	var shader_path: String = "res://modules/world/%s/shaders/%s.gdshader" % [map_text, shader_text]
	if not ResourceLoader.exists(shader_path, "Shader"):
		return null

	var shader: Shader = ResourceLoader.load(shader_path) as Shader
	if shader == null:
		push_warning("WorldShaderLibrary: failed to load shader: %s" % shader_path)
		return null

	var material := ShaderMaterial.new()
	material.shader = shader
	_material_cache[cache_key] = material
	return material


## Loads a map-owned Shader resource and caches it by map and shader name.
static func get_shader(map_id: StringName, shader_name: StringName) -> Shader:
	var map_text: String = str(map_id)
	var shader_text: String = str(shader_name)
	if map_text.is_empty() or shader_text.is_empty():
		return null
	if map_text.contains("/") or map_text.contains("..") or map_text.contains("\\"):
		push_warning("WorldShaderLibrary: invalid map ID: %s" % map_text)
		return null
	if shader_text.contains("/") or shader_text.contains("..") or shader_text.contains("\\"):
		push_warning("WorldShaderLibrary: invalid shader name: %s" % shader_text)
		return null

	var cache_key: StringName = StringName("%s/%s" % [map_text, shader_text])
	if _shader_cache.has(cache_key):
		return _shader_cache[cache_key] as Shader
	var shader_path: String = "res://modules/world/%s/shaders/%s.gdshader" % [map_text, shader_text]
	if not ResourceLoader.exists(shader_path, "Shader"):
		return null
	var shader := ResourceLoader.load(shader_path) as Shader
	if shader == null:
		push_warning("WorldShaderLibrary: failed to load shader: %s" % shader_path)
		return null
	_shader_cache[cache_key] = shader
	return shader

## Applies per-node values through a unique material copy.
static func apply_instance_parameters(instance: GeometryInstance3D, parameters: Dictionary) -> void:
	if instance == null or parameters.is_empty():
		return
	var shared_material := instance.material_override as ShaderMaterial
	if shared_material == null:
		return
	var unique_material := shared_material.duplicate() as ShaderMaterial
	if unique_material == null:
		return
	for parameter_name: Variant in parameters:
		unique_material.set_shader_parameter(StringName(parameter_name), parameters[parameter_name])
	instance.material_override = unique_material

## Clears cached materials, useful when explicitly reloading map shaders.
static func clear_cache() -> void:
	_material_cache.clear()
	_shader_cache.clear()
