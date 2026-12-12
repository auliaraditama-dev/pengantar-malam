extends Node3D

const PSX_SURFACE_SHADER: Shader = preload("res://shaders/psx_surface.gdshader")
const INTERACTABLE_PROP_SCRIPT: Script = preload("res://scripts/systems/InteractableProp.gd")
const CHARACTER_FACTORY: Script = preload("res://scripts/systems/HumanoidVisualFactory.gd")

@export_group("Pengaturan Jalan")
@export var panjang_jalan_z: float = 540.0
@export var ukuran_tanah: float = 120.0
@export var lebar_jalan: float = 7.5
@export var jarak_antar_kavling: float = 12.0
@export var batas_zona_perumahan: float = 260.0

@export_group("Variasi Warna Rumah Warga")
@export var warna_dinding: Array[Color] = [
	Color("#c9c2b2"),
	Color("#a8b5a2"),
	Color("#c7b299"),
	Color("#8c7a6b")
]

@export_group("Path Aset Opsional (Otomatis Dipakai Jika File Ada)")
@export var tekstur_aspal_path: String = "res://assets/textures/world/asphalt_wet.png"
@export var tekstur_dinding_path: String = "res://assets/textures/world/plaster_moss.png"
@export var tekstur_genteng_path: String = "res://assets/textures/world/terracotta_roof.png"
@export var model_pohon_path: String = "res://assets/models/environment/pohon_psx.glb"

var _radio_player: AudioStreamPlayer3D
var _tiang_kabel_kiri: Array[Vector3] = []
var _tiang_kabel_kanan: Array[Vector3] = []


func _ready() -> void:
	seed(25014)
	_bangun_jalanan_dan_lingkungan()
	_upgrade_road_surface()
	_connect_power_lines()
	_build_warung_roadside()
	_build_old_house_approach()
	_build_ground_mist()
	_buat_radio_warga()


func _exit_tree() -> void:
	if is_instance_valid(_radio_player):
		_radio_player.stop()
		_radio_player.stream = null


func _bangun_jalanan_dan_lingkungan() -> void:
	# Jalan dan trotoar dibagi per 20 m agar mudah dirawat dan tidak membentuk mesh raksasa.
	var panjang_segmen: float = 20.0
	var jumlah_segmen: int = int(ceil(panjang_jalan_z / panjang_segmen))
	for index in range(jumlah_segmen):
		var panjang_aktual: float = minf(panjang_segmen, panjang_jalan_z - float(index) * panjang_segmen)
		var z_pusat: float = -(float(index) * panjang_segmen + panjang_aktual * 0.5)
		_buat_balok("Aspal_%02d" % index, Vector3(0.0, -0.1, z_pusat), Vector3(lebar_jalan, 0.2, panjang_aktual), Color("#242428"), true, null, tekstur_aspal_path)
		_buat_balok("TrotoarKiri_%02d" % index, Vector3(-(lebar_jalan * 0.5 + 1.2), -0.125, z_pusat), Vector3(2.4, 0.25, panjang_aktual), Color("#38383d"), true, null, "res://assets/textures/world/stone_pavers.png")
		_buat_balok("TrotoarKanan_%02d" % index, Vector3(lebar_jalan * 0.5 + 1.2, -0.125, z_pusat), Vector3(2.4, 0.25, panjang_aktual), Color("#38383d"), true, null, "res://assets/textures/world/stone_pavers.png")
	# Tanah dasar bersegmen 25 m mencakup Z +35 sampai -560; atasnya berada di Y=-0.02.
	var z_awal_tanah: float = 35.0
	var panjang_tanah: float = panjang_jalan_z + 55.0
	var panjang_segmen_tanah: float = 25.0
	var jumlah_segmen_tanah: int = int(ceil(panjang_tanah / panjang_segmen_tanah))
	for index in range(jumlah_segmen_tanah):
		var mulai: float = float(index) * panjang_segmen_tanah
		var panjang_aktual: float = minf(panjang_segmen_tanah, panjang_tanah - mulai)
		var z_pusat: float = z_awal_tanah - mulai - panjang_aktual * 0.5
		_buat_balok("Tanah_%02d" % index, Vector3(0.0, -0.17, z_pusat), Vector3(ukuran_tanah, 0.3, panjang_aktual), Color("#141a14"), true, null, "res://assets/textures/world/mud_grass.png")
	# Jalan sambungan mengisi celah antara jalan utama Z=0 dan pelataran teras Z=7..14.
	_buat_balok("DrivewayGudang", Vector3(3.2, -0.077, 3.5), Vector3(8.0, 0.16, 7.1), Color("#343238"), true, null, "res://assets/textures/world/concrete_worn.png")
	_buat_balok("TerasGudang", Vector3(7.5, -0.077, 10.5), Vector3(12.0, 0.16, 7.0), Color("#343238"), true, null, "res://assets/textures/world/stone_pavers.png")
	_buat_balok("AksesBuRatna", Vector3(-15.0, -0.077, -180.0), Vector3(30.0, 0.16, 7.0), Color("#343238"), true, null, "res://assets/textures/world/stone_pavers.png")
	_buat_balok("AksesPosRonda", Vector3(5.0, -0.077, -340.0), Vector3(12.0, 0.16, 10.0), Color("#343238"), true, null, "res://assets/textures/world/concrete_worn.png")
	_buat_balok("AksesRumahTua", Vector3(5.0, -0.077, -474.0), Vector3(16.0, 0.16, 8.0), Color("#343238"), true, null, "res://assets/textures/world/stone_pavers.png")

	for index in range(int(ceil(panjang_jalan_z / 10.0))):
		var z_line := -float(index) * 10.0 - 5.0
		_buat_balok("GarisJalan_%02d" % index, Vector3(0, 0.016, z_line), Vector3(0.12, 0.025, 3.0), Color("#aaa49a"), false)

	var z_pos := -12.0
	var indeks := 0
	while absf(z_pos) < panjang_jalan_z - 10.0:
		for sisi in [-1.0, 1.0]:
			if _berada_di_area_khusus(z_pos, sisi):
				continue
			if sisi > 0.0 and z_pos > -20.0:
				continue

			if absf(z_pos) < batas_zona_perumahan:
				if indeks % 3 == 0:
					_buat_pohon_pinggir_jalan(sisi, z_pos, indeks)
				else:
					_buat_rumah_warga(sisi, z_pos, indeks)
			else:
				_buat_pohon_pinggir_jalan(sisi, z_pos, indeks)
				if not _berada_di_area_khusus(z_pos - 4.5, sisi):
					_buat_pohon_pinggir_jalan(sisi, z_pos - 4.5, indeks + 1)
			if z_pos >= -228.0 and z_pos <= -132.0 and absf(z_pos + 180.0) > 9.0 and sisi < 0.0:
				_buat_rumah_warga(sisi, z_pos, indeks + 40, -42.0)

		var dekat_persimpangan_gang := z_pos > -97.0 and z_pos < -73.0
		if indeks % 2 == 0 and absf(z_pos) < panjang_jalan_z - 10.0 and not _berada_di_area_khusus(z_pos, 1.0) and not dekat_persimpangan_gang:
			var sisi_lampu: float = -1.0 if indeks % 4 == 0 else 1.0
			_buat_tiang_listrik(sisi_lampu, z_pos, absf(z_pos) < batas_zona_perumahan)

		z_pos -= jarak_antar_kavling
		indeks += 1

	# Satu lampu khusus menandai mulut Gang Haji Somad dan berkedip tidak teratur.
	_buat_tiang_listrik(-1.0, -85.0, true, true)


