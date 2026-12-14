class_name NeighborhoodInfrastructureBuilder
extends RefCounted

var output_root: Node3D
var geometry: NeighborhoodGeometryFactory
var road_width: float
var _left_power_poles: Array[Vector3] = []
var _right_power_poles: Array[Vector3] = []
var _cable_transforms: Array[Transform3D] = []
var _mission_clearance_checker: Callable

const MAX_POWER_CABLE_SPAN_METERS: float = 52.0


func configure(root: Node3D, geometry_factory: NeighborhoodGeometryFactory, width: float, clearance_checker: Callable = Callable()) -> void:
	output_root = root
	geometry = geometry_factory
	road_width = width
	_mission_clearance_checker = clearance_checker


func build_power_pole(sisi: float, z_pos: float, lampu_nyala: bool, berkedip: bool = false, intensitas_lampu: float = 2.2) -> void:
	# Tiang dipindah ke bahu luar agar tidak berdiri di tengah jalur pejalan kaki.
	var pos_x := sisi * ((road_width * 0.5) + 3.35)
	if sisi < 0.0:
		_left_power_poles.append(Vector3(pos_x, 6.0, z_pos))
	else:
		_right_power_poles.append(Vector3(pos_x, 6.0, z_pos))
	var suffix := "%s_%d" % ["Kanan" if sisi > 0.0 else "Kiri", roundi(absf(z_pos) * 10.0)]
	geometry.create_box("TiangListrik_%s" % suffix, Vector3(pos_x, 3.0, z_pos), Vector3(0.18, 6.0, 0.18), Color("#4a4a4f"), true)
	var arm := MeshInstance3D.new()
	arm.name = "LenganLampuJalan_%s" % suffix
	var arm_mesh := BoxMesh.new()
	arm_mesh.size = Vector3(0.92, 0.08, 0.08)
	arm.mesh = arm_mesh
	arm.position = Vector3(pos_x - (sisi * 0.38), 5.76, z_pos)
	arm.material_override = geometry.create_material(Color("#4a4a4f"))
	output_root.add_child(arm)

	# Palang isolator sederhana memperjelas siluet tiang listrik desa.
	var crossarm := MeshInstance3D.new()
	crossarm.name = "PalangIsolator_%s" % suffix
	var crossarm_mesh := BoxMesh.new()
	crossarm_mesh.size = Vector3(1.22, 0.11, 0.16)
	crossarm.mesh = crossarm_mesh
	crossarm.position = Vector3(pos_x, 5.12, z_pos)
	crossarm.material_override = geometry.create_material(Color("#514d46"), "res://assets/textures/world/weathered_wood.png")
	output_root.add_child(crossarm)
	for insulator_index in range(3):
		var insulator := MeshInstance3D.new()
		insulator.name = "Isolator_%s_%d" % [suffix, insulator_index]
		var insulator_mesh := CylinderMesh.new()
		insulator_mesh.top_radius = 0.075
		insulator_mesh.bottom_radius = 0.11
		insulator_mesh.height = 0.24
		insulator_mesh.radial_segments = 5
		insulator.mesh = insulator_mesh
		insulator.position = Vector3(pos_x - 0.42 + float(insulator_index) * 0.42, 5.29, z_pos)
		insulator.material_override = geometry.create_material(Color("#77766d"))
		output_root.add_child(insulator)

	if lampu_nyala:
		build_street_light(Vector3(pos_x - (sisi * 0.8), 5.62, z_pos), berkedip, intensitas_lampu)


func build_street_light(pos_bohlam: Vector3, berkedip: bool = false, intensitas: float = 2.2) -> void:
	var suffix := str(roundi(absf(pos_bohlam.z) * 10.0))
	var bohlam := MeshInstance3D.new()
	bohlam.name = "BohlamJalan_%s" % suffix
	var box := BoxMesh.new()
	box.size = Vector3(0.35, 0.12, 0.22)
	bohlam.mesh = box
	bohlam.position = pos_bohlam
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#ffb35c")
	material.emission_enabled = true
	material.emission = Color("#ff9838")
	material.emission_energy_multiplier = lerpf(0.9, 1.75, clampf(intensitas / 1.8, 0.0, 1.0))
	bohlam.material_override = material
	output_root.add_child(bohlam)

	var lampu := OmniLight3D.new()
	lampu.name = "LampuJalan_%s" % suffix
	lampu.position = pos_bohlam - Vector3(0.0, 0.25, 0.0)
	lampu.light_color = Color("#ff9d42")
	lampu.light_energy = intensitas
	lampu.omni_range = lerpf(6.8, 10.5, clampf(intensitas / 1.8, 0.0, 1.0))
	lampu.shadow_enabled = false
	output_root.add_child(lampu)
	if berkedip:
		var tween := lampu.create_tween().set_loops()
		tween.tween_property(lampu, "light_energy", 0.2, 0.08)
		tween.tween_property(lampu, "light_energy", intensitas, 0.12)
		tween.tween_interval(randf_range(1.2, 2.8))

	if posmod(roundi(absf(pos_bohlam.z) / 24.0), 2) != 0:
		return
	var fireflies := GPUParticles3D.new()
	fireflies.name = "LaronDiBawahLampu_%s" % suffix
	fireflies.position = pos_bohlam + Vector3(0.0, -1.5, 0.0)
	fireflies.amount = 4
	fireflies.lifetime = 2.2
	var process_material := ParticleProcessMaterial.new()
	process_material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process_material.emission_box_extents = Vector3(1.1, 0.65, 1.1)
	process_material.direction = Vector3.UP
	process_material.spread = 180.0
	process_material.gravity = Vector3(0.0, -0.04, 0.0)
	process_material.initial_velocity_min = 0.08
	process_material.initial_velocity_max = 0.28
	process_material.scale_min = 0.32
	process_material.scale_max = 0.72
	process_material.color = Color("#d9efa0")
	fireflies.process_material = process_material
	var firefly_mesh := SphereMesh.new()
	firefly_mesh.radius = 0.035
	firefly_mesh.height = 0.07
	firefly_mesh.radial_segments = 4
	firefly_mesh.rings = 2
	fireflies.draw_pass_1 = firefly_mesh
	var firefly_material := StandardMaterial3D.new()
	firefly_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	firefly_material.albedo_color = Color("#d9efa0")
	firefly_material.emission_enabled = true
	firefly_material.emission = Color("#b8dc6b")
	firefly_material.emission_energy_multiplier = 1.2
	fireflies.material_override = firefly_material
	output_root.add_child(fireflies)


