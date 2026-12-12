extends CharacterBody3D

const CHARACTER_FACTORY: Script = preload("res://scripts/systems/HumanoidVisualFactory.gd")
const FIRST_PERSON_VIEW_SCRIPT: Script = preload("res://scripts/player/MotorFirstPersonView.gd")

signal dismount_finished

const POSISI_KEPALA_DEFAULT := Vector3(0.0, 1.8, -0.36)

@export_group("Performa Motor")
@export var kecepatan_maks: float = 8.5
@export var kecepatan_mundur_maks: float = 3.5
@export var akselerasi: float = 5.5
@export var pengereman: float = 11.0
@export var gesekan_aspal: float = 3.2
@export var jarak_pandang_kamera: float = 26.0

@export_group("Kontrol Stang & Mouse")
@export var sensitivitas_stang_mouse: float = 0.0032
@export var sensitivitas_kepala_y: float = 0.0025
@export var sudut_stang_maks: float = 0.55
@export var kecepatan_belok_motor: float = 2.3
@export var auto_lurus_stang: float = 1.6

var sedang_dikendarai: bool = false
var sedang_cutscene_jalan: bool = false
var sedang_transisi: bool = false
var kecepatan_saat_ini: float = 0.0
var sudut_stang: float = 0.0
var pitch_kepala: float = -0.22
var pemain_ref: CharacterBody3D

var _waktu_getar: float = 0.0
var _suspensi_offset: float = 0.0
var _suspensi_kecepatan: float = 0.0
var _player_process_mode_before_mount: Node.ProcessMode = Node.PROCESS_MODE_INHERIT
var _mount_interaction_lock: float = 0.0
var _transition_serial: int = 0
var _skip_mouse_frames: int = 0
var _gate_warning_active: bool = false
var _rider_visual: Node3D
var _rider_head: Node3D
var _player_camera: Camera3D
var _player_interaction_ray: Node
var _player_ray_was_enabled: bool = true
var _last_safe_transform: Transform3D
var _reset_cooldown: float = 0.0
var _first_person_view: Node3D

@onready var head_pivot: Node3D = $HeadPivot
@onready var motor_cam: Camera3D = $HeadPivot/MotorCamera
@onready var visual_motor: Node3D = $VisualMotor
@onready var stang_pivot: Node3D = $VisualMotor/StangPivot
@onready var posisi_turun: Marker3D = $PosisiTurun
@onready var lampu_depan: SpotLight3D = $VisualMotor/StangPivot/LampuDepan
@onready var roda_depan: MeshInstance3D = $VisualMotor/StangPivot/RodaDepan
@onready var roda_belakang: MeshInstance3D = $VisualMotor/RodaBelakang
@onready var _motor_audio: Node = $MotorAudio
@onready var _cargo_visuals: Node = $VisualMotor/SlotPaket


func _ready() -> void:
	collision_layer = 1
	collision_mask = 1
	floor_snap_length = 0.2
	add_to_group("motor_vehicle")
	motor_cam.far = jarak_pandang_kamera
	motor_cam.fov = 72.0
	motor_cam.current = false
	motor_cam.set_cull_mask_value(2, true)
	_first_person_view = Node3D.new()
	_first_person_view.set_script(FIRST_PERSON_VIEW_SCRIPT)
	motor_cam.add_child(_first_person_view)
	_first_person_view.call("set_riding_visible", false)
	head_pivot.position = POSISI_KEPALA_DEFAULT
	head_pivot.rotation = Vector3(pitch_kepala, 0.0, 0.0)
	lampu_depan.light_energy = 3.5
	lampu_depan.spot_range = 22.0
	_last_safe_transform = global_transform
	_sync_cargo_display()
	_rider_visual = CHARACTER_FACTORY.create_rider(visual_motor, 3)
	_rider_head = _rider_visual.call("get_head_pivot") as Node3D
	_rider_visual.visible = false
	_resolve_player()


