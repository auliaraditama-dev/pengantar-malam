extends Node3D

const PLAYER_SCENE: PackedScene = preload("res://scenes/entities/Player.tscn")
const BUILDER_FACTORY: Script = preload("res://scripts/systems/GreyboxLevelBuilderFactory.gd")
const ROOF_GHOST_MAX_VIEW_DISTANCE: float = 18.0
const ROOF_GHOST_VIEW_DOT_THRESHOLD: float = 0.85
const ROOF_GHOST_REQUIRED_GAZE_TIME: float = 0.5
const ESCAPE_GHOST_CHASE_SPEED: float = 5.0

@export_range(1, 4) var act_id: int = 1
@export var prolog_mode: bool = false
@export var spawn_player: bool = true
@export var initially_active: bool = true
@export var external_player_path: NodePath = ^"../Player"

var player: CharacterBody3D
var ghost: CharacterBody3D
var _ghost_atap: CharacterBody3D
var _scare_zone: Area3D
var _paket_merah_meja: StaticBody3D
var _spawn_position: Vector3 = Vector3(0.0, 0.0, 2.0)
var _builder: GreyboxLevelBuilder
var _player_camera: Camera3D

var _act1_paket_diambil: int = 0
var _act1_scare_done: bool = false
var _act3_sign_checked: bool = false
var _act3_empty_house_checked: bool = false
var _act3_gaze_time: float = 0.0
var _act3_attack_started: bool = false
var _act4_package_set: bool = false
var jumlah_dobrakan: int = 0
var _boleh_akhiri_di_jalan: bool = false
var _is_active: bool = true
var _old_gate_body: StaticBody3D
var _old_front_door_pivot: Node3D
var _old_front_door_interaction: StaticBody3D
var _old_back_door: StaticBody3D
var _old_gate_open: bool = false
var _old_front_door_open: bool = false
var _old_front_door_locked: bool = false
var _warehouse_door_left: StaticBody3D
var _warehouse_door_right: StaticBody3D
var _warehouse_lock_prop: StaticBody3D
var _warehouse_lock_visual: Node3D
var _warehouse_door_locked: bool = false


func _ready() -> void:
	add_to_group("greybox_level")
	_is_active = initially_active
	if not prolog_mode:
		match act_id:
			1:
				AudioManager.set_ambience("dengung_neon.ogg")
			2, 3:
				AudioManager.set_ambience("malam_jangkrik.ogg")
			4:
				AudioManager.set_ambience("detak_jam.ogg")

	_builder = BUILDER_FACTORY.create_for_act(act_id)
	_builder.name = "LevelEnvironmentBuilder"
	add_child(_builder)
	_builder.build_for_act(self, act_id, prolog_mode)
	ghost = _builder.ghost
	_ghost_atap = _builder.roof_ghost
	_scare_zone = _builder.warehouse_scare_zone
	_paket_merah_meja = _builder.old_house_package_on_table
	_warehouse_door_left = _builder.warehouse_door_left
	_warehouse_door_right = _builder.warehouse_door_right
	_warehouse_lock_prop = _builder.warehouse_lock_prop
	_warehouse_lock_visual = _builder.warehouse_lock_visual
	_old_gate_body = _builder.old_gate
	_old_front_door_pivot = _builder.old_front_door_pivot
	_old_front_door_interaction = _builder.old_front_door_interaction
	_old_back_door = _builder.old_house_back_door

	match act_id:
		1:
			_spawn_position = Vector3(0.0, 0.0, 2.4)
		2:
			_spawn_position = Vector3(0.0, 0.0, 5.8)
		3:
			_spawn_position = Vector3(0.0, 0.0, 4.5)
		4:
			_spawn_position = Vector3(0.0, 0.0, 2.4)

	if spawn_player:
		player = PLAYER_SCENE.instantiate() as CharacterBody3D
		player.position = _spawn_position
		add_child(player)
	else:
		player = get_node_or_null(external_player_path) as CharacterBody3D
	if not is_instance_valid(player):
		push_warning("GreyboxLevel memerlukan Player yang valid.")
	else:
		_player_camera = player.call("get_camera_reference") as Camera3D if player.has_method("get_camera_reference") else null
	if _is_active:
		match act_id:
			1:
				call_deferred("_warehouse_intro")
			2:
				GameManager.tampilkan_subtitle("Antar paket Bu Ratna di rumah No. 04.", 4.5)
			3:
				GameManager.tampilkan_subtitle("Periksa rumah kosong di samping pos ronda, lalu sorot atapnya dengan kamera HP.", 5.0)
			4:
				if prolog_mode and MissionManager.prolog_progress >= 6:
					GameManager.tampilkan_subtitle("Pintu belakang sudah terbuka—larilah dari hantu sampai ke jalan raya!", 4.5)
				else:
					GameManager.tampilkan_subtitle("Gerbang rumah terkunci. Geser gerbang beton, buka pintu utama, lalu antar paket merah ke meja ruang tamu.", 5.0)
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
	if not _is_active or act_id != 3 or _act3_attack_started or not _act3_empty_house_checked:
		return
	if not GameManager.phone_is_open or not is_instance_valid(_ghost_atap) or not is_instance_valid(player):
		_act3_gaze_time = 0.0
		return

	var camera := _player_camera
	if not is_instance_valid(camera):
		_act3_gaze_time = 0.0
		return
	if _is_roof_ghost_visible_to_camera(camera):
		_act3_gaze_time += delta
		if _act3_gaze_time >= ROOF_GHOST_REQUIRED_GAZE_TIME:
			_attack_from_roof(camera)
	else:
		_act3_gaze_time = 0.0


