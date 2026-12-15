extends Node

var _ambience_player: AudioStreamPlayer
var _ambience_file_name: String = ""
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_priorities: Array[int] = []
var _sfx_start_order: Array[int] = []
var _sfx_order_counter: int = 0
var _fallback_stream_cache: Dictionary = {}


func _process(_delta: float) -> void:
	# Keep the selected world ambience alive if a decoder or stream ends unexpectedly.
	if not _ambience_file_name.is_empty() and is_instance_valid(_ambience_player):
		if _ambience_player.stream != null and not _ambience_player.playing:
			_ambience_player.play()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not GameManager.game_reset.is_connected(stop_all):
		GameManager.game_reset.connect(stop_all)
	_ambience_player = AudioStreamPlayer.new()
	_ambience_player.name = "AmbiencePlayer"
	_ambience_player.finished.connect(_on_ambience_finished)
	add_child(_ambience_player)
	for index in range(8):
		var player := AudioStreamPlayer.new()
		player.name = "SFXPlayer_%02d" % index
		player.finished.connect(_on_sfx_finished.bind(index))
		add_child(player)
		_sfx_players.append(player)
		_sfx_priorities.append(0)
		_sfx_start_order.append(0)


func _exit_tree() -> void:
	if is_instance_valid(GameManager) and GameManager.game_reset.is_connected(stop_all):
		GameManager.game_reset.disconnect(stop_all)
	stop_all()
	_fallback_stream_cache.clear()


func play_sfx(file_name: String) -> void:
	var key: String = file_name.get_file()
	var audio_path := "res://assets/audio/sfx/%s" % key
	var stream: AudioStream
	if ResourceLoader.exists(audio_path):
		stream = load(audio_path) as AudioStream
	if stream == null:
		stream = _get_fallback_stream("sfx", key)
	if stream == null:
		return
	var priority: int = _get_sfx_priority(key)
	var chosen_index: int = -1
	for index in range(_sfx_players.size()):
		if not _sfx_players[index].playing:
			chosen_index = index
			break
	if chosen_index < 0:
		var lowest_priority: int = 2147483647
		var oldest_order: int = 2147483647
		for index in range(_sfx_players.size()):
			if _sfx_priorities[index] < lowest_priority or (_sfx_priorities[index] == lowest_priority and _sfx_start_order[index] < oldest_order):
				lowest_priority = _sfx_priorities[index]
				oldest_order = _sfx_start_order[index]
				chosen_index = index
		if priority < lowest_priority:
			return
	var player: AudioStreamPlayer = _sfx_players[chosen_index]
	player.stop()
	player.stream = stream
	player.volume_db = -4.0 if stream is AudioStreamWAV and key not in ["scan_beep.wav", "flash_kamera.wav"] else 0.0
	_sfx_order_counter += 1
	_sfx_priorities[chosen_index] = priority
	_sfx_start_order[chosen_index] = _sfx_order_counter
	player.play()