func _resolve_player() -> CharacterBody3D:
	if is_instance_valid(pemain_ref):
		return pemain_ref
	pemain_ref = get_tree().get_first_node_in_group("player") as CharacterBody3D
	_cache_player_references()
	return pemain_ref


func _cache_player_references() -> void:
	if not is_instance_valid(pemain_ref):
		return
	if pemain_ref.has_method("get_camera_reference"):
		_player_camera = pemain_ref.call("get_camera_reference") as Camera3D
	if pemain_ref.has_method("get_interaction_ray_reference"):
		_player_interaction_ray = pemain_ref.call("get_interaction_ray_reference") as Node


func get_interaction_prompt() -> String:
	if sedang_dikendarai or sedang_transisi:
		return ""
	if MissionManager.sedang_bawa_paket:
		if not MissionManager.paket_dari_gudang_di_tangan:
			return "[E] Kembalikan Paket ke Jok"
		return "[E] Muat Paket ke Motor"
	if _boleh_ambil_paket_tujuan():
		return "[E] Ambil Paket: %s" % MissionManager.get_tujuan_aktif()
	if has_meta("motor_mogok"):
		return "Motor mogok total — ambil paket merah dari jok"
	if MissionManager.prolog_mode:
		match MissionManager.prolog_progress:
			0:
				if MissionManager.paket_di_motor.size() >= MissionManager.total_paket_gudang and MissionManager.jumpscare_gudang_selesai and not MissionManager.gudang_sudah_digembok:
					return "Kunci pintu gudang dahulu"
				return "Selesaikan pengumpulan paket di gudang"
			1:
				if not MissionManager.gudang_sudah_digembok:
					return "Kunci pintu gudang dahulu"
				return "[E] Naik Motor Honda"
			2:
				return "Antarkan paket Bu Ratna dahulu"
			3:
				return "[E] Naik Motor menuju Pos Ronda"
			4:
				return "Periksa papan pos dan atapnya"
			5:
				return "[E] Naik Motor menuju Rumah Tua"
			_:
				return "Motor mogok total"
	if MissionManager.siap_keluar_gudang:
		return "[E] Naik Motor Honda"
	return "Muat semua paket dahulu (%d/3)" % MissionManager.paket_terscan


func get_camera_reference() -> Camera3D:
	return motor_cam


func _boleh_ambil_paket_tujuan() -> bool:
	if not MissionManager.paket_tujuan_siap or MissionManager.paket_terscan <= 0:
		return false
	var tujuan: String = MissionManager.get_tujuan_aktif()
	if tujuan == "Bu Ratna":
		var jarak_ke_rumah: float = Vector2(global_position.x, global_position.z).distance_to(Vector2(-25.0, -180.0))
		return MissionManager.prolog_progress >= 2 and MissionManager.prolog_progress <= 3 and jarak_ke_rumah <= 28.0
	if tujuan == "Rumah Tua":
		return MissionManager.prolog_progress >= 6 and has_meta("motor_mogok")
	return false


func interact() -> void:
	if sedang_dikendarai or sedang_transisi or _mount_interaction_lock > 0.0:
		return
	if MissionManager.sedang_bawa_paket:
		_taruhkan_paket_ke_motor()
		return
	if _boleh_ambil_paket_tujuan():
		if MissionManager.ambil_paket_untuk_tujuan(MissionManager.get_tujuan_aktif()):
			_sync_cargo_display()
			AudioManager.play_sfx("scan_beep.wav")
			GameManager.tampilkan_subtitle("Paket atas nama %s sudah di tangan. Antar ke pintunya." % MissionManager.nama_paket_di_tangan, 4.0)
		return
	if has_meta("motor_mogok"):
		GameManager.tampilkan_subtitle("Motornya mogok total, nggak bisa dinyalakan.", 2.5)
		return
	if not _boleh_dinaiki():
		GameManager.tampilkan_subtitle(_pesan_tidak_bisa_naik(), 3.0)
		return
	var player: CharacterBody3D = _resolve_player()
	if is_instance_valid(player):
		naik_motor(player)


