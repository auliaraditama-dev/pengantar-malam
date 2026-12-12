extends CharacterBody3D

@export var kecepatan_kejar: float = 3.6
@export var jarak_tangkap: float = 0.8
@export var aktif_sejak_awal: bool = false
@export var jarak_cek_rintangan: float = 0.75

var target: CharacterBody3D
var is_chasing: bool = false
var is_stunned: bool = false
var _caught: bool = false
var _stun_serial: int = 0
@onready var catch_area: Area3D = get_node_or_null("CatchArea") as Area3D


func _ready() -> void:
	add_to_group("ghosts")
	visible = aktif_sejak_awal
	set_physics_process(aktif_sejak_awal)
	if is_instance_valid(catch_area) and not catch_area.body_entered.is_connected(_on_catch_area_body_entered):
		catch_area.body_entered.connect(_on_catch_area_body_entered)
	if is_instance_valid(catch_area):
		catch_area.monitoring = aktif_sejak_awal
	var model_loaded := false
	var asset_path: String = "res://assets/models/characters/%s.glb" % name
	if ResourceLoader.exists(asset_path):
		var packed_model: PackedScene = load(asset_path) as PackedScene
		if packed_model != null:
			var model: Node3D = packed_model.instantiate() as Node3D
			if model != null:
				model.name = "AssetVisual"
				add_child(model)
				var placeholder: MeshInstance3D = get_node_or_null("PlaceholderMesh") as MeshInstance3D
				if placeholder != null:
					placeholder.visible = false
				model_loaded = true
	if not model_loaded:
		_build_placeholder_figure()
	_set_visual_layers(2)


