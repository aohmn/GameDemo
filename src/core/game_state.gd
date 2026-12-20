extends Node

enum AppState { TITLE, PLAYING, PAUSED }

signal state_changed(new_state: int)
signal app_paused()
signal app_resumed()
signal back_requested()

var _state: AppState = AppState.TITLE
var _save_providers: Dictionary = {}


func set_state(new_state: AppState) -> void:
	if _state == new_state:
		return
	_state = new_state
	state_changed.emit(int(_state))


func get_state() -> AppState:
	return _state


func register_save_provider(key: StringName, saver: Callable) -> void:
	if key == &"" or not saver.is_valid():
		return
	_save_providers[key] = saver


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED:
			_run_save_providers()
			SaveManager.flush_now()
			app_paused.emit()
		NOTIFICATION_APPLICATION_RESUMED:
			app_resumed.emit()
		NOTIFICATION_WM_GO_BACK_REQUEST:
			back_requested.emit()


func _run_save_providers() -> void:
	for key: Variant in _save_providers.keys():
		var saver: Variant = _save_providers[key]
		if saver is Callable and (saver as Callable).is_valid():
			(saver as Callable).call()