func _boleh_dinaiki() -> bool:
	if not MissionManager.prolog_mode:
		return MissionManager.siap_keluar_gudang
	return MissionManager.prolog_progress in [1, 3, 5] and MissionManager.paket_terscan > 0 and (MissionManager.prolog_progress != 1 or MissionManager.gudang_sudah_digembok)


func _pesan_tidak_bisa_naik() -> String:
	match MissionManager.prolog_progress:
		0:
			if MissionManager.paket_di_motor.size() >= MissionManager.total_paket_gudang and MissionManager.jumpscare_gudang_selesai and not MissionManager.gudang_sudah_digembok:
				return "Gembok pintu gudang dahulu atas instruksi Bang Dimas."
			return "Ambil dan taruh semua paket ke motor, lalu selesaikan kejadian gudang."
		1:
			return "Gembok pintu gudang dahulu atas instruksi Bang Dimas."
		2:
			return "Antarkan paket Bu Ratna sebelum melanjutkan perjalanan."
		4:
			return "Periksa rumah kosong di samping pos, lalu sorot atapnya dengan HP."
		_:
			return "Motor belum siap digunakan."


func _taruhkan_paket_ke_motor() -> void:
	if not MissionManager.paket_dari_gudang_di_tangan:
		if MissionManager.kembalikan_paket_ke_motor():
			_sync_cargo_display()
			GameManager.tampilkan_subtitle("Paket dikembalikan ke jok motor. Ambil lagi saat siap mengantar.", 3.0)
		return
	var kapasitas: int = mini(MissionManager.total_paket_gudang, int(_cargo_visuals.call("get_capacity")))
	if MissionManager.paket_terscan >= kapasitas:
		GameManager.tampilkan_subtitle("Semua slot paket sudah terisi.", 2.5)
		return
	if not MissionManager.muat_paket_gudang_ke_motor():
		return
	MissionManager.siap_keluar_gudang = MissionManager.paket_terscan >= MissionManager.total_paket_gudang
	AudioManager.play_sfx("scan_beep.wav")
	_sync_cargo_display()
	if MissionManager.paket_terscan < MissionManager.total_paket_gudang:
		GameManager.tampilkan_subtitle("Paket ditaruh (%d/3). Ambil sisa paket di dalam gudang." % MissionManager.paket_terscan, 3.0)
	else:
		_coba_buka_rute_prolog()
		if MissionManager.prolog_mode and MissionManager.prolog_progress < 1:
			if MissionManager.jumpscare_gudang_selesai and not MissionManager.gudang_sudah_digembok:
				GameManager.tampilkan_subtitle("Paket lengkap. Kembali ke pintu gudang dan tekan E pada kait gembok, sesuai pesan Bang Dimas.", 5.0)
			else:
				GameManager.tampilkan_subtitle("Semua paket lengkap (3/3). Selesaikan kejadian gudang sebelum berangkat.", 4.0)
		else:
			GameManager.tampilkan_subtitle("Semua paket sudah di motor. Tekan E untuk naik.", 3.5)


func _coba_buka_rute_prolog() -> void:
	if MissionManager.prolog_mode and MissionManager.paket_terscan >= MissionManager.total_paket_gudang and MissionManager.jumpscare_gudang_selesai and MissionManager.gudang_sudah_digembok and MissionManager.prolog_progress < 1:
		MissionManager.complete_stage(1)


func _sync_cargo_display() -> void:
	if is_instance_valid(_cargo_visuals):
		_cargo_visuals.call("sync_from_mission")

