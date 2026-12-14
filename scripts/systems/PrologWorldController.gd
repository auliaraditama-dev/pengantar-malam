extends Node3D

const ROAD_STOP_SCRIPT: Script = preload("res://scripts/systems/PrologRoadStop.gd")
const POS_RONDA_MOTOR_SPAWN_LOCAL: Vector3 = Vector3(2.8, 0.0, 4.5)
const POS_RONDA_PLAYER_SPAWN_LOCAL: Vector3 = Vector3(0.0, 0.0, 4.5)
const PLAYER_MOTOR_PARKING_DISTANCE: float = 2.0

@onready var player: CharacterBody3D = $Player
@onready var motor: CharacterBody3D = $MotorHonda
@onready var zona_gudang: Node3D = $Zona1_GudangEkspedisi
@onready var zona_bu_ratna: Node3D = $Zona2_GangKontrakan
@onready var zona_pos: Node3D = $Zona3_PosRonda
@onready var zona_rumah: Node3D = $Zona4_RumahTua
@onready var breakdown_area: Area3D = $CutsceneMogokArea

var _palang_pos: StaticBody3D
var _palang_rumah: StaticBody3D
var _zone_mood_id: int = -1
var _zone_mood_tween: Tween


func _ready() -> void:
	MissionManager.start_prolog()
	AudioManager.set_ambience("malam_jangkrik.ogg")
	if not MissionManager.prolog_stage_completed.is_connected(_on_prolog_stage_completed):
		MissionManager.prolog_stage_completed.connect(_on_prolog_stage_completed)
	if not breakdown_area.is_connected("delivery_area_ready", _on_old_house_delivery_area_ready):
		breakdown_area.connect("delivery_area_ready", _on_old_house_delivery_area_ready)
	_setup_langit_dan_cahaya_malam()
	_pasangkan_lampu_gudang(Vector3(10.0, 0.0, 0.0), Vector3(2.8, 0.0, 11.0))
	_configure_cameras()
	_create_road_stop("BuRatnaArrival", Vector3(0.0, 1.0, -172.0), 1)
	_create_road_stop("PosRondaArrival", Vector3(5.0, 1.0, -340.0), 3)
	_create_road_barriers()
	_restore_checkpoint()
	_set_zone_mood_for_progress(MissionManager.prolog_progress)


func _exit_tree() -> void:
	if is_instance_valid(GameManager) and MissionManager.prolog_stage_completed.is_connected(_on_prolog_stage_completed):
		MissionManager.prolog_stage_completed.disconnect(_on_prolog_stage_completed)
	if is_instance_valid(breakdown_area) and breakdown_area.is_connected("delivery_area_ready", _on_old_house_delivery_area_ready):
		breakdown_area.disconnect("delivery_area_ready", _on_old_house_delivery_area_ready)
	var world_env: WorldEnvironment = get_node_or_null("WorldEnvironment") as WorldEnvironment
	if is_instance_valid(world_env):
		world_env.environment = null


func _setup_langit_dan_cahaya_malam() -> void:
	var world_env: WorldEnvironment = get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_env == null:
		world_env = WorldEnvironment.new()
		world_env.name = "WorldEnvironment"
		add_child(world_env)

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.background_color = Color("#050508")
	var sky := Sky.new()
	var sky_mat := ShaderMaterial.new()
	var night_shader: Shader = load("res://shaders/psx_night_sky.gdshader") as Shader
	if night_shader != null:
		sky_mat.shader = night_shader
		sky.sky_material = sky_mat
		env.sky = sky
	else:
		env.background_mode = Environment.BG_COLOR
		push_error("Shader langit malam tidak ditemukan atau gagal dimuat.")

	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#1e2638")
	env.ambient_light_energy = 0.55
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color("#0c1018")
	env.fog_density = 0.56
	env.fog_depth_begin = 8.5
	env.fog_depth_end = 25.0
	env.fog_depth_curve = 1.25
	env.fog_sky_affect = 0.18
	world_env.environment = env

	var moon_light: DirectionalLight3D = get_node_or_null("CahayaBulan") as DirectionalLight3D
	if moon_light == null:
		moon_light = DirectionalLight3D.new()
		moon_light.name = "CahayaBulan"
		add_child(moon_light)
	moon_light.light_color = Color("#7a94c2")
	moon_light.light_energy = 0.38
	moon_light.rotation_degrees = Vector3(-32.0, -25.0, 0.0)
	moon_light.shadow_enabled = true
	moon_light.directional_shadow_max_distance = 72.0
	moon_light.shadow_bias = 0.055


