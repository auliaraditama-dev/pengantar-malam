extends StaticBody3D

@export var target_name: String = "Bu Ratna"

var _delivered: bool = false
var _busy: bool = false
var _sequence_id: int = 0
var _door_pivot: Node3D
var _player: CharacterBody3D
var _player_camera: Camera3D
var _scene_camera: Camera3D
var _hand_package: MeshInstance3D
var _hand_package_was_visible: bool = false
var _hand_package_start_transform: Transform3D
var _ratna_visual: Node3D
var _interaction_ray: Node
var _player_physics_was_enabled: bool = true
var _player_input_was_enabled: bool = true
var _ray_physics_was_enabled: bool = true


func _ready() -> void:
	_door_pivot = get_parent() as Node3D


func get_interaction_prompt() -> String:
	if _busy:
		return ""
	if _delivered:
		return "Paket Bu Ratna sudah ditaruh di teras"
	if MissionManager.get_tujuan_aktif() != target_name:
		return "Alamat paket ini belum menjadi tujuan aktif"
	if MissionManager.sedang_bawa_paket and MissionManager.nama_paket_di_tangan == target_name:
		return "[E] Ketuk dan serahkan paket Bu Ratna"
	if MissionManager.paket_tujuan_siap:
		return "Ambil paket Bu Ratna dari motor dahulu"
	return "Cari paket Bu Ratna di motor"


func interact() -> void:
	if _busy or _delivered:
		return
	if MissionManager.get_tujuan_aktif() != target_name:
		GameManager.tampilkan_subtitle("Alamat paket ini belum menjadi tujuan aktif.", 2.5)
		return
	if not MissionManager.sedang_bawa_paket or MissionManager.nama_paket_di_tangan != target_name:
		AudioManager.play_sfx("ketuk_pintu.wav")
		GameManager.tampilkan_subtitle("Paket Bu Ratna masih di motor. Ambil paket yang benar sebelum mengetuk.", 3.0)
		return
	if MissionManager.paket_dari_gudang_di_tangan:
		GameManager.tampilkan_subtitle("Paket ini belum diturunkan dari jok motor.", 2.5)
		return
	_start_delivery_sequence()