func naik_motor(player: CharacterBody3D) -> void:
	if has_meta("motor_mogok"):
		GameManager.tampilkan_subtitle("Motornya mogok total, nggak bisa dinyalakan.", 2.5)
		return
	if not _boleh_dinaiki():
		GameManager.tampilkan_subtitle(_pesan_tidak_bisa_naik(), 3.0)
		return
	if not is_instance_valid(player):
		return
	pemain_ref = player
	_cache_player_references()
	if not is_instance_valid(_player_camera):
		GameManager.tampilkan_subtitle("Kamera pemain tidak ditemukan; motor tidak bisa dinaiki.", 3.0)
		return

	GameManager.set_phone_open(false)
	GameManager.interaction_prompt_requested.emit("")
	_player_process_mode_before_mount = pemain_ref.process_mode
	if not is_instance_valid(_player_interaction_ray):
		_cache_player_references()
	_player_ray_was_enabled = is_instance_valid(_player_interaction_ray) and _player_interaction_ray.is_physics_processing()
	if is_instance_valid(_player_interaction_ray):
		_player_interaction_ray.call("_clear_prompt")
		_player_interaction_ray.set_physics_process(false)
	sedang_dikendarai = true
	sedang_transisi = true
	sedang_cutscene_jalan = false
	sudut_stang = 0.0
	pitch_kepala = -0.22
	_mount_interaction_lock = 0.45
	_skip_mouse_frames = 3
	_transition_serial += 1
	var serial: int = _transition_serial
	pemain_ref.visible = false
	if is_instance_valid(_rider_visual):
		_rider_visual.visible = true
		_rider_visual.call("play_action", "mount", 0.65)
	pemain_ref.set_physics_process(false)
	pemain_ref.set_process_unhandled_input(false)
	pemain_ref.process_mode = Node.PROCESS_MODE_DISABLED
	_player_camera.current = false
	var start_transform: Transform3D = _player_camera.global_transform
	head_pivot.global_transform = start_transform
	motor_cam.current = true
	motor_cam.fov = 72.0
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if is_instance_valid(_motor_audio):
		_motor_audio.call("start_engine")
	var tween_naik: Tween = create_tween().set_parallel(true)
	tween_naik.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween_naik.tween_property(head_pivot, "global_position", to_global(POSISI_KEPALA_DEFAULT), 0.4)
	tween_naik.tween_property(head_pivot, "global_rotation", Vector3(pitch_kepala, global_rotation.y, 0.0), 0.4)
	tween_naik.finished.connect(_selesaikan_naik_motor.bind(serial), CONNECT_ONE_SHOT)
	GameManager.tampilkan_subtitle("[W] Gas | [S] Rem/mundur | [Geser Mouse] Belok | [E] Parkir & turun", 4.5)


func _selesaikan_naik_motor(serial: int) -> void:
	if not is_inside_tree() or serial != _transition_serial:
		return
	head_pivot.position = POSISI_KEPALA_DEFAULT
	sedang_transisi = false
	if is_instance_valid(_first_person_view):
		_first_person_view.call("set_riding_visible", true)


func turun_motor() -> Tween:
	var posisi: Vector3 = posisi_turun.global_position if is_instance_valid(posisi_turun) else global_position + global_basis * Vector3(-1.1, 0.0, 0.0)
	return turun_motor_di(posisi)


func turun_motor_di(posisi: Vector3) -> Tween:
	if not sedang_dikendarai or sedang_transisi:
		return null
	sedang_transisi = true
	if is_instance_valid(_first_person_view):
		_first_person_view.call("set_riding_visible", false)
	kecepatan_saat_ini = 0.0
	sudut_stang = 0.0
	velocity = Vector3.ZERO
	_mount_interaction_lock = 0.55
	_transition_serial += 1
	var serial: int = _transition_serial
	var target_yaw: float = global_rotation.y + PI * 0.5
	var target_eye: Vector3 = posisi + Vector3(0.0, 1.8, 0.0)
	if is_instance_valid(_rider_visual):
		_rider_visual.call("play_action", "dismount", 0.6)
	var tween_turun: Tween = create_tween().set_parallel(true)
	tween_turun.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween_turun.tween_property(head_pivot, "global_position", target_eye, 0.45)
	tween_turun.tween_property(head_pivot, "global_rotation", Vector3(-0.1, target_yaw, 0.0), 0.45)
	tween_turun.finished.connect(_selesaikan_turun_motor.bind(serial, posisi, target_yaw), CONNECT_ONE_SHOT)
	return tween_turun