func set_ambience(file_name: String) -> void:
	if _ambience_player == null:
		return
	var requested_file: String = file_name.strip_edges()
	if requested_file == _ambience_file_name and _ambience_player.playing:
		return
	_ambience_player.stop()
	_ambience_player.stream = null
	_ambience_file_name = ""
	_ambience_player.pitch_scale = 1.0
	if requested_file.is_empty():
		return
	var audio_path := "res://assets/audio/ambience/%s" % requested_file
	var next_stream: AudioStream
	if ResourceLoader.exists(audio_path):
		next_stream = load(audio_path) as AudioStream
	if next_stream == null:
		next_stream = _get_fallback_stream("ambience", requested_file)
	if next_stream == null:
		return
	if next_stream is AudioStreamOggVorbis:
		(next_stream as AudioStreamOggVorbis).loop = true
	elif next_stream is AudioStreamWAV and requested_file.get_base_dir().ends_with("ambience"):
		(next_stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
		(next_stream as AudioStreamWAV).loop_begin = 0
		(next_stream as AudioStreamWAV).loop_end = int((next_stream as AudioStreamWAV).data.size() / 2)
	_ambience_player.stream = next_stream
	_ambience_player.volume_db = -26.0 if "radio" in requested_file.to_lower() else (-20.0 if next_stream is AudioStreamWAV else 0.0)
	_ambience_file_name = requested_file
	_ambience_player.play()


func set_ambience_pitch_scale(pitch_scale: float) -> void:
	if _ambience_player != null:
		_ambience_player.pitch_scale = clampf(pitch_scale, 0.5, 2.0)


func get_audio_fallback(kind: String, file_name: String) -> AudioStream:
	return _get_fallback_stream(kind, file_name)


func stop_all() -> void:
	if is_instance_valid(_ambience_player):
		_ambience_player.stop()
		_ambience_player.stream = null
	_ambience_file_name = ""
	for index in range(_sfx_players.size()):
		var player: AudioStreamPlayer = _sfx_players[index]
		if is_instance_valid(player):
			player.stop()
			player.stream = null
		if index < _sfx_priorities.size():
			_sfx_priorities[index] = 0


func _on_ambience_finished() -> void:
	if _ambience_file_name.is_empty() or not is_instance_valid(_ambience_player):
		return
	if _ambience_player.stream != null and not _ambience_player.playing:
		_ambience_player.play()


func _on_sfx_finished(index: int) -> void:
	if index >= 0 and index < _sfx_priorities.size():
		_sfx_priorities[index] = 0


func _get_sfx_priority(file_name: String) -> int:
	var key: String = file_name.to_lower()
	if "jumpscare" in key or "dobrak" in key:
		return 3
	if "flash" in key or "ketuk" in key:
		return 2
	return 1


func _get_fallback_stream(kind: String, file_name: String) -> AudioStream:
	var cache_key: String = "%s:%s" % [kind, file_name.to_lower()]
	if _fallback_stream_cache.has(cache_key):
		return _fallback_stream_cache[cache_key] as AudioStream
	var stream: AudioStreamWAV = _build_procedural_audio(kind, file_name)
	if stream != null:
		_fallback_stream_cache[cache_key] = stream
	return stream


func _build_procedural_audio(kind: String, file_name: String) -> AudioStreamWAV:
	const SAMPLE_RATE: int = 22050
	var is_ambience: bool = kind == "ambience"
	var seconds: float = 3.6 if is_ambience else 0.75
	var lower_name: String = file_name.to_lower()
	if "jumpscare" in lower_name:
		seconds = 1.15
	var frame_count: int = int(SAMPLE_RATE * seconds)
	var pcm := PackedByteArray()
	pcm.resize(frame_count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(lower_name)
	for frame in range(frame_count):
		var time: float = float(frame) / SAMPLE_RATE
		var envelope: float = 1.0
		if not is_ambience:
			envelope = minf(1.0, time * 90.0) * pow(maxf(0.0, 1.0 - time / seconds), 1.5)
		var sample: float = 0.0
		if is_ambience and "motor" in lower_name:
			var motor_frequency: float = 50.0 + 2.2 * sin(TAU * 3.0 * time)
			sample = (sin(TAU * motor_frequency * time) * 0.42 + sin(TAU * motor_frequency * 2.0 * time) * 0.12 + sin(TAU * 0.8333333 * time) * 0.15) * 0.23
		elif is_ambience and "radio" in lower_name:
			sample = sin(TAU * 135.0 * time) * 0.13 + sin(TAU * 220.0 * time) * 0.06
		elif is_ambience:
			var chirp_phase: float = fposmod(time, 0.72)
			var chirp_envelope: float = exp(-maxf(0.0, chirp_phase - 0.04) * 9.0) if chirp_phase > 0.04 else chirp_phase / 0.04
			sample = sin(TAU * 1700.0 * time) * chirp_envelope * 0.12
			sample += sin(TAU * 70.0 * time) * 0.018
		elif "scan" in lower_name or "notif" in lower_name:
			sample = sin(TAU * (660.0 + 420.0 * time / seconds) * time) * 0.42
		elif "flash" in lower_name:
			sample = (rng.randf_range(-1.0, 1.0) * exp(-time * 28.0) * 0.52) + sin(TAU * 90.0 * time) * exp(-time * 18.0) * 0.15
		elif "dobrak" in lower_name or "ketuk" in lower_name:
			var pulse: float = 0.0
			for pulse_time: float in [0.0, 0.18, 0.36]:
				pulse = maxf(pulse, exp(-absf(time - pulse_time) * 45.0))
			sample = pulse * (sin(TAU * 72.0 * time) * 0.46 + rng.randf_range(-0.3, 0.3) * 0.32)
		elif "jumpscare" in lower_name:
			var sweep: float = 220.0 + 480.0 * (1.0 - time / seconds)
			sample = sin(TAU * sweep * time) * 0.42 + rng.randf_range(-1.0, 1.0) * 0.28
		else:
			sample = sin(TAU * 185.0 * time) * 0.23 + rng.randf_range(-1.0, 1.0) * 0.08
		sample = clampf(sample * envelope, -0.85, 0.85)
		pcm.encode_s16(frame * 2, int(round(sample * 32767.0)))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = pcm
	if is_ambience:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = frame_count
	return wav
