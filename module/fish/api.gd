extends RefCounted
## Public fish API used by the fishing module and UI.
## Mỗi loài cá nằm trong một thư mục riêng dưới `module/fish/species/<id>/`.

const SPECIES_SCRIPTS: Array[Script] = [
	preload("res://module/fish/species/ro_dong/species.gd"),
]

var _species_registry: Dictionary = {}


func _init() -> void:
	for script_res in SPECIES_SCRIPTS:
		if script_res and script_res.has_method("get_species_data"):
			var data: Dictionary = script_res.get_species_data()
			var species_id: String = str(data.get("id", ""))
			if not species_id.is_empty():
				_species_registry[species_id] = data


func choose_fish(spot_id: String) -> Dictionary:
	var candidates: Array[Dictionary] = _get_species_for_spot(spot_id)
	if candidates.is_empty():
		candidates = _get_all_species()
	if candidates.is_empty():
		return {}

	var species: Dictionary = candidates[randi_range(0, candidates.size() - 1)]
	var variant: Dictionary = _roll_variant(species.get("variants", []))
	return _build_fish_instance(species, variant)


func get_fish_for_spot(spot_id: String) -> Array:
	var result: Array = []
	for species in _get_species_for_spot(spot_id):
		for variant in species.get("variants", []):
			result.append(_build_fish_instance(species, variant))
	return result


func get_all_species() -> Array:
	return _get_all_species()


func get_species_sheet(species_id: String) -> Texture2D:
	if not _species_registry.has(species_id):
		return null
	var data: Dictionary = _species_registry[species_id]
	var sheet_path: String = str(data.get("sprite_sheet_path", ""))
	if sheet_path.is_empty() or not ResourceLoader.exists(sheet_path):
		return null
	return load(sheet_path) as Texture2D


func _get_species_for_spot(spot_id: String) -> Array[Dictionary]:
	var matched: Array[Dictionary] = []
	for species_id in _species_registry.keys():
		var data: Dictionary = _species_registry[species_id]
		var habitats: Array = data.get("habitats", [])
		if habitats.has(spot_id):
			matched.append(data)
	return matched


func _get_all_species() -> Array[Dictionary]:
	var all_list: Array[Dictionary] = []
	for species_id in _species_registry.keys():
		all_list.append(_species_registry[species_id])
	return all_list


func _roll_variant(variants: Array) -> Dictionary:
	if variants.is_empty():
		return {}
	var total_weight: float = 0.0
	for v in variants:
		total_weight += maxf(0.0, float(v.get("spawn_weight", 1.0)))
	if total_weight <= 0.0:
		return variants[0]

	var roll: float = randf() * total_weight
	var acc: float = 0.0
	for v in variants:
		acc += maxf(0.0, float(v.get("spawn_weight", 1.0)))
		if roll <= acc:
			return v
	return variants[variants.size() - 1]


func _build_fish_instance(species: Dictionary, variant: Dictionary) -> Dictionary:
	var size_range: Array = variant.get("size_cm", [10, 15])
	var min_cm: int = int(size_range[0]) if size_range.size() >= 1 else 10
	var max_cm: int = int(size_range[1]) if size_range.size() >= 2 else min_cm
	return {
		"id": str(species.get("id", "")),
		"species_id": str(species.get("id", "")),
		"variant_id": str(variant.get("variant_id", "default")),
		"display_name": str(variant.get("display_name", species.get("display_name", "Cá"))),
		"rarity": str(variant.get("rarity", "Phổ biến")),
		"is_boss": bool(variant.get("is_boss", false)),
		"temperament": str(variant.get("temperament", "Ôn hòa")),
		"intelligence": int(variant.get("intelligence", 1)),
		"intelligence_label": str(variant.get("intelligence_label", "Thấp")),
		"pull_strength": float(variant.get("pull_strength", 1.0)),
		"bite_patience": float(variant.get("bite_patience", 1.0)),
		"size_cm": randi_range(min_cm, max_cm),
		"skin": str(variant.get("skin", "default")),
		"sprite_frames_path": str(variant.get("sprite_frames_path", species.get("sprite_frames_path", ""))),
		"sprite_sheet_path": str(variant.get("sprite_sheet_path", species.get("sprite_sheet_path", ""))),
	}
