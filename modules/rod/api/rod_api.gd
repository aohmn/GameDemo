class_name RodAPI
extends RefCounted
## Facade công khai của module ROD cung cấp thông số trang bị đã kiểm tra hợp lệ.

const DEFAULT_ROD_PATH: String = "res://modules/rod/data/rods/bamboo_rod.tres"

var _initialized: bool = false
var _active_rod: RodData = null


func initialize() -> bool:
    if _initialized:
        return true
    var loaded: Resource = ResourceLoader.load(DEFAULT_ROD_PATH)
    var rod: RodData = loaded as RodData
    if rod == null or not rod.is_valid():
        return false
    _active_rod = rod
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