func _build_placeholder_figure() -> void:
	var body_mesh: MeshInstance3D = get_node_or_null("PlaceholderMesh") as MeshInstance3D
	if body_mesh == null:
		body_mesh = MeshInstance3D.new()
		body_mesh.name = "PlaceholderMesh"
		add_child(body_mesh)
	var cloak := CapsuleMesh.new()
	cloak.radius = 0.32
	cloak.height = 1.45
	body_mesh.mesh = cloak
	body_mesh.position = Vector3(0.0, 0.77, 0.0)
	var shadow_material := StandardMaterial3D.new()
	shadow_material.albedo_color = Color("#100d16")
	shadow_material.roughness = 1.0
	shadow_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	body_mesh.material_override = shadow_material

	# A tapered, angular shroud gives the placeholder a readable silhouette at night.
	var robe := MeshInstance3D.new()
	robe.name = "JubahBawah"
	var robe_mesh := CylinderMesh.new()
	robe_mesh.top_radius = 0.19
	robe_mesh.bottom_radius = 0.48
	robe_mesh.height = 1.58
	robe_mesh.radial_segments = 7
	robe.mesh = robe_mesh
	robe.position = Vector3(0.0, 0.8, 0.025)
	robe.material_override = shadow_material
	add_child(robe)

	var shoulder := MeshInstance3D.new()
	shoulder.name = "BahuJubah"
	var shoulder_mesh := SphereMesh.new()
	shoulder_mesh.radius = 0.34
	shoulder_mesh.height = 0.56
	shoulder_mesh.radial_segments = 7
	shoulder_mesh.rings = 4
	shoulder.mesh = shoulder_mesh
	shoulder.scale = Vector3(1.3, 0.75, 0.85)
	shoulder.position = Vector3(0.0, 1.18, 0.02)
	shoulder.material_override = shadow_material
	add_child(shoulder)

	# Ragged hem strips create motion-like edges without expensive skeletal animation.
	for strip_index in range(5):
		var strip := MeshInstance3D.new()
		strip.name = "UjungJubah_%d" % strip_index
		var strip_mesh := BoxMesh.new()
		strip_mesh.size = Vector3(0.13, 0.62 + float(strip_index % 2) * 0.18, 0.045)
		strip.mesh = strip_mesh
		var angle := TAU * float(strip_index) / 5.0
		strip.position = Vector3(cos(angle) * 0.34, 0.45, sin(angle) * 0.34)
		strip.rotation.y = angle
		strip.rotation.z = deg_to_rad(float(strip_index % 2) * 9.0 - 4.5)
		strip.material_override = shadow_material
		add_child(strip)

	var head := MeshInstance3D.new()
	head.name = "SilhouetteHead"
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.23
	head_mesh.height = 0.46
	head_mesh.radial_segments = 6
	head_mesh.rings = 3
	head.mesh = head_mesh
	head.position = Vector3(0.0, 1.58, 0.0)
	head.material_override = shadow_material
	add_child(head)

	for side in [-1.0, 1.0]:
		var arm := MeshInstance3D.new()
		arm.name = "SilhouetteArm_%s" % ("L" if side < 0.0 else "R")
		var arm_mesh := CapsuleMesh.new()
		arm_mesh.radius = 0.1
		arm_mesh.height = 0.82
		arm.mesh = arm_mesh
		arm.position = Vector3(side * 0.38, 0.82, 0.0)
		arm.rotation.z = side * deg_to_rad(16.0)
		arm.material_override = shadow_material
		add_child(arm)

	# A pale, cracked porcelain-like face emerges from the black hood at close range.
	var face_material := StandardMaterial3D.new()
	face_material.albedo_color = Color("#b9b6ad")
	face_material.roughness = 0.96
	face_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	var face := MeshInstance3D.new()
	face.name = "WajahPucat"
	var face_mesh := SphereMesh.new()
	face_mesh.radius = 0.205
	face_mesh.height = 0.42
	face_mesh.radial_segments = 7
	face_mesh.rings = 5
	face.mesh = face_mesh
	face.scale = Vector3(0.92, 1.0, 0.43)
	face.position = Vector3(0.0, 1.59, -0.205)
	face.material_override = face_material
	add_child(face)

	var socket_material := StandardMaterial3D.new()
	socket_material.albedo_color = Color("#08090d")
	socket_material.roughness = 1.0
	for side in [-1.0, 1.0]:
		var socket := MeshInstance3D.new()
		socket.name = "RonggaMata_%s" % ("Kiri" if side < 0.0 else "Kanan")
		var socket_mesh := SphereMesh.new()
		socket_mesh.radius = 0.078
		socket_mesh.height = 0.12
		socket_mesh.radial_segments = 6
		socket_mesh.rings = 3
		socket.mesh = socket_mesh
		socket.scale = Vector3(1.0, 0.72, 0.36)
		socket.position = Vector3(side * 0.092, 1.66, -0.238)
		socket.material_override = socket_material
		add_child(socket)

	var eye_material := StandardMaterial3D.new()
	eye_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	eye_material.albedo_color = Color("#ff6870")
	eye_material.emission_enabled = true
	eye_material.emission = Color("#ff1428")
	eye_material.emission_energy_multiplier = 2.4
	for side in [-1.0, 1.0]:
		var eye := MeshInstance3D.new()
		eye.name = "MataMerah_%s" % ("Kiri" if side < 0.0 else "Kanan")
		var eye_mesh := SphereMesh.new()
		eye_mesh.radius = 0.026
		eye_mesh.height = 0.05
		eye_mesh.radial_segments = 5
		eye_mesh.rings = 3
		eye.mesh = eye_mesh
		eye.position = Vector3(side * 0.092, 1.66, -0.282)
		eye.material_override = eye_material
		add_child(eye)

	var brow_material := StandardMaterial3D.new()
	brow_material.albedo_color = Color("#17151a")
	for side in [-1.0, 1.0]:
		var brow := MeshInstance3D.new()
		brow.name = "AlisGelap_%s" % int(side)
		var brow_mesh := BoxMesh.new()
		brow_mesh.size = Vector3(0.15, 0.035, 0.045)
		brow.mesh = brow_mesh
		brow.position = Vector3(side * 0.092, 1.755, -0.245)
		brow.rotation.z = deg_to_rad(-12.0 * side)
		brow.material_override = brow_material
		add_child(brow)

	var nose := MeshInstance3D.new()
	nose.name = "BayangHidung"
	var nose_mesh := BoxMesh.new()
	nose_mesh.size = Vector3(0.055, 0.12, 0.055)
	nose.mesh = nose_mesh
	nose.position = Vector3(0.0, 1.565, -0.252)
	nose.material_override = face_material
	add_child(nose)
	var mouth := MeshInstance3D.new()
	mouth.name = "MulutHitam"
	var mouth_mesh := SphereMesh.new()
	mouth_mesh.radius = 0.072
	mouth_mesh.height = 0.17
	mouth_mesh.radial_segments = 6
	mouth_mesh.rings = 4
	mouth.mesh = mouth_mesh
	mouth.scale = Vector3(0.72, 1.0, 0.25)
	mouth.position = Vector3(0.0, 1.465, -0.244)
	mouth.material_override = socket_material
	add_child(mouth)

	# Strands of dark hair frame the cheeks and make the head silhouette less generic.
	for side in [-1.0, 1.0]:
		var strand := MeshInstance3D.new()
		strand.name = "RambutMenjuntai_%s" % int(side)
		var strand_mesh := CapsuleMesh.new()
		strand_mesh.radius = 0.042
		strand_mesh.height = 0.62
		strand.mesh = strand_mesh
		strand.position = Vector3(side * 0.205, 1.43, -0.08)
		strand.rotation.z = deg_to_rad(side * 13.0)
		strand.material_override = shadow_material
		add_child(strand)

	var forehead_mark := MeshInstance3D.new()
	forehead_mark.name = "RetakTopengDahi"
	var mark_mesh := BoxMesh.new()
	mark_mesh.size = Vector3(0.018, 0.22, 0.012)
	forehead_mark.mesh = mark_mesh
	forehead_mark.position = Vector3(0.035, 1.82, -0.242)
	forehead_mark.rotation.z = deg_to_rad(18.0)
	forehead_mark.material_override = socket_material
	add_child(forehead_mark)


