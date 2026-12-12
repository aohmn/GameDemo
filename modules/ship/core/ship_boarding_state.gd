class_name ShipBoardingState
extends RefCounted
## Quản lý trạng thái onboard/ashore và xác nhận chuyển tiếp tại bến tàu.

enum Pending { NONE, BOARDING, DISEMBARKING }

const VALID_BERTH_IDS: Array[StringName] = [&"marina_berth_0"]

var onboard: bool = false
var pending: Pending = Pending.NONE
var active_berth_id: StringName = &""
var last_dock_position: Vector3 = Vector3.ZERO
var pending_berth_id: StringName = &""
var pending_dock_position: Vector3 = Vector3.ZERO


func request_boarding(berth_id: StringName, dock_position: Vector3, moored_berth_id: StringName) -> bool:
    if onboard or pending != Pending.NONE or berth_id != moored_berth_id:
        return false
    if berth_id == &"" or not VALID_BERTH_IDS.has(berth_id) or not dock_position.is_finite():
        return false
    pending = Pending.BOARDING
    pending_berth_id = berth_id
    pending_dock_position = dock_position
    return true


func confirm_boarding(berth_id: StringName, dock_position: Vector3, moored_berth_id: StringName) -> bool:
    if pending != Pending.BOARDING or onboard or berth_id != moored_berth_id:
        return false
    if berth_id != pending_berth_id or not dock_position.is_equal_approx(pending_dock_position):
        return false
    pending = Pending.NONE
    onboard = true
    active_berth_id = berth_id
    last_dock_position = dock_position
    pending_berth_id = &""
    pending_dock_position = Vector3.ZERO
    return true


func request_disembark(moored_berth_id: StringName) -> bool:
    if not onboard or pending != Pending.NONE or moored_berth_id == &"" or moored_berth_id != active_berth_id:
        return false
    pending = Pending.DISEMBARKING
    return true


func confirm_disembark(moored_berth_id: StringName) -> bool:
    if pending != Pending.DISEMBARKING or not onboard or moored_berth_id != active_berth_id:
        return false
    pending = Pending.NONE
    onboard = false
    return true


func cancel_pending_transition() -> bool:
    if pending == Pending.NONE:
        return false
    pending = Pending.NONE
    pending_berth_id = &""
    pending_dock_position = Vector3.ZERO
    return true