func set_zone_visual_mood(zone_id: int) -> void:
	var world_env := get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_env == null or world_env.environment == null or zone_id == _zone_mood_id:
		return
	var env: Environment = world_env.environment
	var ambient_color: Color
	var ambient_energy: float
	var fog_color: Color
	var fog_density: float
	var fog_start: float
	var fog_end: float
	match zone_id:
		1: # Gudang: bias baja kehijauan; neon tetap menjadi sumber kontras utama.
			ambient_color = Color("#253236")
			ambient_energy = 0.5
			fog_color = Color("#11191c")
			fog_density = 0.46
			fog_start = 10.0
			fog_end = 26.0
		2: # Gang Bu Ratna: biru malam di luar, pendar TV dan lampu rumah lokal.
			ambient_color = Color("#293449")
			ambient_energy = 0.52
			fog_color = Color("#0d121c")
			fog_density = 0.54
			fog_start = 9.0
			fog_end = 25.0
		3: # Sukamati: kabut biru lebih terasa, lampu pos tetap kuning redup.
			ambient_color = Color("#24334a")
			ambient_energy = 0.47
			fog_color = Color("#0b1220")
			fog_density = 0.66
			fog_start = 7.5
			fog_end = 23.5
		4: # Rumah tua: nilai ambient terendah; flash dan lampu motor menjadi jangkar.
			ambient_color = Color("#161b29")
			ambient_energy = 0.4
			fog_color = Color("#090d15")
			fog_density = 0.76
			fog_start = 6.5
			fog_end = 21.5
		_:
			return
	if _zone_mood_tween != null and _zone_mood_tween.is_running():
		_zone_mood_tween.kill()
	_zone_mood_id = zone_id
	_zone_mood_tween = create_tween().set_parallel(true)
	_zone_mood_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_zone_mood_tween.tween_property(env, "ambient_light_color", ambient_color, 1.4)
	_zone_mood_tween.tween_property(env, "ambient_light_energy", ambient_energy, 1.4)
	_zone_mood_tween.tween_property(env, "fog_light_color", fog_color, 1.4)
	_zone_mood_tween.tween_property(env, "fog_density", fog_density, 1.4)
	_zone_mood_tween.tween_property(env, "fog_depth_begin", fog_start, 1.4)
	_zone_mood_tween.tween_property(env, "fog_depth_end", fog_end, 1.4)


func _set_zone_mood_for_progress(progress: int) -> void:
	var zone_id: int = 1
	if progress > 0 and progress <= 2:
		zone_id = 2
	elif progress > 2 and progress <= 4:
		zone_id = 3
	elif progress > 4:
		zone_id = 4
	set_zone_visual_mood(zone_id)


func _pasangkan_lampu_gudang(pusat_gudang: Vector3, pos_motor: Vector3) -> void:
	for offset_z: float in [-3.5, 3.5]:
		var neon_pos: Vector3 = pusat_gudang + Vector3(0.0, 4.1, offset_z)
		_buat_tabung_neon(neon_pos, Color("#d7e8df"), 2.1, 12.0)

	var lampu_admin := OmniLight3D.new()
	lampu_admin.name = "LampuMejaAdmin"
	lampu_admin.position = pusat_gudang + Vector3(4.5, 2.6, 4.5)
	lampu_admin.light_color = Color("#ffbe6b")
	lampu_admin.light_energy = 1.2
	lampu_admin.omni_range = 6.5
	lampu_admin.shadow_enabled = false
	add_child(lampu_admin)

	var lampu_teras := OmniLight3D.new()
	lampu_teras.name = "LampuKanopiGudang"
	lampu_teras.position = pos_motor + Vector3(0.0, 3.2, 0.0)
	lampu_teras.light_color = Color("#ffa84c")
	lampu_teras.light_energy = 1.75
	lampu_teras.omni_range = 8.0
	lampu_teras.shadow_enabled = false
	add_child(lampu_teras)


func _buat_tabung_neon(pos: Vector3, warna: Color, energi: float, jangkauan: float) -> void:
	var suffix: String = str(roundi(absf(pos.z) * 10.0))
	var mesh_inst := MeshInstance3D.new()
	mesh_inst.name = "TabungNeonGudang_%s" % suffix
	var box := BoxMesh.new()
	box.size = Vector3(1.6, 0.08, 0.18)
	mesh_inst.mesh = box
	mesh_inst.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = warna
	mat.emission_enabled = true
	mat.emission = warna
	mat.emission_energy_multiplier = 2.0
	mesh_inst.material_override = mat
	add_child(mesh_inst)

	var light := OmniLight3D.new()
	light.name = "LampuNeonGudang_%s" % suffix
	light.position = pos - Vector3(0.0, 0.25, 0.0)
	light.light_color = warna
	light.light_energy = energi
	light.omni_range = jangkauan
	light.shadow_enabled = false
	add_child(light)
	if pos.z > 1.0:
		var flicker := light.create_tween().set_loops()
		flicker.tween_interval(randf_range(2.8, 5.5))
		flicker.tween_property(light, "light_energy", energi * 0.88, 0.045)
		flicker.tween_property(light, "light_energy", energi, 0.075)
		flicker.tween_interval(randf_range(0.08, 0.2))
		flicker.tween_property(light, "light_energy", energi * 0.52, 0.055)
		flicker.tween_property(light, "light_energy", energi, 0.095)


