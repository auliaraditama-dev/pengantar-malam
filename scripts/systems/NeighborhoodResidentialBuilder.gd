class_name NeighborhoodResidentialBuilder
extends RefCounted

const FOLIAGE_CUTOUT_SHADER: Shader = preload("res://shaders/psx_foliage_cutout.gdshader")

var output_root: Node3D
var geometry: NeighborhoodGeometryFactory
var road_width: float
var wall_colors: Array[Color]
var wall_texture_path: String
var roof_texture_path: String
var tree_model_path: String


func configure(root: Node3D, geometry_factory: NeighborhoodGeometryFactory, width: float, colors: Array[Color], wall_texture: String, roof_texture: String, tree_model: String) -> void:
	output_root = root
	geometry = geometry_factory
	road_width = width
	wall_colors = colors
	wall_texture_path = wall_texture
	roof_texture_path = roof_texture
	tree_model_path = tree_model


func build_house(sisi: float, z_pos: float, seed_idx: int, x_override: float = NAN, walkway_end_override: float = NAN) -> void:
	var rumah := Node3D.new()
	rumah.name = "RumahWarga_%03d_%s" % [seed_idx, "Kiri" if sisi < 0.0 else "Kanan"]
	# Keep the full house and roof footprint clear of both the main road and sidewalk.
	# A 9.15 m center setback leaves about 2.6 m between the largest roof overhang and sidewalk edge.
	var jarak_dari_tengah: float = (road_width * 0.5) + 9.15
	var posisi_x: float = sisi * jarak_dari_tengah if is_nan(x_override) else x_override
	rumah.position = Vector3(posisi_x, 0.0, z_pos)
	rumah.rotation.y = -PI * 0.5 if sisi > 0.0 else PI * 0.5
	output_root.add_child(rumah)

	var tipe_rumah: int = posmod(seed_idx + (1 if sisi > 0.0 else 0), 3)
	var nama_tipe: Array[String] = ["Sederhana", "Kontrakan", "RumahLama"]
	rumah.set_meta("tipe_rumah", nama_tipe[tipe_rumah])
	var lebar: float
	var dalam: float
	match tipe_rumah:
		0:
			lebar = randf_range(7.0, 8.5)
			dalam = randf_range(6.4, 7.5)
		1:
			lebar = randf_range(6.2, 6.9)
			dalam = randf_range(6.2, 7.1)
		_:
			lebar = randf_range(7.4, 8.5)
			dalam = randf_range(6.0, 7.0)
	var tinggi := randf_range(3.2, 4.0)
	var col_dinding := wall_colors[posmod(seed_idx, wall_colors.size())]
	var wall_texture := wall_texture_path
	var wood_texture := "res://assets/textures/world/weathered_wood.png"
	var roof_texture := roof_texture_path
	if tipe_rumah == 1:
		col_dinding = col_dinding.lerp(Color("#737b7b"), 0.38)
		roof_texture = "res://assets/textures/world/corrugated_rust.png"
	elif tipe_rumah == 2:
		col_dinding = col_dinding.darkened(0.2)
		wall_texture = wood_texture

	# Massa utama rumah dan lis beton bawah yang sedikit lembap.
	geometry.create_box("Badan", Vector3(0, tinggi * 0.5, 0), Vector3(lebar, tinggi, dalam), col_dinding, true, rumah, wall_texture)
	geometry.create_box("PlintBeton", Vector3(0, 0.17, 0), Vector3(lebar + 0.18, 0.34, dalam + 0.18), Color("#555951"), false, rumah, "res://assets/textures/world/concrete_worn.png")

	# Atap pelana dua sisi. Bentuk ini menggantikan atap datar/prism polos.
	var sudut_atap := deg_to_rad(27.0)
	var panel_atap_kiri := geometry.create_visual_box("AtapKiri", Vector3(-lebar * 0.25, tinggi + 0.47, 0), Vector3(lebar * 0.58, 0.22, dalam + 0.78), geometry.create_material(Color("#704338"), roof_texture, Vector3(0.72, 0.72, 0.72)), rumah)
	panel_atap_kiri.rotation.z = sudut_atap
	var panel_atap_kanan := geometry.create_visual_box("AtapKanan", Vector3(lebar * 0.25, tinggi + 0.47, 0), Vector3(lebar * 0.58, 0.22, dalam + 0.78), geometry.create_material(Color("#704338"), roof_texture, Vector3(0.72, 0.72, 0.72)), rumah)
	panel_atap_kanan.rotation.z = -sudut_atap
	geometry.create_visual_box("NokAtap", Vector3(0, tinggi + 1.09, 0), Vector3(0.22, 0.24, dalam + 0.88), geometry.create_material(Color("#49312d"), wood_texture), rumah)
	for ujung_z in [-1.0, 1.0]:
		geometry.create_visual_box("LisGable_%s" % str(ujung_z), Vector3(0, tinggi + 0.45, ujung_z * (dalam * 0.5 + 0.2)), Vector3(lebar + 0.15, 0.16, 0.13), geometry.create_material(Color("#3e3330"), wood_texture), rumah)

	# Kanopi teras, dua tiang, undakan dan kusen pintu.
	geometry.create_visual_box("KanopiTeras", Vector3(0, tinggi - 0.12, dalam * 0.5 + 1.05), Vector3(3.9, 0.18, 2.25), geometry.create_material(Color("#514039"), roof_texture), rumah)
	for x_post in [-1.78, 1.78]:
		geometry.create_visual_box("TiangTeras_%s" % str(x_post), Vector3(x_post, (tinggi - 0.2) * 0.5, dalam * 0.5 + 1.85), Vector3(0.16, tinggi - 0.2, 0.16), geometry.create_material(Color("#60483a"), wood_texture), rumah)
	geometry.create_box("UndakanTeras", Vector3(0, 0.12, dalam * 0.5 + 1.25), Vector3(3.0, 0.24, 1.0), Color("#67635a"), false, rumah, "res://assets/textures/world/concrete_worn.png")
	# Jalur paving menghubungkan undakan tiap rumah ke trotoar tanpa menutup gerbang pagar.
	var walkway_start: float = dalam * 0.5 + 1.12
	var walkway_end: float = 6.05
	if not is_nan(walkway_end_override):
		walkway_end = maxf(walkway_start + 0.8, walkway_end_override)
	elif is_nan(x_override):
		walkway_end = maxf(6.05, absf(posisi_x) - (road_width * 0.5 + 2.4))
	var walkway_length: float = maxf(0.8, walkway_end - walkway_start)
	var walkway_center: float = (walkway_start + walkway_end) * 0.5
	geometry.create_box("JalurPavingRumah", Vector3(0.0, -0.015, walkway_center), Vector3(1.32, 0.07, walkway_length), Color("#656361"), false, rumah, "res://assets/textures/world/stone_pavers.png")
	# Dua petak halaman non-collision membingkai jalur depan dan memberi ruang untuk properti rumah.
	var yard_start: float = minf(walkway_end, walkway_start + 0.65)
	var yard_length: float = maxf(0.0, walkway_end - yard_start)
	var yard_width: float = maxf(1.0, lebar * 0.5 - 0.82)
	var yard_side_x: float = 0.82 + yard_width * 0.5
	var yard_material := geometry.create_material(Color("#514d42") if tipe_rumah != 2 else Color("#3b4438"), "res://assets/textures/world/mud_grass.png")
	if yard_length > 0.1:
		for yard_side: float in [-1.0, 1.0]:
			geometry.create_visual_box("PetakHalaman_%s" % int(yard_side), Vector3(yard_side * yard_side_x, 0.003, yard_start + yard_length * 0.5), Vector3(yard_width, 0.018, yard_length), yard_material, rumah)
	for path_edge_x in [-0.69, 0.69]:
		geometry.create_visual_box("LisJalurPavingRumah_%s" % path_edge_x, Vector3(path_edge_x, 0.02, walkway_center), Vector3(0.055, 0.045, walkway_length), geometry.create_material(Color("#514f4d")), rumah)
	for paver_joint in range(1, 5):
		var joint_z := walkway_start + walkway_length * float(paver_joint) / 5.0
		geometry.create_visual_box("SambunganPavingRumah_%d" % paver_joint, Vector3(0.0, 0.022, joint_z), Vector3(1.22, 0.012, 0.035), geometry.create_material(Color("#484a49")), rumah)
	geometry.create_visual_box("AmbangTrotoarRumah", Vector3(0.0, 0.025, walkway_end - 0.12), Vector3(1.32, 0.045, 0.28), geometry.create_material(Color("#77736a")), rumah)
	for tactile_index in range(3):
		var tactile_z := walkway_end - 0.52 + float(tactile_index) * 0.16
		geometry.create_visual_box("PemanduTrotoarRumah_%d" % tactile_index, Vector3(0.0, 0.053, tactile_z), Vector3(1.12, 0.016, 0.045), geometry.create_material(Color("#b0a895")), rumah)
	geometry.create_box("Pintu", Vector3(0.0, 1.05, (dalam * 0.5) + 0.08), Vector3(0.98, 2.1, 0.16), Color("#4c352c"), false, rumah, wood_texture)
	geometry.create_visual_box("KusenPintuKiri", Vector3(-0.56, 1.08, dalam * 0.5 + 0.15), Vector3(0.12, 2.25, 0.12), geometry.create_material(Color("#2c2928"), wood_texture), rumah)
	geometry.create_visual_box("KusenPintuKanan", Vector3(0.56, 1.08, dalam * 0.5 + 0.15), Vector3(0.12, 2.25, 0.12), geometry.create_material(Color("#2c2928"), wood_texture), rumah)
	geometry.create_visual_box("AmbangPintu", Vector3(0, 2.2, dalam * 0.5 + 0.15), Vector3(1.24, 0.14, 0.12), geometry.create_material(Color("#2c2928"), wood_texture), rumah)
	geometry.create_visual_box("GagangPintu", Vector3(0.34, 1.03, dalam * 0.5 + 0.19), Vector3(0.06, 0.16, 0.05), geometry.create_material(Color("#b28b4e")), rumah)

	# Jendela kaca dengan kusen, ambang, pembagi, dan daun jendela.
	var lampu_menyala := seed_idx % 3 != 1
	var mat_jendela := StandardMaterial3D.new()
	mat_jendela.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_jendela.roughness = 0.88
	if lampu_menyala:
		mat_jendela.albedo_color = Color("#b77d47")
		mat_jendela.emission_enabled = true
		mat_jendela.emission = Color("#ffb65e")
		mat_jendela.emission_energy_multiplier = 0.85
	else:
		mat_jendela.albedo_color = Color("#151b21")
	for window_index in range(2):
		var wx := -1.72 + float(window_index) * 3.44
		var wz := (dalam * 0.5) + 0.075
		geometry.create_visual_box("KusenJendelaVertikal_%dA" % window_index, Vector3(wx - 0.66, 1.82, wz + 0.07), Vector3(0.13, 1.3, 0.12), geometry.create_material(Color("#41342e"), wood_texture), rumah)
		geometry.create_visual_box("KusenJendelaVertikal_%dB" % window_index, Vector3(wx + 0.66, 1.82, wz + 0.07), Vector3(0.13, 1.3, 0.12), geometry.create_material(Color("#41342e"), wood_texture), rumah)
		geometry.create_visual_box("KusenJendelaAtas_%d" % window_index, Vector3(wx, 2.47, wz + 0.07), Vector3(1.42, 0.13, 0.12), geometry.create_material(Color("#41342e"), wood_texture), rumah)
		geometry.create_visual_box("KusenJendelaBawah_%d" % window_index, Vector3(wx, 1.17, wz + 0.07), Vector3(1.42, 0.13, 0.12), geometry.create_material(Color("#41342e"), wood_texture), rumah)
		var pane := MeshInstance3D.new()
		pane.name = "KacaJendela_%d" % window_index
		var pane_mesh := BoxMesh.new()
		pane_mesh.size = Vector3(1.18, 1.05, 0.045)
		pane.mesh = pane_mesh
		pane.position = Vector3(wx, 1.82, wz + 0.02)
		pane.material_override = mat_jendela
		rumah.add_child(pane)
		geometry.create_visual_box("MullionJendela_%d" % window_index, Vector3(wx, 1.82, wz + 0.13), Vector3(0.07, 1.05, 0.06), geometry.create_material(Color("#43352f"), wood_texture), rumah)
		# Dua daun jendela menutup kaca rapat; bilah tipis membuat daun tetap terbaca sebagai kayu.
		for shutter_side: float in [-1.0, 1.0]:
			var shutter_x: float = wx + shutter_side * 0.295
			var shutter_front_z: float = wz + 0.235
			geometry.create_visual_box("DaunJendelaTertutup_%d_%d" % [window_index, int(shutter_side)], Vector3(shutter_x, 1.82, wz + 0.18), Vector3(0.59, 1.04, 0.1), geometry.create_material(Color("#514039"), wood_texture), rumah)
			for shutter_slats in range(4):
				var slat_y := 1.43 + float(shutter_slats) * 0.26
				geometry.create_visual_box("BilahJendelaTertutup_%d_%d_%d" % [window_index, int(shutter_side), shutter_slats], Vector3(shutter_x, slat_y, shutter_front_z), Vector3(0.54, 0.045, 0.025), geometry.create_material(Color("#76553e"), wood_texture), rumah)
		geometry.create_visual_box("KaitJendelaTertutup_%d" % window_index, Vector3(wx, 1.82, wz + 0.255), Vector3(0.055, 0.14, 0.025), geometry.create_material(Color("#b29464")), rumah)

	# Lis fasad, talang, pipa air, ventilasi, dan kotak meteran listrik.
	geometry.create_visual_box("LisBawahAtap", Vector3(0, tinggi + 0.1, dalam * 0.5 + 0.03), Vector3(lebar + 0.2, 0.17, 0.16), geometry.create_material(Color("#59473e"), wood_texture), rumah)
	geometry.create_visual_box("TalangDepan", Vector3(0, tinggi + 0.03, dalam * 0.5 + 0.45), Vector3(lebar + 0.7, 0.12, 0.15), geometry.create_material(Color("#353a3b"), "res://assets/textures/world/corrugated_rust.png"), rumah)
	geometry.create_visual_box("PipaTalang", Vector3(lebar * 0.5 - 0.18, tinggi * 0.5, dalam * 0.5 + 0.4), Vector3(0.12, tinggi, 0.12), geometry.create_material(Color("#42484a")), rumah)
	geometry.create_visual_box("Ventilasi", Vector3(0, tinggi - 0.2, dalam * 0.5 + 0.09), Vector3(0.55, 0.18, 0.08), geometry.create_material(Color("#303438")), rumah)
	geometry.create_visual_box("MeteranListrik", Vector3(-lebar * 0.5 - 0.08, 1.5, 0.0), Vector3(0.25, 0.42, 0.38), geometry.create_material(Color("#555b58")), rumah)

	# Nomor rumah dan lampu teras memberi landmark visual di kabut.
	var nomor_rumah_z := dalam * 0.5 + 0.02
	geometry.create_visual_box("PapanNomorRumah", Vector3(0.95, 2.16, nomor_rumah_z), Vector3(0.64, 0.32, 0.08), geometry.create_material(Color("#303638")), rumah)
	var nomor := Label3D.new()
	nomor.name = "NomorRumah"
	nomor.text = "%02d" % (abs(seed_idx) % 38 + 1)
	nomor.position = Vector3(0.95, 2.16, dalam * 0.5 + 0.07)
	nomor.pixel_size = 0.007
	nomor.font_size = 26
	nomor.modulate = Color("#e5d5b7")
	nomor.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	rumah.add_child(nomor)
	if tipe_rumah == 1 and posmod(seed_idx, 3) == 1:
		geometry.create_visual_box("PapanTamuWajibLapor", Vector3(0.0, 3.0, dalam * 0.5 + 0.12), Vector3(1.72, 0.3, 0.045), geometry.create_material(Color("#51483e"), wood_texture), rumah)
		var guest_notice := Label3D.new()
		guest_notice.name = "TulisanTamuWajibLapor"
		guest_notice.text = "TAMU WAJIB LAPOR"
		guest_notice.position = Vector3(0.0, 3.0, dalam * 0.5 + 0.15)
		guest_notice.pixel_size = 0.003
		guest_notice.font_size = 13
		guest_notice.modulate = Color("#d8c5a1")
		guest_notice.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		rumah.add_child(guest_notice)
	var fixture_mat := geometry.create_material(Color("#ffdf9a") if lampu_menyala else Color("#50483d"))
	fixture_mat.emission_enabled = lampu_menyala
	fixture_mat.emission = Color("#ffc36d")
	fixture_mat.emission_energy_multiplier = 1.35
	geometry.create_visual_box("DudukanLampuTeras", Vector3(0, 2.55, dalam * 0.5 + 0.18), Vector3(0.32, 0.32, 0.08), geometry.create_material(Color("#393638")), rumah)
	geometry.create_visual_box("LampuTerasVisual", Vector3(0, 2.55, dalam * 0.5 + 0.25), Vector3(0.22, 0.27, 0.1), fixture_mat, rumah)
	if lampu_menyala:
		var porch_light := OmniLight3D.new()
		porch_light.name = "LampuTeras"
		porch_light.position = Vector3(0, 2.5, dalam * 0.5 + 0.55)
		porch_light.light_color = Color("#ffca83")
		porch_light.light_energy = 0.38
		porch_light.omni_range = 4.8
		porch_light.shadow_enabled = false
		rumah.add_child(porch_light)
	if lampu_menyala and seed_idx % 4 == 0:
		var bollard_z := walkway_end - 0.42
		geometry.create_visual_box("TapakLampuJalurRumah", Vector3(0.92, 0.08, bollard_z), Vector3(0.24, 0.16, 0.24), geometry.create_material(Color("#4f504e")), rumah)
		geometry.create_visual_box("TiangLampuJalurRumah", Vector3(0.92, 0.38, bollard_z), Vector3(0.1, 0.46, 0.1), geometry.create_material(Color("#4d4a44")), rumah)
		var bollard_cap_mat := geometry.create_material(Color("#ffd697"))
		bollard_cap_mat.emission_enabled = true
		bollard_cap_mat.emission = Color("#ffc36d")
		bollard_cap_mat.emission_energy_multiplier = 1.1
		geometry.create_visual_box("KapLampuJalurRumah", Vector3(0.92, 0.67, bollard_z), Vector3(0.2, 0.12, 0.2), bollard_cap_mat, rumah)
		var bollard_light := OmniLight3D.new()
		bollard_light.name = "CahayaLampuJalurRumah"
		bollard_light.position = Vector3(0.92, 0.72, bollard_z)
		bollard_light.light_color = Color("#ffca83")
		bollard_light.light_energy = 0.24
		bollard_light.omni_range = 3.6
		bollard_light.shadow_enabled = false
		rumah.add_child(bollard_light)

	# Pagar depan terbelah di tengah untuk akses pejalan kaki.
	var fence_z := dalam * 0.5 + 2.3
	var fence_len := maxf(1.5, (lebar - 1.35) * 0.5)
	for fence_side in [-1.0, 1.0]:
		geometry.create_box("PagarDepan_%s" % int(fence_side), Vector3(fence_side * (lebar * 0.5 - fence_len * 0.5), 0.58, fence_z), Vector3(fence_len, 1.12, 0.18), Color("#595652"), false, rumah, wood_texture)
		for post_index in range(3):
			var post_x: float = fence_side * (lebar * 0.5 - float(post_index) * (fence_len * 0.5))
			geometry.create_visual_box("TiangPagar_%s_%d" % [int(fence_side), post_index], Vector3(post_x, 0.6, fence_z), Vector3(0.16, 1.2, 0.2), geometry.create_material(Color("#594536"), wood_texture), rumah)
	for side_z in [-1.0, 1.0]:
		geometry.create_box("PagarSamping_%s" % int(side_z), Vector3(side_z * (lebar * 0.5), 0.5, dalam * 0.5 + 1.2), Vector3(0.18, 1.0, 2.3), Color("#595652"), false, rumah, wood_texture)

	# Pot bunga, bangku pendek, dan drum air memberi variasi siluet antarrumah.
	if seed_idx % 2 == 0:
		geometry.create_visual_box("PotBunga", Vector3(-2.45, 0.27, dalam * 0.5 + 1.1), Vector3(0.48, 0.54, 0.48), geometry.create_material(Color("#745343")), rumah)
		var plant := MeshInstance3D.new()
		plant.name = "TanamanPot"
		var plant_mesh := SphereMesh.new()
		plant_mesh.radius = 0.36
		plant_mesh.height = 0.62
		plant_mesh.radial_segments = 6
		plant_mesh.rings = 4
		plant.mesh = plant_mesh
		plant.position = Vector3(-2.45, 0.78, dalam * 0.5 + 1.1)
		plant.material_override = geometry.create_material(Color("#344a35"))
		rumah.add_child(plant)
	if seed_idx % 5 == 0:
		geometry.create_visual_box("BangkuTeras", Vector3(2.1, 0.42, dalam * 0.5 + 1.18), Vector3(1.2, 0.12, 0.42), geometry.create_material(Color("#584333"), wood_texture), rumah)
		for leg_x in [-0.48, 0.48]:
			geometry.create_visual_box("KakiBangku_%s" % leg_x, Vector3(2.1 + leg_x, 0.2, dalam * 0.5 + 1.18), Vector3(0.1, 0.4, 0.1), geometry.create_material(Color("#44342b"), wood_texture), rumah)
	if tipe_rumah == 2:
		# Semak dan rumput liar hanya visual, di sisi halaman agar tidak menutup jalur pintu.
		for weed_side: float in [-1.0, 1.0]:
			var weed := MeshInstance3D.new()
			weed.name = "SemakLiar_%s" % int(weed_side)
			var weed_mesh := SphereMesh.new()
			weed_mesh.radius = 0.34
			weed_mesh.height = 0.52
			weed_mesh.radial_segments = 5
			weed_mesh.rings = 3
			weed.mesh = weed_mesh
			weed.position = Vector3(weed_side * (lebar * 0.5 + 0.35), 0.24, walkway_end - 0.45)
			weed.material_override = geometry.create_material(Color("#29382c"))
			rumah.add_child(weed)
	# Patch daun alpha-cutout memecah bidang fasad tanpa menambah collider atau model berat.
	if tipe_rumah == 2 or posmod(seed_idx, 6) == 1:
		for vine_side: float in [-1.0, 1.0]:
			_add_foliage_cutout(
				rumah,
				"RambatFasad_%s" % int(vine_side),
				Vector3(vine_side * (lebar * 0.5 - 0.52), 0.88, dalam * 0.5 + 0.085),
				Vector2(0.72, 1.72),
				float(seed_idx) + vine_side
			)
	# Jemuran visual-only di sebagian kavling kontrakan; posisinya di sisi halaman agar jalur pintu tetap terbuka.
	if tipe_rumah == 1 and posmod(seed_idx, 7) == 3 and walkway_end - walkway_start > 1.8:
		var line_x: float = -lebar * 0.36
		var line_z_start: float = walkway_start + 0.15
		var line_z_end: float = walkway_end - 0.15
		for pole_z in [line_z_start, line_z_end]:
			geometry.create_visual_box("TiangJemuran_%s" % pole_z, Vector3(line_x, 0.95, pole_z), Vector3(0.08, 1.9, 0.08), geometry.create_material(Color("#494a46")), rumah)
		geometry.create_visual_box("TaliJemuran", Vector3(line_x, 1.76, (line_z_start + line_z_end) * 0.5), Vector3(0.025, 0.025, line_z_end - line_z_start), geometry.create_material(Color("#8d8370")), rumah)
		var laundry_colors: Array[Color] = [Color("#6a4641"), Color("#77705d"), Color("#344653")]
		for laundry_index in range(3):
			var laundry_z: float = line_z_start + 0.35 + float(laundry_index) * 0.55
			if laundry_z >= line_z_end - 0.2:
				continue
			geometry.create_visual_box("KainJemuran_%d" % laundry_index, Vector3(line_x, 1.25, laundry_z), Vector3(0.035, 0.86, 0.46), geometry.create_material(laundry_colors[laundry_index]), rumah)


