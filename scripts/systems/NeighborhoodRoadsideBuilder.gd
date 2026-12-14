class_name NeighborhoodRoadsideBuilder
extends RefCounted

const INTERACTABLE_PROP_SCRIPT: Script = preload("res://scripts/systems/InteractableProp.gd")
const CHARACTER_FACTORY: Script = preload("res://scripts/systems/HumanoidVisualFactory.gd")

var output_root: Node3D
var geometry: NeighborhoodGeometryFactory
var road_length: float
var road_width: float
var asphalt_texture_path: String
var interaction_callback: Callable
var mission_clearance_checker: Callable
var _occupied_spots: Array[Vector2] = []


func configure(root: Node3D, geometry_factory: NeighborhoodGeometryFactory, length: float, width: float, asphalt_texture: String, on_interaction: Callable, clearance_checker: Callable = Callable()) -> void:
	output_root = root
	geometry = geometry_factory
	road_length = length
	road_width = width
	asphalt_texture_path = asphalt_texture
	interaction_callback = on_interaction
	mission_clearance_checker = clearance_checker
	_occupied_spots.clear()


func build_road_surface() -> void:
	var _concrete_mat := geometry.create_material(Color("#666a69"), "res://assets/textures/world/concrete_worn.png", Vector3(0.7, 0.7, 0.7))
	var amber_reflect_mat := _create_emissive_material(Color("#bb9b58"), Color("#493a22"), 0.35)

	# Daftarkan zona bangunan utama agar properti tambahan tetap berjarak aman.
	_register_prop_spot(1.0, -50.0)   # Warung Pak Darto
	_register_prop_spot(1.0, -480.0)  # Halaman Rumah Tua

	# Garis tepi, drainase, dan kedua bibir trotoar memiliki bukaan di akses kawasan.
	for side: float in [-1.0, 1.0]:
		var access_intervals: Array[Vector2] = _road_access_intervals(side)
		_build_segmented_roadside_feature("GarisTepiJalan_%s" % int(side), side * (road_width * 0.5 - 0.22), 0.017, 0.08, 0.025, Color("#c5c0aa"), "", access_intervals)
		_build_segmented_roadside_feature("SaluranAir_%s" % int(side), side * 6.65, -0.02, 0.48, 0.1, Color("#292f30"), "res://assets/textures/world/concrete_worn.png", access_intervals)
		_build_segmented_roadside_feature("KurbDalamTrotoar_%s" % int(side), side * (road_width * 0.5 + 0.08), 0.06, 0.16, 0.12, Color("#777879"), "res://assets/textures/world/concrete_worn.png", access_intervals)
		_build_segmented_roadside_feature("BibirTrotoar_%s" % int(side), side * 6.36, 0.07, 0.22, 0.28, Color("#66686a"), "res://assets/textures/world/concrete_worn.png", access_intervals)

	# Kelompokkan detail kecil ke MultiMesh per 80 m. Bentuk dan posisi tetap,
	# tetapi ratusan MeshInstance3D individual diganti dengan sejumlah kecil batch.
	var reflector_transforms: Array[Transform3D] = []
	var paver_transforms: Array[Transform3D] = []
	var grate_transforms: Array[Transform3D] = []
	var grate_slot_transforms: Array[Transform3D] = []
	var paver_material := geometry.create_material(Color("#34383b"))
	var grate_slot_material := geometry.create_material(Color("#25292c"))
	for index in range(int(ceil(road_length / 10.0))):
		var z_line := -float(index) * 10.0 - 5.0
		if index % 4 == 0:
			for side: float in [-1.0, 1.0]:
				var reflector_pos := Vector3(side * (road_width * 0.5 - 0.48), 0.04, z_line)
				reflector_transforms.append(Transform3D(Basis(Vector3.UP, deg_to_rad(12.0)), reflector_pos))

	# Paver, sambungan ekspansi, dan kisi drainase memakai transformasi identik
	# dengan versi sebelumnya; semua material dibagi per jenis, bukan per mesh.
	for side: float in [-1.0, 1.0]:
		for index in range(int(ceil(road_length / 8.0))):
			var z_mid := -float(index) * 8.0 - 4.0
			if _is_road_access_opening(side, z_mid):
				continue
			paver_transforms.append(Transform3D(Basis.IDENTITY, Vector3(side * 4.95, 0.006, z_mid)))
			if index % 3 == 0:
				grate_transforms.append(Transform3D(Basis.IDENTITY, Vector3(side * 6.65, 0.035, z_mid)))
				for grate_line in range(4):
					var slot_z := z_mid - 0.32 + float(grate_line) * 0.21
					grate_slot_transforms.append(Transform3D(Basis.IDENTITY, Vector3(side * 6.65, 0.057, slot_z)))

	_add_box_multimesh_chunked("PakuJalan", Vector3(0.12, 0.055, 0.18), amber_reflect_mat, reflector_transforms)
	_add_box_multimesh_chunked("NatTrotoar", Vector3(2.35, 0.012, 0.045), paver_material, paver_transforms)
	_add_box_multimesh_chunked("KisiDrainase", Vector3(0.36, 0.035, 0.9), _concrete_mat, grate_transforms)
	_add_box_multimesh_chunked("SlotKisiDrainase", Vector3(0.3, 0.012, 0.045), grate_slot_material, grate_slot_transforms)

	# Retak, tambalan aspal dan genangan kecil diletakkan di luar jalur utama roda.
	var patch_positions: Array[Vector3] = [
		Vector3(-2.25, 0.012, -64.0), Vector3(1.85, 0.012, -104.0),
		Vector3(1.7, 0.012, -146.0), Vector3(-1.4, 0.012, -230.0),
		Vector3(-2.15, 0.012, -312.0), Vector3(2.3, 0.012, -372.0),
		Vector3(-2.0, 0.012, -435.0), Vector3(1.8, 0.012, -496.0),
		Vector3(1.25, 0.012, -548.0), Vector3(-2.1, 0.012, -594.0),
		Vector3(2.0, 0.012, -656.0), Vector3(-1.15, 0.012, -698.0)
	]
	for index in range(patch_positions.size()):
		if absf(patch_positions[index].z) > road_length - 8.0:
			continue
		var patch := geometry.create_visual_box("TambalanAspal_%d" % index, patch_positions[index], Vector3(0.78 + float(index % 2) * 0.25, 0.018, 1.2), geometry.create_material(Color("#292e33"), asphalt_texture_path), output_root)
		patch.rotation.y = deg_to_rad(float(index * 13 - 20))

	var puddle_positions: Array[Vector3] = [
		Vector3(-2.1, 0.015, -92.0), Vector3(2.25, 0.015, -196.0),
		Vector3(2.45, 0.015, -292.0), Vector3(-1.9, 0.015, -402.0),
		Vector3(-2.3, 0.015, -514.0), Vector3(2.2, 0.015, -572.0),
		Vector3(-2.4, 0.015, -674.0)
	]
	for puddle_data: Vector3 in puddle_positions:
		if absf(puddle_data.z) > road_length - 8.0:
			continue
		var puddle := MeshInstance3D.new()
		puddle.name = "GenanganJalan_%d" % roundi(absf(puddle_data.z))
		var puddle_mesh := CylinderMesh.new()
		puddle_mesh.top_radius = 0.62
		puddle_mesh.bottom_radius = 0.62
		puddle_mesh.height = 0.012
		puddle_mesh.radial_segments = 10
		puddle.mesh = puddle_mesh
		puddle.position = puddle_data
		puddle.scale = Vector3(1.0, 1.0, 0.62)
		var puddle_mat := StandardMaterial3D.new()
		puddle_mat.albedo_color = Color(0.11, 0.15, 0.18, 0.6)
		puddle_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		puddle_mat.roughness = 0.12
		puddle_mat.metallic = 0.12
		puddle.material_override = puddle_mat
		output_root.add_child(puddle)

	# Patok reflektor menandai belokan dan batas hutan.
	for z_pos: float in [-220.0, -248.0, -264.0, -364.0, -392.0, -408.0, -456.0, -504.0, -616.0]:
		for side: float in [-1.0, 1.0]:
			var post := geometry.create_visual_box("PatokReflektor_%s_%d" % [int(side), roundi(absf(z_pos))], Vector3(side * 5.2, 0.55, z_pos), Vector3(0.16, 1.1, 0.16), geometry.create_material(Color("#a19a80")), output_root)
			geometry.create_visual_box("PitaReflektor_%s_%d" % [int(side), roundi(absf(z_pos))], Vector3(side * 5.2, 0.72, z_pos - 0.01), Vector3(0.18, 0.18, 0.18), geometry.create_material(Color("#d8b66d")), output_root)
			post.rotation.z = deg_to_rad(2.0)

	# Penanda gang yang terbaca dari arah kedatangan motor.
	build_road_sign(Vector3(-7.8, 0.0, -78.0), "GANG HAJI SOMAD", "RUMAH NO. 04  →", Color("#53634d"))
	build_road_sign(Vector3(7.8, 0.0, -326.0), "POS RONDA", "DESA SUKAMATI", Color("#4a5960"))
	build_road_sign(Vector3(-7.8, 0.0, -452.0), "JALAN BUNTU", "RUMAH TUA", Color("#624b3f"))
	_build_sidewalk_moss_details()
	_build_roadside_warning_detail()
	_build_psx_verge_dressing()