func connect_power_lines() -> void:
	_cable_transforms.clear()
	for pole_side in range(2):
		var pole_list: Array[Vector3] = _left_power_poles if pole_side == 0 else _right_power_poles
		var ordered_poles: Array[Vector3] = pole_list.duplicate()
		ordered_poles.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.z > b.z)
		for index in range(ordered_poles.size() - 1):
			var span_start_z: float = ordered_poles[index].z
			var span_finish_z: float = ordered_poles[index + 1].z
			var span_length: float = absf(span_finish_z - span_start_z)
			# Tiang normal berjarak 48 m pada sisi jalan yang sama. Hubungkan bentangan
			# tersebut, tetapi tetap kosongkan seluruh span yang melintasi zona misi.
			if span_length > MAX_POWER_CABLE_SPAN_METERS:
				continue
			var side_value: float = -1.0 if pole_side == 0 else 1.0
			if _span_crosses_mission_clearance(span_start_z, span_finish_z, side_value):
				continue
			var start := ordered_poles[index] + Vector3(0, 0.2, 0)
			var finish := ordered_poles[index + 1] + Vector3(0, 0.2, 0)
			for cable_offset in [0.0, -0.42]:
				var a := start + Vector3(0, cable_offset, 0)
				var b := finish + Vector3(0, cable_offset, 0)
				var sag: float = clampf(a.distance_to(b) * 0.022, 0.25, 0.65)
				var previous := a
				for segment_index in range(1, 7):
					var t := float(segment_index) / 6.0
					var current := a.lerp(b, t)
					current.y -= sin(t * PI) * sag
					build_power_cable(previous, current)
					previous = current
	_flush_power_cable_multimesh()


func _span_crosses_mission_clearance(start_z: float, finish_z: float, side: float) -> bool:
	if not _mission_clearance_checker.is_valid():
		return false
	var span_length: float = absf(finish_z - start_z)
	var sample_count: int = maxi(1, ceili(span_length / 4.0))
	for sample_index in range(sample_count + 1):
		var t: float = float(sample_index) / float(sample_count)
		var sample_z: float = lerpf(start_z, finish_z, t)
		if bool(_mission_clearance_checker.call(sample_z, side)):
			return true
	return false


func build_power_cable(start: Vector3, finish: Vector3) -> void:
	# Unit-cylinder instances are accumulated, then drawn in chunked MultiMeshes.
	# No physics node is created for electrical cables.
	var direction := finish - start
	var cable_length: float = direction.length()
	if cable_length <= 0.001:
		return
	var cable_basis := Basis(Quaternion(Vector3.UP, direction / cable_length)).scaled(Vector3(1.0, cable_length, 1.0))
	_cable_transforms.append(Transform3D(cable_basis, (start + finish) * 0.5))


func _flush_power_cable_multimesh() -> void:
	if _cable_transforms.is_empty():
		return
	var chunks: Dictionary = {}
	for cable_transform: Transform3D in _cable_transforms:
		var chunk_index: int = maxi(0, int(floor(absf(cable_transform.origin.z) / 80.0)))
		if not chunks.has(chunk_index):
			chunks[chunk_index] = []
		var chunk_items: Array = chunks[chunk_index]
		chunk_items.append(cable_transform)
		chunks[chunk_index] = chunk_items
	var cable_mesh := CylinderMesh.new()
	cable_mesh.top_radius = 0.022
	cable_mesh.bottom_radius = 0.022
	cable_mesh.height = 1.0
	cable_mesh.radial_segments = 5
	var cable_material := geometry.create_material(Color("#20262b"))
	for chunk_variant: Variant in chunks.keys():
		var chunk_index: int = int(chunk_variant)
		var chunk_transforms: Array = chunks[chunk_index]
		var multi_mesh := MultiMesh.new()
		multi_mesh.transform_format = MultiMesh.TRANSFORM_3D
		multi_mesh.mesh = cable_mesh
		multi_mesh.instance_count = chunk_transforms.size()
		for transform_index in range(chunk_transforms.size()):
			multi_mesh.set_instance_transform(transform_index, chunk_transforms[transform_index])
		# Extra Z padding accounts for the half-length of spans crossing chunk boundaries.
		var z_min: float = -float(chunk_index + 1) * 80.0 - 8.0
		var z_max: float = -float(chunk_index) * 80.0 + 8.0
		multi_mesh.custom_aabb = AABB(Vector3(-12.0, 4.4, z_min), Vector3(24.0, 3.5, z_max - z_min))
		var cable_batch := MultiMeshInstance3D.new()
		cable_batch.name = "KabelListrikBatch_%02d" % chunk_index
		cable_batch.multimesh = multi_mesh
		cable_batch.material_override = cable_material
		cable_batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		output_root.add_child(cable_batch)
