extends Area3D

signal delivery_area_ready

@onready var titik_berhenti: Marker3D = $TitikBerhentiMotor
@onready var posisi_turun: Marker3D = $PosisiTurun
@onready var cutscene_cam: Camera3D = $CutsceneCamera
@onready var asap_mesin: GPUParticles3D = $AsapMesin
@onready var anim_player: AnimationPlayer = $AnimationPlayer

var sudah_diputar: bool = false
var _sedang_menunggu_turun: bool = false
var _cutscene_token: int = 0
var _camera_tween: Tween


func _ready() -> void:
	cutscene_cam.far = 26.0
	cutscene_cam.fov = 62.0
	cutscene_cam.current = false
	asap_mesin.emitting = false
	if not anim_player.has_animation("cutscene_mogok"):
		push_warning("Animasi cutscene_mogok belum terpasang; cutscene menggunakan durasi cadangan.")
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if sudah_diputar or not body.is_in_group("motor_vehicle"):
		return
	if MissionManager.prolog_progress < 5 or MissionManager.get_tujuan_aktif() != "Rumah Tua" or body.get("sedang_dikendarai") != true:
		return
	var motor: CharacterBody3D = body as CharacterBody3D
	if not is_instance_valid(motor):
		return
	sudah_diputar = true
	_jalankan_cutscene_mogok(motor)


func _jalankan_cutscene_mogok(motor: CharacterBody3D) -> void:
	_cutscene_token += 1
	var current_token: int = _cutscene_token
	motor.set("sedang_cutscene_jalan", true)
	motor.set("kecepatan_saat_ini", 0.0)
	if motor.has_method("stop_engine_audio"):
		motor.call("stop_engine_audio")
	var tween_motor: Tween = create_tween()
	tween_motor.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween_motor.tween_property(motor, "global_position", titik_berhenti.global_position, 1.4)
	cutscene_cam.current = true
	cutscene_cam.far = 48.0
	AudioManager.set_ambience("")
	AudioManager.play_sfx("mesin_mogok.wav")
	asap_mesin.global_position = titik_berhenti.global_position + Vector3(0.0, 0.3, 0.0)
	asap_mesin.emitting = true
	_run_camera_sequence()
	GameManager.tampilkan_subtitle("Brebet... brebet... Lah?! Kok mesinnya mati mendadak di depan gerbang ini?!", 2.6)
	get_tree().create_timer(2.4).timeout.connect(_cutscene_second_beat.bind(motor, current_token), CONNECT_ONE_SHOT)

	if anim_player.has_animation("cutscene_mogok"):
		anim_player.animation_finished.connect(_selesaikan_cutscene.bind(motor), CONNECT_ONE_SHOT)
		anim_player.play("cutscene_mogok")
	else:
		get_tree().create_timer(6.0).timeout.connect(_selesaikan_cutscene_tanpa_animasi.bind(motor), CONNECT_ONE_SHOT)


func _run_camera_sequence() -> void:
	if is_instance_valid(_camera_tween):
		_camera_tween.kill()
	var stop_position: Vector3 = titik_berhenti.global_position
	# Wide three-quarter angles keep the entire parked motorcycle and seated courier in frame.
	var shot_one: Vector3 = stop_position + Vector3(5.2, 3.0, 5.8)
	var shot_two: Vector3 = stop_position + Vector3(4.8, 1.75, -1.8)
	var shot_three: Vector3 = stop_position + Vector3(-4.8, 1.85, 2.1)
	var shot_four: Vector3 = stop_position + Vector3(-2.8, 3.7, 5.2)
	var target_one: Vector3 = stop_position + Vector3(0.0, 1.0, 0.0)
	var target_two: Vector3 = stop_position + Vector3(0.0, 1.05, -0.5)
	var target_three: Vector3 = stop_position + Vector3(0.0, 0.95, 0.1)
	var target_four: Vector3 = stop_position + Vector3(0.0, 0.9, -0.3)
	cutscene_cam.global_position = shot_one
	cutscene_cam.global_rotation = Basis.looking_at(target_one - shot_one, Vector3.UP).get_euler()
	_camera_tween = create_tween()
	_camera_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_camera_tween.tween_property(cutscene_cam, "global_position", shot_two, 1.45)
	_camera_tween.parallel().tween_property(cutscene_cam, "global_rotation", Basis.looking_at(target_two - shot_two, Vector3.UP).get_euler(), 1.45)
	_camera_tween.tween_property(cutscene_cam, "global_position", shot_three, 1.55)
	_camera_tween.parallel().tween_property(cutscene_cam, "global_rotation", Basis.looking_at(target_three - shot_three, Vector3.UP).get_euler(), 1.55)
	_camera_tween.tween_property(cutscene_cam, "global_position", shot_four, 1.55)
	_camera_tween.parallel().tween_property(cutscene_cam, "global_rotation", Basis.looking_at(target_four - shot_four, Vector3.UP).get_euler(), 1.55)


func _cutscene_second_beat(motor: CharacterBody3D, current_token: int) -> void:
	if not is_inside_tree() or current_token != _cutscene_token or not is_instance_valid(motor):
		return
	GameManager.tampilkan_subtitle("Lampu depan berkedip... lalu padam. Mesin benar-benar berhenti.", 2.2)
	AudioManager.play_sfx("jumpscare_stinger.ogg")


func _selesaikan_cutscene_tanpa_animasi(motor: CharacterBody3D) -> void:
	if not is_inside_tree():
		return
	_selesaikan(motor)


func _selesaikan_cutscene(animation_name: StringName, motor: CharacterBody3D) -> void:
	if not is_inside_tree():
		return
	if animation_name != &"cutscene_mogok":
		return
	_selesaikan(motor)


func _selesaikan(motor: CharacterBody3D) -> void:
	if not is_inside_tree() or not is_instance_valid(motor):
		return
	if is_instance_valid(_camera_tween):
		_camera_tween.kill()
	cutscene_cam.current = false
	asap_mesin.emitting = false
	motor.set("sedang_cutscene_jalan", false)
	motor.set("kecepatan_saat_ini", 0.0)
	if MissionManager.get_tujuan_aktif() != "Rumah Tua":
		AudioManager.set_ambience("malam_jangkrik.ogg")
		return
	motor.set_meta("motor_mogok", true)
	AudioManager.set_ambience("malam_jangkrik.ogg")
	if motor.has_method("turun_motor_di"):
		if _sedang_menunggu_turun:
			return
		_sedang_menunggu_turun = true
		var tween_turun: Tween = motor.call("turun_motor_di", posisi_turun.global_position) as Tween
		if tween_turun != null:
			tween_turun.finished.connect(_setelah_turun_motor.bind(motor), CONNECT_ONE_SHOT)
		else:
			_setelah_turun_motor(motor)
	elif motor.has_method("turun_motor"):
		motor.call("turun_motor")
		_setelah_turun_motor(motor)
	else:
		_setelah_turun_motor(motor)


func _setelah_turun_motor(motor: CharacterBody3D) -> void:
	if not is_inside_tree() or not is_instance_valid(motor) or MissionManager.get_tujuan_aktif() != "Rumah Tua":
		return
	if not MissionManager.buka_tujuan_paket():
		push_warning("Paket Rumah Tua belum dapat dibuka setelah cutscene motor mogok.")
		return
	delivery_area_ready.emit()
	GameManager.tampilkan_subtitle("Motor mogok di depan gerbang. Ambil paket merah dari rak, geser gerbang beton, buka pintu rumah, lalu antar paket ke meja ruang tamu.", 5.0)