func _start_delivery_sequence() -> void:
	if not is_instance_valid(_door_pivot):
		_door_pivot = get_parent() as Node3D
	_player = get_tree().get_first_node_in_group("player") as CharacterBody3D
	if not is_instance_valid(_player):
		GameManager.tampilkan_subtitle("Pemain tidak ditemukan; serah-terima dibatalkan.", 2.5)
		return
	_player_camera = _player.call("get_camera_reference") as Camera3D if _player.has_method("get_camera_reference") else null
	if not is_instance_valid(_player_camera) or not is_instance_valid(_door_pivot):
		GameManager.tampilkan_subtitle("Kamera atau engsel pintu tidak siap; coba lagi.", 2.5)
		return
	_hand_package = _player.call("get_package_visual") as MeshInstance3D if _player.has_method("get_package_visual") else null
	_hand_package_was_visible = is_instance_valid(_hand_package) and _hand_package.visible
	if is_instance_valid(_hand_package):
		_hand_package_start_transform = _hand_package.global_transform
	_ratna_visual = get_tree().get_first_node_in_group("npc_bu_ratna") as Node3D

	_busy = true
	_sequence_id += 1
	var current_sequence: int = _sequence_id
	_player_physics_was_enabled = _player.is_physics_processing()
	_player_input_was_enabled = _player.is_processing_unhandled_input()
	_interaction_ray = _player.call("get_interaction_ray_reference") as Node if _player.has_method("get_interaction_ray_reference") else null
	_ray_physics_was_enabled = is_instance_valid(_interaction_ray) and _interaction_ray.is_physics_processing()
	if is_instance_valid(_interaction_ray):
		_interaction_ray.call("_clear_prompt")
	_player.set_physics_process(false)
	_player.set_process_unhandled_input(false)
	if is_instance_valid(_hand_package):
		_hand_package.visible = false
	if is_instance_valid(_ratna_visual):
		_ratna_visual.call("set_received_package_visible", false)
		_ratna_visual.call("clear_hand_targets")
	var player_visual: Node3D = _player.call("get_character_visual") as Node3D if _player.has_method("get_character_visual") else null
	if is_instance_valid(player_visual):
		player_visual.call("clear_hand_targets")
	if is_instance_valid(_interaction_ray):
		_interaction_ray.set_physics_process(false)
	GameManager.set_phone_open(false)
	GameManager.interaction_prompt_requested.emit("")
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	_scene_camera = Camera3D.new()
	_scene_camera.name = "KameraSerahTerimaBuRatna"
	var scene_root: Node3D = get_parent().get_parent() as Node3D
	scene_root.add_child(_scene_camera)
	_scene_camera.global_transform = _player_camera.global_transform
	_scene_camera.fov = _player_camera.fov
	_scene_camera.far = _player_camera.far
	_scene_camera.current = true
	var cinematic_fov_tween: Tween = create_tween()
	cinematic_fov_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	cinematic_fov_tween.tween_property(_scene_camera, "fov", 48.0, 0.7)

	var target_position: Vector3 = global_position + Vector3(2.7, 1.7, 2.8)
	var door_look_at: Vector3 = global_position + Vector3(0.0, 1.0, 0.0)
	var target_basis: Basis = Basis.looking_at(door_look_at - target_position, Vector3.UP)
	var camera_tween: Tween = create_tween().set_parallel(true)
	camera_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	camera_tween.tween_property(_scene_camera, "global_position", target_position, 0.55)
	camera_tween.tween_property(_scene_camera, "global_rotation", target_basis.get_euler(), 0.55)
	var knock_tween: Tween = create_tween()
	if is_instance_valid(player_visual):
		player_visual.call("set_animation_state", "carry" if MissionManager.sedang_bawa_paket else "idle")
		player_visual.call("play_action", "knock", 1.8)
	knock_tween.tween_interval(0.45)
	knock_tween.tween_callback(_play_delivery_line.bind(0, current_sequence))
	knock_tween.tween_interval(0.9)
	knock_tween.tween_callback(_play_delivery_line.bind(1, current_sequence))
	knock_tween.tween_interval(0.8)
	knock_tween.tween_callback(_play_delivery_line.bind(2, current_sequence))
	knock_tween.tween_property(_door_pivot, "rotation:y", deg_to_rad(-64.0), 0.62)
	knock_tween.parallel().tween_callback(_push_delivery_camera.bind(current_sequence))
	knock_tween.tween_callback(_begin_package_exchange.bind(current_sequence))
	knock_tween.tween_interval(0.6)
	knock_tween.tween_callback(_play_delivery_line.bind(3, current_sequence))
	knock_tween.tween_interval(1.1)
	knock_tween.tween_callback(_complete_delivery.bind(current_sequence))


func _play_delivery_line(line_index: int, current_sequence: int) -> void:
	if not _sequence_is_current(current_sequence):
		return
	match line_index:
		0:
			AudioManager.play_sfx("ketuk_pintu.wav")
			GameManager.tampilkan_subtitle("Tok... tok... Permisi, Bu Ratna. Saya antar paket COD.", 2.2)
		1:
			GameManager.tampilkan_subtitle("Hening. Dari dalam rumah terdengar suara televisi yang langsung mati.", 2.5)
		2:
			AudioManager.play_sfx("ketuk_pintu.wav")
			if is_instance_valid(_ratna_visual):
				_ratna_visual.call("play_action", "greet", 1.2)
			GameManager.tampilkan_subtitle("Pintu terbuka sedikit. Bu Ratna: 'Taruh saja di teras, Mas.'", 2.5)
		3:
			if is_instance_valid(_ratna_visual):
				_ratna_visual.call("play_action", "talk", 1.5)
			GameManager.tampilkan_subtitle("Bu Ratna: 'Terima kasih. Hati-hati di jalan, sudah malam.'", 2.5)


func _begin_package_exchange(current_sequence: int) -> void:
	if not _sequence_is_current(current_sequence) or not is_instance_valid(_ratna_visual):
		return
	_ratna_visual.call("set_hand_target", "left", Vector3(-0.21, 0.16, -0.39), 1.0)
	_ratna_visual.call("set_hand_target", "right", Vector3(0.21, 0.16, -0.39), 1.0)
	_ratna_visual.call("play_action", "receive", 1.5)
	var player_visual: Node3D = _player.call("get_character_visual") as Node3D if _player.has_method("get_character_visual") else null
	if is_instance_valid(player_visual):
		player_visual.call("clear_hand_targets")
		player_visual.call("play_action", "hand_over", 0.9)
	if not is_instance_valid(_hand_package):
		return
	var ratna_package: MeshInstance3D = _ratna_visual.call("get_received_package") as MeshInstance3D
	if not is_instance_valid(ratna_package):
		return
	_hand_package.visible = true
	var exchange_tween: Tween = create_tween()
	exchange_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	exchange_tween.tween_property(_hand_package, "global_position", ratna_package.global_position, 0.55)
	exchange_tween.finished.connect(_finish_package_exchange.bind(current_sequence), CONNECT_ONE_SHOT)