func _configure_cameras() -> void:
	var player_camera: Camera3D = player.call("get_camera_reference") as Camera3D
	if player_camera != null:
		player_camera.far = 26.0
	var bike_camera: Camera3D = motor.call("get_camera_reference") as Camera3D
	if bike_camera != null:
		bike_camera.far = 26.0
	var cutscene_camera: Camera3D = get_node_or_null("CutsceneMogokArea/CutsceneCamera") as Camera3D
	if cutscene_camera != null:
		cutscene_camera.far = 26.0


func _create_road_stop(stop_name: String, stop_position: Vector3, expected_progress: int) -> void:
	var stop_area := Area3D.new()
	stop_area.name = stop_name
	stop_area.position = stop_position
	stop_area.collision_layer = 0
	stop_area.collision_mask = 1
	stop_area.set_script(ROAD_STOP_SCRIPT)
	stop_area.set("expected_progress", expected_progress)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(38.0, 3.0, 8.0)
	collision.shape = shape
	stop_area.add_child(collision)
	add_child(stop_area)


func _create_road_barriers() -> void:
	_palang_pos = _create_road_barrier("PalangMenujuPosRonda", -280.0)
	_palang_rumah = _create_road_barrier("PalangMenujuRumahTua", -420.0)
	_update_road_barriers()