func _is_roof_ghost_visible_to_camera(camera: Camera3D) -> bool:
	if not is_instance_valid(camera) or not is_instance_valid(_ghost_atap) or not _ghost_atap.is_visible_in_tree():
		return false
	var target_position: Vector3 = _ghost_atap.global_position + Vector3.UP * 1.15
	var offset_to_ghost: Vector3 = target_position - camera.global_position
	var distance_to_ghost: float = offset_to_ghost.length()
	if distance_to_ghost <= 0.1 or distance_to_ghost > ROOF_GHOST_MAX_VIEW_DISTANCE:
		return false
	var direction_to_ghost: Vector3 = offset_to_ghost / distance_to_ghost
	var camera_forward: Vector3 = -camera.global_transform.basis.z
	if camera_forward.dot(direction_to_ghost) < ROOF_GHOST_VIEW_DOT_THRESHOLD:
		return false

	# Query during _physics_process and ignore the player's own body so only world geometry can block the view.
	var excluded_bodies: Array[RID] = [player.get_rid()]
	var query := PhysicsRayQueryParameters3D.create(camera.global_position, target_position, 1, excluded_bodies)
	query.collide_with_areas = false
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	return hit.is_empty()


func activate() -> void:
	if _is_active:
		return
	_is_active = true
	match act_id:
		1:
			AudioManager.set_ambience("dengung_neon.ogg")
			call_deferred("_warehouse_intro")
		2:
			AudioManager.set_ambience("malam_jangkrik.ogg")
			GameManager.tampilkan_subtitle("Antar paket Bu Ratna di rumah No. 04.", 4.5)
		3:
			AudioManager.set_ambience("malam_jangkrik.ogg")
			GameManager.tampilkan_subtitle("Periksa rumah kosong di samping pos ronda, lalu sorot atapnya dengan kamera HP.", 5.0)
		4:
			AudioManager.set_ambience("detak_jam.ogg")
			if prolog_mode and MissionManager.prolog_progress >= 6:
				GameManager.tampilkan_subtitle("Lari dari hantu sampai mencapai jalan raya!", 4.0)
			else:
				GameManager.tampilkan_subtitle("Taruh paket merah di meja ruang tamu.", 4.0)


func deactivate() -> void:
	_is_active = false


func restore_escape_state() -> void:
	if act_id != 4 or not prolog_mode or MissionManager.prolog_progress < 6:
		return
	_is_active = true
	_act4_package_set = true
	_old_gate_open = true
	_old_front_door_open = true
	_old_front_door_locked = true
	jumlah_dobrakan = 3
	_boleh_akhiri_di_jalan = true
	if is_instance_valid(_old_gate_body):
		_old_gate_body.position.x = -7.25
		_old_gate_body.set_deferred("collision_layer", 0)
		_old_gate_body.set_deferred("collision_mask", 0)
		_old_gate_body.set("prompt_text", "Gerbang terbuka")
	if is_instance_valid(_old_front_door_pivot):
		_old_front_door_pivot.rotation.y = 0.0
	if is_instance_valid(_old_front_door_interaction):
		_old_front_door_interaction.set("prompt_text", "Pintu terkunci")
		_old_front_door_interaction.set_deferred("collision_layer", 1)
		_old_front_door_interaction.set_deferred("collision_mask", 1)
	if is_instance_valid(_paket_merah_meja):
		_paket_merah_meja.visible = true
	if is_instance_valid(_old_back_door):
		_old_back_door.queue_free()
	if is_instance_valid(ghost):
		ghost.call("mulai_mengejar", player)
		ghost.call("percepat_pengejaran", ESCAPE_GHOST_CHASE_SPEED)