func _selesaikan_turun_motor(serial: int, posisi: Vector3, target_yaw: float) -> void:
	if not is_inside_tree() or serial != _transition_serial:
		return
	sedang_dikendarai = false
	sedang_transisi = false
	sedang_cutscene_jalan = false
	kecepatan_saat_ini = 0.0
	velocity = Vector3.ZERO
	motor_cam.current = false
	visual_motor.position.y = 0.0
	visual_motor.rotation = Vector3.ZERO
	head_pivot.position = POSISI_KEPALA_DEFAULT
	head_pivot.rotation = Vector3(-0.1, 0.0, 0.0)
	if is_instance_valid(_rider_visual):
		_rider_visual.visible = false
	if is_instance_valid(_first_person_view):
		_first_person_view.call("set_riding_visible", false)
	if is_instance_valid(pemain_ref):
		pemain_ref.global_position = posisi
		pemain_ref.global_rotation = Vector3(0.0, target_yaw, 0.0)
		pemain_ref.visible = true
		pemain_ref.process_mode = _player_process_mode_before_mount
		pemain_ref.set_physics_process(true)
		pemain_ref.set_process_unhandled_input(true)
		if is_instance_valid(_player_interaction_ray):
			_player_interaction_ray.call("_clear_prompt")
			_player_interaction_ray.set_physics_process(_player_ray_was_enabled)
		var player_head: Node3D = pemain_ref.call("get_head_reference") as Node3D if pemain_ref.has_method("get_head_reference") else null
		if is_instance_valid(player_head):
			player_head.rotation = Vector3(-0.1, 0.0, 0.0)
		_cache_player_references()
		if is_instance_valid(_player_camera):
			_player_camera.current = true
			_player_camera.far = jarak_pandang_kamera
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	GameManager.interaction_prompt_requested.emit("")
	if is_instance_valid(_motor_audio):
		_motor_audio.call("stop_engine")
	dismount_finished.emit()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("reset_motor"):
		if not sedang_dikendarai:
			var player: CharacterBody3D = _resolve_player()
			if not is_instance_valid(player) or player.global_position.distance_to(global_position) > 6.0:
				return
		_try_reset_motor()
		get_viewport().set_input_as_handled()
		return
	if not sedang_dikendarai or sedang_transisi or sedang_cutscene_jalan or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	if not (event is InputEventMouseMotion):
		return
	if _skip_mouse_frames > 0:
		_skip_mouse_frames -= 1
		return
	var motion: InputEventMouseMotion = event as InputEventMouseMotion
	sudut_stang -= clampf(motion.relative.x, -24.0, 24.0) * sensitivitas_stang_mouse
	sudut_stang = clampf(sudut_stang, -sudut_stang_maks, sudut_stang_maks)
	pitch_kepala -= clampf(motion.relative.y, -24.0, 24.0) * sensitivitas_kepala_y
	pitch_kepala = clampf(pitch_kepala, -0.45, 0.35)


func _notification(what: int) -> void:
	if what == NOTIFICATION_UNPAUSED:
		_skip_mouse_frames = 3