func _berada_di_area_khusus(z_pos: float, sisi: float) -> bool:
	if sisi < 0.0 and z_pos <= -166.0 and z_pos >= -194.0:
		return true
	if z_pos <= -324.0 and z_pos >= -356.0:
		return true
	if z_pos <= -466.0 and z_pos >= -494.0:
		return true
	return false


func _buat_rumah_warga(sisi: float, z_pos: float, seed_idx: int, x_override: float = NAN) -> void:
	var rumah := Node3D.new()
	rumah.name = "RumahWarga_%03d_%s" % [seed_idx, "Kiri" if sisi < 0.0 else "Kanan"]
	var jarak_dari_tengah := (lebar_jalan * 0.5) + 6.2
	var posisi_x: float = sisi * jarak_dari_tengah if is_nan(x_override) else x_override
	rumah.position = Vector3(posisi_x, 0.0, z_pos)
	rumah.rotation.y = -PI * 0.5 if sisi > 0.0 else PI * 0.5
	add_child(rumah)

	var lebar := randf_range(6.5, 8.5)
	var tinggi := randf_range(3.2, 4.0)
	var dalam := randf_range(6.0, 7.5)
	var col_dinding := warna_dinding[posmod(seed_idx, warna_dinding.size())]
	var wall_texture := tekstur_dinding_path
	var wood_texture := "res://assets/textures/world/weathered_wood.png"
	var roof_texture := tekstur_genteng_path

	# Massa utama rumah dan lis beton bawah yang sedikit lembap.
	_buat_balok("Badan", Vector3(0, tinggi * 0.5, 0), Vector3(lebar, tinggi, dalam), col_dinding, true, rumah, wall_texture)
	_buat_balok("PlintBeton", Vector3(0, 0.17, 0), Vector3(lebar + 0.18, 0.34, dalam + 0.18), Color("#555951"), false, rumah, "res://assets/textures/world/concrete_worn.png")

	# Atap pelana dua sisi. Bentuk ini menggantikan atap datar/prism polos.
	var sudut_atap := deg_to_rad(27.0)
	var panel_atap_kiri := _buat_visual_box("AtapKiri", Vector3(-lebar * 0.25, tinggi + 0.47, 0), Vector3(lebar * 0.58, 0.22, dalam + 0.78), _buat_material(Color("#704338"), roof_texture, Vector3(0.72, 0.72, 0.72)), rumah)
	panel_atap_kiri.rotation.z = sudut_atap
	var panel_atap_kanan := _buat_visual_box("AtapKanan", Vector3(lebar * 0.25, tinggi + 0.47, 0), Vector3(lebar * 0.58, 0.22, dalam + 0.78), _buat_material(Color("#704338"), roof_texture, Vector3(0.72, 0.72, 0.72)), rumah)
	panel_atap_kanan.rotation.z = -sudut_atap
	_buat_visual_box("NokAtap", Vector3(0, tinggi + 1.09, 0), Vector3(0.22, 0.24, dalam + 0.88), _buat_material(Color("#49312d"), wood_texture), rumah)
	for ujung_z in [-1.0, 1.0]:
		_buat_visual_box("LisGable_%s" % str(ujung_z), Vector3(0, tinggi + 0.45, ujung_z * (dalam * 0.5 + 0.2)), Vector3(lebar + 0.15, 0.16, 0.13), _buat_material(Color("#3e3330"), wood_texture), rumah)

	# Kanopi teras, dua tiang, undakan dan kusen pintu.
	_buat_visual_box("KanopiTeras", Vector3(0, tinggi - 0.12, dalam * 0.5 + 1.05), Vector3(3.9, 0.18, 2.25), _buat_material(Color("#514039"), roof_texture), rumah)
	for x_post in [-1.78, 1.78]:
		_buat_visual_box("TiangTeras_%s" % str(x_post), Vector3(x_post, (tinggi - 0.2) * 0.5, dalam * 0.5 + 1.85), Vector3(0.16, tinggi - 0.2, 0.16), _buat_material(Color("#60483a"), wood_texture), rumah)
	_buat_balok("UndakanTeras", Vector3(0, 0.12, dalam * 0.5 + 1.25), Vector3(3.0, 0.24, 1.0), Color("#67635a"), false, rumah, "res://assets/textures/world/concrete_worn.png")
	# Jalur paving menghubungkan undakan tiap rumah ke trotoar tanpa menutup gerbang pagar.
	var walkway_start: float = dalam * 0.5 + 1.12
	var walkway_end: float = 6.05
	var walkway_length: float = maxf(0.8, walkway_end - walkway_start)
	var walkway_center: float = (walkway_start + walkway_end) * 0.5
	_buat_balok("JalurPavingRumah", Vector3(0.0, -0.015, walkway_center), Vector3(1.32, 0.07, walkway_length), Color("#656361"), false, rumah, "res://assets/textures/world/stone_pavers.png")
	for path_edge_x in [-0.69, 0.69]:
		_buat_visual_box("LisJalurPavingRumah_%s" % path_edge_x, Vector3(path_edge_x, 0.02, walkway_center), Vector3(0.055, 0.045, walkway_length), _buat_material(Color("#514f4d")), rumah)
	for paver_joint in range(1, 5):
		var joint_z := walkway_start + walkway_length * float(paver_joint) / 5.0
		_buat_visual_box("SambunganPavingRumah_%d" % paver_joint, Vector3(0.0, 0.022, joint_z), Vector3(1.22, 0.012, 0.035), _buat_material(Color("#484a49")), rumah)
	_buat_visual_box("AmbangTrotoarRumah", Vector3(0.0, 0.025, walkway_end - 0.12), Vector3(1.32, 0.045, 0.28), _buat_material(Color("#77736a")), rumah)
	for tactile_index in range(3):
		var tactile_z := walkway_end - 0.52 + float(tactile_index) * 0.16
		_buat_visual_box("PemanduTrotoarRumah_%d" % tactile_index, Vector3(0.0, 0.053, tactile_z), Vector3(1.12, 0.016, 0.045), _buat_material(Color("#b0a895")), rumah)
	_buat_balok("Pintu", Vector3(0.0, 1.05, (dalam * 0.5) + 0.08), Vector3(0.98, 2.1, 0.16), Color("#4c352c"), false, rumah, wood_texture)
	_buat_visual_box("KusenPintuKiri", Vector3(-0.56, 1.08, dalam * 0.5 + 0.15), Vector3(0.12, 2.25, 0.12), _buat_material(Color("#2c2928"), wood_texture), rumah)
	_buat_visual_box("KusenPintuKanan", Vector3(0.56, 1.08, dalam * 0.5 + 0.15), Vector3(0.12, 2.25, 0.12), _buat_material(Color("#2c2928"), wood_texture), rumah)
	_buat_visual_box("AmbangPintu", Vector3(0, 2.2, dalam * 0.5 + 0.15), Vector3(1.24, 0.14, 0.12), _buat_material(Color("#2c2928"), wood_texture), rumah)
	_buat_visual_box("GagangPintu", Vector3(0.34, 1.03, dalam * 0.5 + 0.19), Vector3(0.06, 0.16, 0.05), _buat_material(Color("#b28b4e")), rumah)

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
		_buat_visual_box("KusenJendelaVertikal_%dA" % window_index, Vector3(wx - 0.66, 1.82, wz + 0.07), Vector3(0.13, 1.3, 0.12), _buat_material(Color("#41342e"), wood_texture), rumah)
		_buat_visual_box("KusenJendelaVertikal_%dB" % window_index, Vector3(wx + 0.66, 1.82, wz + 0.07), Vector3(0.13, 1.3, 0.12), _buat_material(Color("#41342e"), wood_texture), rumah)
		_buat_visual_box("KusenJendelaAtas_%d" % window_index, Vector3(wx, 2.47, wz + 0.07), Vector3(1.42, 0.13, 0.12), _buat_material(Color("#41342e"), wood_texture), rumah)
		_buat_visual_box("KusenJendelaBawah_%d" % window_index, Vector3(wx, 1.17, wz + 0.07), Vector3(1.42, 0.13, 0.12), _buat_material(Color("#41342e"), wood_texture), rumah)
		var pane := MeshInstance3D.new()
		pane.name = "KacaJendela_%d" % window_index
		var pane_mesh := BoxMesh.new()
		pane_mesh.size = Vector3(1.18, 1.05, 0.045)
		pane.mesh = pane_mesh
		pane.position = Vector3(wx, 1.82, wz + 0.02)
		pane.material_override = mat_jendela
		rumah.add_child(pane)
		_buat_visual_box("MullionJendela_%d" % window_index, Vector3(wx, 1.82, wz + 0.13), Vector3(0.07, 1.05, 0.06), _buat_material(Color("#43352f"), wood_texture), rumah)
		# Dua daun jendela menutup kaca rapat; bilah tipis membuat daun tetap terbaca sebagai kayu.
		for shutter_side: float in [-1.0, 1.0]:
			var shutter_x: float = wx + shutter_side * 0.295
			var shutter_front_z: float = wz + 0.235
			_buat_visual_box("DaunJendelaTertutup_%d_%d" % [window_index, int(shutter_side)], Vector3(shutter_x, 1.82, wz + 0.18), Vector3(0.59, 1.04, 0.1), _buat_material(Color("#514039"), wood_texture), rumah)
			for shutter_slats in range(4):
				var slat_y := 1.43 + float(shutter_slats) * 0.26
				_buat_visual_box("BilahJendelaTertutup_%d_%d_%d" % [window_index, int(shutter_side), shutter_slats], Vector3(shutter_x, slat_y, shutter_front_z), Vector3(0.54, 0.045, 0.025), _buat_material(Color("#76553e"), wood_texture), rumah)
		_buat_visual_box("KaitJendelaTertutup_%d" % window_index, Vector3(wx, 1.82, wz + 0.255), Vector3(0.055, 0.14, 0.025), _buat_material(Color("#b29464")), rumah)

	# Lis fasad, talang, pipa air, ventilasi, dan kotak meteran listrik.
	_buat_visual_box("LisBawahAtap", Vector3(0, tinggi + 0.1, dalam * 0.5 + 0.03), Vector3(lebar + 0.2, 0.17, 0.16), _buat_material(Color("#59473e"), wood_texture), rumah)
	_buat_visual_box("TalangDepan", Vector3(0, tinggi + 0.03, dalam * 0.5 + 0.45), Vector3(lebar + 0.7, 0.12, 0.15), _buat_material(Color("#353a3b"), "res://assets/textures/world/corrugated_rust.png"), rumah)
	_buat_visual_box("PipaTalang", Vector3(lebar * 0.5 - 0.18, tinggi * 0.5, dalam * 0.5 + 0.4), Vector3(0.12, tinggi, 0.12), _buat_material(Color("#42484a")), rumah)
	_buat_visual_box("Ventilasi", Vector3(0, tinggi - 0.2, dalam * 0.5 + 0.09), Vector3(0.55, 0.18, 0.08), _buat_material(Color("#303438")), rumah)
	_buat_visual_box("MeteranListrik", Vector3(-lebar * 0.5 - 0.08, 1.5, 0.0), Vector3(0.25, 0.42, 0.38), _buat_material(Color("#555b58")), rumah)

	# Nomor rumah dan lampu teras memberi landmark visual di kabut.
	var nomor_rumah_z := dalam * 0.5 + 0.02
	_buat_visual_box("PapanNomorRumah", Vector3(0.95, 2.16, nomor_rumah_z), Vector3(0.64, 0.32, 0.08), _buat_material(Color("#303638")), rumah)
	var nomor := Label3D.new()
	nomor.name = "NomorRumah"
	nomor.text = "%02d" % (abs(seed_idx) % 38 + 1)
	nomor.position = Vector3(0.95, 2.16, dalam * 0.5 + 0.07)
	nomor.pixel_size = 0.007
	nomor.font_size = 26
	nomor.modulate = Color("#e5d5b7")
	nomor.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	rumah.add_child(nomor)
	var fixture_mat := _buat_material(Color("#ffdf9a") if lampu_menyala else Color("#50483d"))
	fixture_mat.emission_enabled = lampu_menyala
	fixture_mat.emission = Color("#ffc36d")
	fixture_mat.emission_energy_multiplier = 1.35
	_buat_visual_box("DudukanLampuTeras", Vector3(0, 2.55, dalam * 0.5 + 0.18), Vector3(0.32, 0.32, 0.08), _buat_material(Color("#393638")), rumah)
	_buat_visual_box("LampuTerasVisual", Vector3(0, 2.55, dalam * 0.5 + 0.25), Vector3(0.22, 0.27, 0.1), fixture_mat, rumah)
	if lampu_menyala:
		var porch_light := OmniLight3D.new()
		porch_light.name = "LampuTeras"
		porch_light.position = Vector3(0, 2.5, dalam * 0.5 + 0.55)
		porch_light.light_color = Color("#ffca83")
		porch_light.light_energy = 0.38
		porch_light.omni_range = 4.8
		rumah.add_child(porch_light)
	if lampu_menyala and seed_idx % 4 == 0:
		var bollard_z := walkway_end - 0.42
		_buat_visual_box("TapakLampuJalurRumah", Vector3(0.92, 0.08, bollard_z), Vector3(0.24, 0.16, 0.24), _buat_material(Color("#4f504e")), rumah)
		_buat_visual_box("TiangLampuJalurRumah", Vector3(0.92, 0.38, bollard_z), Vector3(0.1, 0.46, 0.1), _buat_material(Color("#4d4a44")), rumah)
		var bollard_cap_mat := _buat_material(Color("#ffd697"))
		bollard_cap_mat.emission_enabled = true
		bollard_cap_mat.emission = Color("#ffc36d")
		bollard_cap_mat.emission_energy_multiplier = 1.1
		_buat_visual_box("KapLampuJalurRumah", Vector3(0.92, 0.67, bollard_z), Vector3(0.2, 0.12, 0.2), bollard_cap_mat, rumah)
		var bollard_light := OmniLight3D.new()
		bollard_light.name = "CahayaLampuJalurRumah"
		bollard_light.position = Vector3(0.92, 0.72, bollard_z)
		bollard_light.light_color = Color("#ffca83")
		bollard_light.light_energy = 0.24
		bollard_light.omni_range = 3.6
		rumah.add_child(bollard_light)

	# Pagar depan terbelah di tengah untuk akses pejalan kaki.
	var fence_z := dalam * 0.5 + 2.3
	var fence_len := maxf(1.5, (lebar - 1.35) * 0.5)
	for fence_side in [-1.0, 1.0]:
		_buat_balok("PagarDepan_%s" % int(fence_side), Vector3(fence_side * (lebar * 0.5 - fence_len * 0.5), 0.58, fence_z), Vector3(fence_len, 1.12, 0.18), Color("#595652"), false, rumah, wood_texture)
		for post_index in range(3):
			var post_x: float = fence_side * (lebar * 0.5 - float(post_index) * (fence_len * 0.5))
			_buat_visual_box("TiangPagar_%s_%d" % [int(fence_side), post_index], Vector3(post_x, 0.6, fence_z), Vector3(0.16, 1.2, 0.2), _buat_material(Color("#594536"), wood_texture), rumah)
	for side_z in [-1.0, 1.0]:
		_buat_balok("PagarSamping_%s" % int(side_z), Vector3(side_z * (lebar * 0.5), 0.5, dalam * 0.5 + 1.2), Vector3(0.18, 1.0, 2.3), Color("#595652"), false, rumah, wood_texture)

	# Pot bunga, bangku pendek, dan drum air memberi variasi siluet antarrumah.
	if seed_idx % 2 == 0:
		_buat_visual_box("PotBunga", Vector3(-2.45, 0.27, dalam * 0.5 + 1.1), Vector3(0.48, 0.54, 0.48), _buat_material(Color("#745343")), rumah)
		var plant := MeshInstance3D.new()
		plant.name = "TanamanPot"
		var plant_mesh := SphereMesh.new()
		plant_mesh.radius = 0.36
		plant_mesh.height = 0.62
		plant_mesh.radial_segments = 6
		plant_mesh.rings = 4
		plant.mesh = plant_mesh
		plant.position = Vector3(-2.45, 0.78, dalam * 0.5 + 1.1)
		plant.material_override = _buat_material(Color("#344a35"))
		rumah.add_child(plant)
	if seed_idx % 5 == 0:
		_buat_visual_box("BangkuTeras", Vector3(2.1, 0.42, dalam * 0.5 + 1.18), Vector3(1.2, 0.12, 0.42), _buat_material(Color("#584333"), wood_texture), rumah)
		for leg_x in [-0.48, 0.48]:
			_buat_visual_box("KakiBangku_%s" % leg_x, Vector3(2.1 + leg_x, 0.2, dalam * 0.5 + 1.18), Vector3(0.1, 0.4, 0.1), _buat_material(Color("#44342b"), wood_texture), rumah)