func aktifkan_hantu() -> void:
	aktif_sejak_awal = true
	visible = true
	set_physics_process(is_chasing)


func mulai_mengejar(player_node: CharacterBody3D) -> void:
	if not is_instance_valid(player_node):
		return
	target = player_node
	is_chasing = true
	is_stunned = false
	_caught = false
	visible = true
	_set_visual_layers(1)
	if is_instance_valid(catch_area):
		catch_area.set_deferred("monitoring", true)
	set_physics_process(true)


func percepat_pengejaran(kecepatan_baru: float) -> void:
	if not is_chasing:
		return
	kecepatan_kejar = maxf(kecepatan_kejar, kecepatan_baru)


func hentikan_pengejaran() -> void:
	is_chasing = false
	is_stunned = false
	target = null
	velocity = Vector3.ZERO
	if is_instance_valid(catch_area):
		catch_area.set_deferred("monitoring", false)
	set_physics_process(false)


func kena_flash_hp(duration: float = 2.5) -> void:
	if is_stunned or not is_chasing:
		return
	is_stunned = true
	velocity = Vector3.ZERO
	if is_instance_valid(catch_area):
		catch_area.set_deferred("monitoring", false)
	_stun_serial += 1
	var serial: int = _stun_serial
	get_tree().create_timer(maxf(0.1, duration)).timeout.connect(_lepas_stun.bind(serial), CONNECT_ONE_SHOT)


func _lepas_stun(serial: int) -> void:
	if not is_inside_tree() or serial != _stun_serial:
		return
	is_stunned = false
	if is_chasing and is_instance_valid(catch_area):
		catch_area.set_deferred("monitoring", true)


