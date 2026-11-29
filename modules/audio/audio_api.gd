extends RefCounted
## Audio API cho game tu tiên.
## - Phát âm thanh qua AudioStreamPlayer3D (dòng) và AudioStreamPlayer (HUD).
## - 2 bus riêng: BUS_MUSIC ( nhạc nền ) và BUS_SFX ( tiếng impact ).
## - Mức âm lượng đọc từ user://settings.cfg (keys: music_volume, sfx_volume).
## - Subscribe vào EventBus cho các sự kiện gameplay.
## - Singleton có thể qua Autoload hoặc _get_audio_api().

const AUDIO_CONFIG_PATH: String = "user://settings.cfg"
const CONFIG_SECTION: String = "audio"

enum Bus { MUSIC = 0, SFX = 1 }

var _music_volume: float = 1.0
var _sfx_volume: float = 1.0
var _master_volume: float = 1.0

var _bus_volume: Array[float] = [1.0, 1.0]  # [music, sfx]

# Audio players (created lazily)
var _music_player: AudioStreamPlayer3D = null
var _sfx_player: AudioStreamPlayer = null

var _initialized: bool = false


func _init() -> void:
	_load_settings()
	_initialize_players()


func _load_settings() -> void:
	var cfg := ConfigFile.new()
	var err := cfg.load(AUDIO_CONFIG_PATH)
	if err == OK:
		_music_volume = clampf(float(cfg.get_value(CONFIG_SECTION, "music_volume", 1.0)), 0.0, 1.0)
		_sfx_volume = clampf(float(cfg.get_value(CONFIG_SECTION, "sfx_volume", 1.0)), 0.0, 1.0)
	_save_settings()


func _save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.load(AUDIO_CONFIG_PATH)
	cfg.set_value(CONFIG_SECTION, "music_volume", _music_volume)
	cfg.set_value(CONFIG_SECTION, "sfx_volume", _sfx_volume)
	var _: bool = cfg.save(AUDIO_CONFIG_PATH)


## Khởi tạo AudioStream players (chỉ tạo 1 lần).
func _initialize_players() -> void:
	if _initialized:
		return
	_initialized = true

	# Music player - looping background music
	var music_scene := preload("res://assets/audio/music/background.tres") as AudioStreamPlayer3D
	_music_player = music_scene
	_music_player.position = Vector3(0, 0, 0)
	_music_player.volume_db = -20.0 * log10(clampf(_music_volume, 0.001, 1.0))
	get_tree().root.add_child(_music_player)

	# SFX player - 2D for UI/battle effects
	var sfx_scene := preload("res://assets/audio/sfx/click.tres") as AudioStreamPlayer
	_sfx_player = sfx_scene
	_sfx_player.global_position = Vector3(0, 0, 0)
	_sfx_player.volume_db = -20.0 * log10(clampf(_sfx_volume, 0.001, 1.0))
	get_tree().root.add_child(_sfx_player)


## Đăng ký lắng nghe EventBus.
func subscribe_to_bus(bus: String) -> void:
	var root: Node = get_tree().root
	var event_bus: Node = root.get_node_or_null("/root/EventBus")
	if event_bus == null:
		push_warning("EventBus không tồn tại khi subscribe AudioAPI")
		return

	# Fishing events
	if bus.has_method("subscribe"):
		event_bus.call("subscribe", "fishing_fish_biting", Callable(self, "_on_fishing_fish_biting"))
		event_bus.call("subscribe", "fishing_fish_caught", Callable(self, "_on_fishing_fish_caught"))
		event_bus.call("subscribe", "fishing_fish_escaped", Callable(self, "_on_fishing_fish_escaped"))
		event_bus.call("subscribe", "fishing_fight_update", Callable(self, "_on_fishing_fight_update"))

	# Cultivation events
	event_bus.call("subscribe", "cultivation_exp_gained", Callable(self, "_on_cultivation_exp_gained"))
	event_bus.call("subscribe", "cultivation_layer_upgraded", Callable(self, "_on_cultivation_layer_upgraded"))
	event_bus.call("subscribe", "cultivation_breakthrough_success", Callable(self, "_on_cultivation_breakthrough_success"))
	event_bus.call("subscribe", "cultivation_breakthrough_failed", Callable(self, "_on_cultivation_breakthrough_failed"))

	# Other events có thể thêm ở đây


## --- Callback xử lý sự kiện ---


func _on_fishing_fish_biting(payload: Dictionary) -> void:
	_play_sfx("bite")


func _on_fishing_fish_caught(payload: Dictionary) -> void:
	var qi: int = payload.get("qi_value", 0) as int
	var weight: int = payload.get("weight_g", 0) as int
	_play_sfx("catch", {"qi": qi, "weight": weight})


func _on_fishing_fish_escaped(payload: Dictionary) -> void:
	var reason: String = payload.get("reason", "unknown") as String
	_play_sfx("escape", {"reason": reason})


func _on_fishing_fight_update(payload: Dictionary) -> void:
	var tension: float = payload.get("line_tension", 0.0) as float
	if tension > 80.0:
		_play_sfx("high_tension")
	elif tension > 50.0:
		_play_sfx("medium_tension")


func _on_cultivation_exp_gained(payload: Dictionary) -> void:
	var amount: int = payload.get("amount_change", 0) as int
	if amount > 0:
		_play_sfx("level_up", {"amount": amount})


func _on_cultivation_layer_upgraded(payload: Dictionary) -> void:
	_play_sfx("layer_upgrade")


func _on_cultivation_breakthrough_success(payload: Dictionary) -> void:
	_play_sfx("breakthrough")


func _on_cultivation_breakthrough_failed(payload: Dictionary) -> void:
	_play_sfx("fail")


## --- Phát âm thanh ---


static func play(resource_path: String, vars: Dictionary = {}) -> AudioStreamPlayer:
	var player: AudioStreamPlayer
	var resource: AudioStream = preload(resource_path) as AudioStream

	if resource_path.begins_with("res://assets/audio/sfx/"):
		player = AudioStreamPlayer.new()
		get_tree().root.add_child(player)
		player.play()
	else:
		player = AudioStreamPlayer3D.new()
		get_tree().root.add_child(player)
		player.play()

	# Apply volumes
	var vol_music: float = AudioAPI._bus_volume[0] if AudioAPI != null else 1.0
	var vol_sfx: float = AudioAPI._bus_volume[1] if AudioAPI != null else 1.0

	if resource_path.begins_with("res://assets/audio/sfx/"):
		player.volume_db = -20.0 * log10(clampf(vol_sfx, 0.001, 1.0))
	else:
		player.volume_db = -20.0 * log10(clampf(vol_music, 0.001, 1.0))

	return player


static func set_music_volume(volume: float) -> void:
	_music_volume = clampf(volume, 0.0, 1.0)
	_bus_volume[0] = _music_volume
	if _music_player != null:
		_music_player.volume_db = -20.0 * log10(clampf(_music_volume, 0.001, 1.0))
	_save_settings()


static func set_sfx_volume(volume: float) -> void:
	_sfx_volume = clampf(volume, 0.0, 1.0)
	_bus_volume[1] = _sfx_volume
	if _sfx_player != null:
		_sfx_player.volume_db = -20.0 * log10(clampf(_sfx_volume, 0.001, 1.0))
	_save_settings()


static func get_music_volume() -> float:
	return _music_volume


static func get_sfx_volume() -> float:
	return _sfx_volume