func _finish_package_exchange(current_sequence: int) -> void:
	if not _sequence_is_current(current_sequence):
		return
	if is_instance_valid(_hand_package):
		_hand_package.visible = false
	if is_instance_valid(_ratna_visual):
		_ratna_visual.call("set_received_package_visible", true)


func _push_delivery_camera(current_sequence: int) -> void:
	if not _sequence_is_current(current_sequence) or not is_instance_valid(_scene_camera):
		return
	var push_tween: Tween = create_tween()
	push_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	push_tween.tween_property(_scene_camera, "global_position", _scene_camera.global_position + Vector3(-0.22, 0.0, 0.48), 0.48)
	push_tween.parallel().tween_property(_scene_camera, "fov", 44.0, 0.48)


func _complete_delivery(current_sequence: int) -> void:
	if not _sequence_is_current(current_sequence):
		return
	if not MissionManager.serahkan_paket_tujuan(target_name):
		GameManager.tampilkan_subtitle("Serah-terima gagal dicatat. Paket masih ada di tangan.", 3.0)
		_restore_player_view(current_sequence, false)
		return
	_delivered = true
	if is_instance_valid(_ratna_visual):
		_ratna_visual.call("set_received_package_visible", false)
	_spawn_porch_packages()
	AudioManager.play_sfx("scan_beep.wav")
	GameManager.tampilkan_subtitle("Dua paket sudah ditaruh di teras Bu Ratna. Perjalanan berikutnya menuju Pos Ronda Desa Sukamati.", 4.5)
	_restore_player_view(current_sequence, true)


func _spawn_porch_packages() -> void:
	var zone_root: Node3D = get_parent().get_parent() as Node3D
	if not is_instance_valid(zone_root):
		return

	# Teras is a slab whose top surface is at local Y=0. Keep the package
	# bottom exactly on that surface rather than offsetting from the raised door.
	var porch_drop_points: Array[Vector3] = [
		zone_root.to_global(Vector3(5.22, 0.175, -0.72)),
		zone_root.to_global(Vector3(5.22, 0.175, 0.72))
	]
	for index in range(porch_drop_points.size()):
		var parcel_body := StaticBody3D.new()
		parcel_body.name = "PaketBuRatnaDiTeras_%d" % (index + 1)
		parcel_body.collision_layer = 0
		parcel_body.collision_mask = 0

		var parcel_mesh := MeshInstance3D.new()
		parcel_mesh.name = "KardusPaket"
		var box := BoxMesh.new()
		box.size = Vector3(0.42, 0.34, 0.42)
		parcel_mesh.mesh = box
		var material := StandardMaterial3D.new()
		material.albedo_color = Color("#9c7a54")
		material.roughness = 1.0
		material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		parcel_mesh.material_override = material
		parcel_body.add_child(parcel_mesh)

		var tape_material := StandardMaterial3D.new()
		tape_material.albedo_color = Color("#d1b783")
		tape_material.roughness = 0.95
		var tape_top := MeshInstance3D.new()
		tape_top.name = "PitaAtas"
		var tape_top_mesh := BoxMesh.new()
		tape_top_mesh.size = Vector3(0.055, 0.012, 0.425)
		tape_top.mesh = tape_top_mesh
		tape_top.position = Vector3(0.0, 0.176, 0.0)
		tape_top.material_override = tape_material
		parcel_mesh.add_child(tape_top)
		var tape_front := MeshInstance3D.new()
		tape_front.name = "PitaDepan"
		var tape_front_mesh := BoxMesh.new()
		tape_front_mesh.size = Vector3(0.055, 0.29, 0.012)
		tape_front.mesh = tape_front_mesh
		tape_front.position = Vector3(0.0, 0.0, 0.214)
		tape_front.material_override = tape_material
		parcel_mesh.add_child(tape_front)

		var label := MeshInstance3D.new()
		label.name = "LabelAlamat"
		var label_mesh := BoxMesh.new()
		label_mesh.size = Vector3(0.19, 0.13, 0.012)
		label.mesh = label_mesh
		label.position = Vector3(-0.105, 0.035, 0.215)
		var label_material := StandardMaterial3D.new()
		label_material.albedo_color = Color("#e0d5bb")
		label_material.roughness = 1.0
		label.material_override = label_material
		parcel_mesh.add_child(label)

		var barcode := MeshInstance3D.new()
		barcode.name = "Barcode"
		var barcode_mesh := BoxMesh.new()
		barcode_mesh.size = Vector3(0.105, 0.045, 0.006)
		barcode.mesh = barcode_mesh
		barcode.position = Vector3(-0.105, 0.035, 0.224)
		var barcode_material := StandardMaterial3D.new()
		barcode_material.albedo_color = Color("#292827")
		barcode.material_override = barcode_material
		parcel_mesh.add_child(barcode)

		var destination_label := Label3D.new()
		destination_label.name = "TujuanPaket"
		destination_label.text = "BU RATNA  •  COD"
		destination_label.position = Vector3(-0.005, 0.035, 0.232)
		destination_label.font_size = 12
		destination_label.pixel_size = 0.0015
		destination_label.modulate = Color("#332b25")
		destination_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		parcel_mesh.add_child(destination_label)

		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = box.size
		collision.shape = shape
		parcel_body.add_child(collision)
		zone_root.add_child(parcel_body)
		parcel_body.global_position = porch_drop_points[index]


