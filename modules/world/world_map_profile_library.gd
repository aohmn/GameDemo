class_name WorldMapProfileLibrary
extends RefCounted
## Loads and caches optional map-owned profiles.

static var _profile_cache: Dictionary = {}

static func get_profile(map_id: StringName) -> MapProfile:
	var map_text: String = str(map_id)
	if map_text.is_empty() or map_text.contains("/") or map_text.contains("..") or map_text.contains("\\"):
		push_warning("WorldMapProfileLibrary: invalid map ID: %s" % map_text)
		return MapProfile.new()
	if _profile_cache.has(map_text):
		return _profile_cache[map_text] as MapProfile

	var profile: MapProfile = MapProfile.new()
	var profile_path: String = "res://modules/world/%s/%s_profile.gd" % [map_text, map_text]
	if ResourceLoader.exists(profile_path, "Script"):
		var profile_script := ResourceLoader.load(profile_path) as Script
		if profile_script != null:
			var instance: Variant = profile_script.new()
			if instance is MapProfile:
				profile = instance as MapProfile
			else:
				push_warning("WorldMapProfileLibrary: profile must extend MapProfile: %s" % profile_path)
	_profile_cache[map_text] = profile
	return profile

static func clear_cache() -> void:
	_profile_cache.clear()
