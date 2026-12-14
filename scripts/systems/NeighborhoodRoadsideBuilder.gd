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


func configure(root: Node3D, geometry_factory: NeighborhoodGeometryFactory, length: float, width: float, asphalt_texture: String, on_interaction: Callable) -> void:
	output_root = root
	geometry = geometry_factory
	road_length = length
	road_width = width
	asphalt_texture_path = asphalt_texture
	interaction_callback = on_interaction


func build_road_surface() -> void:
	var _concrete_mat := geometry.create_material(Color("#666a69"), "res://assets/textures/world/concrete_worn.png", Vector3(0.7, 0.7, 0.7))
	var amber_reflect_mat := geometry.create_material(Color("#bb9b58"))
	amber_reflect_mat.emission_enabled = true
	amber_reflect_mat.emission = Color("#493a22")
	amber_reflect_mat.emission_energy_multiplier = 0.35

	# Garis tepi, drainase, dan kedua bibir trotoar memiliki bukaan di akses kawasan.
	for side in [-1.0, 1.0]:
		var access_intervals: Array[Vector2] = _road_access_intervals(side)
		_build_segmented_roadside_feature("GarisTepiJalan_%s" % int(side), side * (road_width * 0.5 - 0.22), 0.017, 0.08, 0.025, Color("#c5c0aa"), "", access_intervals)
		_build_segmented_roadside_feature("SaluranAir_%s" % int(side), side * 6.65, -0.02, 0.48, 0.1, Color("#292f30"), "res://assets/textures/world/concrete_worn.png", access_intervals)
		_build_segmented_roadside_feature("KurbDalamTrotoar_%s" % int(side), side * (road_width * 0.5 + 0.08), 0.06, 0.16, 0.12, Color("#777879"), "res://assets/textures/world/concrete_worn.png", access_intervals)
		_build_segmented_roadside_feature("BibirTrotoar_%s" % int(side), side * 6.36, 0.07, 0.22, 0.28, Color("#66686a"), "res://assets/textures/world/concrete_worn.png", access_intervals)

	# Marka tengah reflektif dan mata kucing setiap beberapa meter.
	for index in range(int(ceil(road_length / 10.0))):
		var z_line := -float(index) * 10.0 - 5.0
		if index % 4 == 0:
			for side in [-1.0, 1.0]:
				var reflector := geometry.create_visual_box("PakuJalan_%02d_%d" % [index, int(side)], Vector3(side * (road_width * 0.5 - 0.48), 0.04, z_line), Vector3(0.12, 0.055, 0.18), amber_reflect_mat, output_root)
				reflector.rotation.y = deg_to_rad(12.0)

	# Paver di trotoar, sambungan ekspansi, dan kisi drainase.
	for side in [-1.0, 1.0]:
		for index in range(int(ceil(road_length / 8.0))):
			var z_mid := -float(index) * 8.0 - 4.0
			if _is_road_access_opening(side, z_mid):
				continue
			geometry.create_visual_box("NatTrotoar_%s_%03d" % [int(side), index], Vector3(side * 4.95, 0.006, z_mid), Vector3(2.35, 0.012, 0.045), geometry.create_material(Color("#34383b")), output_root)
			if index % 3 == 0:
				geometry.create_visual_box("KisiDrainase_%s_%03d" % [int(side), index], Vector3(side * 6.65, 0.035, z_mid), Vector3(0.36, 0.035, 0.9), _concrete_mat, output_root)
				for grate_line in range(4):
					geometry.create_visual_box("SlotKisi_%s_%03d_%d" % [int(side), index, grate_line], Vector3(side * 6.65, 0.057, z_mid - 0.32 + float(grate_line) * 0.21), Vector3(0.3, 0.012, 0.045), geometry.create_material(Color("#25292c")), output_root)
	# Retak, tambalan aspal dan genangan kecil diletakkan di luar jalur utama roda.
	var patch_positions: Array[Vector3] = [
		Vector3(-2.25, 0.012, -64.0), Vector3(1.7, 0.012, -146.0),
		Vector3(-1.4, 0.012, -230.0), Vector3(2.3, 0.012, -372.0),
		Vector3(-2.0, 0.012, -435.0), Vector3(1.25, 0.012, -548.0),
		Vector3(-2.1, 0.012, -594.0), Vector3(2.0, 0.012, -656.0),
		Vector3(-1.15, 0.012, -698.0)
	]
	for index in range(patch_positions.size()):
		if absf(patch_positions[index].z) > road_length - 8.0:
			continue
		var patch := geometry.create_visual_box("TambalanAspal_%d" % index, patch_positions[index], Vector3(0.78 + float(index % 2) * 0.25, 0.018, 1.2), geometry.create_material(Color("#292e33"), asphalt_texture_path), output_root)
		patch.rotation.y = deg_to_rad(float(index * 13 - 20))
	for puddle_data: Vector3 in [Vector3(-2.1, 0.015, -92.0), Vector3(2.45, 0.015, -292.0), Vector3(-1.9, 0.015, -402.0), Vector3(2.2, 0.015, -572.0), Vector3(-2.4, 0.015, -674.0)]:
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
	for z_pos in [-248.0, -264.0, -392.0, -408.0, -456.0, -504.0]:
		for side in [-1.0, 1.0]:
			var post := geometry.create_visual_box("PatokReflektor_%s_%d" % [int(side), roundi(absf(z_pos))], Vector3(side * 5.2, 0.55, z_pos), Vector3(0.16, 1.1, 0.16), geometry.create_material(Color("#a19a80")), output_root)
			geometry.create_visual_box("PitaReflektor_%s_%d" % [int(side), roundi(absf(z_pos))], Vector3(side * 5.2, 0.72, z_pos - 0.01), Vector3(0.18, 0.18, 0.18), geometry.create_material(Color("#d8b66d")), output_root)
			post.rotation.z = deg_to_rad(2.0)

	# Penanda gang yang terbaca dari arah kedatangan motor.
	build_road_sign(Vector3(-7.8, 0.0, -78.0), "GANG HAJI SOMAD", "RUMAH NO. 04  →", Color("#53634d"))
	build_road_sign(Vector3(7.8, 0.0, -326.0), "POS RONDA", "DESA SUKAMATI", Color("#4a5960"))
	build_road_sign(Vector3(-7.8, 0.0, -452.0), "JALAN BUNTU", "RUMAH TUA", Color("#624b3f"))
	_build_sidewalk_moss_details()
	_build_roadside_warning_detail()


