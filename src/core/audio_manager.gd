extends Node

signal mute_changed(channel: StringName, muted: bool)

const CHANNEL_BGM: StringName = &"bgm"
const CHANNEL_SFX: StringName = &"sfx"
const SFX_POOL_SIZE: int = 8

var _bgm_player: AudioStreamPlayer
var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_index: int = 0
var _muted: Dictionary = {
	CHANNEL_BGM: false,
	CHANNEL_SFX: false,
}
var _current_bgm_path: String = ""
var _bgm_tween: Tween


func _ready() -> void:
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.name = "BGMPlayer"
	add_child(_bgm_player)

	for i: int in SFX_POOL_SIZE:
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		player.name = "SFXPlayer%d" % i
		add_child(player)
		_sfx_pool.append(player)


func play_bgm(path: String, fade_sec: float = 0.4) -> void:
	if path.is_empty():
		return
	if path == _current_bgm_path and _bgm_player.playing:
		return
	var stream: AudioStream = _load_stream(path)
	if stream == null:
		return
	_current_bgm_path = path
	_apply_bgm_fade(stream, maxf(fade_sec, 0.0))


func play_sfx(path: String, volume_db: float = 0.0, pitch_jitter: float = 0.0) -> void:
	if bool(_muted.get(CHANNEL_SFX, false)):
		return
	if path.is_empty() or _sfx_pool.is_empty():
		return
	var stream: AudioStream = _load_stream(path)
	if stream == null:
		return
	var player: AudioStreamPlayer = _sfx_pool[_sfx_index]
	_sfx_index = (_sfx_index + 1) % _sfx_pool.size()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = 1.0 + randf_range(-absf(pitch_jitter), absf(pitch_jitter))
	player.play()


func set_muted(channel: StringName, muted: bool) -> void:
	_muted[channel] = muted
	if channel == CHANNEL_BGM:
		_bgm_player.volume_db = -80.0 if muted else 0.0
	elif channel == CHANNEL_SFX and muted:
		for player: AudioStreamPlayer in _sfx_pool:
			player.stop()
	mute_changed.emit(channel, muted)


func _apply_bgm_fade(new_stream: AudioStream, fade_sec: float) -> void:
	if _bgm_tween != null and _bgm_tween.is_valid():
		_bgm_tween.kill()
	var target_db: float = -80.0 if bool(_muted.get(CHANNEL_BGM, false)) else 0.0
	if fade_sec <= 0.0 or not _bgm_player.playing:
		_bgm_player.stream = new_stream
		_bgm_player.volume_db = target_db
		_bgm_player.play()
		return
	_bgm_tween = create_tween()
	_bgm_tween.tween_property(_bgm_player, "volume_db", -80.0, fade_sec * 0.5)
	_bgm_tween.tween_callback(func() -> void:
		_bgm_player.stream = new_stream
		_bgm_player.play()
	)
	_bgm_tween.tween_property(_bgm_player, "volume_db", target_db, fade_sec * 0.5)


func _load_stream(path: String) -> AudioStream:
	if not ResourceLoader.exists(path):
		return null
	var res: Resource = load(path)
	if res is AudioStream:
		return res as AudioStream
	return null