func _lock_warehouse_from_interaction() -> void:
	if _warehouse_door_locked:
		GameManager.tampilkan_subtitle("Pintu gudang sudah digembok.", 2.5)
		return
	if not is_instance_valid(player) or to_local(player.global_position).z < 4.65:
		GameManager.tampilkan_subtitle("Keluar lewat pintu gudang dulu, lalu gembok dari sisi luar.", 3.5)
		return
	if MissionManager.sedang_bawa_paket or MissionManager.paket_di_motor.size() < MissionManager.total_paket_gudang:
		GameManager.tampilkan_subtitle("Taruh semua 3 paket COD ke motor sebelum mengunci pintu.", 3.5)
		return
	if not MissionManager.jumpscare_gudang_selesai:
		GameManager.tampilkan_subtitle("Selesaikan dulu kejadian di lorong rak.", 3.0)
		return
	_warehouse_door_locked = true
	MissionManager.mark_warehouse_door_locked()
	if is_instance_valid(_warehouse_lock_prop):
		_warehouse_lock_prop.collision_layer = 0
		_warehouse_lock_prop.collision_mask = 0
	AudioManager.play_sfx("gerbang_geser.wav")
	_warehouse_lock_visual.visible = true
	_warehouse_lock_visual.scale = Vector3(1.0, 0.1, 1.0)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(_warehouse_door_left, "position:x", -0.44, 0.85).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_warehouse_door_right, "position:x", 0.44, 0.85).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_warehouse_lock_visual, "scale", Vector3.ONE, 0.3).set_delay(0.5)
	tween.finished.connect(_finish_warehouse_door_lock, CONNECT_ONE_SHOT)


func restore_warehouse_lock_state() -> void:
	if act_id != 1 or not prolog_mode or not MissionManager.gudang_sudah_digembok:
		return
	_warehouse_door_locked = true
	if is_instance_valid(_warehouse_door_left):
		_warehouse_door_left.position.x = -0.44
		_warehouse_door_left.collision_layer = 1
		_warehouse_door_left.collision_mask = 1
	if is_instance_valid(_warehouse_door_right):
		_warehouse_door_right.position.x = 0.44
		_warehouse_door_right.collision_layer = 1
		_warehouse_door_right.collision_mask = 1
	if is_instance_valid(_warehouse_lock_prop):
		_warehouse_lock_prop.collision_layer = 0
		_warehouse_lock_prop.collision_mask = 0
	if is_instance_valid(_warehouse_lock_visual):
		_warehouse_lock_visual.visible = true
		_warehouse_lock_visual.scale = Vector3.ONE


func _finish_warehouse_door_lock() -> void:
	if not is_instance_valid(_warehouse_door_left) or not is_instance_valid(_warehouse_door_right):
		return
	_warehouse_door_left.collision_layer = 1
	_warehouse_door_left.collision_mask = 1
	_warehouse_door_right.collision_layer = 1
	_warehouse_door_right.collision_mask = 1
	GameManager.tampilkan_subtitle("Pintu gudang sudah digembok. Balik ke motor untuk berangkat.", 4.0)
	if prolog_mode and MissionManager.paket_terscan >= MissionManager.total_paket_gudang and MissionManager.jumpscare_gudang_selesai:
		MissionManager.complete_stage(1)


func _on_backyard_exit(body: Node3D) -> void:
	if not _boleh_akhiri_di_jalan or body != player:
		return
	if prolog_mode and not MissionManager.complete_stage(7):
		push_warning("Pemain mencapai jalan raya, tetapi stage pelarian tidak dapat diselesaikan.")
		return
	_boleh_akhiri_di_jalan = false
	if is_instance_valid(ghost):
		ghost.call("hentikan_pengejaran")
		ghost.visible = false
	GameManager.akhiri_permainan()


func _warehouse_intro() -> void:
	get_tree().create_timer(1.2).timeout.connect(_warehouse_intro_message, CONNECT_ONE_SHOT)


