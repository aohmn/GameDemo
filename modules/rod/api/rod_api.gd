class_name RodAPI
extends RefCounted
## Facade công khai của module ROD cung cấp thông số trang bị đã kiểm tra hợp lệ.

const DEFAULT_ROD_PATH: String = "res://modules/rod/data/rods/bamboo_rod.tres"
const DEFAULT_REEL_PATH: String = "res://modules/rod/data/reels/starter_reel.tres"
const DEFAULT_LINE_PATH: String = "res://modules/rod/data/lines/nylon_line.tres"
const DEFAULT_BAIT_PATH: String = "res://modules/rod/data/baits/shrimp_bait.tres"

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


## Trả về control_power của cần câu đang hoạt động.
## Caller phải kiểm tra is_initialized() trước khi gọi.
func get_control_power() -> float:
    if not _initialized or _active_rod == null:
        return 0.0
    return _active_rod.control_power


## Trả về drag_force của máy câu đang hoạt động.
## Caller phải kiểm tra is_initialized() trước khi gọi.
func get_drag_force() -> float:
    if not _initialized or _active_reel == null:
        return 0.0
    return _active_reel.drag_force


## Trả về retrieve_speed của máy câu đang hoạt động.
## Caller phải kiểm tra is_initialized() trước khi gọi.
func get_retrieve_speed() -> float:
    if not _initialized or _active_reel == null:
        return 0.0
    return _active_reel.retrieve_speed


## Trả về ngưỡng đứt dây hiệu dụng của dây câu đang hoạt động.
## Caller phải kiểm tra is_initialized() trước khi gọi.
func get_effective_break_threshold() -> float:
    if not _initialized or _active_line == null:
        return 0.0
    return _active_line.get_effective_break_threshold()


## Trả về bản sao độc lập danh sách nhóm cá thu hút của mồi đang hoạt động.
## Caller phải kiểm tra is_initialized() trước khi gọi.
func get_target_fish_groups() -> Array[StringName]:
    if not _initialized or _active_bait == null:
        return []
    return _active_bait.target_fish_groups.duplicate()


## Trả về attraction_bonus của mồi đang hoạt động.
## Caller phải kiểm tra is_initialized() trước khi gọi.
func get_attraction_bonus() -> float:
    if not _initialized or _active_bait == null:
        return 0.0
    return _active_bait.attraction_bonus
