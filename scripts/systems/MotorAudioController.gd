extends Node

const ENGINE_LOOP: String = "mesin_motor_loop.ogg"

var _engine_player: AudioStreamPlayer


func _ready() -> void:
	_engine_player = AudioStreamPlayer.new()
	_engine_player.name = "EngineLoopPlayer"
	add_child(_engine_player)


func start_engine() -> void:
	if not is_instance_valid(_engine_player) or _engine_player.playing:
		return
	var audio_path: String = "res://assets/audio/ambience/%s" % ENGINE_LOOP
	var engine_stream: AudioStream
	if ResourceLoader.exists(audio_path):
		engine_stream = load(audio_path) as AudioStream
	if engine_stream == null:
		engine_stream = AudioManager.get_audio_fallback("ambience", ENGINE_LOOP)
	if engine_stream == null:
		return
	_engine_player.stream = engine_stream
	_engine_player.volume_db = -5.0
	_engine_player.pitch_scale = 0.85
	_engine_player.play()


func update_engine_speed(speed_ratio: float) -> void:
	if is_instance_valid(_engine_player) and _engine_player.playing:
		_engine_player.pitch_scale = lerpf(0.85, 1.45, clampf(speed_ratio, 0.0, 1.0))


func stop_engine() -> void:
	if is_instance_valid(_engine_player):
		_engine_player.stop()
		_engine_player.stream = null
		_engine_player.pitch_scale = 1.0