func _warehouse_intro_message() -> void:
	if not is_inside_tree() or not _is_active:
		return
	GameManager.kirim_chat_hp("Bang Dimas", "Ka, pintu gudang nanti gembok ya. Tinggal 3 paket COD di rak pojok kanan. Hati-hati kabut turun.")
	get_tree().create_timer(2.0).timeout.connect(_warehouse_intro_reply, CONNECT_ONE_SHOT)


func _warehouse_intro_reply() -> void:
	if is_inside_tree() and _is_active:
		GameManager.tampilkan_subtitle("Oke siap Bang. Lumayan buat bayar kos besok pagi.", 3.5)


func _finish_old_gate_open() -> void:
	if not is_instance_valid(_old_gate_body):
		return
	_old_gate_body.set_deferred("collision_layer", 0)
	_old_gate_body.set_deferred("collision_mask", 0)
	_old_gate_body.set("prompt_text", "Gerbang terbuka")


func _on_prop_interacted(prop: StaticBody3D) -> void:
	if not _is_active:
		return
	var interaction_id := str(prop.get_meta("interaction_id", ""))
	match act_id:
		1:
			if interaction_id == "lock_warehouse" and prolog_mode:
				_lock_warehouse_from_interaction()
			elif interaction_id.begins_with("paket_"):
				if prolog_mode:
					if MissionManager.sedang_bawa_paket:
						GameManager.tampilkan_subtitle("Tangan penuh! Bawa keluar dan taruh dulu paket ini ke jok motor [E].", 3.0)
						return
					if not MissionManager.mulai_bawa_paket_gudang(interaction_id):
						return
					_act1_paket_diambil += 1
					AudioManager.play_sfx("scan_beep.wav")
					prop.queue_free()
					if _act1_paket_diambil < MissionManager.total_paket_gudang:
						GameManager.tampilkan_subtitle("Paket diambil (%d/3). Bawa keluar dan taruh di jok motor [E]." % _act1_paket_diambil, 3.5)
					else:
						ghost.visible = true
						_scare_zone.monitoring = true
						GameManager.tampilkan_subtitle("Paket merah terakhir diambil! Taruh ke motor lalu berangkat.", 4.0)
				else:
					if MissionManager.paket_terscan >= MissionManager.total_paket_gudang:
						return
					var scanned_count: int = MissionManager.record_warehouse_scan()
					AudioManager.play_sfx("scan_beep.wav")
					var scan_text := ""
					match scanned_count:
						1:
							scan_text = "Satu... alamat Gang Haji Somad."
						2:
							scan_text = "Paket kedua beres. Tinggal satu lagi."
						_:
							scan_text = "Paket merah terakhir... selesai juga."
					GameManager.tampilkan_subtitle(scan_text, 2.5)
					prop.queue_free()
					if scanned_count == MissionManager.total_paket_gudang:
						ghost.visible = true
						ghost.call("_set_visual_layers", 1)
						_scare_zone.monitoring = true
						GameManager.tampilkan_subtitle("Ada suara di lorong rak... cek lewat kamera HP. Tiga paket selesai; cari jalan keluar gudang.", 4.5)
						get_tree().create_timer(1.6).timeout.connect(_set_warehouse_ghost_phone_layer, CONNECT_ONE_SHOT)
			elif interaction_id == "exit_warehouse":
				if MissionManager.paket_terscan < MissionManager.total_paket_gudang:
					GameManager.tampilkan_subtitle("Belum semua paket ke-scan. Cek rak pojok dulu.", 3.0)
				elif not _act1_scare_done:
					GameManager.tampilkan_subtitle("Lewati lorong rak sebelum keluar.", 3.0)
				else:
					prop.queue_free()
					_is_active = false
					MissionManager.complete_stage(1)
					GameManager.tampilkan_subtitle("Paket sudah siap diantar. Keluar dan temui motor di teras.", 4.0)
		3:
			if interaction_id == "road_sign":
				if _act3_sign_checked:
					GameManager.tampilkan_subtitle("Papan menyebut desa ini dikosongkan. Rumah warga di samping pos perlu diperiksa.", 3.5)
				else:
					_act3_sign_checked = true
					GameManager.tampilkan_subtitle("Desa Sukamati dikosongkan sejak longsor sepuluh tahun lalu. Periksa rumah kosong di samping pos.", 5.5)
			elif interaction_id == "inspect_warning_board":
				GameManager.tampilkan_subtitle("PERINGATAN DESA SUKAMATI: area dikosongkan karena rawan longsor. Dilarang masuk sendirian. Pos ronda dipakai sebagai titik informasi terakhir.", 4.5)
			elif interaction_id == "inspect_empty_house":
				if _act3_empty_house_checked:
					GameManager.tampilkan_subtitle("Pintunya dipaku dari luar dan rumah ini sudah lama kosong. Periksa atapnya lewat kamera HP.", 4.0)
				else:
					_act3_empty_house_checked = true
					GameManager.tampilkan_subtitle("Rumah ini kosong sejak longsor. Pintunya dipaku dan lampu terasnya mati. Sorot atap rumah dengan kamera HP.", 5.0)
		4:
			if interaction_id == "open_old_gate":
				if _old_gate_open or not is_instance_valid(_old_gate_body):
					GameManager.tampilkan_subtitle("Gerbang beton sudah terbuka. Masuk ke halaman rumah.", 2.5)
					return
				_old_gate_open = true
				AudioManager.play_sfx("gerbang_geser.wav")
				GameManager.tampilkan_subtitle("Gerbang besi bergeser di atas rel. Halaman rumah sekarang terbuka.", 3.0)
				var gate_tween := create_tween()
				gate_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
				gate_tween.tween_property(_old_gate_body, "position:x", -7.25, 1.45)
				gate_tween.finished.connect(_finish_old_gate_open, CONNECT_ONE_SHOT)
			elif interaction_id == "open_old_front_door":
				if _old_front_door_locked:
					GameManager.tampilkan_subtitle("Pintu utama mengunci dari dalam. Jalan keluar hanya lewat pintu dapur belakang!", 3.0)
					return
				if not _old_gate_open:
					GameManager.tampilkan_subtitle("Buka gerbang beton terlebih dahulu.", 2.5)
					return
				if _old_front_door_open or not is_instance_valid(_old_front_door_pivot):
					GameManager.tampilkan_subtitle("Pintu utama sudah terbuka. Masuk dan cari meja di ruang tamu.", 2.5)
					return
				_old_front_door_open = true
				AudioManager.play_sfx("pintu_berderit.wav")
				GameManager.tampilkan_subtitle("Pintu kayu berderit dan terbuka ke dalam rumah.", 3.0)
				var front_door_tween := create_tween()
				front_door_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
				front_door_tween.tween_property(_old_front_door_pivot, "rotation:y", deg_to_rad(82.0), 0.9)
				prop.set_deferred("collision_layer", 0)
				prop.set_deferred("collision_mask", 0)
			elif interaction_id == "place_package" and not _act4_package_set:
				if not _old_gate_open:
					GameManager.tampilkan_subtitle("Geser gerbang beton di halaman terlebih dahulu.", 2.8)
					return
				if not _old_front_door_open:
					GameManager.tampilkan_subtitle("Masuk melalui pintu utama yang sudah dibuka sebelum menaruh paket.", 2.8)
					return
				if prolog_mode:
					if not MissionManager.sedang_bawa_paket or MissionManager.nama_paket_di_tangan != "Rumah Tua":
						GameManager.tampilkan_subtitle("Ambil paket merah Rumah Tua dari motor yang mogok.", 3.0)
						return
					if not MissionManager.serahkan_paket_tujuan("Rumah Tua"):
						GameManager.tampilkan_subtitle("Paket yang dibawa tidak sesuai dengan alamat terakhir.", 3.0)
						return
				_act4_package_set = true
				if is_instance_valid(_paket_merah_meja):
					_paket_merah_meja.visible = true
				_lock_old_front_door_after_delivery()
				# Nonaktifkan interaksi meja tanpa menghapus objek mejanya
				prop.collision_layer = 0
				GameManager.kirim_chat_hp("Nomor Tidak Dikenal", "PAKETNYA SUDAH SAMPAI. SEKARANG GILIRAN KAMU YANG TINGGAL DI SINI.")
				GameManager.picu_jumpscare_layar(0.3)
				GameManager.tampilkan_subtitle("PINTUNYA NGUNCI SENDIRI! Lari ke pintu dapur belakang! Gunakan Flash HP (Klik Kiri) buat tahan dia!", 5.0)
				if is_instance_valid(ghost):
					ghost.call("mulai_mengejar", player)
			elif interaction_id == "break_door":
				if not _act4_package_set:
					GameManager.tampilkan_subtitle("Taruh dulu paket kotak merahnya di meja ruang tamu!", 3.0)
				else:
					jumlah_dobrakan += 1
					AudioManager.play_sfx("dobrak_pintu.wav")
					if jumlah_dobrakan < 3:
						GameManager.tampilkan_subtitle("Mendobrak pintu dapur... (%d/3)" % jumlah_dobrakan, 2.0)
					else:
						GameManager.tampilkan_subtitle("Pintu terbuka! Hantunya ikut menerobos—lari menuruni jalan setapak sampai ke jalan raya!", 4.5)
						prop.queue_free()
						_boleh_akhiri_di_jalan = true
						if is_instance_valid(ghost):
							ghost.call("percepat_pengejaran", ESCAPE_GHOST_CHASE_SPEED)


