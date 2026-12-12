class_name RodAPI
extends RefCounted
## Facade công khai của module ROD quản lý trang bị đang chọn và thông số đã kiểm tra.

const DEFAULT_ROD_PATH: String = "res://modules/rod/data/rods/bamboo_rod.tres"
const DEFAULT_REEL_PATH: String = "res://modules/rod/data/reels/starter_reel.tres"
const DEFAULT_LINE_PATH: String = "res://modules/rod/data/lines/nylon_line.tres"
const DEFAULT_BAIT_PATH: String = "res://modules/rod/data/baits/shrimp_bait.tres"
const UNEQUIPPED_LINE_BREAK_THRESHOLD: float = 100.0

const ROD_PATHS: Dictionary = {&"bamboo_rod": DEFAULT_ROD_PATH, &"carbon_rod": "res://modules/rod/data/rods/carbon_rod.tres", &"reef_rod": "res://modules/rod/data/rods/reef_rod.tres"}
const REEL_PATHS: Dictionary = {&"starter_reel": DEFAULT_REEL_PATH, &"swift_reel": "res://modules/rod/data/reels/swift_reel.tres", &"heavy_reel": "res://modules/rod/data/reels/heavy_reel.tres"}
const LINE_PATHS: Dictionary = {&"nylon_line": DEFAULT_LINE_PATH, &"braid_line": "res://modules/rod/data/lines/braid_line.tres", &"fluoro_line": "res://modules/rod/data/lines/fluoro_line.tres"}
const BAIT_PATHS: Dictionary = {&"shrimp_bait": DEFAULT_BAIT_PATH, &"minnow_bait": "res://modules/rod/data/baits/minnow_bait.tres", &"crab_bait": "res://modules/rod/data/baits/crab_bait.tres"}

var _initialized: bool = false
var _active_rod: RodData = null
var _active_reel: ReelData = null
var _active_line: LineData = null
var _active_bait: BaitData = null


func initialize() -> bool:
    if _initialized:
        return true
    var rod: RodData = ResourceLoader.load(DEFAULT_ROD_PATH) as RodData
    if rod == null or not rod.is_valid():
        return false
    var reel: ReelData = ResourceLoader.load(DEFAULT_REEL_PATH) as ReelData
    if reel == null or not reel.is_valid():
        return false
    var line: LineData = ResourceLoader.load(DEFAULT_LINE_PATH) as LineData
    if line == null or not line.is_valid():
        return false
    var bait: BaitData = ResourceLoader.load(DEFAULT_BAIT_PATH) as BaitData
    if bait == null or not bait.is_valid():
        return false
    _active_rod = rod
    _active_reel = reel
    _active_line = line
    _active_bait = bait
    _initialized = true
    return true


func is_initialized() -> bool:
    return _initialized


func equip_rod(rod_id: StringName) -> bool:
    if not _initialized or rod_id == &"" or not ROD_PATHS.has(rod_id):
        return false
    var rod: RodData = ResourceLoader.load(str(ROD_PATHS[rod_id])) as RodData
    if rod == null or not rod.is_valid() or rod.id != rod_id:
        return false
    _active_rod = rod
    return true


func equip_reel(reel_id: StringName) -> bool:
    if not _initialized or reel_id == &"" or not REEL_PATHS.has(reel_id):
        return false
    var reel: ReelData = ResourceLoader.load(str(REEL_PATHS[reel_id])) as ReelData
    if reel == null or not reel.is_valid() or reel.id != reel_id:
        return false
    _active_reel = reel
    return true


func equip_line(line_id: StringName) -> bool:
    if not _initialized or line_id == &"" or not LINE_PATHS.has(line_id):
        return false
    var line: LineData = ResourceLoader.load(str(LINE_PATHS[line_id])) as LineData
    if line == null or not line.is_valid() or line.id != line_id:
        return false
    _active_line = line
    return true


func equip_bait(bait_id: StringName) -> bool:
    if not _initialized or bait_id == &"" or not BAIT_PATHS.has(bait_id):
        return false
    var bait: BaitData = ResourceLoader.load(str(BAIT_PATHS[bait_id])) as BaitData
    if bait == null or not bait.is_valid() or bait.id != bait_id:
        return false
    _active_bait = bait
    return true


func unequip_rod() -> void:
    if _initialized: _active_rod = null
func unequip_reel() -> void:
    if _initialized: _active_reel = null
func unequip_line() -> void:
    if _initialized: _active_line = null
func unequip_bait() -> void:
    if _initialized: _active_bait = null


func get_equipped_rod_id() -> StringName:
    return _active_rod.id if _initialized and _active_rod != null else &""
func get_equipped_reel_id() -> StringName:
    return _active_reel.id if _initialized and _active_reel != null else &""
func get_equipped_line_id() -> StringName:
    return _active_line.id if _initialized and _active_line != null else &""
func get_equipped_bait_id() -> StringName:
    return _active_bait.id if _initialized and _active_bait != null else &""


func get_control_power() -> float:
    if not _initialized: return 0.0
    return _active_rod.control_power if _active_rod != null else 1.0
func get_drag_force() -> float:
    if not _initialized: return 0.0
    return _active_reel.drag_force if _active_reel != null else 1.0
func get_retrieve_speed() -> float:
    if not _initialized: return 0.0
    return _active_reel.retrieve_speed if _active_reel != null else 1.0
func get_effective_break_threshold() -> float:
    if not _initialized: return 0.0
    return _active_line.get_effective_break_threshold() if _active_line != null else UNEQUIPPED_LINE_BREAK_THRESHOLD
func get_target_fish_groups() -> Array[StringName]:
    if not _initialized or _active_bait == null: return []
    return _active_bait.target_fish_groups.duplicate()
func get_attraction_bonus() -> float:
    if not _initialized: return 0.0
    return _active_bait.attraction_bonus if _active_bait != null else 1.0


func save_equipment() -> bool:
    if not _initialized: return false
    return RodEquipmentStore.save_loadout(get_equipped_rod_id(), get_equipped_reel_id(), get_equipped_line_id(), get_equipped_bait_id())


func load_equipment() -> bool:
    if not _initialized: return false
    var loaded: Dictionary = RodEquipmentStore.load_loadout(ROD_PATHS, REEL_PATHS, LINE_PATHS, BAIT_PATHS)
    if loaded.is_empty(): return false
    _active_rod = loaded["rod"]
    _active_reel = loaded["reel"]
    _active_line = loaded["line"]
    _active_bait = loaded["bait"]
    return true