func _create_emissive_material(base_color: Color, emission_color: Color, emission_energy: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = base_color
	mat.emission_enabled = true
	mat.emission = emission_color
	mat.emission_energy_multiplier = emission_energy
	return mat


func _register_prop_spot(side: float, z_pos: float) -> void:
	_occupied_spots.append(Vector2(signf(side), z_pos))


func _is_spot_clear(side: float, z_pos: float, min_spacing: float = 12.0) -> bool:
	if absf(z_pos) < 16.0 or absf(z_pos) > road_length - 10.0:
		return false
	var half_span: float = min_spacing * 0.45
	if _is_road_access_opening(side, z_pos) or _is_road_access_opening(side, z_pos - half_span) or _is_road_access_opening(side, z_pos + half_span):
		return false
	if mission_clearance_checker.is_valid():
		if bool(mission_clearance_checker.call(z_pos, side)):
			return false
		if bool(mission_clearance_checker.call(z_pos - half_span, side)) or bool(mission_clearance_checker.call(z_pos + half_span, side)):
			return false
	var side_sign: float = signf(side)
	for spot: Vector2 in _occupied_spots:
		if spot.x == side_sign and absf(spot.y - z_pos) < min_spacing:
			return false
	return true


func _build_sidewalk_moss_details() -> void:
	var moss_material := geometry.create_material(Color("#384238"), "res://assets/textures/world/mud_grass.png", Vector3(0.5, 0.5, 0.5))
	var moss_z_positions: Array[float] = [
		-46.0, -88.0, -126.0, -168.0, -214.0, -270.0,
		-354.0, -390.0, -442.0, -512.0, -558.0, -630.0, -690.0
	]
	var moss_transforms: Array[Transform3D] = []
	for side: float in [-1.0, 1.0]:
		for z_pos: float in moss_z_positions:
			if absf(z_pos) > road_length - 5.0 or _is_road_access_opening(side, z_pos):
				continue
			moss_transforms.append(Transform3D(Basis.IDENTITY, Vector3(side * 6.05, 0.008, z_pos)))
	_add_box_multimesh_chunked("LumutTrotoar", Vector3(0.12, 0.014, 1.45), moss_material, moss_transforms)


func _add_box_multimesh_chunked(base_name: String, box_size: Vector3, material: Material, transforms: Array[Transform3D]) -> void:
	if transforms.is_empty():
		return
	var chunks: Dictionary = {}
	var max_chunk: int = maxi(0, int(ceil(road_length / 80.0)) - 1)
	for item_transform: Transform3D in transforms:
		var chunk_index: int = clampi(int(floor(absf(item_transform.origin.z) / 80.0)), 0, max_chunk)
		if not chunks.has(chunk_index):
			chunks[chunk_index] = []
		var chunk_items: Array = chunks[chunk_index]
		chunk_items.append(item_transform)
		chunks[chunk_index] = chunk_items
	for chunk_variant: Variant in chunks.keys():
		var chunk_index: int = int(chunk_variant)
		var chunk_transforms: Array = chunks[chunk_index]
		var box_mesh := BoxMesh.new()
		box_mesh.size = box_size
		var multi_mesh := MultiMesh.new()
		multi_mesh.transform_format = MultiMesh.TRANSFORM_3D
		multi_mesh.mesh = box_mesh
		multi_mesh.instance_count = chunk_transforms.size()
		for transform_index in range(chunk_transforms.size()):
			multi_mesh.set_instance_transform(transform_index, chunk_transforms[transform_index])
		var z_min: float = -float(chunk_index + 1) * 80.0 - 3.0
		var z_max: float = -float(chunk_index) * 80.0 + 3.0
		multi_mesh.custom_aabb = AABB(Vector3(-9.0, -1.0, z_min), Vector3(18.0, 4.0, z_max - z_min))
		var batch := MultiMeshInstance3D.new()
		batch.name = "%s_%02d" % [base_name, chunk_index]
		batch.multimesh = multi_mesh
		batch.material_override = material
		batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		output_root.add_child(batch)


func _build_roadside_warning_detail() -> void:
	# Papan pudar dan sampah kecil memperkuat transisi ke bagian desa yang lebih sepi.
	# Diletakkan di luar trotoar dan tidak menambah collision/interaksi baru.
	var detail_root := Node3D.new()
	detail_root.name = "DetailPeringatanJalanSepi"
	detail_root.position = Vector3(-8.8, 0.0, -548.0)
	detail_root.rotation.y = PI * 0.5
	output_root.add_child(detail_root)
	_register_prop_spot(-1.0, -548.0)

	var wood_material := geometry.create_material(Color("#493a30"), "res://assets/textures/world/weathered_wood.png")
	var board_material := geometry.create_material(Color("#5b4b36"), "res://assets/textures/world/concrete_worn.png")
	for post_x: float in [-0.72, 0.72]:
		geometry.create_visual_box("TiangPapanPeringatan_%s" % post_x, Vector3(post_x, 0.85, 0.0), Vector3(0.12, 1.7, 0.12), wood_material, detail_root)
	geometry.create_visual_box("PapanPeringatanJalanSepi", Vector3(0.0, 1.42, 0.0), Vector3(1.75, 0.8, 0.13), board_material, detail_root)
	var warning := Label3D.new()
	warning.name = "TulisanPapanPeringatanJalanSepi"
	warning.text = "JANGAN BERHENTI"
	warning.position = Vector3(0.0, 1.48, 0.075)
	warning.font_size = 19
	warning.pixel_size = 0.004
	warning.modulate = Color("#d0b98c")
	warning.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	detail_root.add_child(warning)
	var warning_subtitle := Label3D.new()
	warning_subtitle.name = "KeteranganPapanPeringatanJalanSepi"
	warning_subtitle.text = "AREA RAWAN — SUKAMATI"
	warning_subtitle.position = Vector3(0.0, 1.18, 0.075)
	warning_subtitle.font_size = 11
	warning_subtitle.pixel_size = 0.004
	warning_subtitle.modulate = Color("#b4a17e")
	warning_subtitle.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	detail_root.add_child(warning_subtitle)


func _build_psx_verge_dressing() -> void:
	# Decorative-only verge dressing. Keep props outside the sidewalk/drainage edge,
	# away from mission clearances, and without StaticBody3D/collision nodes.
	var grass_dark := geometry.create_material(Color("#263326"), "res://assets/textures/world/mud_grass.png")
	var grass_mid := geometry.create_material(Color("#3d4b32"), "res://assets/textures/world/mud_grass.png")
	var soil_material := geometry.create_material(Color("#292b25"), "res://assets/textures/world/mud_grass.png")
	var stone_material := geometry.create_material(Color("#454642"), "res://assets/textures/world/concrete_worn.png")
	var dressing_z_positions: Array[float] = [
		-24.0, -44.0, -68.0, -108.0, -148.0, -206.0, -258.0, -286.0,
		-366.0, -396.0, -424.0, -464.0, -508.0, -534.0, -574.0,
		-604.0, -638.0, -672.0, -694.0
	]

	for side: float in [-1.0, 1.0]:
		for index in range(dressing_z_positions.size()):
			var z_pos: float = dressing_z_positions[index]
			if absf(z_pos) > road_length - 8.0 or _is_road_access_opening(side, z_pos):
				continue
			if mission_clearance_checker.is_valid() and bool(mission_clearance_checker.call(z_pos, side)):
				continue
			# Small irregular soil stain, kept on the outer verge (outside the wheel path).
			var verge_x: float = side * (7.65 + float(index % 2) * 0.22)
			var soil := geometry.create_visual_box(
				"TanahLembapBahu_%d_%02d" % [int(side), index],
				Vector3(verge_x, 0.008, z_pos),
				Vector3(0.84 + float(index % 3) * 0.16, 0.016, 1.25),
				soil_material,
				output_root,
				Vector3(0.0, deg_to_rad(float((index * 19) % 31) - 15.0), 0.0)
			)
			soil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

			# Five angular grass blades form a dense, compact PSX tuft.
			for blade_index in range(5):
				var blade_height: float = 0.22 + float((index + blade_index) % 3) * 0.08
				var blade_x: float = verge_x + side * (float(blade_index % 3) - 1.0) * 0.14
				var blade_z: float = z_pos + (float(blade_index) - 2.0) * 0.11
				var blade_material: Material = grass_dark if blade_index % 2 == 0 else grass_mid
				var blade := geometry.create_visual_box(
					"RumpunRumput_%d_%02d_%d" % [int(side), index, blade_index],
					Vector3(blade_x, blade_height * 0.5, blade_z),
					Vector3(0.08, blade_height, 0.08),
					blade_material,
					output_root,
					Vector3(
						deg_to_rad(float((index + blade_index * 3) % 17) - 8.0),
						deg_to_rad(float((index * 23 + blade_index * 41) % 360)),
						deg_to_rad(side * (8.0 + float(blade_index) * 4.5))
					)
				)
				blade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

			# Paired low stones ground the cluster, denser toward the forest end of the route.
			if absf(z_pos) >= 180.0 and index % 2 == 0:
				var stone := geometry.create_visual_box(
					"BatuBahuJalan_%d_%02d" % [int(side), index],
					Vector3(verge_x + side * 0.34, 0.10, z_pos + 0.38),
					Vector3(0.36, 0.19, 0.30),
					stone_material,
					output_root,
					Vector3(
						deg_to_rad(float(index % 7) - 3.0),
						deg_to_rad(float((index * 29) % 360)),
						deg_to_rad(float((index * 5) % 9) - 4.0)
					)
				)
				stone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

				var pebble := geometry.create_visual_box(
					"KerikilBahuJalan_%d_%02d" % [int(side), index],
					Vector3(verge_x + side * 0.18, 0.06, z_pos - 0.32),
					Vector3(0.22, 0.12, 0.20),
					stone_material,
					output_root,
					Vector3(0.0, deg_to_rad(float((index * 47) % 360)), 0.0)
				)
				pebble.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _road_access_intervals(side: float) -> Array[Vector2]:
	var intervals: Array[Vector2] = []
	if side < 0.0:
		intervals.append(Vector2(-31.25, -28.75)) # Gang kecil permukiman.
		intervals.append(Vector2(-183.5, -176.5)) # Akses permukiman Bu Ratna.
	else:
		intervals.append(Vector2(-122.0, -118.0)) # Sambungan jalan kolektor utara.
		intervals.append(Vector2(-242.0, -238.0)) # Sambungan jalan kolektor selatan.
		intervals.append(Vector2(-346.0, -334.0)) # JalanDesa Pos Ronda menggantikan trotoar sisi ini.
		intervals.append(Vector2(-474.32, -471.08)) # Apron menuju driveway gerbang Rumah Tua.
	return intervals


func _is_road_access_opening(side: float, z_pos: float) -> bool:
	for interval: Vector2 in _road_access_intervals(side):
		if z_pos >= interval.x and z_pos <= interval.y:
			return true
	return false


func _build_segmented_roadside_feature(feature_name: String, x_pos: float, y_pos: float, width: float, height: float, color: Color, texture_path: String, openings: Array[Vector2]) -> void:
	var cursor_z: float = 0.0
	var segment_index: int = 0
	for interval: Vector2 in openings:
		var opening_min: float = maxf(-road_length, interval.x)
		var opening_max: float = minf(0.0, interval.y)
		if opening_max <= -road_length or opening_min >= 0.0 or opening_max >= cursor_z:
			continue
		if opening_max < cursor_z:
			_build_roadside_feature_segment(feature_name, segment_index, x_pos, y_pos, width, height, opening_max, cursor_z, color, texture_path)
			segment_index += 1
		cursor_z = minf(cursor_z, opening_min)
	if cursor_z > -road_length:
		_build_roadside_feature_segment(feature_name, segment_index, x_pos, y_pos, width, height, -road_length, cursor_z, color, texture_path)


func _build_roadside_feature_segment(feature_name: String, segment_index: int, x_pos: float, y_pos: float, width: float, height: float, z_min: float, z_max: float, color: Color, texture_path: String) -> void:
	var segment_length: float = z_max - z_min
	if segment_length <= 0.001:
		return
	var segment_name: String = "%s_%02d" % [feature_name, segment_index]
	geometry.create_box(segment_name, Vector3(x_pos, y_pos, (z_min + z_max) * 0.5), Vector3(width, height, segment_length), color, false, output_root, texture_path)


func build_road_sign(pos: Vector3, title_text: String, sub_text: String, panel_color: Color) -> void:
	var sign_root := Node3D.new()
	sign_root.name = "Rambu_%s" % title_text.replace(" ", "")
	sign_root.position = pos
	output_root.add_child(sign_root)
	_register_prop_spot(pos.x, pos.z)

	geometry.create_visual_box("TiangRambu", Vector3(0, 1.45, 0), Vector3(0.13, 2.9, 0.13), geometry.create_material(Color("#51565a")), sign_root)
	geometry.create_visual_box("TapakTiangRambu", Vector3(0, 0.08, 0), Vector3(0.34, 0.16, 0.34), geometry.create_material(Color("#5a5b5a")), sign_root)
	geometry.create_visual_box("PanelRambu", Vector3(0, 2.4, 0.06), Vector3(2.9, 0.88, 0.12), geometry.create_material(panel_color, "res://assets/textures/world/concrete_worn.png"), sign_root)
	var title := Label3D.new()
	title.name = "JudulRambu"
	title.text = title_text
	title.position = Vector3(0, 2.55, 0.14)
	title.font_size = 24
	title.pixel_size = 0.005
	title.modulate = Color("#eee2c5")
	title.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	sign_root.add_child(title)
	var subtitle := Label3D.new()
	subtitle.name = "SubRambu"
	subtitle.text = sub_text
	subtitle.position = Vector3(0, 2.22, 0.14)
	subtitle.font_size = 14
	subtitle.pixel_size = 0.0045
	subtitle.modulate = Color("#d6cfb8")
	subtitle.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	sign_root.add_child(subtitle)
	var interaction_id := "road_sign_bu_ratna" if "GANG" in title_text else ("road_sign_pos" if "POS" in title_text else "road_sign_old_house")
	build_environment_interactable(sign_root, "InteraksiRambu", Vector3(0, 2.4, 0.2), Vector3(2.9, 0.9, 0.3), "Baca rambu", interaction_id)


func build_environment_interactable(parent: Node3D, object_name: String, local_pos: Vector3, box_size: Vector3, prompt_text: String, interaction_id: String) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = object_name
	body.position = local_pos
	body.collision_layer = 2
	body.collision_mask = 0
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = box_size
	collision.shape = shape
	body.add_child(collision)
	body.set_script(INTERACTABLE_PROP_SCRIPT)
	body.set("prompt_text", prompt_text)
	body.set("interaction_id", interaction_id)
	body.set_meta("interaction_id", interaction_id)
	body.connect("interacted", interaction_callback)
	parent.add_child(body)
	return body


func build_roadside_stall() -> void:
	var warung := Node3D.new()
	warung.name = "WarungPakDarto"
	warung.position = Vector3(10.0, 0.0, -50.0)
	warung.rotation.y = -PI * 0.5
	output_root.add_child(warung)
	var wood := "res://assets/textures/world/weathered_wood.png"
	var metal := "res://assets/textures/world/corrugated_rust.png"
	geometry.create_box("LantaiWarung", Vector3(0, -0.08, 0), Vector3(6.0, 0.16, 4.6), Color("#51483e"), false, warung, "res://assets/textures/world/concrete_worn.png")
	geometry.create_box("DindingBelakangWarung", Vector3(0, 1.7, -2.1), Vector3(6.0, 3.4, 0.18), Color("#6b5b46"), true, warung, wood)
	for x_side: float in [-2.9, 2.9]:
		geometry.create_box("DindingSampingWarung_%s" % x_side, Vector3(x_side, 1.7, -0.1), Vector3(0.18, 3.4, 4.2), Color("#55483c"), true, warung, wood)
	geometry.create_box("AtapWarung", Vector3(0, 3.48, -0.05), Vector3(6.5, 0.22, 5.1), Color("#43484a"), false, warung, metal)
	geometry.create_visual_box("KanopiWarung", Vector3(0, 3.0, 1.6), Vector3(6.3, 0.18, 1.9), geometry.create_material(Color("#763e35"), metal), warung)
	for x_side: float in [-2.65, 2.65]:
		geometry.create_visual_box("TiangKanopi_%s" % x_side, Vector3(x_side, 1.5, 2.15), Vector3(0.15, 3.0, 0.15), geometry.create_material(Color("#423b35"), wood), warung)
	geometry.create_box("EtalaseWarung", Vector3(0, 0.95, 1.55), Vector3(4.9, 0.9, 0.8), Color("#604b3b"), false, warung, wood)
	geometry.create_visual_box("PapanWarung", Vector3(0, 3.55, 2.15), Vector3(3.9, 0.58, 0.12), geometry.create_material(Color("#28352d"), wood), warung)
	var sign_label := Label3D.new()
	sign_label.name = "TulisanWarung"
	sign_label.text = "WARUNG PAK DARTO  •  24 JAM"
	sign_label.position = Vector3(0, 3.57, 2.23)
	sign_label.font_size = 20
	sign_label.pixel_size = 0.005
	sign_label.modulate = Color("#e5d8b5")
	sign_label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	warung.add_child(sign_label)
	build_environment_interactable(warung, "InteraksiEtalaseWarung", Vector3(0, 1.0, 2.02), Vector3(4.4, 1.0, 0.55), "Periksa warung", "warung_info")
	for stool_x: float in [-1.5, 0.0, 1.5]:
		geometry.create_visual_box("BangkuWarung_%s" % stool_x, Vector3(stool_x, 0.42, 2.75), Vector3(0.65, 0.16, 0.65), geometry.create_material(Color("#624a36"), wood), warung)
		for dx: float in [-0.22, 0.22]:
			for dz: float in [-0.22, 0.22]:
				geometry.create_visual_box("KakiBangku_%s_%s_%s" % [stool_x, dx, dz], Vector3(stool_x + dx, 0.2, 2.75 + dz), Vector3(0.08, 0.4, 0.08), geometry.create_material(Color("#42352c"), wood), warung)
	for crate_index in range(3):
		geometry.create_box("PetiMinuman_%d" % crate_index, Vector3(-2.2 + float(crate_index) * 0.72, 0.35, -0.9), Vector3(0.62, 0.7, 0.62), Color("#5a4936"), false, warung, wood)
	var lamp_mat := _create_emissive_material(Color("#ffd594"), Color("#ffad55"), 2.0)
	geometry.create_visual_box("LampuWarung", Vector3(0, 2.9, 1.82), Vector3(0.42, 0.18, 0.38), lamp_mat, warung)
	var lamp := OmniLight3D.new()
	lamp.name = "CahayaWarung"
	lamp.position = Vector3(0, 2.65, 1.7)
	lamp.light_color = Color("#ffb767")
	lamp.light_energy = 1.35
	lamp.omni_range = 8.0
	lamp.shadow_enabled = false
	warung.add_child(lamp)

	# Visible villagers give the roadside stall a lived-in silhouette without adding collision.
	var pak_darto: Node3D = CHARACTER_FACTORY.create_humanoid(warung, "NPC_PakDarto", Color("#5a6250"), Color("#a9785c"), Color("#201b18"), Color("#c9a66d"), false, 1, 0.98)
	pak_darto.position = Vector3(1.35, 0.0, -1.05)
	pak_darto.rotation.y = PI
	pak_darto.call("set_animation_state", "talking")
	var pelanggan_kiri: Node3D = CHARACTER_FACTORY.create_humanoid(warung, "NPC_PelangganWarung_01", Color("#394b58"), Color("#b98568"), Color("#211d1b"), Color("#a9b8ba"), true, 1, 0.96)
	pelanggan_kiri.position = Vector3(-1.5, 0.48, 2.75)
	pelanggan_kiri.rotation.y = 0.0
	pelanggan_kiri.call("set_animation_state", "sit")
	var pelanggan_kanan: Node3D = CHARACTER_FACTORY.create_humanoid(warung, "NPC_PelangganWarung_02", Color("#66513f"), Color("#c08d70"), Color("#201a18"), Color("#c2a16b"), false, 1, 0.94)
	pelanggan_kanan.position = Vector3(1.55, 0.0, 3.45)
	pelanggan_kanan.rotation.y = deg_to_rad(-15.0)
	var rute_pelanggan: Array[Vector3] = [Vector3(1.55, 0.0, 3.45), Vector3(1.85, 0.0, 3.05), Vector3(1.05, 0.0, 3.35)]
	pelanggan_kanan.call("set_walk_route", rute_pelanggan, 0.48, 1.25)
	pelanggan_kanan.call("play_action", "greet", 1.4)


func build_environmental_props() -> void:
	# Fase 6.2 & 6.3+: aset dekoratif tambahan yang ramai namun berjarak dan padat.
	# Semua mesh di sini visual-only tanpa StaticBody3D/CollisionShape3D.
	_build_simple_rural_shelter()
	_build_rural_waste_bins()
	_build_weathered_fence_sections()
	_build_forest_edge_debris()
	_build_roadside_micro_vignettes()
	_build_storytelling_vignettes()
	_build_psx_vegetation()


func _build_simple_rural_shelter() -> void:
	# Dua halte desa sederhana di titik berjarak jauh dari akses misi.
	var shelter_configs: Array[Dictionary] = [
		{"name": "HalteDesaSukamati", "pos": Vector3(-10.6, 0.0, -270.0), "rot": PI * 0.5, "title": "HALTE SUKAMATI"},
		{"name": "HalteUjungDesa", "pos": Vector3(10.6, 0.0, -412.0), "rot": -PI * 0.5, "title": "POS SINGGAH"}
	]

	var wood := geometry.create_material(Color("#493b30"), "res://assets/textures/world/weathered_wood.png")
	var roof_mat := geometry.create_material(Color("#45494a"), "res://assets/textures/world/corrugated_rust.png")
	var concrete := geometry.create_material(Color("#55534d"), "res://assets/textures/world/concrete_worn.png")
	var faded := geometry.create_material(Color("#51483b"), "res://assets/textures/world/weathered_wood.png")

	for cfg: Dictionary in shelter_configs:
		var pos: Vector3 = cfg["pos"]
		var side: float = signf(pos.x)
		if not _is_spot_clear(side, pos.z, 14.0):
			continue
		_register_prop_spot(side, pos.z)

		var shelter := Node3D.new()
		shelter.name = String(cfg["name"])
		shelter.position = pos
		shelter.rotation.y = float(cfg["rot"])
		output_root.add_child(shelter)

		geometry.create_visual_box("LantaiHalte", Vector3(0.0, 0.08, 0.0), Vector3(3.8, 0.16, 2.25), concrete, shelter)
		geometry.create_visual_box("AtapHalte", Vector3(0.0, 2.65, -0.05), Vector3(4.15, 0.16, 2.65), roof_mat, shelter)
		for x: float in [-1.82, 1.82]:
			geometry.create_visual_box("TiangHalte_%s" % x, Vector3(x, 1.32, -1.05), Vector3(0.14, 2.64, 0.14), wood, shelter)
			geometry.create_visual_box("TiangDepanHalte_%s" % x, Vector3(x, 1.32, 1.0), Vector3(0.14, 2.64, 0.14), wood, shelter)
		geometry.create_visual_box("DindingBelakangHalte", Vector3(0.0, 1.35, -1.05), Vector3(3.7, 2.45, 0.12), wood, shelter)
		geometry.create_visual_box("BangkuHalte", Vector3(0.0, 0.62, -0.48), Vector3(2.55, 0.16, 0.48), faded, shelter)
		for x: float in [-1.08, 1.08]:
			geometry.create_visual_box("KakiBangkuHalte_%s" % x, Vector3(x, 0.32, -0.48), Vector3(0.12, 0.58, 0.12), wood, shelter)

		# Tambahan peti kayu kecil di samping bangku agar halte terasa lebih padat.
		geometry.create_visual_box("PetiSudutHalte", Vector3(1.42, 0.34, -0.42), Vector3(0.46, 0.36, 0.44), wood, shelter)

		geometry.create_visual_box("PapanHalte", Vector3(0.0, 2.12, 1.13), Vector3(2.15, 0.42, 0.10), faded, shelter)
		var label := Label3D.new()
		label.name = "TulisanHalte"
		label.text = String(cfg["title"])
		label.position = Vector3(0.0, 2.08, 1.19)
		label.font_size = 18
		label.pixel_size = 0.005
		label.modulate = Color("#d0c4a8")
		label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		shelter.add_child(label)


func _build_rural_waste_bins() -> void:
	var bin_mat := geometry.create_material(Color("#35403a"), "res://assets/textures/world/corrugated_rust.png")
	var lid_mat := geometry.create_material(Color("#55564e"), "res://assets/textures/world/concrete_worn.png")
	var sack_mat := geometry.create_material(Color("#433c32"), "res://assets/textures/world/weathered_wood.png")
	var positions: Array[Vector3] = [
		Vector3(-8.25, 0.0, -94.0),
		Vector3(8.35, 0.0, -162.0),
		Vector3(-8.30, 0.0, -234.0),
		Vector3(8.35, 0.0, -310.0),
		Vector3(8.30, 0.0, -518.0),
		Vector3(-8.35, 0.0, -590.0)
	]
	for index in range(positions.size()):
		var pos: Vector3 = positions[index]
		var side: float = signf(pos.x)
		if not _is_spot_clear(side, pos.z, 11.0):
			continue
		_register_prop_spot(side, pos.z)

		var bin := Node3D.new()
		bin.name = "TempatSampahDesa_%02d" % index
		bin.position = pos
		output_root.add_child(bin)
		geometry.create_visual_box("BadanTempatSampah", Vector3(0.0, 0.48, 0.0), Vector3(0.62, 0.92, 0.58), bin_mat, bin)
		geometry.create_visual_box("TutupTempatSampah", Vector3(0.0, 0.96, 0.0), Vector3(0.7, 0.12, 0.64), lid_mat, bin)
		geometry.create_visual_box("PeganganTempatSampah", Vector3(0.0, 1.04, 0.0), Vector3(0.24, 0.05, 0.08), bin_mat, bin)
		for side_foot: float in [-1.0, 1.0]:
			geometry.create_visual_box("KakiTempatSampah_%s" % side_foot, Vector3(side_foot * 0.2, 0.08, 0.0), Vector3(0.08, 0.16, 0.48), lid_mat, bin)
		# Karung sampah padat di samping bak agar tidak berdiri sendirian.
		geometry.create_visual_box("KarungSamping_%d" % index, Vector3(side * 0.12, 0.22, 0.52), Vector3(0.42, 0.44, 0.38), sack_mat, bin, Vector3(0.08, 0.35, -0.06))


func _build_weathered_fence_sections() -> void:
	var wood := geometry.create_material(Color("#40352b"), "res://assets/textures/world/weathered_wood.png")
	var positions: Array[Vector3] = [
		Vector3(-9.1, 0.0, -54.0),
		Vector3(-9.1, 0.0, -138.0),
		Vector3(-9.1, 0.0, -158.0),
		Vector3(9.2, 0.0, -206.0),
		Vector3(-9.15, 0.0, -356.0),
		Vector3(-9.15, 0.0, -376.0),
		Vector3(9.25, 0.0, -560.0),
		Vector3(9.25, 0.0, -580.0)
	]
	for index in range(positions.size()):
		var pos: Vector3 = positions[index]
		var side: float = signf(pos.x)
		if not _is_spot_clear(side, pos.z, 10.0):
			continue
		_register_prop_spot(side, pos.z)

		var fence := Node3D.new()
		fence.name = "PagarKayuLapuk_%02d" % index
		fence.position = pos
		fence.rotation.y = deg_to_rad(-4.0 if index % 2 == 0 else 3.0)
		output_root.add_child(fence)
		for post_index in range(4):
			var x := -1.8 + float(post_index) * 1.2
			var lean := deg_to_rad(float((post_index + index) % 3 - 1) * 2.5)
			var post := geometry.create_visual_box("PatokPagar_%d" % post_index, Vector3(x, 0.68, 0.0), Vector3(0.14, 1.36, 0.14), wood, fence, Vector3(0.0, 0.0, lean))
			post.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for rail_y: float in [0.42, 1.02]:
			var rail := geometry.create_visual_box("PalangPagar_%s" % rail_y, Vector3(0.0, rail_y, 0.0), Vector3(3.75, 0.13, 0.12), wood, fence)
			rail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _build_forest_edge_debris() -> void:
	var stone := geometry.create_material(Color("#3d403b"), "res://assets/textures/world/concrete_worn.png")
	var timber := geometry.create_material(Color("#403329"), "res://assets/textures/world/weathered_wood.png")
	var rust := geometry.create_material(Color("#493b32"), "res://assets/textures/world/corrugated_rust.png")
	var debris_positions: Array[Vector3] = [
		Vector3(-8.20, 0.0, -498.0),
		Vector3(8.25, 0.0, -536.0),
		Vector3(-8.15, 0.0, -610.0),
		Vector3(8.20, 0.0, -626.0),
		Vector3(8.25, 0.0, -650.0),
		Vector3(-8.25, 0.0, -660.0),
		Vector3(8.15, 0.0, -686.0)
	]
	for index in range(debris_positions.size()):
		var pos: Vector3 = debris_positions[index]
		var side: float = signf(pos.x)
		if not _is_spot_clear(side, pos.z, 10.0):
			continue
		_register_prop_spot(side, pos.z)

		var debris := Node3D.new()
		debris.name = "PuingTepiHutan_%02d" % index
		debris.position = pos
		debris.rotation.y = deg_to_rad(float(index * 23))
		output_root.add_child(debris)
		geometry.create_visual_box("BatuPuing_%d" % index, Vector3(0.0, 0.14, 0.0), Vector3(0.54, 0.28, 0.42), stone, debris, Vector3(0.08, 0.0, 0.12))
		geometry.create_visual_box("BatuPuingKecil_%d" % index, Vector3(-0.34, 0.09, 0.24), Vector3(0.32, 0.18, 0.28), stone, debris, Vector3(-0.06, 0.4, 0.08))
		geometry.create_visual_box("KayuLapuk_%d" % index, Vector3(0.34, 0.12, 0.28), Vector3(0.95, 0.16, 0.15), timber, debris, Vector3(0.0, 0.0, 0.18))
		geometry.create_visual_box("KayuLapukSilang_%d" % index, Vector3(0.18, 0.22, 0.12), Vector3(0.72, 0.13, 0.13), timber, debris, Vector3(0.12, 0.75, -0.14))
		if index % 2 == 0:
			geometry.create_visual_box("SisaSeng_%d" % index, Vector3(-0.3, 0.08, -0.28), Vector3(0.66, 0.08, 0.46), rust, debris, Vector3(0.0, 0.0, -0.12))


func _build_roadside_micro_vignettes() -> void:
	# Vinyet mikro berjarak (~70-95 m) yang padat detail di setiap titiknya
	# agar tepi jalan terasa hidup tanpa mengganggu jalur motor.
	var wood := geometry.create_material(Color("#4c3c2e"), "res://assets/textures/world/weathered_wood.png")
	var dark_wood := geometry.create_material(Color("#382c22"), "res://assets/textures/world/weathered_wood.png")
	var rust := geometry.create_material(Color("#553b30"), "res://assets/textures/world/corrugated_rust.png")
	var concrete := geometry.create_material(Color("#5b5d5a"), "res://assets/textures/world/concrete_worn.png")
	var sack := geometry.create_material(Color("#6b5f49"), "res://assets/textures/world/weathered_wood.png")

	# 1. Tumpukan kayu bakar & drum berkarat di pinggir permukiman.
	var woodpile_spots: Array[Vector3] = [
		Vector3(8.85, 0.0, -86.0),
		Vector3(-8.85, 0.0, -202.0),
		Vector3(8.85, 0.0, -372.0)
	]
	for index in range(woodpile_spots.size()):
		var pos: Vector3 = woodpile_spots[index]
		var side: float = signf(pos.x)
		if not _is_spot_clear(side, pos.z, 12.0):
			continue
		_register_prop_spot(side, pos.z)

		var cluster := Node3D.new()
		cluster.name = "TumpukanKayuDrum_%02d" % index
		cluster.position = pos
		cluster.rotation.y = deg_to_rad(-8.0 if side > 0.0 else 11.0)
		output_root.add_child(cluster)

		# Alas papan + 2 tingkat batang kayu bertumpuk padat.
		geometry.create_visual_box("AlasKayu", Vector3(0.0, 0.05, 0.0), Vector3(0.95, 0.1, 1.65), dark_wood, cluster)
		for row in range(2):
			for log_idx in range(4):
				var log_z: float = -0.54 + float(log_idx) * 0.36 + float(row) * 0.12
				var log_y: float = 0.20 + float(row) * 0.20
				geometry.create_visual_box("BatangKayu_%d_%d" % [row, log_idx], Vector3(0.0, log_y, log_z), Vector3(0.86, 0.20, 0.22), wood, cluster)
		# Drum minyak berkarat + papan sandaran di sisi tumpukan.
		geometry.create_visual_box("DrumBerkarat", Vector3(side * 0.18, 0.48, 1.15), Vector3(0.58, 0.96, 0.58), rust, cluster)
		geometry.create_visual_box("TutupDrum", Vector3(side * 0.18, 0.97, 1.15), Vector3(0.62, 0.05, 0.62), dark_wood, cluster)
		geometry.create_visual_box("PapanSandaran", Vector3(-side * 0.38, 0.44, -0.95), Vector3(0.12, 0.92, 0.46), wood, cluster, Vector3(0.0, 0.2, side * 0.24))

	# 2. Gardu ronda kecil / pos kentongan kayu di titik strategis desa.
	var watchpost_spots: Array[Vector3] = [
		Vector3(-9.4, 0.0, -116.0),
		Vector3(9.4, 0.0, -276.0)
	]
	for index in range(watchpost_spots.size()):
		var pos: Vector3 = watchpost_spots[index]
		var side: float = signf(pos.x)
		if not _is_spot_clear(side, pos.z, 13.0):
			continue
		_register_prop_spot(side, pos.z)

		var pos_ronda := Node3D.new()
		pos_ronda.name = "GarduKecilDesa_%02d" % index
		pos_ronda.position = pos
		pos_ronda.rotation.y = PI * 0.5 if side < 0.0 else -PI * 0.5
		output_root.add_child(pos_ronda)

		geometry.create_visual_box("LantaiGardu", Vector3(0.0, 0.10, 0.0), Vector3(2.2, 0.20, 1.8), concrete, pos_ronda)
		for px: float in [-0.95, 0.95]:
			for pz: float in [-0.75, 0.75]:
				geometry.create_visual_box("TiangGardu_%s_%s" % [px, pz], Vector3(px, 1.18, pz), Vector3(0.12, 2.16, 0.12), dark_wood, pos_ronda)
		geometry.create_visual_box("AtapGardu", Vector3(0.0, 2.32, 0.0), Vector3(2.55, 0.14, 2.15), rust, pos_ronda, Vector3(0.08, 0.0, 0.0))
		geometry.create_visual_box("DudukGardu", Vector3(0.0, 0.52, -0.32), Vector3(1.85, 0.14, 0.65), wood, pos_ronda)
		# Kentongan bambu tergantung di tiang depan.
		geometry.create_visual_box("KentonganGardu", Vector3(0.95, 1.55, 0.92), Vector3(0.16, 0.68, 0.16), wood, pos_ronda)
		geometry.create_visual_box("PemukulKentongan", Vector3(0.78, 1.48, 0.92), Vector3(0.05, 0.36, 0.05), dark_wood, pos_ronda, Vector3(0.0, 0.0, 0.25))

	# 3. Tumpukan karung hasil bumi & peti kayu di area permukiman.
	var cargo_spots: Array[Vector3] = [
		Vector3(8.55, 0.0, -142.0),
		Vector3(-8.55, 0.0, -318.0)
	]
	for index in range(cargo_spots.size()):
		var pos: Vector3 = cargo_spots[index]
		var side: float = signf(pos.x)
		if not _is_spot_clear(side, pos.z, 11.0):
			continue
		_register_prop_spot(side, pos.z)

		var pile := Node3D.new()
		pile.name = "TumpukanKarungDesa_%02d" % index
		pile.position = pos
		output_root.add_child(pile)

		geometry.create_visual_box("PaletKarung", Vector3(0.0, 0.06, 0.0), Vector3(1.1, 0.12, 1.3), dark_wood, pile)
		geometry.create_visual_box("KarungBawah_A", Vector3(-0.18, 0.26, -0.25), Vector3(0.55, 0.28, 0.68), sack, pile, Vector3(0.0, 0.12, 0.0))
		geometry.create_visual_box("KarungBawah_B", Vector3(0.22, 0.26, 0.26), Vector3(0.52, 0.28, 0.66), sack, pile, Vector3(0.0, -0.18, 0.0))
		geometry.create_visual_box("KarungAtas", Vector3(0.02, 0.50, -0.04), Vector3(0.50, 0.26, 0.62), sack, pile, Vector3(0.05, 0.32, -0.04))
		geometry.create_visual_box("PetiSampingKarung", Vector3(side * 0.15, 0.28, -0.82), Vector3(0.48, 0.44, 0.48), wood, pile)

	# 4. Patok kilometer beton berjarak setiap 100 meter di sisi kiri jalan.
	for km_index in range(1, 7):
		var z_km: float = -float(km_index) * 100.0 + 18.0
		if not _is_spot_clear(-1.0, z_km, 8.0):
			continue
		_register_prop_spot(-1.0, z_km)

		var km_post := Node3D.new()
		km_post.name = "PatokKilometer_%02d" % km_index
		km_post.position = Vector3(-7.45, 0.0, z_km)
		output_root.add_child(km_post)

		geometry.create_visual_box("BadanPatokKM", Vector3(0.0, 0.38, 0.0), Vector3(0.24, 0.76, 0.16), concrete, km_post)
		geometry.create_visual_box("KepalaPatokKM", Vector3(0.0, 0.78, 0.0), Vector3(0.26, 0.10, 0.18), rust, km_post)
		var km_label := Label3D.new()
		km_label.name = "TulisanKM"
		km_label.text = "KM 0%d" % km_index
		km_label.position = Vector3(0.0, 0.46, 0.09)
		km_label.font_size = 14
		km_label.pixel_size = 0.004
		km_label.modulate = Color("#dfd7c2")
		km_label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		km_post.add_child(km_label)


func _build_storytelling_vignettes() -> void:
	# Cerita baru ditempatkan di bahu luar hutan, bukan di area misi Rumah Tua.
	# Rumah kosong di samping pos ronda dan Rumah Tua sudah dibuat builder misi;
	# jangan menggandakan bangunan atau mengubah trigger yang dimilikinya.
	var side: float = 1.0
	var z_pos: float = -600.0
	if not _is_spot_clear(side, z_pos, 18.0):
		return
	_register_prop_spot(side, z_pos)

	var story_root := Node3D.new()
	story_root.name = "VinyetMotorTerlantarHutan"
	story_root.position = Vector3(9.1, 0.0, z_pos)
	story_root.rotation.y = deg_to_rad(-12.0)
	output_root.add_child(story_root)

	var rust_material := geometry.create_material(Color("#4a342c"), "res://assets/textures/world/corrugated_rust.png")
	var dark_metal := geometry.create_material(Color("#252a2b"))
	var faded_red := geometry.create_material(Color("#573b34"), "res://assets/textures/world/weathered_wood.png")
	var rubber := geometry.create_material(Color("#171b1d"))
	var dusty_chrome := geometry.create_material(Color("#68675f"))
	var seat_material := geometry.create_material(Color("#282624"))

	# Motor bebek tua yang ditinggalkan. Seluruh bagian visual-only: tanpa body,
	# collision, raycast, atau interaksi baru.
	var wheel_mesh := CylinderMesh.new()
	wheel_mesh.top_radius = 0.34
	wheel_mesh.bottom_radius = 0.34
	wheel_mesh.height = 0.12
	wheel_mesh.radial_segments = 8
	for wheel_index in range(2):
		var wheel := MeshInstance3D.new()
		wheel.name = "RodaMotorTerlantar_%d" % wheel_index
		wheel.mesh = wheel_mesh
		wheel.position = Vector3(0.0, 0.35, -0.82 + float(wheel_index) * 1.64)
		wheel.rotation.z = PI * 0.5
		wheel.material_override = rubber
		story_root.add_child(wheel)
		var hub := MeshInstance3D.new()
		hub.name = "TromolRodaMotor_%d" % wheel_index
		var hub_mesh := CylinderMesh.new()
		hub_mesh.top_radius = 0.13
		hub_mesh.bottom_radius = 0.13
		hub_mesh.height = 0.135
		hub_mesh.radial_segments = 7
		hub.mesh = hub_mesh
		hub.position = wheel.position
		hub.rotation.z = PI * 0.5
		hub.material_override = dusty_chrome
		story_root.add_child(hub)

	geometry.create_visual_box("RangkaMotorTerlantar", Vector3(0.0, 0.66, 0.0), Vector3(0.13, 0.34, 1.12), dark_metal, story_root, Vector3(deg_to_rad(-8.0), 0.0, 0.0))
	geometry.create_visual_box("TangkiMotorTerlantar", Vector3(0.0, 0.94, -0.12), Vector3(0.52, 0.34, 0.54), faded_red, story_root, Vector3(0.0, 0.0, deg_to_rad(-8.0)))
	geometry.create_visual_box("JokMotorTerlantar", Vector3(0.0, 0.88, 0.43), Vector3(0.48, 0.13, 0.62), seat_material, story_root)
	geometry.create_visual_box("MesinMotorTerlantar", Vector3(0.0, 0.53, 0.05), Vector3(0.44, 0.42, 0.48), rust_material, story_root)
	geometry.create_visual_box("SpakborBelakangMotorTerlantar", Vector3(0.0, 0.7, 0.88), Vector3(0.56, 0.08, 0.7), rust_material, story_root, Vector3(deg_to_rad(-9.0), 0.0, 0.0))
	geometry.create_visual_box("LampuDepanPecahMotorTerlantar", Vector3(0.0, 1.0, -0.72), Vector3(0.25, 0.22, 0.12), dusty_chrome, story_root)
	geometry.create_visual_box("StangMotorTerlantar", Vector3(0.0, 1.12, -0.68), Vector3(0.82, 0.06, 0.07), dark_metal, story_root, Vector3(0.0, 0.0, deg_to_rad(7.0)))
	var exhaust := MeshInstance3D.new()
	exhaust.name = "KnalpotBerkaratMotorTerlantar"
	var exhaust_mesh := CylinderMesh.new()
	exhaust_mesh.top_radius = 0.07
	exhaust_mesh.bottom_radius = 0.09
	exhaust_mesh.height = 0.78
	exhaust_mesh.radial_segments = 6
	exhaust.mesh = exhaust_mesh
	exhaust.position = Vector3(0.34, 0.47, 0.48)
	exhaust.rotation.x = PI * 0.5
	exhaust.material_override = rust_material
	story_root.add_child(exhaust)
	geometry.create_visual_box("StandarSampingMotorTerlantar", Vector3(0.26, 0.13, 0.16), Vector3(0.055, 0.28, 0.07), dark_metal, story_root, Vector3(0.0, 0.0, deg_to_rad(-18.0)))

	# Bekas aktivitas terakhir: peti terbuka, jeriken rebah, dan sandal yang tertinggal.
	var belongings := Node3D.new()
	belongings.name = "BarangWargaTertinggal"
	belongings.position = Vector3(0.95, 0.0, 0.58)
	belongings.rotation.y = deg_to_rad(18.0)
	story_root.add_child(belongings)
	geometry.create_visual_box("PetiKayuTerbuka", Vector3(0.0, 0.18, 0.0), Vector3(0.62, 0.36, 0.52), rust_material, belongings, Vector3(0.0, 0.0, deg_to_rad(8.0)))
	geometry.create_visual_box("PapanPetiTerlepas", Vector3(0.48, 0.08, -0.12), Vector3(0.58, 0.055, 0.14), faded_red, belongings, Vector3(0.0, 0.0, deg_to_rad(22.0)))
	var jerrycan := MeshInstance3D.new()
	jerrycan.name = "JerikenRebah"
	var jerrycan_mesh := BoxMesh.new()
	jerrycan_mesh.size = Vector3(0.27, 0.42, 0.18)
	jerrycan.mesh = jerrycan_mesh
	jerrycan.position = Vector3(-0.52, 0.14, 0.38)
	jerrycan.rotation.z = deg_to_rad(68.0)
	jerrycan.material_override = geometry.create_material(Color("#545b46"))
	belongings.add_child(jerrycan)
	var sandal_material := geometry.create_material(Color("#292d2c"))
	geometry.create_visual_box("SandalTertinggalKiri", Vector3(-0.48, 0.035, -0.42), Vector3(0.14, 0.045, 0.34), sandal_material, belongings, Vector3(0.0, 0.0, deg_to_rad(16.0)))
	geometry.create_visual_box("SandalTertinggalKanan", Vector3(-0.2, 0.035, -0.58), Vector3(0.14, 0.045, 0.34), sandal_material, belongings, Vector3(0.0, 0.0, deg_to_rad(-22.0)))

	# Petunjuk supernatural dibuat samar dan hanya terbaca saat disorot: jejak
	# berwarna dingin pada tanah, tanpa animasi, Light node, atau trigger gameplay.
	var trace_material := StandardMaterial3D.new()
	trace_material.albedo_color = Color("#34443e")
	trace_material.roughness = 1.0
	trace_material.emission_enabled = true
	trace_material.emission = Color("#45594f")
	trace_material.emission_energy_multiplier = 0.12
	trace_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	for print_index in range(7):
		var footprint := MeshInstance3D.new()
		footprint.name = "JejakTakWajar_%02d" % print_index
		var footprint_mesh := BoxMesh.new()
		footprint_mesh.size = Vector3(0.12, 0.014, 0.26)
		footprint.mesh = footprint_mesh
		var foot_side: float = -0.13 if print_index % 2 == 0 else 0.13
		footprint.position = Vector3(1.28 + foot_side, 0.012, -0.9 - float(print_index) * 0.62)
		footprint.rotation.y = deg_to_rad(9.0 if print_index % 2 == 0 else -13.0)
		footprint.material_override = trace_material
		story_root.add_child(footprint)
	geometry.create_visual_box("GoresanTanahTertarik", Vector3(1.28, 0.012, -3.15), Vector3(0.08, 0.012, 1.05), geometry.create_material(Color("#262d29")), story_root, Vector3(0.0, 0.0, deg_to_rad(-7.0)))


func _build_psx_vegetation() -> void:
	# Fase 6.3+: chunked MultiMeshes dengan kepadatan tinggi per klaster (semak + rumput + batu pangkal)
	# namun tetap menjaga jarak aman dari jalan, bukaan akses, dan properti tepi jalan.
	var shrub_mesh := SphereMesh.new()
	shrub_mesh.radius = 0.62
	shrub_mesh.height = 1.05
	shrub_mesh.radial_segments = 5
	shrub_mesh.rings = 3
	var shrub_material := StandardMaterial3D.new()
	shrub_material.albedo_color = Color.WHITE
	shrub_material.vertex_color_use_as_albedo = true
	shrub_material.roughness = 1.0
	shrub_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST

	var grass_mesh := CylinderMesh.new()
	grass_mesh.top_radius = 0.015
	grass_mesh.bottom_radius = 0.085
	grass_mesh.height = 0.64
	grass_mesh.radial_segments = 4
	var grass_material := StandardMaterial3D.new()
	grass_material.albedo_color = Color.WHITE
	grass_material.vertex_color_use_as_albedo = true
	grass_material.roughness = 1.0
	grass_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST

	var rock_mesh := SphereMesh.new()
	rock_mesh.radius = 0.28
	rock_mesh.height = 0.34
	rock_mesh.radial_segments = 5
	rock_mesh.rings = 2
	var rock_material := StandardMaterial3D.new()
	rock_material.albedo_color = Color.WHITE
	rock_material.vertex_color_use_as_albedo = true
	rock_material.roughness = 1.0
	rock_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST

	var shrub_palette: Array[Color] = [
		Color("#26382b"), Color("#30412c"), Color("#3b4930"), Color("#202f28")
	]
	var grass_palette: Array[Color] = [
		Color("#34432c"), Color("#465238"), Color("#29392a")
	]
	var rock_palette: Array[Color] = [
		Color("#464743"), Color("#393b37"), Color("#52514b")
	]

	# Bagi rute 720 m menjadi 4 region culling/light dengan interval stasiun 14 m.
	for chunk_index in range(4):
		var station_start: int = 2 + chunk_index * 12
		var station_end: int = mini(50, station_start + 12)
		var shrub_transforms: Array[Transform3D] = []
		var shrub_colors: Array[Color] = []
		var grass_transforms: Array[Transform3D] = []
		var grass_colors: Array[Color] = []
		var rock_transforms: Array[Transform3D] = []
		var rock_colors: Array[Color] = []

		for station_index in range(station_start, station_end):
			var z_pos: float = -float(station_index) * 14.0
			var forest_factor: float = clampf((absf(z_pos) - 240.0) / 340.0, 0.0, 1.0)
			for side: float in [-1.0, 1.0]:
				if _is_vegetation_reserved(side, z_pos):
					continue
				var cluster_count: int = 1 + int(floor(forest_factor * 2.0))
				for cluster_index in range(cluster_count):
					var lateral_offset: float = 8.05 + float(cluster_index) * 0.85 + float((station_index + cluster_index) % 3) * 0.18
					var cluster_z: float = z_pos + float((station_index * 3 + cluster_index * 5) % 5 - 2) * 0.68
					if _is_vegetation_reserved(side, cluster_z):
						continue
					var center := Vector3(side * lateral_offset, 0.0, cluster_z)

					# 3 siluet semak low-poly bertumpuk rapat per klaster.
					for shrub_index in range(3):
						var shrub_scale := Vector3(
							0.58 + float((station_index + shrub_index) % 3) * 0.14,
							0.40 + float((station_index + cluster_index + shrub_index) % 2) * 0.14,
							0.56 + float((station_index + shrub_index * 2) % 3) * 0.13
						)
						var shrub_position := center + Vector3(
							side * (float(shrub_index % 2) * 0.44 - 0.18),
							0.525 * shrub_scale.y + 0.015,
							(float(shrub_index) - 1.0) * 0.34
						)
						var shrub_basis := Basis.from_euler(Vector3(0.0, deg_to_rad(float((station_index * 17 + shrub_index * 41) % 360)), 0.0)).scaled(shrub_scale)
						shrub_transforms.append(Transform3D(shrub_basis, shrub_position))
						shrub_colors.append(shrub_palette[posmod(station_index + cluster_index + shrub_index, shrub_palette.size())])

					# 5-8 helai rumput padat mengelilingi pangkal semak.
					var blade_count: int = 5 + int(round(forest_factor * 3.0))
					for blade_index in range(blade_count):
						var blade_height: float = 0.70 + float((station_index + blade_index) % 4) * 0.16 + forest_factor * 0.20
						var blade_scale := Vector3(0.84, blade_height, 0.84)
						var blade_rotation := Vector3(
							deg_to_rad(float((station_index + blade_index * 3) % 17) - 8.0),
							deg_to_rad(float((station_index * 29 + blade_index * 53) % 360)),
							deg_to_rad(float((blade_index % 3) - 1) * 14.0)
						)
						var blade_position := center + Vector3(
							side * (float(blade_index % 3) - 1.0) * 0.20,
							blade_height * 0.48,
							(float(blade_index) - float(blade_count - 1) * 0.5) * 0.12
						)
						grass_transforms.append(Transform3D(Basis.from_euler(blade_rotation).scaled(blade_scale), blade_position))
						grass_colors.append(grass_palette[posmod(station_index + blade_index, grass_palette.size())])

					# 1-2 batu rendah di pangkal klaster untuk mengikat siluet ke tanah.
					var rock_count: int = 1 if forest_factor < 0.4 else 2
					for rock_index in range(rock_count):
						var rock_scale := Vector3(
							0.75 + float((station_index + rock_index) % 3) * 0.22,
							0.55 + float((station_index + cluster_index) % 2) * 0.18,
							0.70 + float((station_index + rock_index * 2) % 3) * 0.20
						)
						var rock_position := center + Vector3(
							-side * (0.28 + float(rock_index) * 0.18),
							0.12 * rock_scale.y,
							(float(rock_index) - 0.5) * 0.42
						)
						var rock_basis := Basis.from_euler(Vector3(0.06, deg_to_rad(float((station_index * 31 + rock_index * 67) % 360)), -0.05)).scaled(rock_scale)
						rock_transforms.append(Transform3D(rock_basis, rock_position))
						rock_colors.append(rock_palette[posmod(station_index + rock_index, rock_palette.size())])

		var bounds_start_z: float = -float(station_end) * 14.0 - 4.0
		var bounds_end_z: float = -float(station_start) * 14.0 + 4.0
		var chunk_bounds := AABB(Vector3(-13.5, -0.25, bounds_start_z), Vector3(27.0, 2.8, bounds_end_z - bounds_start_z))
		_add_vegetation_multimesh("SemakPSX_%02d" % chunk_index, shrub_mesh, shrub_material, shrub_transforms, shrub_colors, chunk_bounds)
		_add_vegetation_multimesh("RumputLiarPSX_%02d" % chunk_index, grass_mesh, grass_material, grass_transforms, grass_colors, chunk_bounds)
		_add_vegetation_multimesh("BatuSemakPSX_%02d" % chunk_index, rock_mesh, rock_material, rock_transforms, rock_colors, chunk_bounds)


func _add_vegetation_multimesh(node_name: String, mesh: Mesh, material: Material, transforms: Array[Transform3D], colors: Array[Color], bounds: AABB) -> void:
	if transforms.is_empty():
		return
	var multi_mesh := MultiMesh.new()
	multi_mesh.transform_format = MultiMesh.TRANSFORM_3D
	multi_mesh.use_colors = true
	multi_mesh.mesh = mesh
	multi_mesh.custom_aabb = bounds
	multi_mesh.instance_count = transforms.size()
	for index in range(transforms.size()):
		multi_mesh.set_instance_transform(index, transforms[index])
		multi_mesh.set_instance_color(index, colors[index])
	var multi_instance := MultiMeshInstance3D.new()
	multi_instance.name = node_name
	multi_instance.multimesh = multi_mesh
	multi_instance.material_override = material
	multi_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	output_root.add_child(multi_instance)


func _is_vegetation_reserved(side: float, z_pos: float) -> bool:
	if absf(z_pos) > road_length - 10.0 or _is_road_access_opening(side, z_pos):
		return true
	if mission_clearance_checker.is_valid() and bool(mission_clearance_checker.call(z_pos, side)):
		return true
	# Jaga jarak bersih 6.5 m di sekitar seluruh properti struktural & vinyet yang sudah terpasang.
	var side_sign: float = signf(side)
	for spot: Vector2 in _occupied_spots:
		if spot.x == side_sign and absf(spot.y - z_pos) < 6.5:
			return true
	return false


func build_old_house_approach() -> void:
	# Pagar tua dan tumbuhan liar mengarahkan pemain; permukaan jalan dibuat oleh builder Rumah Tua.
	var approach := Node3D.new()
	approach.name = "HalamanRumahTua"
	approach.position = Vector3(12.0, 0.0, -480.0)
	output_root.add_child(approach)
	# Lantai porch, JalurMasukGerbang, dan parkiran dibuat builder Rumah Tua;
	# hindari mesh jalan visual kedua yang coplanar di atas ketiga permukaan itu.
	# The mansion has a concrete perimeter wall; avoid overlaying a second, conflicting wooden fence.
	for side: float in [-1.0, 1.0]:
		for stone_index in range(4):
			var stone := MeshInstance3D.new()
			stone.name = "BatuTamanGerbang_%s_%d" % [int(side), stone_index]
			var stone_mesh := SphereMesh.new()
			stone_mesh.radius = randf_range(0.18, 0.32)
			stone_mesh.height = 0.22
			stone_mesh.radial_segments = 6
			stone_mesh.rings = 3
			stone.mesh = stone_mesh
			stone.position = Vector3(side * randf_range(5.9, 7.1), 0.1, 2.3 - float(stone_index) * 2.1)
			stone.material_override = geometry.create_material(Color("#41413e"))
			approach.add_child(stone)
	for weed_index in range(16):
		var weed := MeshInstance3D.new()
		weed.name = "RumpunRumputTua_%02d" % weed_index
		var weed_mesh := SphereMesh.new()
		weed_mesh.radius = randf_range(0.25, 0.48)
		weed_mesh.height = 0.24
		weed_mesh.radial_segments = 5
		weed_mesh.rings = 3
		weed.mesh = weed_mesh
		var side := -1.0 if weed_index % 2 == 0 else 1.0
		weed.position = Vector3(side * randf_range(5.7, 7.1), 0.12, randf_range(-8.0, 9.0))
		weed.material_override = geometry.create_material(Color("#26352a"))
		approach.add_child(weed)