func _buat_pohon_pinggir_jalan(sisi: float, z_pos: float, seed_idx: int) -> void:
	var pohon := Node3D.new()
	pohon.name = "Pohon_%03d_%s" % [seed_idx, "Kiri" if sisi < 0.0 else "Kanan"]
	var offset_x := (lebar_jalan * 0.5) + randf_range(3.8, 5.9)
	pohon.position = Vector3(sisi * offset_x, 0.0, z_pos)
	var skala := randf_range(0.9, 1.35)
	pohon.scale = Vector3(skala, skala, skala)
	add_child(pohon)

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

	if ResourceLoader.exists(model_pohon_path):
		var pohon_scene := load(model_pohon_path) as PackedScene
		if pohon_scene != null:
			pohon.add_child(pohon_scene.instantiate())
			return

	var bark_mat := _buat_material(Color("#3d3028"), "res://assets/textures/world/weathered_wood.png", Vector3(0.55, 0.55, 0.55))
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

	var canopy_colors := [Color("#1c3329"), Color("#243b2b"), Color("#293f30"), Color("#304632")]
	for leaf_index in range(5):
		var canopy := MeshInstance3D.new()
		canopy.name = "RumpunDaun_%d" % leaf_index
		var sphere := SphereMesh.new()
		sphere.radius = randf_range(1.1, 1.55)
		sphere.height = sphere.radius * 1.55
		sphere.radial_segments = 7
		sphere.rings = 5
		canopy.mesh = sphere
		var angle := float(leaf_index) * TAU / 5.0
		canopy.position = Vector3(cos(angle) * 0.72, 4.0 + randf_range(-0.45, 0.6), sin(angle) * 0.72)
		canopy.material_override = _buat_material(canopy_colors[(seed_idx + leaf_index) % canopy_colors.size()])
		pohon.add_child(canopy)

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