func _restore_player_view(current_sequence: int, delivered: bool) -> void:
	if not _sequence_is_current(current_sequence):
		return
	if is_instance_valid(_scene_camera) and is_instance_valid(_player_camera):
		var return_tween: Tween = create_tween()
		return_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		return_tween.tween_property(_scene_camera, "global_position", _player_camera.global_position, 0.4)
		return_tween.parallel().tween_property(_scene_camera, "global_rotation", _player_camera.global_rotation, 0.4)
		return_tween.finished.connect(_finish_restore.bind(current_sequence, delivered), CONNECT_ONE_SHOT)
	else:
		_finish_restore(current_sequence, delivered)


func _finish_restore(current_sequence: int, delivered: bool) -> void:
	if not _sequence_is_current(current_sequence):
		return
	if is_instance_valid(_scene_camera):
		_scene_camera.current = false
		_scene_camera.queue_free()
	if is_instance_valid(_player_camera):
		_player_camera.current = true
	if is_instance_valid(_player):
		_player.set_physics_process(_player_physics_was_enabled)
		_player.set_process_unhandled_input(_player_input_was_enabled)
		if is_instance_valid(_hand_package):
			_hand_package.global_transform = _hand_package_start_transform
		if _player.has_method("_update_visual_paket_tangan"):
			_player.call("_update_visual_paket_tangan")
		elif is_instance_valid(_hand_package):
			_hand_package.visible = _hand_package_was_visible
	if is_instance_valid(_interaction_ray):
		_interaction_ray.call("_clear_prompt")
		_interaction_ray.set_physics_process(_ray_physics_was_enabled)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_busy = false
	if delivered:
		GameManager.interaction_prompt_requested.emit("")


func _sequence_is_current(current_sequence: int) -> bool:
	return is_inside_tree() and _busy and current_sequence == _sequence_id and is_instance_valid(_player)


func _exit_tree() -> void:
	_sequence_id += 1
	if is_instance_valid(_scene_camera):
		_scene_camera.current = false
	if is_instance_valid(_player_camera):
		_player_camera.current = true
	if is_instance_valid(_player):
		_player.set_physics_process(_player_physics_was_enabled)
		_player.set_process_unhandled_input(_player_input_was_enabled)
		if is_instance_valid(_hand_package):
			_hand_package.global_transform = _hand_package_start_transform
		if _player.has_method("_update_visual_paket_tangan"):
			_player.call("_update_visual_paket_tangan")
		elif is_instance_valid(_hand_package):
			_hand_package.visible = _hand_package_was_visible
	if is_instance_valid(_interaction_ray):
		_interaction_ray.call("_clear_prompt")
		_interaction_ray.set_physics_process(_ray_physics_was_enabled)