func _lock_old_front_door_after_delivery() -> void:
	if _old_front_door_locked:
		return
	_old_front_door_locked = true
	if is_instance_valid(_old_front_door_interaction):
		_old_front_door_interaction.set("prompt_text", "Pintu terkunci")
	AudioManager.play_sfx("pintu_berderit.wav")
	if not is_instance_valid(_old_front_door_pivot):
		_finish_old_front_door_lock()
		return
	var close_tween := create_tween()
	close_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	close_tween.tween_property(_old_front_door_pivot, "rotation:y", 0.0, 0.32)
	close_tween.tween_callback(_finish_old_front_door_lock)


func _finish_old_front_door_lock() -> void:
	if not is_instance_valid(_old_front_door_interaction):
		return
	_old_front_door_interaction.set("prompt_text", "Pintu terkunci")
	_old_front_door_interaction.set_deferred("collision_layer", 1)
	_old_front_door_interaction.set_deferred("collision_mask", 1)


func _on_warehouse_scare(body: Node3D) -> void:
	var syarat_terpenuhi := (_act1_paket_diambil >= MissionManager.total_paket_gudang) if prolog_mode else MissionManager.siap_keluar_gudang
	if body != player or _act1_scare_done or not syarat_terpenuhi:
		return
	_act1_scare_done = true
	if prolog_mode:
		MissionManager.mark_warehouse_scare_complete()
	ghost.visible = false
	GameManager.picu_jumpscare_layar(0.35)
	GameManager.tampilkan_subtitle("Anjir... tikus kali ya? Besar banget suaranya. Buruan taruh paket ke motor deh.", 3.5)
	if prolog_mode and MissionManager.paket_terscan >= MissionManager.total_paket_gudang and MissionManager.gudang_sudah_digembok:
		MissionManager.complete_stage(1)