func _buat_tiang_listrik(sisi: float, z_pos: float, lampu_nyala: bool, berkedip: bool = false) -> void:
	# Tiang dipindah ke bahu luar agar tidak berdiri di tengah jalur pejalan kaki.
	var pos_x := sisi * ((lebar_jalan * 0.5) + 3.35)
	if sisi < 0.0:
		_tiang_kabel_kiri.append(Vector3(pos_x, 6.0, z_pos))
	else:
		_tiang_kabel_kanan.append(Vector3(pos_x, 6.0, z_pos))
	var suffix := "%s_%d" % ["Kanan" if sisi > 0.0 else "Kiri", roundi(absf(z_pos) * 10.0)]
	_buat_balok("TiangListrik_%s" % suffix, Vector3(pos_x, 3.0, z_pos), Vector3(0.18, 6.0, 0.18), Color("#4a4a4f"), true)
	var arm := MeshInstance3D.new()
	arm.name = "LenganLampuJalan_%s" % suffix
	var arm_mesh := BoxMesh.new()
	arm_mesh.size = Vector3(0.92, 0.08, 0.08)
	arm.mesh = arm_mesh
	arm.position = Vector3(pos_x - (sisi * 0.38), 5.76, z_pos)
	arm.material_override = _buat_material(Color("#4a4a4f"))
	add_child(arm)

	if lampu_nyala:
		_buat_lampu_jalan_hidup(Vector3(pos_x - (sisi * 0.8), 5.62, z_pos), berkedip)