func _physics_process(delta: float) -> void:
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	if not is_chasing or is_stunned or not is_instance_valid(target) or not target.visible:
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		return
	var direction: Vector3 = target.global_position - global_position
	direction.y = 0.0
	var distance: float = direction.length()
	if distance <= jarak_tangkap:
		_tangkap_pemain()
		return
	if distance > 0.01:
		direction = direction.normalized()
		var chase_direction: Vector3 = _pilih_arah_tanpa_tabrakan(direction, delta)
		velocity.x = chase_direction.x * kecepatan_kejar
		velocity.z = chase_direction.z * kecepatan_kejar
		look_at(Vector3(target.global_position.x, global_position.y, target.global_position.z), Vector3.UP)
	else:
		velocity.x = 0.0
		velocity.z = 0.0
	move_and_slide()


func _pilih_arah_tanpa_tabrakan(direction: Vector3, delta: float) -> Vector3:
	var kandidat_sudut: Array[float] = [0.0, -0.75, 0.75, -1.35, 1.35]
	var jarak_terbaik: float = INF
	var arah_terbaik := Vector3.ZERO
	var jarak_lihat: float = maxf(jarak_cek_rintangan, kecepatan_kejar * delta * 2.0)
	for sudut: float in kandidat_sudut:
		var kandidat: Vector3 = direction.rotated(Vector3.UP, sudut).normalized()
		if test_move(global_transform, kandidat * jarak_lihat):
			continue
		var posisi_prediksi: Vector3 = global_position + kandidat * 0.8
		posisi_prediksi.y = target.global_position.y
		var jarak_prediksi: float = posisi_prediksi.distance_to(target.global_position)
		if jarak_prediksi < jarak_terbaik:
			jarak_terbaik = jarak_prediksi
			arah_terbaik = kandidat
	if arah_terbaik.length_squared() > 0.0:
		return arah_terbaik
	return _pilih_arah_pemulihan(direction, jarak_lihat)


func _pilih_arah_pemulihan(direction: Vector3, jarak_lihat: float) -> Vector3:
	# Jika semua arah dekat ke target terhalang, cari jalur lokal pada seluruh lingkaran.
	# Pergerakan tetap memakai move_and_slide; tidak ada teleport atau pengabaian collider.
	var jarak_terbaik: float = INF
	var arah_terbaik := Vector3.ZERO
	var posisi_target: Vector3 = target.global_position
	for index in range(16):
		var sudut: float = TAU * float(index) / 16.0
		var kandidat: Vector3 = direction.rotated(Vector3.UP, sudut).normalized()
		if test_move(global_transform, kandidat * jarak_lihat):
			continue
		var posisi_prediksi: Vector3 = global_position + kandidat * jarak_lihat
		posisi_prediksi.y = posisi_target.y
		var perubahan_jarak: float = posisi_prediksi.distance_to(posisi_target)
		var penalti_belok: float = (1.0 - direction.dot(kandidat)) * 0.35
		var skor: float = perubahan_jarak + penalti_belok
		if skor < jarak_terbaik:
			jarak_terbaik = skor
			arah_terbaik = kandidat
	return arah_terbaik


func _on_catch_area_body_entered(body: Node3D) -> void:
	if is_chasing and not is_stunned and body == target:
		_tangkap_pemain()


func _tangkap_pemain() -> void:
	if _caught:
		return
	_caught = true
	is_chasing = false
	velocity = Vector3.ZERO
	if is_instance_valid(catch_area):
		catch_area.set_deferred("monitoring", false)
	set_physics_process(false)
	GameManager.tampilkan_subtitle("KAMU TERTANGKAP...", 1.5)
	GameManager.picu_jumpscare_layar(0.85)
	get_tree().create_timer(1.5).timeout.connect(_ulang_setelah_tangkap, CONNECT_ONE_SHOT)


func _ulang_setelah_tangkap() -> void:
	if not is_inside_tree():
		return
	GameManager.reset_semua_progres()
	GameManager.minta_ganti_level("res://scenes/levels/PrologWorld.tscn")


func _set_visual_layers(layer_mask: int) -> void:
	for child: Node in find_children("*", "VisualInstance3D", true, false):
		var visual: VisualInstance3D = child as VisualInstance3D
		if is_instance_valid(visual):
			visual.layers = layer_mask