func _physics_process(delta: float) -> void:
	var dt: float = clampf(delta, 0.0, 0.05)
	_reset_cooldown = maxf(0.0, _reset_cooldown - dt)
	if _mount_interaction_lock > 0.0:
		_mount_interaction_lock = maxf(0.0, _mount_interaction_lock - dt)
	if not sedang_dikendarai or sedang_transisi:
		return
	if global_position.y < -8.0:
		_recover_to_last_safe_transform()
		GameManager.tampilkan_subtitle("Motor dipulihkan ke posisi aman.", 2.5)
		return
	if sedang_cutscene_jalan:
		_waktu_getar += dt * (22.0 + absf(kecepatan_saat_ini) * 2.2)
		visual_motor.position.y = sin(_waktu_getar) * 0.008
		_sync_motor_camera_to_rider_head()
		return
	if Input.is_action_just_pressed("interact"):
		if _mount_interaction_lock <= 0.0 and absf(kecepatan_saat_ini) < 1.8:
			turun_motor()
			return
		elif _mount_interaction_lock <= 0.0:
			GameManager.tampilkan_subtitle("Kurangi kecepatan sebelum turun dari motor.", 2.0)

	var input_gas: float = Input.get_axis("move_backward", "move_forward")
	var pitch_suspensi: float = 0.0
	if input_gas > 0.0:
		kecepatan_saat_ini = move_toward(kecepatan_saat_ini, input_gas * kecepatan_maks, akselerasi * dt)
		pitch_suspensi = 0.03
	elif input_gas < 0.0:
		if kecepatan_saat_ini > 0.3:
			kecepatan_saat_ini = move_toward(kecepatan_saat_ini, 0.0, pengereman * dt)
			pitch_suspensi = -0.045
		else:
			kecepatan_saat_ini = move_toward(kecepatan_saat_ini, input_gas * kecepatan_mundur_maks, akselerasi * 0.7 * dt)
			pitch_suspensi = -0.01
	else:
		kecepatan_saat_ini = move_toward(kecepatan_saat_ini, 0.0, gesekan_aspal * dt)

	var steer_buttons: float = Input.get_axis("move_right", "move_left")
	if absf(steer_buttons) > 0.01:
		sudut_stang = clampf(sudut_stang + steer_buttons * 1.4 * dt, -sudut_stang_maks, sudut_stang_maks)
	elif absf(kecepatan_saat_ini) > 1.0:
		sudut_stang = move_toward(sudut_stang, 0.0, auto_lurus_stang * 0.35 * dt)
	var speed_ratio: float = clampf(absf(kecepatan_saat_ini) / 4.5, 0.0, 1.0)
	if is_instance_valid(_first_person_view):
		var braking: bool = Input.is_action_pressed("move_backward") and kecepatan_saat_ini > 0.3
		_first_person_view.call("update_speed", absf(kecepatan_saat_ini) * 3.6)
		_first_person_view.call("update_controls", sudut_stang, braking, dt)
	if is_instance_valid(_rider_visual):
		var braking_state: float = 1.0 if input_gas < 0.0 and kecepatan_saat_ini > 0.3 else 0.0
		_rider_visual.call("set_ride_controls", sudut_stang / maxf(sudut_stang_maks, 0.01), braking_state, speed_ratio)
	if speed_ratio > 0.02:
		var forward_reverse: float = 1.0 if kecepatan_saat_ini >= 0.0 else -1.0
		rotate_y(sudut_stang * kecepatan_belok_motor * speed_ratio * forward_reverse * dt)

	stang_pivot.rotation.y = lerp_angle(stang_pivot.rotation.y, sudut_stang, clampf(14.0 * dt, 0.0, 1.0))
	var lean_target: float = sudut_stang * 0.42 * speed_ratio
	visual_motor.rotation.z = lerpf(visual_motor.rotation.z, lean_target, clampf(7.0 * dt, 0.0, 1.0))
	visual_motor.rotation.x = lerpf(visual_motor.rotation.x, pitch_suspensi, clampf(6.0 * dt, 0.0, 1.0))
	var suspension_target: float = pitch_suspensi * 0.55
	var suspension_acceleration: float = (suspension_target - _suspensi_offset) * 42.0 - _suspensi_kecepatan * 9.0
	_suspensi_kecepatan += suspension_acceleration * dt
	_suspensi_offset = clampf(_suspensi_offset + _suspensi_kecepatan * dt, -0.06, 0.04)
	_waktu_getar += dt * (18.0 + absf(kecepatan_saat_ini) * 2.2)
	var vibration: float = sin(_waktu_getar) * (0.005 + speed_ratio * 0.012)
	visual_motor.position.y = _suspensi_offset + vibration
	head_pivot.rotation.x = lerpf(head_pivot.rotation.x, pitch_kepala + pitch_suspensi * 0.6, clampf(10.0 * dt, 0.0, 1.0))
	head_pivot.rotation.y = lerp_angle(head_pivot.rotation.y, sudut_stang * 0.32, clampf(8.0 * dt, 0.0, 1.0))
	head_pivot.rotation.z = lerpf(head_pivot.rotation.z, lean_target * 0.45, clampf(7.0 * dt, 0.0, 1.0))
	motor_cam.fov = lerpf(motor_cam.fov, 72.0 + speed_ratio * 7.0, clampf(5.0 * dt, 0.0, 1.0))
	if is_instance_valid(_motor_audio):
		_motor_audio.call("update_engine_speed", speed_ratio)
	roda_depan.rotation.x -= kecepatan_saat_ini * dt / 0.28
	roda_belakang.rotation.x -= kecepatan_saat_ini * dt / 0.28

	var forward: Vector3 = -global_basis.z
	var next_z: float = global_position.z + forward.z * kecepatan_saat_ini * dt
	var world_node: Node = get_parent()
	if kecepatan_saat_ini > 0.0 and is_instance_valid(world_node) and world_node.has_method("motor_di_balik_pembatas") and bool(world_node.call("motor_di_balik_pembatas", next_z)):
		kecepatan_saat_ini = 0.0
		if not _gate_warning_active:
			GameManager.tampilkan_subtitle("Jalan ditutup. Selesaikan urusan di zona ini dulu.", 3.0)
			_gate_warning_active = true
	else:
		_gate_warning_active = false
	forward = -global_basis.z
	velocity.x = forward.x * kecepatan_saat_ini
	velocity.z = forward.z * kecepatan_saat_ini
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= 15.0 * dt
	move_and_slide()
	_sync_motor_camera_to_rider_head()
	if is_on_floor() and not is_on_wall() and global_position.y > -5.0:
		_last_safe_transform = global_transform


