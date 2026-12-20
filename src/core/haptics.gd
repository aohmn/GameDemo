extends Node

const MIN_DURATION_MS: int = 10
const MAX_DURATION_MS: int = 60

var _enabled: bool = true


func pulse(duration_ms: int = 20) -> void:
	if not _enabled:
		return
	var clamped_ms: int = clampi(duration_ms, MIN_DURATION_MS, MAX_DURATION_MS)
	Input.vibrate_handheld(clamped_ms)


func set_enabled(enabled: bool) -> void:
	_enabled = enabled


func is_enabled() -> bool:
	return _enabled
