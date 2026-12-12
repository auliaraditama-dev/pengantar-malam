extends Node

signal subtitle_requested(text: String, duration: float)
signal chat_received(sender: String, message: String)
signal level_change_requested(scene_path: String)
signal jumpscare_flash_requested(duration: float)
signal phone_crack_requested(is_cracked: bool)
signal phone_open_changed(is_open: bool)
signal phone_flash_requested
signal phone_flash_cooldown_started(seconds: float)
signal game_reset
signal interaction_prompt_requested(text: String)
signal ending_requested

var hp_retak: bool = false
var phone_is_open: bool = false

var _subtitle_token: int = 0
var _cooldown_flash: float = 0.0
var _ending_started: bool = false
var _phone_flash_hint_cooldown: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	_phone_flash_hint_cooldown = maxf(0.0, _phone_flash_hint_cooldown - delta)
	if get_tree().paused:
		return
	if _cooldown_flash > 0.0:
		_cooldown_flash = maxf(0.0, _cooldown_flash - delta)


func reset_semua_progres() -> void:
	MissionManager.reset_progress()
	hp_retak = false
	phone_is_open = false
	_cooldown_flash = 0.0
	_ending_started = false
	_phone_flash_hint_cooldown = 0.0
	_subtitle_token += 1
	AudioManager.stop_all()
	phone_open_changed.emit(false)
	phone_crack_requested.emit(false)
	interaction_prompt_requested.emit("")
	game_reset.emit()
	tampilkan_subtitle("", 0.0)


func tampilkan_subtitle(text: String, duration: float = 3.5) -> void:
	_subtitle_token += 1
	var token := _subtitle_token
	subtitle_requested.emit(text, duration)
	if text.is_empty() or duration <= 0.0:
		return
	get_tree().create_timer(duration).timeout.connect(_clear_subtitle_if_current.bind(token), CONNECT_ONE_SHOT)


func _clear_subtitle_if_current(token: int) -> void:
	if token == _subtitle_token:
		subtitle_requested.emit("", 0.0)


func kirim_chat_hp(sender: String, message: String) -> void:
	chat_received.emit(sender, message)


func minta_ganti_level(scene_path: String) -> void:
	interaction_prompt_requested.emit("")
	level_change_requested.emit(scene_path)


func picu_jumpscare_layar(duration: float = 0.35) -> void:
	jumpscare_flash_requested.emit(duration)


func retakkan_layar_hp(is_cracked: bool = true) -> void:
	hp_retak = is_cracked
	phone_crack_requested.emit(is_cracked)


func set_hp_retak(is_cracked: bool) -> void:
	retakkan_layar_hp(is_cracked)


func set_phone_open(is_open: bool) -> void:
	if is_open and MissionManager.motor_sedang_dikendarai():
		return
	if phone_is_open == is_open:
		return
	phone_is_open = is_open
	phone_open_changed.emit(is_open)


func toggle_phone() -> void:
	set_phone_open(not phone_is_open)


func request_phone_flash() -> void:
	if not phone_is_open:
		if not MissionManager.motor_sedang_dikendarai() and _phone_flash_hint_cooldown <= 0.0:
			_phone_flash_hint_cooldown = 2.0
			tampilkan_subtitle("Buka HP terlebih dahulu [Klik Kanan / Tab] untuk memakai Flash.", 2.5)
		return
	if MissionManager.motor_sedang_dikendarai():
		return
	if _cooldown_flash > 0.0:
		tampilkan_subtitle("Flash HP mengisi ulang (%.1f dtk)..." % _cooldown_flash, 1.2)
		return
	_cooldown_flash = 3.0
	phone_flash_cooldown_started.emit(_cooldown_flash)
	phone_flash_requested.emit()


func get_flash_cooldown_remaining() -> float:
	return maxf(0.0, _cooldown_flash)


func akhiri_permainan() -> void:
	if _ending_started:
		return
	_ending_started = true
	phone_is_open = false
	phone_open_changed.emit(false)
	ending_requested.emit()