func _create_road_barrier(barrier_name: String, z_position: float) -> StaticBody3D:
	var barrier := StaticBody3D.new()
	barrier.name = barrier_name
	barrier.position = Vector3(0.0, 0.0, z_position)
	barrier.collision_layer = 1
	barrier.collision_mask = 1

	var warning_visuals := Node3D.new()
	warning_visuals.name = "Peringatan"
	barrier.add_child(warning_visuals)

	var visual := MeshInstance3D.new()
	visual.name = "Visual"
	visual.position.y = 1.22
	var bar_mesh := BoxMesh.new()
	bar_mesh.size = Vector3(14.0, 0.24, 0.42)
	visual.mesh = bar_mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#713d36")
	material.roughness = 1.0
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	visual.material_override = material
	warning_visuals.add_child(visual)

	# Reflective bands on the road barrier improve readability in the dark.
	for stripe_index in range(7):
		var stripe := MeshInstance3D.new()
		stripe.name = "PitaReflektif_%d" % stripe_index
		var stripe_mesh := BoxMesh.new()
		stripe_mesh.size = Vector3(0.44, 0.25, 0.45)
		stripe.mesh = stripe_mesh
		stripe.position = Vector3(-5.85 + float(stripe_index) * 1.95, 1.22, 0.0)
		var stripe_mat := StandardMaterial3D.new()
		stripe_mat.albedo_color = Color("#e2c18a") if stripe_index % 2 == 0 else Color("#9c4638")
		stripe_mat.roughness = 0.8
		stripe_mat.emission_enabled = true
		stripe_mat.emission = stripe_mat.albedo_color * 0.18
		stripe_mat.emission_energy_multiplier = 0.45
		stripe.material_override = stripe_mat
		warning_visuals.add_child(stripe)

	# Two concrete feet, warning board, and low red lamps.
	for side in [-1.0, 1.0]:
		var foot := MeshInstance3D.new()
		foot.name = "KakiPembatas_%s" % int(side)
		var foot_mesh := BoxMesh.new()
		foot_mesh.size = Vector3(0.9, 0.48, 0.8)
		foot.mesh = foot_mesh
		foot.position = Vector3(side * 6.15, 0.24, 0.0)
		var foot_mat := StandardMaterial3D.new()
		foot_mat.albedo_color = Color("#505154")
		foot_mat.roughness = 1.0
		foot.material_override = foot_mat
		warning_visuals.add_child(foot)

		var lamp := MeshInstance3D.new()
		lamp.name = "LampuPeringatan_%s" % int(side)
		var lamp_mesh := SphereMesh.new()
		lamp_mesh.radius = 0.12
		lamp_mesh.height = 0.24
		lamp_mesh.radial_segments = 7
		lamp_mesh.rings = 4
		lamp.mesh = lamp_mesh
		lamp.position = Vector3(side * 6.15, 0.66, 0.0)
		var lamp_mat := StandardMaterial3D.new()
		lamp_mat.albedo_color = Color("#e84c3d")
		lamp_mat.emission_enabled = true
		lamp_mat.emission = Color("#e84c3d")
		lamp_mat.emission_energy_multiplier = 1.4
		lamp.material_override = lamp_mat
		warning_visuals.add_child(lamp)

	var sign_board := MeshInstance3D.new()
	sign_board.name = "PapanRuteDitutup"
	var sign_mesh := BoxMesh.new()
	sign_mesh.size = Vector3(3.1, 0.92, 0.12)
	sign_board.mesh = sign_mesh
	sign_board.position = Vector3(0.0, 2.45, 0.0)
	var sign_mat := StandardMaterial3D.new()
	sign_mat.albedo_color = Color("#282d30")
	sign_mat.roughness = 0.96
	sign_board.material_override = sign_mat
	warning_visuals.add_child(sign_board)
	for support_side in [-1.0, 1.0]:
		var sign_support := MeshInstance3D.new()
		sign_support.name = "TiangPapanPenutupJalan_%s" % int(support_side)
		var support_mesh := BoxMesh.new()
		support_mesh.size = Vector3(0.12, 2.44, 0.14)
		sign_support.mesh = support_mesh
		sign_support.position = Vector3(support_side * 1.36, 1.22, -0.125)
		var support_mat := StandardMaterial3D.new()
		support_mat.albedo_color = Color("#4e5051")
		support_mat.roughness = 1.0
		sign_support.material_override = support_mat
		warning_visuals.add_child(sign_support)
		var foot := MeshInstance3D.new()
		foot.name = "TapakTiangPapanPenutupJalan_%s" % int(support_side)
		var foot_mesh := BoxMesh.new()
		foot_mesh.size = Vector3(0.3, 0.14, 0.3)
		foot.mesh = foot_mesh
		foot.position = Vector3(support_side * 1.36, 0.07, -0.125)
		foot.material_override = support_mat
		warning_visuals.add_child(foot)
	var label := Label3D.new()
	label.name = "TulisanRuteDitutup"
	label.text = "AKSES DITUTUP\nTUNGGU INSTRUKSI"
	label.position = Vector3(0.0, 2.48, 0.09)
	label.font_size = 22
	label.pixel_size = 0.005
	label.modulate = Color("#ead9b8")
	label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	warning_visuals.add_child(label)

	var collision := CollisionShape3D.new()
	collision.position.y = 1.25
	var shape := BoxShape3D.new()
	shape.size = Vector3(14.0, 2.5, 0.5)
	collision.shape = shape
	barrier.add_child(collision)
	add_child(barrier)
	return barrier


func _update_road_barriers() -> void:
	_set_barrier_open(_palang_pos, MissionManager.prolog_progress >= 3)
	_set_barrier_open(_palang_rumah, MissionManager.prolog_progress >= 5)


func _set_barrier_open(barrier: StaticBody3D, is_open: bool) -> void:
	if not is_instance_valid(barrier):
		return
	var warning_visuals := barrier.get_node_or_null("Peringatan") as Node3D
	if warning_visuals != null:
		warning_visuals.visible = not is_open
	barrier.set_deferred("collision_layer", 0 if is_open else 1)
	barrier.set_deferred("collision_mask", 0 if is_open else 1)


func motor_di_balik_pembatas(z_target: float) -> bool:
	if z_target < -280.0 and MissionManager.prolog_progress < 3:
		return true
	if z_target < -420.0 and MissionManager.prolog_progress < 5:
		return true
	return false


