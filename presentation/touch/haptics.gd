extends RefCounted
## Rung nhẹ phản hồi khi cá cắn câu / bắt được cá. Tôn trọng công tắc Rung trong Cài Đặt.

const PREFS_SCRIPT: Script = preload("res://presentation/touch/touch_prefs.gd")


static func bite() -> bool:
	return pulse(30)


static func success() -> bool:
	return pulse(60)


## Trả về true nếu thực sự phát rung (để test kiểm tra công tắc).
static func pulse(ms: int) -> bool:
	var prefs: RefCounted = PREFS_SCRIPT.new() as RefCounted
	prefs.call("load_from_disk")
	if not bool(prefs.get("vibrate")):
		return false
	Input.vibrate_handheld(ms)
	return true
