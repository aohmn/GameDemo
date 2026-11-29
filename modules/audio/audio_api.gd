extends Node
## Quan ly am thanh: nhac nen va hieu ung tao bang PCM.

const CONFIG_PATH := "user://settings.cfg"
const SAMPLE_RATE := 22050
const MAX_SFX_PLAYERS := 8

var _music_volume: float = 1.0
var _sfx_volume: float = 1.0
var _music_player: AudioStreamPlayer
var _event_bus: Node
var _active_players: Array[AudioStreamPlayer] = []
var _tension_cooldown: float = 0.0

const EVENT_NAMES: Array[String] = [
	"fishing_fish_biting",
	"fishing_fish_caught",
	"fishing_fish_escaped",
	"fishing_fight_update",
	"cultivation_exp_gained",
	"cultivation_layer_upgraded",
	"cultivation_breakthrough_success",
    "cultivation_breakthrough_failed"
]

const SOUND_DATA: Dictionary = {
	"bite": [440.0, 0.18],
	"catch": [659.0, 0.42],
	"escape": [180.0, 0.35],
	"high_tension": [330.0, 0.24],
	"medium_tension": [260.0, 0.20],
	"level_up": [784.0, 0.45],
	"layer_upgrade": [587.0, 0.38],
	"breakthrough": [880.0, 0.65],
	"fail": [140.0, 0.48]
}


func _ready() -> void:
	_load_settings()
	_create_music_player()
	_connect_event_bus()


func _process(delta: float) -> void:
	_tension_cooldown = maxf(0.0, _tension_cooldown - delta)


func _exit_tree() -> void:
	if is_instance_valid(_event_bus):
		for event_name in EVENT_NAMES:
			_event_bus.unsubscribe(event_name, _event_callback(event_name))


func _event_callback(event_name: String) -> Callable:
	match event_name:
		"fishing_fish_biting":
			return Callable(self, "_on_fish_biting")
		"fishing_fish_caught":
			return Callable(self, "_on_fish_caught")
		"fishing_fish_escaped":
			return Callable(self, "_on_fish_escaped")
		"fishing_fight_update":
			return Callable(self, "_on_fight_update")
		"cultivation_exp_gained":
			return Callable(self, "_on_exp_gained")
		"cultivation_layer_upgraded":
			return Callable(self, "_on_layer_upgraded")
		"cultivation_breakthrough_success":
			return Callable(self, "_on_breakthrough")
		"cultivation_breakthrough_failed":
			return Callable(self, "_on_breakthrough_failed")
	return Callable()


func _connect_event_bus() -> void:
	_event_bus = get_node_or_null("/root/EventBus")
	if _event_bus == null or not _event_bus.has_method("subscribe"):
		push_warning("Audio: khong tim thay EventBus")
		return
	for event_name in EVENT_NAMES:
		_event_bus.subscribe(event_name, _event_callback(event_name))


func _create_music_player() -> void:
	_music_player = AudioStreamPlayer.new()
	_music_player.name = "BackgroundMusic"
	_music_player.stream = _make_tone(110.0, 4.0, 0.12)
	var stream := _music_player.stream as AudioStreamWAV
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = int(SAMPLE_RATE * 4.0)
	_music_player.volume_db = _volume_to_db(_music_volume)
	add_child(_music_player)
	_music_player.play()


func _make_tone(frequency: float, duration: float, amplitude: float) -> AudioStreamWAV:
	var sample_count: int = maxi(1, int(float(SAMPLE_RATE) * duration))
	var pcm := PackedByteArray()
	pcm.resize(sample_count * 2)

	for i in range(sample_count):
		var t: float = float(i) / float(SAMPLE_RATE)
		var fade_in: float = minf(1.0, t / 0.04)
		var fade_out: float = minf(1.0, (duration - t) / 0.06)
		var envelope: float = minf(fade_in, fade_out)
		var sample: float = sin(TAU * frequency * t) * amplitude * envelope
		pcm.encode_s16(i * 2, int(round(sample * 32767.0)))

	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = pcm
	return stream


func _volume_to_db(value: float) -> float:
	if value <= 0.001:
		return -80.0
	return linear_to_db(clampf(value, 0.0, 1.0))


func _play_sfx(sound_id: String) -> void:
	if not SOUND_DATA.has(sound_id):
		push_warning("Audio: khong co SFX: " + sound_id)
		return
	if _active_players.size() >= MAX_SFX_PLAYERS:
		return

	var info: Array = SOUND_DATA[sound_id]
	var player := AudioStreamPlayer.new()
	player.stream = _make_tone(float(info[0]), float(info[1]), 0.35)
	player.volume_db = _volume_to_db(_sfx_volume)
	player.finished.connect(_on_sfx_finished.bind(player))
	add_child(player)
	_active_players.append(player)
	player.play()


func _on_sfx_finished(player: AudioStreamPlayer) -> void:
	_active_players.erase(player)
	if is_instance_valid(player):
		player.queue_free()


func _on_fish_biting(_payload: Dictionary) -> void:
	_play_sfx("bite")


func _on_fish_caught(_payload: Dictionary) -> void:
	_play_sfx("catch")


func _on_fish_escaped(_payload: Dictionary) -> void:
	_play_sfx("escape")


func _on_fight_update(payload: Dictionary) -> void:
	if _tension_cooldown > 0.0:
		return
	var tension: float = float(payload.get("line_tension", 0.0))
	if tension > 80.0:
		_play_sfx("high_tension")
		_tension_cooldown = 0.8
	elif tension > 50.0:
		_play_sfx("medium_tension")
		_tension_cooldown = 1.2


func _on_exp_gained(payload: Dictionary) -> void:
	if int(payload.get("amount_change", 0)) > 0:
		_play_sfx("level_up")


func _on_layer_upgraded(_payload: Dictionary) -> void:
	_play_sfx("layer_upgrade")


func _on_breakthrough(_payload: Dictionary) -> void:
	_play_sfx("breakthrough")


func _on_breakthrough_failed(_payload: Dictionary) -> void:
	_play_sfx("fail")


func set_music_volume(value: float) -> void:
	_music_volume = clampf(value, 0.0, 1.0)
	if is_instance_valid(_music_player):
		_music_player.volume_db = _volume_to_db(_music_volume)
	_save_settings()


func set_sfx_volume(value: float) -> void:
	_sfx_volume = clampf(value, 0.0, 1.0)
	_save_settings()


func get_music_volume() -> float:
	return _music_volume


func get_sfx_volume() -> float:
	return _sfx_volume


func _load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(CONFIG_PATH) != OK:
		return
	_music_volume = clampf(float(cfg.get_value("audio", "music_volume", 1.0)), 0.0, 1.0)
	_sfx_volume = clampf(float(cfg.get_value("audio", "sfx_volume", 1.0)), 0.0, 1.0)


func _save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.load(CONFIG_PATH)
	cfg.set_value("audio", "music_volume", _music_volume)
	cfg.set_value("audio", "sfx_volume", _sfx_volume)
	var err: Error = cfg.save(CONFIG_PATH)
	if err != OK:
		push_warning("Audio: khong luu duoc cau hinh")