func _sync_motor_camera_to_rider_head() -> void:
	if not is_instance_valid(_rider_visual) or not is_instance_valid(head_pivot):
		return
	var rider_head: Node3D = _rider_head
	if not is_instance_valid(rider_head):
		return
	var head_forward: Vector3 = -rider_head.global_basis.z.normalized()
	head_pivot.global_position = rider_head.global_position + head_forward * 0.36


func _try_reset_motor() -> void:
	if _reset_cooldown > 0.0 or absf(kecepatan_saat_ini) > 0.8 or sedang_transisi or sedang_cutscene_jalan:
		if _reset_cooldown <= 0.0:
			GameManager.tampilkan_subtitle("Berhenti dulu sebelum memulihkan motor.", 2.0)
		return
	if global_position.distance_to(_last_safe_transform.origin) < 0.75:
		GameManager.tampilkan_subtitle("Motor masih berada di posisi aman.", 2.0)
		return
	_recover_to_last_safe_transform()
	_reset_cooldown = 2.5
	GameManager.tampilkan_subtitle("Motor kembali ke posisi aman terakhir.", 2.5)


func _recover_to_last_safe_transform() -> void:
	global_transform = _last_safe_transform
	velocity = Vector3.ZERO
	kecepatan_saat_ini = 0.0
	sudut_stang = 0.0
	_gate_warning_active = false
	_reset_cooldown = 2.5
	if is_instance_valid(visual_motor):
		visual_motor.position = Vector3.ZERO
		visual_motor.rotation = Vector3.ZERO
	if is_instance_valid(head_pivot) and sedang_dikendarai:
		head_pivot.position = POSISI_KEPALA_DEFAULT
		head_pivot.rotation = Vector3(pitch_kepala, 0.0, 0.0)



