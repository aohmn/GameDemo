extends Node
## Fishing state machine prototype; equipment definitions and counts are separate module data.

signal state_changed(state: String, message: String)
signal catch_completed(catch_record: Dictionary)

var _fish_api
var _timer: Timer
var _state := "idle"
var _spot_id := ""


func _ready() -> void:
	_timer = Timer.new()
	_timer.one_shot = true
	_timer.timeout.connect(_on_timer_timeout)
	add_child(_timer)


func set_fish_api(api: RefCounted) -> void:
	_fish_api = api


func get_state() -> String:
	return _state


func start_cast(spot_id: String) -> void:
	if _state == "waiting" or _state == "bite":
		return
	_spot_id = spot_id
	_state = "waiting"
	state_changed.emit(_state, "Phao đang trôi trên dòng sông…")
	_timer.start(randf_range(2.4, 4.0))


func reel_in() -> void:
	if _state == "bite":
		_timer.stop()
		var record := _choose_valid_fish()
		if record.is_empty():
			_state = "missed"
			state_changed.emit(_state, "Cá nhả mồi mất rồi. Thử lại nhé.")
			return
		_state = "caught"
		catch_completed.emit(record)
		state_changed.emit(_state, "Bạn vừa bắt được %s!" % str(record.get("display_name", "cá")))
	elif _state == "waiting":
		state_changed.emit(_state, "Chờ phao chìm rồi hãy kéo cần nhé.")


func _choose_valid_fish() -> Dictionary:
	if _fish_api == null or not _fish_api.has_method("choose_fish"):
		return {}
	var raw = _fish_api.choose_fish(_spot_id)
	if not raw is Dictionary:
		return {}
	var record: Dictionary = raw
	if record.is_empty() or str(record.get("display_name", "")).is_empty():
		return {}
	return record


func reset_round() -> void:
	_timer.stop()
	_state = "idle"
	state_changed.emit(_state, "Sẵn sàng cho lần câu tiếp theo.")


func _on_timer_timeout() -> void:
	if _state == "waiting":
		_state = "bite"
		state_changed.emit(_state, "Phao chìm rồi! Chạm nút KÉO CẦN!")
		_timer.start(3.2)
	elif _state == "bite":
		_state = "missed"
		state_changed.emit(_state, "Cá nhả mồi mất rồi. Thử lại nhé.")
