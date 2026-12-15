class_name NeighborhoodAtmosphereBuilder
extends RefCounted

var output_root: Node3D


func configure(root: Node3D) -> void:
	output_root = root


func build_ground_mist() -> void:
	# Empat bank kabut memakai kepadatan dan ukuran berbeda agar jarak desa-ke-hutan terasa bertahap.
	# Jumlah node tetap empat; variasi dilakukan lewat parameter partikel, bukan menambah emitter.
	var particle_amounts: Array[int] = [8, 12, 16, 18]
	var lifetimes: Array[float] = [7.0, 8.0, 9.0, 10.0]
	var extents: Array[Vector3] = [
		Vector3(7.5, 0.22, 10.0),
		Vector3(8.5, 0.26, 12.0),
		Vector3(10.0, 0.32, 15.0),
		Vector3(11.0, 0.36, 17.0)
	]
	var alphas: Array[float] = [0.045, 0.06, 0.078, 0.09]
	var mist_z_positions: Array[float] = [-286.0, -388.0, -548.0, -646.0]
	for bank_index in range(4):
		var mist := GPUParticles3D.new()
		mist.name = "KabutRendah_%d" % bank_index
		mist.position = Vector3(0.0, 0.25 + float(bank_index) * 0.04, mist_z_positions[bank_index])
		mist.amount = particle_amounts[bank_index]
		mist.lifetime = lifetimes[bank_index]
		mist.speed_scale = 0.78 + float(bank_index) * 0.06
		mist.visibility_aabb = AABB(Vector3(-14, -1, -18), Vector3(28, 4, 36))
		var process := ParticleProcessMaterial.new()
		process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		process.emission_box_extents = extents[bank_index]
		process.direction = Vector3.RIGHT
		process.spread = 18.0
		process.gravity = Vector3.ZERO
		process.initial_velocity_min = 0.055 + float(bank_index) * 0.008
		process.initial_velocity_max = 0.16 + float(bank_index) * 0.018
		process.angular_velocity_min = -2.2
		process.angular_velocity_max = 2.2
		process.scale_min = 0.8 + float(bank_index) * 0.06
		process.scale_max = 1.45 + float(bank_index) * 0.1
		process.color = Color(0.57, 0.64, 0.72, alphas[bank_index])
		mist.process_material = process
		var cloud := SphereMesh.new()
		cloud.radius = 0.68 + float(bank_index) * 0.09
		cloud.height = 0.26 + float(bank_index) * 0.025
		cloud.radial_segments = 6
		cloud.rings = 3
		var cloud_mat := StandardMaterial3D.new()
		cloud_mat.albedo_color = Color(0.57, 0.64, 0.72, alphas[bank_index])
		cloud_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		cloud_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		cloud_mat.roughness = 1.0
		cloud.material = cloud_mat
		mist.draw_pass_1 = cloud
		output_root.add_child(mist)


func build_radio() -> AudioStreamPlayer3D:
	var radio := AudioStreamPlayer3D.new()
	radio.name = "RadioTVSamar"
	radio.position = Vector3(9.0, 1.5, -28.0)
	radio.max_distance = 14.0
	radio.volume_db = -22.0
	var radio_path := "res://assets/audio/ambience/radio_tv.ogg"
	if ResourceLoader.exists(radio_path):
		radio.stream = load(radio_path) as AudioStream
	if radio.stream == null:
		radio.stream = AudioManager.get_audio_fallback("ambience", "radio_tv.ogg")
	if radio.stream is AudioStreamOggVorbis:
		(radio.stream as AudioStreamOggVorbis).loop = true
	elif radio.stream is AudioStreamWAV:
		(radio.stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
		(radio.stream as AudioStreamWAV).loop_begin = 0
		(radio.stream as AudioStreamWAV).loop_end = int((radio.stream as AudioStreamWAV).data.size() / 2)
	output_root.add_child(radio)
	if radio.stream != null:
		radio.play()
	return radio