func _buat_lampu_jalan_hidup(pos_bohlam: Vector3, berkedip: bool = false) -> void:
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
	material.emission_energy_multiplier = 2.2
	bohlam.material_override = material
	add_child(bohlam)

	var lampu := OmniLight3D.new()
	lampu.name = "LampuJalan_%s" % suffix
	lampu.position = pos_bohlam - Vector3(0.0, 0.25, 0.0)
	lampu.light_color = Color("#ff9d42")
	lampu.light_energy = 2.2
	lampu.omni_range = 13.5
	add_child(lampu)
	if berkedip:
		var tween := lampu.create_tween().set_loops()
		tween.tween_property(lampu, "light_energy", 0.2, 0.08)
		tween.tween_property(lampu, "light_energy", 2.2, 0.12)
		tween.tween_interval(randf_range(1.2, 2.8))

	var fireflies := GPUParticles3D.new()
	fireflies.name = "LaronDiBawahLampu_%s" % suffix
	fireflies.position = pos_bohlam + Vector3(0.0, -1.5, 0.0)
	fireflies.amount = 8
	fireflies.lifetime = 2.2
	var process_material := ParticleProcessMaterial.new()
	process_material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process_material.emission_box_extents = Vector3(1.1, 0.65, 1.1)
	process_material.direction = Vector3.UP
	process_material.spread = 180.0
	process_material.gravity = Vector3(0.0, -0.04, 0.0)
	process_material.initial_velocity_min = 0.08
	process_material.initial_velocity_max = 0.28
	process_material.scale_min = 0.45
	process_material.scale_max = 1.0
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
	add_child(fireflies)


