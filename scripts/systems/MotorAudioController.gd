extends Node

const ENGINE_LOOP: String = "mesin_motor_loop.ogg"

var _engine_player: AudioStreamPlayer
var _engine_requested: bool = false


func _ready() -> void:
	_engine_player = AudioStreamPlayer.new()
	_engine_player.name = "EngineLoopPlayer"
	_engine_player.finished.connect(_on_engine_finished)
	add_child(_engine_player)


func _process(_delta: float) -> void:
	# Recovery guard: engine audio must not silently die while the rider is mounted.
	if _engine_requested and is_instance_valid(_engine_player):
		if _engine_player.stream != null and not _engine_player.playing:
			_engine_player.play()


func start_engine() -> void:
	_engine_requested = true
	if not is_instance_valid(_engine_player):
		return
	if _engine_player.stream == null:
		var audio_path: String = "res://assets/audio/ambience/%s" % ENGINE_LOOP
		var engine_stream: AudioStream
		if ResourceLoader.exists(audio_path):
			engine_stream = load(audio_path) as AudioStream
		if engine_stream == null:
			engine_stream = AudioManager.get_audio_fallback("ambience", ENGINE_LOOP)
		if engine_stream == null:
			_engine_requested = false
			return
		if engine_stream is AudioStreamOggVorbis:
			(engine_stream as AudioStreamOggVorbis).loop = true
		elif engine_stream is AudioStreamWAV:
			(engine_stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
			(engine_stream as AudioStreamWAV).loop_begin = 0
			(engine_stream as AudioStreamWAV).loop_end = int((engine_stream as AudioStreamWAV).data.size() / 2)
		_engine_player.stream = engine_stream
	_engine_player.volume_db = -5.0
	_engine_player.pitch_scale = 0.85
	if not _engine_player.playing:
		_engine_player.play()


func update_engine_speed(speed_ratio: float) -> void:
	if not _engine_requested:
		return
	if is_instance_valid(_engine_player):
		_engine_player.pitch_scale = lerpf(0.85, 1.45, clampf(speed_ratio, 0.0, 1.0))
		if _engine_player.stream != null and not _engine_player.playing:
			_engine_player.play()


func stop_engine() -> void:
	_engine_requested = false
	if is_instance_valid(_engine_player):
		_engine_player.stop()
		_engine_player.stream = null
		_engine_player.pitch_scale = 1.0


func _on_engine_finished() -> void:
	if _engine_requested and is_instance_valid(_engine_player) and _engine_player.stream != null:
		_engine_player.play()