func _build_sidewalk_moss_details() -> void:
	var moss_material := geometry.create_material(Color("#384238"), "res://assets/textures/world/mud_grass.png", Vector3(0.5, 0.5, 0.5))
	var moss_z_positions: Array[float] = [-46.0, -126.0, -214.0, -270.0, -390.0, -558.0, -630.0, -690.0]
	for side in [-1.0, 1.0]:
		for index in range(moss_z_positions.size()):
			var z_pos: float = moss_z_positions[index]
			if absf(z_pos) > road_length - 5.0 or _is_road_access_opening(side, z_pos):
				continue
			# Lumut tipis mengikuti tepi trotoar, sepenuhnya dekoratif dan tanpa collider.
			geometry.create_visual_box(
				"LumutTrotoar_%d_%02d" % [int(side), index],
				Vector3(side * 6.05, 0.008, z_pos),
				Vector3(0.11, 0.014, 1.35),
				moss_material,
				output_root
			)


func _build_roadside_warning_detail() -> void:
	# Papan pudar dan sampah kecil memperkuat transisi ke bagian desa yang lebih sepi.
	# Diletakkan di luar trotoar dan tidak menambah collision/interaksi baru.
	var detail_root := Node3D.new()
	detail_root.name = "DetailPeringatanJalanSepi"
	detail_root.position = Vector3(-8.8, 0.0, -548.0)
	detail_root.rotation.y = PI * 0.5
	output_root.add_child(detail_root)
	var wood_material := geometry.create_material(Color("#493a30"), "res://assets/textures/world/weathered_wood.png")
	var board_material := geometry.create_material(Color("#5b4b36"), "res://assets/textures/world/concrete_worn.png")
	for post_x in [-0.72, 0.72]:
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
	for x_side in [-2.9, 2.9]:
		geometry.create_box("DindingSampingWarung_%s" % x_side, Vector3(x_side, 1.7, -0.1), Vector3(0.18, 3.4, 4.2), Color("#55483c"), true, warung, wood)
	geometry.create_box("AtapWarung", Vector3(0, 3.48, -0.05), Vector3(6.5, 0.22, 5.1), Color("#43484a"), false, warung, metal)
	geometry.create_visual_box("KanopiWarung", Vector3(0, 3.0, 1.6), Vector3(6.3, 0.18, 1.9), geometry.create_material(Color("#763e35"), metal), warung)
	for x_side in [-2.65, 2.65]:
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
	for stool_x in [-1.5, 0.0, 1.5]:
		geometry.create_visual_box("BangkuWarung_%s" % stool_x, Vector3(stool_x, 0.42, 2.75), Vector3(0.65, 0.16, 0.65), geometry.create_material(Color("#624a36"), wood), warung)
		for dx in [-0.22, 0.22]:
			for dz in [-0.22, 0.22]:
				geometry.create_visual_box("KakiBangku_%s_%s_%s" % [stool_x, dx, dz], Vector3(stool_x + dx, 0.2, 2.75 + dz), Vector3(0.08, 0.4, 0.08), geometry.create_material(Color("#42352c"), wood), warung)
	for crate_index in range(3):
		geometry.create_box("PetiMinuman_%d" % crate_index, Vector3(-2.2 + float(crate_index) * 0.72, 0.35, -0.9), Vector3(0.62, 0.7, 0.62), Color("#5a4936"), false, warung, wood)
	var lamp_visual := geometry.create_visual_box("LampuWarung", Vector3(0, 2.9, 1.82), Vector3(0.42, 0.18, 0.38), geometry.create_material(Color("#ffd594")), warung)
	var lamp_mat := lamp_visual.material_override as StandardMaterial3D
	lamp_mat.emission_enabled = true
	lamp_mat.emission = Color("#ffad55")
	lamp_mat.emission_energy_multiplier = 2.0
	var lamp := OmniLight3D.new()
	lamp.name = "CahayaWarung"
	lamp.position = Vector3(0, 2.65, 1.7)
	lamp.light_color = Color("#ffb767")
	lamp.light_energy = 1.35
	lamp.omni_range = 8.0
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
func build_old_house_approach() -> void:
	# Pagar tua dan tumbuhan liar mengarahkan pemain; permukaan jalan dibuat oleh builder Rumah Tua.
	var approach := Node3D.new()
	approach.name = "HalamanRumahTua"
	approach.position = Vector3(12.0, 0.0, -480.0)
	output_root.add_child(approach)
	# Lantai porch, JalurMasukGerbang, dan parkiran dibuat builder Rumah Tua;
	# hindari mesh jalan visual kedua yang coplanar di atas ketiga permukaan itu.
	# The mansion has a concrete perimeter wall; avoid overlaying a second, conflicting wooden fence.
	for side in [-1.0, 1.0]:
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