func _set_warehouse_ghost_phone_layer() -> void:
	if is_instance_valid(ghost) and ghost.visible and not _act1_scare_done:
		ghost.call("_set_visual_layers", 2)


func _attack_from_roof(camera: Camera3D) -> void:
	if _act3_attack_started:
		return
	_act3_attack_started = true
	var target_position := camera.to_global(Vector3(0.0, 0.0, -0.6))
	_ghost_atap.call("_set_visual_layers", 1)
	var tween := create_tween()
	tween.tween_property(_ghost_atap, "global_position", target_position, 0.15)
	tween.finished.connect(_hadap_kamera_roof_attack.bind(camera), CONNECT_ONE_SHOT)
	GameManager.picu_jumpscare_layar(0.4)
	GameManager.set_hp_retak(true)
	GameManager.tampilkan_subtitle("SIALAN! Layar HP gue retak! Cabut dari sini!", 3.0)
	get_tree().create_timer(2.8).timeout.connect(_complete_roof_event, CONNECT_ONE_SHOT)


func _hadap_kamera_roof_attack(camera: Camera3D) -> void:
	if is_instance_valid(_ghost_atap) and is_instance_valid(camera):
		_ghost_atap.look_at(camera.global_position, Vector3.UP)


func _complete_roof_event() -> void:
	if not is_inside_tree() or not _is_active or act_id != 3 or not _act3_attack_started:
		return
	if is_instance_valid(_ghost_atap):
		_ghost_atap.visible = false
	MissionManager.catat_event_pos_ronda_selesai()
	GameManager.tampilkan_subtitle("Lari dari rumah kosong. Jalan ke Rumah Tua sudah terbuka.", 3.5)