func _restore_checkpoint() -> void:
	for zone: Node3D in [zona_gudang, zona_bu_ratna, zona_pos, zona_rumah]:
		zone.call("deactivate")
	if MissionManager.gudang_sudah_digembok:
		# The warehouse builder reconstructs default-open door leaves on every scene load.
		# Reapply the persisted mission state to visuals and collision before gameplay resumes.
		zona_gudang.call("restore_warehouse_lock_state")
	motor.remove_meta("motor_mogok")
	motor.global_position = Vector3(2.8, 0.0, 11.0)
	motor.global_rotation = Vector3.ZERO
	motor.set("sedang_dikendarai", false)
	motor.set("sedang_cutscene_jalan", false)

	match MissionManager.prolog_progress:
		0:
			MissionManager.restore_checkpoint_mission_state(0)
			motor.call("sync_cargo_display")
			player.global_position = zona_gudang.to_global(Vector3(0.0, 0.0, 2.4))
			player.global_rotation = Vector3(0.0, PI, 0.0)
			zona_gudang.call("activate")
		1:
			motor.global_position = Vector3(2.8, 0.0, 11.0)
			_place_player_by_motor()
		2:
			motor.global_position = Vector3(-3.0, 0.0, -174.0)
			_place_player_by_motor()
			zona_bu_ratna.call("activate")
			MissionManager.buka_tujuan_paket()
		3:
			motor.global_position = Vector3(-3.0, 0.0, -174.0)
			_place_player_by_motor()
		4:
			# Park on the open right shoulder of the Pos Ronda zone, clear of both signboards.
			motor.global_position = zona_pos.to_global(POS_RONDA_MOTOR_SPAWN_LOCAL)
			motor.global_rotation = Vector3(0.0, zona_pos.global_rotation.y, 0.0)
			player.global_position = zona_pos.to_global(POS_RONDA_PLAYER_SPAWN_LOCAL)
			player.global_rotation = Vector3(0.0, zona_pos.global_rotation.y, 0.0)
			zona_pos.call("activate")
		5:
			# Keep the bike at the same safe parking bay after the Pos Ronda event is complete.
			motor.global_position = zona_pos.to_global(POS_RONDA_MOTOR_SPAWN_LOCAL)
			motor.global_rotation = Vector3(0.0, zona_pos.global_rotation.y, 0.0)
			_place_player_by_motor()
		_:
			motor.global_position = zona_rumah.to_global(Vector3(0.0, 0.0, 11.2))
			motor.set_meta("motor_mogok", true)
			MissionManager.restore_checkpoint_mission_state(6)
			motor.call("sync_cargo_display")
			player.global_position = zona_rumah.to_global(Vector3(-0.8, 0.0, -8.2))
			player.global_rotation = Vector3.ZERO
			zona_rumah.call("activate")
			zona_rumah.call("restore_escape_state")
	_update_road_barriers()
	if motor.has_method("set_last_safe_transform_to_current"):
		# MotorController._ready ran before this checkpoint-specific transform was applied.
		# Make R recover to the restored location, never to the original warehouse spawn.
		motor.call("set_last_safe_transform_to_current")


func _place_player_by_motor() -> void:
	var parking_offset: Vector3 = motor.global_basis * Vector3(-PLAYER_MOTOR_PARKING_DISTANCE, 0.0, 0.0)
	player.global_position = motor.global_position + parking_offset
	player.global_rotation = Vector3(0.0, motor.global_rotation.y, 0.0)


func _on_prolog_stage_completed(stage: int) -> void:
	match stage:
		1:
			zona_gudang.call("deactivate")
		2:
			zona_bu_ratna.call("activate")
			MissionManager.buka_tujuan_paket()
		3:
			zona_bu_ratna.call("deactivate")
		4:
			zona_pos.call("activate")
		5:
			zona_pos.call("deactivate")
		6:
			zona_rumah.call("activate")
		7:
			zona_rumah.call("activate")
	_update_road_barriers()
	var next_zone: int = 2 if stage <= 2 else (3 if stage <= 4 else 4)
	set_zone_visual_mood(next_zone)


func _on_old_house_delivery_area_ready() -> void:
	if MissionManager.prolog_progress == 5 and MissionManager.get_tujuan_aktif() == "Rumah Tua":
		zona_rumah.call("activate")


func _on_road_stop_entered(expected_progress: int, entrant: Node3D) -> bool:
	if not is_instance_valid(entrant):
		return false
	var motor_dikendarai: bool = motor.get("sedang_dikendarai") == true
	if entrant == motor:
		if not motor_dikendarai:
			return false
	elif entrant.is_in_group("player"):
		if motor_dikendarai or motor.global_position.distance_to(entrant.global_position) > 18.0:
			return false
	else:
		return false
	if expected_progress == 1 and MissionManager.prolog_progress == 1:
		MissionManager.complete_stage(2)
		MissionManager.buka_tujuan_paket()
		GameManager.tampilkan_subtitle("Perumahan Bu Ratna. Parkir di tepi jalan, turun, lalu ambil paket atas namanya dari jok.", 5.0)
		return true
	if expected_progress == 3 and MissionManager.prolog_progress == 3:
		MissionManager.complete_stage(4)
		GameManager.tampilkan_subtitle("Desa Sukamati. Periksa rumah kosong di samping pos ronda, lalu sorot atapnya dengan kamera HP.", 5.0)
		return true
	return false

