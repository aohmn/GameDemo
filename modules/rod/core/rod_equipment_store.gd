class_name RodEquipmentStore
extends RefCounted
## Lưu và tải trạng thái trang bị đang chọn của module ROD bằng ConfigFile.

const SAVE_PATH: String = "user://rod_equipment.cfg"
const SECTION: String = "equipment"
const SAVE_VERSION: int = 1


static func save_loadout(rod_id: StringName, reel_id: StringName, line_id: StringName, bait_id: StringName) -> bool:
    var cfg := ConfigFile.new()
    cfg.set_value(SECTION, "version", SAVE_VERSION)
    cfg.set_value(SECTION, "rod", String(rod_id))
    cfg.set_value(SECTION, "reel", String(reel_id))
    cfg.set_value(SECTION, "line", String(line_id))
    cfg.set_value(SECTION, "bait", String(bait_id))
    return cfg.save(SAVE_PATH) == OK


static func load_loadout(rod_paths: Dictionary, reel_paths: Dictionary, line_paths: Dictionary, bait_paths: Dictionary) -> Dictionary:
    var cfg := ConfigFile.new()
    if cfg.load(SAVE_PATH) != OK:
        return {}
    var version_val: Variant = cfg.get_value(SECTION, "version", 0)
    if typeof(version_val) != TYPE_INT or int(version_val) != SAVE_VERSION:
        return {}
    for key: String in ["rod", "reel", "line", "bait"]:
        if not cfg.has_section_key(SECTION, key):
            return {}
        if typeof(cfg.get_value(SECTION, key)) != TYPE_STRING:
            return {}
    var rod_id := StringName(cfg.get_value(SECTION, "rod") as String)
    var reel_id := StringName(cfg.get_value(SECTION, "reel") as String)
    var line_id := StringName(cfg.get_value(SECTION, "line") as String)
    var bait_id := StringName(cfg.get_value(SECTION, "bait") as String)
    var rod: RodData = null
    if rod_id != &"":
        rod = _load_valid(rod_paths, rod_id, RodData) as RodData
        if rod == null: return {}
    var reel: ReelData = null
    if reel_id != &"":
        reel = _load_valid(reel_paths, reel_id, ReelData) as ReelData
        if reel == null: return {}
    var line: LineData = null
    if line_id != &"":
        line = _load_valid(line_paths, line_id, LineData) as LineData
        if line == null: return {}
    var bait: BaitData = null
    if bait_id != &"":
        bait = _load_valid(bait_paths, bait_id, BaitData) as BaitData
        if bait == null: return {}
    return {"rod": rod, "reel": reel, "line": line, "bait": bait}


static func _load_valid(paths: Dictionary, item_id: StringName, expected_type: Variant) -> Resource:
    if not paths.has(item_id):
        return null
    var res: Resource = ResourceLoader.load(str(paths[item_id]))
    if res == null or not is_instance_of(res, expected_type):
        return null
    if not res.call("is_valid") or res.get("id") != item_id:
        return null
    return res