func _build_ground_mist() -> void:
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
		add_child(mist)


func _buat_radio_warga() -> void:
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
	_radio_player = radio
	add_child(radio)
	if radio.stream != null:
		radio.play()


func _buat_material_psx(warna: Color, tex_path: String = "", uv_scale: Vector3 = Vector3.ONE) -> Material:
	if not tex_path.is_empty() and ResourceLoader.exists(tex_path):
		return _buat_material(warna, tex_path, uv_scale)
	var material := ShaderMaterial.new()
	material.shader = PSX_SURFACE_SHADER
	material.set_shader_parameter("albedo", warna)
	return material


func _buat_balok(nama: String, pos: Vector3, ukuran: Vector3, warna: Color, solid: bool, parent: Node3D = null, tex_path: String = "") -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = nama
	body.position = pos
	var mesh_inst := MeshInstance3D.new()
	mesh_inst.name = "Visual"
	var box := BoxMesh.new()
	box.size = ukuran
	mesh_inst.mesh = box
	var texture_scale := Vector3(maxf(1.0, ukuran.x * 0.7), maxf(1.0, ukuran.y * 0.7), maxf(1.0, ukuran.z * 0.7))
	if nama.begins_with("Aspal_") or nama in ["DrivewayGudang", "TerasGudang"]:
		mesh_inst.material_override = _buat_material_psx(warna, tex_path, texture_scale)
	else:
		mesh_inst.material_override = _buat_material(warna, tex_path, texture_scale)
	body.add_child(mesh_inst)

	if solid:
		var col := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		var collision_size: Vector3 = ukuran
		if ukuran.y > 0.6:
			collision_size.x = maxf(collision_size.x, 0.35)
			collision_size.z = maxf(collision_size.z, 0.35)
		shape.size = collision_size
		col.shape = shape
		body.add_child(col)

	var target_parent := self if parent == null else parent
	target_parent.add_child(body)
	return body