func _add_foliage_cutout(parent: Node3D, patch_name: String, position: Vector3, size: Vector2, seed_value: float) -> void:
	var patch := MeshInstance3D.new()
	patch.name = patch_name
	var plane := PlaneMesh.new()
	plane.size = size
	patch.mesh = plane
	patch.position = position
	var material := ShaderMaterial.new()
	material.shader = FOLIAGE_CUTOUT_SHADER
	material.set_shader_parameter("variation_seed", seed_value)
	material.set_shader_parameter("leaf_shadow", Color("#182a1c"))
	material.set_shader_parameter("leaf_lit", Color("#34452b"))
	patch.material_override = material
	parent.add_child(patch)


func build_tree(sisi: float, z_pos: float, seed_idx: int) -> void:
	var pohon := Node3D.new()
	pohon.name = "Pohon_%03d_%s" % [seed_idx, "Kiri" if sisi < 0.0 else "Kanan"]
	# Jalur pohon berada di luar tepi rumah dan jauh dari lengan lampu agar siluetnya tidak bertumpuk.
	var offset_x: float = (road_width * 0.5) + randf_range(13.5, 14.8)
	pohon.position = Vector3(sisi * offset_x, 0.0, z_pos)
	# Putar siluet secara deterministik supaya barisan vegetasi tidak terlihat seperti prefab berulang.
	pohon.rotation.y = deg_to_rad(float(posmod(seed_idx * 5, 8)) * 45.0)
	var skala := randf_range(0.9, 1.35)
	pohon.scale = Vector3(skala, skala, skala)
	output_root.add_child(pohon)

	var batang_body := StaticBody3D.new()
	batang_body.name = "Batang"
	var trunk_collision := CollisionShape3D.new()
	var trunk_shape := CylinderShape3D.new()
	trunk_shape.radius = 0.3
	trunk_shape.height = 4.0
	trunk_collision.shape = trunk_shape
	trunk_collision.position.y = 2.0
	batang_body.add_child(trunk_collision)
	pohon.add_child(batang_body)

	if ResourceLoader.exists(tree_model_path):
		var pohon_scene := load(tree_model_path) as PackedScene
		if pohon_scene != null:
			pohon.add_child(pohon_scene.instantiate())
			return

	var bark_mat := geometry.create_material(Color("#3d3028"), "res://assets/textures/world/weathered_wood.png", Vector3(0.55, 0.55, 0.55))
	var trunk := MeshInstance3D.new()
	trunk.name = "BatangVisual"
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.2
	trunk_mesh.bottom_radius = 0.34
	trunk_mesh.height = 4.0
	trunk_mesh.radial_segments = 7
	trunk.mesh = trunk_mesh
	trunk.position.y = 2.0
	trunk.material_override = bark_mat
	batang_body.add_child(trunk)

	var species: int = posmod(abs(seed_idx + (17 if sisi > 0.0 else 0)), 4)
	for branch_index in range(3):
		var branch := MeshInstance3D.new()
		branch.name = "Cabang_%d" % branch_index
		var branch_mesh := CylinderMesh.new()
		branch_mesh.top_radius = 0.08
		branch_mesh.bottom_radius = 0.15
		branch_mesh.height = 1.9
		branch_mesh.radial_segments = 5
		branch.mesh = branch_mesh
		var angle := float(branch_index) * TAU / 3.0 + float(seed_idx % 7) * 0.15
		branch.position = Vector3(cos(angle) * 0.52, 3.2, sin(angle) * 0.52)
		branch.rotation.z = -cos(angle) * 0.65
		branch.rotation.x = sin(angle) * 0.65
		branch.material_override = bark_mat
		pohon.add_child(branch)

	var canopy_colors: Array[Color] = [Color("#1c3329"), Color("#243b2b"), Color("#293f30"), Color("#304632")]
	match species:
		0:
			# Broadleaf: irregular clustered crowns, the baseline village silhouette.
			for leaf_index in range(5):
				var canopy := MeshInstance3D.new()
				canopy.name = "RumpunDaun_%d" % leaf_index
				var sphere := SphereMesh.new()
				sphere.radius = randf_range(1.1, 1.55)
				sphere.height = sphere.radius * 1.55
				sphere.radial_segments = 7
				sphere.rings = 5
				canopy.mesh = sphere
				var leaf_angle := float(leaf_index) * TAU / 5.0
				canopy.position = Vector3(cos(leaf_angle) * 0.72, 4.0 + randf_range(-0.45, 0.6), sin(leaf_angle) * 0.72)
				canopy.material_override = geometry.create_material(canopy_colors[(seed_idx + leaf_index) % canopy_colors.size()])
				pohon.add_child(canopy)
		1:
			# Palm-like tree: fan-shaped low-poly fronds make a narrow vertical silhouette.
			for frond_index in range(7):
				var frond := MeshInstance3D.new()
				frond.name = "PelepahPalem_%d" % frond_index
				var frond_mesh := BoxMesh.new()
				frond_mesh.size = Vector3(1.85, 0.07, 0.22)
				frond.mesh = frond_mesh
				var frond_angle := float(frond_index) * TAU / 7.0
				frond.position = Vector3(cos(frond_angle) * 0.62, 4.42, sin(frond_angle) * 0.62)
				frond.rotation.y = frond_angle
				frond.rotation.z = deg_to_rad(-17.0 - float(frond_index % 3) * 5.0)
				frond.material_override = geometry.create_material(canopy_colors[(seed_idx + frond_index) % canopy_colors.size()])
				pohon.add_child(frond)
		2:
			# Banana-like cluster: broad leaves and two thin secondary stems.
			for stem_index in range(2):
				var secondary_stem := MeshInstance3D.new()
				secondary_stem.name = "BatangPisangSekunder_%d" % stem_index
				var stem_mesh := CylinderMesh.new()
				stem_mesh.top_radius = 0.12
				stem_mesh.bottom_radius = 0.18
				stem_mesh.height = 2.5
				stem_mesh.radial_segments = 5
				secondary_stem.mesh = stem_mesh
				secondary_stem.position = Vector3(-0.48 + float(stem_index) * 0.96, 1.25, 0.18)
				secondary_stem.material_override = bark_mat
				pohon.add_child(secondary_stem)
			for leaf_index in range(6):
				var leaf := MeshInstance3D.new()
				leaf.name = "DaunPisang_%d" % leaf_index
				var leaf_mesh := BoxMesh.new()
				leaf_mesh.size = Vector3(2.0, 0.055, 0.34)
				leaf.mesh = leaf_mesh
				var leaf_angle := float(leaf_index) * TAU / 6.0
				leaf.position = Vector3(cos(leaf_angle) * 0.34, 3.0 + float(leaf_index % 2) * 0.36, sin(leaf_angle) * 0.34)
				leaf.rotation.y = leaf_angle
				leaf.rotation.z = deg_to_rad(-24.0 + float(leaf_index % 3) * 7.0)
				leaf.material_override = geometry.create_material(canopy_colors[(seed_idx + leaf_index + 1) % canopy_colors.size()])
				pohon.add_child(leaf)
		_:
			# Tall tapered crown: a sparse forest/conifer-like mass to break up the skyline.
			for crown_index in range(4):
				var crown := MeshInstance3D.new()
				crown.name = "TajukRuncing_%d" % crown_index
				var cone := CylinderMesh.new()
				cone.top_radius = 0.04
				cone.bottom_radius = 1.18 - float(crown_index) * 0.16
				cone.height = 1.72
				cone.radial_segments = 6
				crown.mesh = cone
				crown.position.y = 2.8 + float(crown_index) * 0.72
				crown.material_override = geometry.create_material(canopy_colors[(seed_idx + crown_index + 2) % canopy_colors.size()])
				pohon.add_child(crown)

	# Akar permukaan dan rumput rendah mengikat pohon ke tanah.
	for root_index in range(3):
		var root := MeshInstance3D.new()
		root.name = "Akar_%d" % root_index
		var root_mesh := CylinderMesh.new()
		root_mesh.top_radius = 0.07
		root_mesh.bottom_radius = 0.15
		root_mesh.height = 0.95
		root.mesh = root_mesh
		var root_angle := float(root_index) * TAU / 3.0
		root.position = Vector3(cos(root_angle) * 0.38, 0.12, sin(root_angle) * 0.38)
		root.rotation.z = -cos(root_angle) * 1.05
		root.rotation.x = sin(root_angle) * 1.05
		root.material_override = bark_mat
		pohon.add_child(root)
