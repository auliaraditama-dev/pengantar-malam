class_name NeighborhoodAtmosphereBuilder
extends RefCounted

var output_root: Node3D


func configure(root: Node3D) -> void:
	output_root = root


func build_ground_mist() -> void:
	# Low, sparse mist banks add depth while staying below the player's sight line.
	for bank_index in range(4):
		var mist := GPUParticles3D.new()
		mist.name = "KabutRendah_%d" % bank_index
		mist.position = Vector3(0.0, 0.28, -270.0 - float(bank_index) * 78.0)
		mist.amount = 18
		mist.lifetime = 9.0
		mist.visibility_aabb = AABB(Vector3(-12, -1, -16), Vector3(24, 4, 32))
		var process := ParticleProcessMaterial.new()
		process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		process.emission_box_extents = Vector3(10.0, 0.32, 14.0)
		process.direction = Vector3.RIGHT
		process.spread = 18.0
		process.gravity = Vector3.ZERO
		process.initial_velocity_min = 0.08
		process.initial_velocity_max = 0.24
		process.angular_velocity_min = -3.0
		process.angular_velocity_max = 3.0
		process.scale_min = 0.9
		process.scale_max = 1.8
		process.color = Color(0.57, 0.64, 0.72, 0.11)
		mist.process_material = process
		var cloud := SphereMesh.new()
		cloud.radius = 0.8
		cloud.height = 0.3
		cloud.radial_segments = 6
		cloud.rings = 3
		var cloud_mat := StandardMaterial3D.new()
		cloud_mat.albedo_color = Color(0.57, 0.64, 0.72, 0.1)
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
	output_root.add_child(radio)
	if radio.stream != null:
		radio.play()
	return radio