func _buat_visual_box(nama: String, pos: Vector3, ukuran: Vector3, material: Material, parent: Node3D, rotasi: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var visual := MeshInstance3D.new()
	visual.name = nama
	var mesh := BoxMesh.new()
	mesh.size = ukuran
	visual.mesh = mesh
	visual.position = pos
	visual.rotation = rotasi
	visual.material_override = material
	parent.add_child(visual)
	return visual


func _upgrade_road_surface() -> void:
	var _concrete_mat := _buat_material(Color("#666a69"), "res://assets/textures/world/concrete_worn.png", Vector3(0.7, 0.7, 0.7))
	var amber_reflect_mat := _buat_material(Color("#bb9b58"))
	amber_reflect_mat.emission_enabled = true
	amber_reflect_mat.emission = Color("#493a22")
	amber_reflect_mat.emission_energy_multiplier = 0.35

	# Bahu jalan, garis tepi, dan saluran drainase kontinu.
	for side in [-1.0, 1.0]:
		_buat_balok("GarisTepiJalan_%s" % int(side), Vector3(side * (lebar_jalan * 0.5 - 0.22), 0.017, -panjang_jalan_z * 0.5), Vector3(0.08, 0.025, panjang_jalan_z), Color("#c5c0aa"), false, self)
		_buat_balok("SaluranAir_%s" % int(side), Vector3(side * 6.65, -0.02, -panjang_jalan_z * 0.5), Vector3(0.48, 0.1, panjang_jalan_z), Color("#292f30"), false, self, "res://assets/textures/world/concrete_worn.png")
		_buat_balok("KurbDalamTrotoar_%s" % int(side), Vector3(side * (lebar_jalan * 0.5 + 0.08), 0.06, -panjang_jalan_z * 0.5), Vector3(0.16, 0.12, panjang_jalan_z), Color("#777879"), false, self, "res://assets/textures/world/concrete_worn.png")
		_buat_balok("BibirTrotoar_%s" % int(side), Vector3(side * 6.36, 0.07, -panjang_jalan_z * 0.5), Vector3(0.22, 0.28, panjang_jalan_z), Color("#66686a"), false, self, "res://assets/textures/world/concrete_worn.png")

	# Marka tengah reflektif dan mata kucing setiap beberapa meter.
	for index in range(int(ceil(panjang_jalan_z / 10.0))):
		var z_line := -float(index) * 10.0 - 5.0
		if index % 4 == 0:
			for side in [-1.0, 1.0]:
				var reflector := _buat_visual_box("PakuJalan_%02d_%d" % [index, int(side)], Vector3(side * (lebar_jalan * 0.5 - 0.48), 0.04, z_line), Vector3(0.12, 0.055, 0.18), amber_reflect_mat, self)
				reflector.rotation.y = deg_to_rad(12.0)

	# Paver di trotoar, sambungan ekspansi, dan kisi drainase.
	for side in [-1.0, 1.0]:
		for index in range(int(ceil(panjang_jalan_z / 8.0))):
			var z_mid := -float(index) * 8.0 - 4.0
			_buat_visual_box("NatTrotoar_%s_%03d" % [int(side), index], Vector3(side * 4.95, 0.006, z_mid), Vector3(2.35, 0.012, 0.045), _buat_material(Color("#34383b")), self)
			if index % 3 == 0:
				_buat_visual_box("KisiDrainase_%s_%03d" % [int(side), index], Vector3(side * 6.65, 0.035, z_mid), Vector3(0.36, 0.035, 0.9), _concrete_mat, self)
				for grate_line in range(4):
					_buat_visual_box("SlotKisi_%s_%03d_%d" % [int(side), index, grate_line], Vector3(side * 6.65, 0.057, z_mid - 0.32 + float(grate_line) * 0.21), Vector3(0.3, 0.012, 0.045), _buat_material(Color("#25292c")), self)

	# Retak, tambalan aspal dan genangan kecil diletakkan di luar jalur utama roda.
	var patch_positions := [Vector3(-2.25, 0.012, -64.0), Vector3(1.7, 0.012, -146.0), Vector3(-1.4, 0.012, -230.0), Vector3(2.3, 0.012, -372.0), Vector3(-2.0, 0.012, -435.0)]
	for index in range(patch_positions.size()):
		var patch := _buat_visual_box("TambalanAspal_%d" % index, patch_positions[index], Vector3(0.78 + float(index % 2) * 0.25, 0.018, 1.2), _buat_material(Color("#292e33"), tekstur_aspal_path), self)
		patch.rotation.y = deg_to_rad(float(index * 13 - 20))
	for puddle_data in [Vector3(-2.1, 0.015, -92.0), Vector3(2.45, 0.015, -292.0), Vector3(-1.9, 0.015, -402.0)]:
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
		add_child(puddle)

	# Patok reflektor menandai belokan dan batas hutan.
	for z_pos in [-248.0, -264.0, -392.0, -408.0, -456.0, -504.0]:
		for side in [-1.0, 1.0]:
			var post := _buat_visual_box("PatokReflektor_%s_%d" % [int(side), roundi(absf(z_pos))], Vector3(side * 5.2, 0.55, z_pos), Vector3(0.16, 1.1, 0.16), _buat_material(Color("#a19a80")), self)
			_buat_visual_box("PitaReflektor_%s_%d" % [int(side), roundi(absf(z_pos))], Vector3(side * 5.2, 0.72, z_pos - 0.01), Vector3(0.18, 0.18, 0.18), _buat_material(Color("#d8b66d")), self)
			post.rotation.z = deg_to_rad(2.0)

	# Penanda gang yang terbaca dari arah kedatangan motor.
	_buat_road_sign(Vector3(-7.8, 0.0, -78.0), "GANG HAJI SOMAD", "RUMAH NO. 04  →", Color("#53634d"))
	_buat_road_sign(Vector3(7.8, 0.0, -326.0), "POS RONDA", "DESA SUKAMATI", Color("#4a5960"))
	_buat_road_sign(Vector3(-7.8, 0.0, -452.0), "JALAN BUNTU", "RUMAH TUA", Color("#624b3f"))


func _buat_road_sign(pos: Vector3, title_text: String, sub_text: String, panel_color: Color) -> void:
	var sign_root := Node3D.new()
	sign_root.name = "Rambu_%s" % title_text.replace(" ", "")
	sign_root.position = pos
	add_child(sign_root)
	_buat_visual_box("TiangRambu", Vector3(0, 1.45, 0), Vector3(0.13, 2.9, 0.13), _buat_material(Color("#51565a")), sign_root)
	_buat_visual_box("TapakTiangRambu", Vector3(0, 0.08, 0), Vector3(0.34, 0.16, 0.34), _buat_material(Color("#5a5b5a")), sign_root)
	_buat_visual_box("PanelRambu", Vector3(0, 2.4, 0.06), Vector3(2.9, 0.88, 0.12), _buat_material(panel_color, "res://assets/textures/world/concrete_worn.png"), sign_root)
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
	_buat_environment_interactable(sign_root, "InteraksiRambu", Vector3(0, 2.4, 0.2), Vector3(2.9, 0.9, 0.3), "Baca rambu", interaction_id)


func _buat_environment_interactable(parent: Node3D, object_name: String, local_pos: Vector3, box_size: Vector3, prompt_text: String, interaction_id: String) -> StaticBody3D:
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
	body.connect("interacted", Callable(self, "_on_environment_prop_interacted"))
	parent.add_child(body)
	return body


func _on_environment_prop_interacted(prop: StaticBody3D) -> void:
	var interaction_id := str(prop.get("interaction_id"))
	var message := ""
	match interaction_id:
		"warung_info":
			message = "WARUNG PAK DARTO 24 JAM. Pemilik tidak terlihat, tetapi radio TV di belakang warung masih menyala."
		"road_sign_bu_ratna":
			message = "GANG HAJI SOMAD — rumah nomor 04. Cari akses kecil di sisi kiri jalan."
		"road_sign_pos":
			message = "DESA SUKAMATI — periksa rumah kosong di samping pos ronda, lalu sorot atapnya."
		"road_sign_old_house":
			message = "JALAN BUNTU — Rumah Tua berada di ujung jalur. Periksa lingkungan sebelum masuk."
	if not message.is_empty():
		GameManager.tampilkan_subtitle(message, 4.0)
		AudioManager.play_sfx("notifikasi_hp.wav")
		prop.set("prompt_text", "Baca lagi")


func _connect_power_lines() -> void:
	for pole_side in range(2):
		var pole_list: Array[Vector3] = _tiang_kabel_kiri if pole_side == 0 else _tiang_kabel_kanan
		var ordered_poles: Array[Vector3] = pole_list.duplicate()
		ordered_poles.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.z > b.z)
		for index in range(ordered_poles.size() - 1):
			# Do not bridge the intentionally open road segments around mission areas.
			if absf(ordered_poles[index + 1].z - ordered_poles[index].z) > 36.0:
				continue
			var start := ordered_poles[index] + Vector3(0, 0.2, 0)
			var finish := ordered_poles[index + 1] + Vector3(0, 0.2, 0)
			for cable_offset in [0.0, -0.42]:
				var a := start + Vector3(0, cable_offset, 0)
				var b := finish + Vector3(0, cable_offset, 0)
				var previous := a
				for segment_index in range(1, 7):
					var t := float(segment_index) / 6.0
					var current := a.lerp(b, t)
					current.y -= sin(t * PI) * 0.48
					_buat_kabel_listrik(previous, current)
					previous = current


func _buat_kabel_listrik(start: Vector3, finish: Vector3) -> void:
	var cable := MeshInstance3D.new()
	cable.name = "KabelListrik"
	var direction := finish - start
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.022
	cylinder.bottom_radius = 0.022
	cylinder.height = direction.length()
	cylinder.radial_segments = 5
	cable.mesh = cylinder
	cable.position = (start + finish) * 0.5
	cable.quaternion = Quaternion(Vector3.UP, direction.normalized())
	cable.material_override = _buat_material(Color("#20262b"))
	add_child(cable)


func _build_warung_roadside() -> void:
	var warung := Node3D.new()
	warung.name = "WarungPakDarto"
	warung.position = Vector3(10.0, 0.0, -50.0)
	warung.rotation.y = -PI * 0.5
	add_child(warung)
	var wood := "res://assets/textures/world/weathered_wood.png"
	var metal := "res://assets/textures/world/corrugated_rust.png"
	_buat_balok("LantaiWarung", Vector3(0, -0.08, 0), Vector3(6.0, 0.16, 4.6), Color("#51483e"), false, warung, "res://assets/textures/world/concrete_worn.png")
	_buat_balok("DindingBelakangWarung", Vector3(0, 1.7, -2.1), Vector3(6.0, 3.4, 0.18), Color("#6b5b46"), true, warung, wood)
	for x_side in [-2.9, 2.9]:
		_buat_balok("DindingSampingWarung_%s" % x_side, Vector3(x_side, 1.7, -0.1), Vector3(0.18, 3.4, 4.2), Color("#55483c"), true, warung, wood)
	_buat_balok("AtapWarung", Vector3(0, 3.48, -0.05), Vector3(6.5, 0.22, 5.1), Color("#43484a"), false, warung, metal)
	_buat_visual_box("KanopiWarung", Vector3(0, 3.0, 1.6), Vector3(6.3, 0.18, 1.9), _buat_material(Color("#763e35"), metal), warung)
	for x_side in [-2.65, 2.65]:
		_buat_visual_box("TiangKanopi_%s" % x_side, Vector3(x_side, 1.5, 2.15), Vector3(0.15, 3.0, 0.15), _buat_material(Color("#423b35"), wood), warung)
	_buat_balok("EtalaseWarung", Vector3(0, 0.95, 1.55), Vector3(4.9, 0.9, 0.8), Color("#604b3b"), false, warung, wood)
	_buat_visual_box("PapanWarung", Vector3(0, 3.55, 2.15), Vector3(3.9, 0.58, 0.12), _buat_material(Color("#28352d"), wood), warung)
	var sign_label := Label3D.new()
	sign_label.name = "TulisanWarung"
	sign_label.text = "WARUNG PAK DARTO  •  24 JAM"
	sign_label.position = Vector3(0, 3.57, 2.23)
	sign_label.font_size = 20
	sign_label.pixel_size = 0.005
	sign_label.modulate = Color("#e5d8b5")
	sign_label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	warung.add_child(sign_label)
	_buat_environment_interactable(warung, "InteraksiEtalaseWarung", Vector3(0, 1.0, 2.02), Vector3(4.4, 1.0, 0.55), "Periksa warung", "warung_info")
	for stool_x in [-1.5, 0.0, 1.5]:
		_buat_visual_box("BangkuWarung_%s" % stool_x, Vector3(stool_x, 0.42, 2.75), Vector3(0.65, 0.16, 0.65), _buat_material(Color("#624a36"), wood), warung)
		for dx in [-0.22, 0.22]:
			for dz in [-0.22, 0.22]:
				_buat_visual_box("KakiBangku_%s_%s_%s" % [stool_x, dx, dz], Vector3(stool_x + dx, 0.2, 2.75 + dz), Vector3(0.08, 0.4, 0.08), _buat_material(Color("#42352c"), wood), warung)
	for crate_index in range(3):
		_buat_balok("PetiMinuman_%d" % crate_index, Vector3(-2.2 + float(crate_index) * 0.72, 0.35, -0.9), Vector3(0.62, 0.7, 0.62), Color("#5a4936"), false, warung, wood)
	var lamp_visual := _buat_visual_box("LampuWarung", Vector3(0, 2.9, 1.82), Vector3(0.42, 0.18, 0.38), _buat_material(Color("#ffd594")), warung)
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


func _build_old_house_approach() -> void:
	# Jalan masuk berbatu, pagar tua dan tumbuhan liar mengarahkan pemain ke Rumah Tua.
	var approach := Node3D.new()
	approach.name = "HalamanRumahTua"
	approach.position = Vector3(12.0, 0.0, -480.0)
	add_child(approach)
	_buat_balok("JalanMasukRumahTua", Vector3(0, -0.045, 8.9), Vector3(5.8, 0.09, 7.8), Color("#393a37"), false, approach, "res://assets/textures/world/stone_pavers.png")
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
			stone.material_override = _buat_material(Color("#41413e"))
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
		weed.material_override = _buat_material(Color("#26352a"))
		approach.add_child(weed)


func _buat_material(warna: Color, tex_path: String = "", uv_scale: Vector3 = Vector3.ONE) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color.WHITE.lerp(warna, 0.18) if not tex_path.is_empty() and ResourceLoader.exists(tex_path) else warna
	material.roughness = 1.0
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	material.uv1_scale = uv_scale
	if not tex_path.is_empty() and ResourceLoader.exists(tex_path):
		material.albedo_texture = load(tex_path) as Texture2D
		material.uv1_triplanar = true
	return material

