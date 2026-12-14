extends Node3D


@export_group("Pengaturan Jalan")
@export var panjang_jalan_z: float = 720.0
@export var ukuran_tanah: float = 120.0
@export var lebar_jalan: float = 7.5
@export var jarak_antar_kavling: float = 12.0
@export var batas_zona_perumahan: float = 320.0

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
var _geometry_factory: NeighborhoodGeometryFactory
var _residential_builder: NeighborhoodResidentialBuilder
var _infrastructure_builder: NeighborhoodInfrastructureBuilder
var _roadside_builder: NeighborhoodRoadsideBuilder
var _atmosphere_builder: NeighborhoodAtmosphereBuilder


func _ready() -> void:
	seed(25014)
	_geometry_factory = NeighborhoodGeometryFactory.new()
	_geometry_factory.configure(self)
	_residential_builder = NeighborhoodResidentialBuilder.new()
	_residential_builder.configure(self, _geometry_factory, lebar_jalan, warna_dinding, tekstur_dinding_path, tekstur_genteng_path, model_pohon_path)
	_infrastructure_builder = NeighborhoodInfrastructureBuilder.new()
	_infrastructure_builder.configure(self, _geometry_factory, lebar_jalan, Callable(self, "_berada_di_area_khusus"))
	_roadside_builder = NeighborhoodRoadsideBuilder.new()
	_roadside_builder.configure(self, _geometry_factory, panjang_jalan_z, lebar_jalan, tekstur_aspal_path, Callable(self, "_on_environment_prop_interacted"))
	_atmosphere_builder = NeighborhoodAtmosphereBuilder.new()
	_atmosphere_builder.configure(self)
	_bangun_jalanan_dan_lingkungan()
	_roadside_builder.build_road_surface()
	_infrastructure_builder.connect_power_lines()
	_roadside_builder.build_roadside_stall()
	_roadside_builder.build_old_house_approach()
	_atmosphere_builder.build_ground_mist()
	_radio_player = _atmosphere_builder.build_radio()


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
		var segment_z_min: float = z_pusat - panjang_aktual * 0.5
		var segment_z_max: float = z_pusat + panjang_aktual * 0.5
		_buat_trotoar_tersegmentasi(-1.0, index, segment_z_min, segment_z_max)
		_buat_trotoar_tersegmentasi(1.0, index, segment_z_min, segment_z_max)
	# Tanah mengikuti panjang jalan: Z +35 sampai 20 m melewati ujung jalan.
	var z_awal_tanah: float = 35.0
	var panjang_tanah: float = panjang_jalan_z + 55.0
	var panjang_segmen_tanah: float = 25.0
	var jumlah_segmen_tanah: int = int(ceil(panjang_tanah / panjang_segmen_tanah))
	for index in range(jumlah_segmen_tanah):
		var mulai: float = float(index) * panjang_segmen_tanah
		var panjang_aktual: float = minf(panjang_segmen_tanah, panjang_tanah - mulai)
		var z_pusat: float = z_awal_tanah - mulai - panjang_aktual * 0.5
		_buat_balok("Tanah_%02d" % index, Vector3(0.0, -0.17, z_pusat), Vector3(ukuran_tanah, 0.3, panjang_aktual), Color("#141a14"), true, null, "res://assets/textures/world/mud_grass.png")
	# Driveway masuk dari ujung jalan (Z=0), tetap di luar footprint dinding gudang (X>=4).
	_buat_balok("DrivewayGudang", Vector3(1.4, -0.08, 4.0), Vector3(4.4, 0.16, 8.0), Color("#343238"), true, null, "res://assets/textures/world/concrete_worn.png")
	# Teras mulai tepat di ujung driveway dan bersambung dengan lantai gudang pada Z=8.
	_buat_balok("TerasGudang", Vector3(6.75, -0.08, 11.5), Vector3(13.5, 0.16, 7.0), Color("#343238"), true, null, "res://assets/textures/world/stone_pavers.png")
	# Rumah Bu Ratna dimundurkan 4,5 m; perpanjang akses ke belakang tanpa mengubah ujung yang bertemu trotoar/jalan.
	# Rentang X akses: -28,5 m (teras baru) sampai -3,73 m (bibir jalan existing).
	_buat_balok("AksesBuRatna", Vector3(-16.115, -0.08, -180.0), Vector3(24.77, 0.16, 7.0), Color("#343238"), true, null, "res://assets/textures/world/stone_pavers.png")
	# Sambungan selebar celah antara aspal utama dan permukaan JalanDesa (X=4..16).
	_buat_balok("AksesPosRonda", Vector3(3.875, -0.08, -340.0), Vector3(0.25, 0.16, 10.0), Color("#343238"), true, null, "res://assets/textures/world/concrete_worn.png")
	# Apron Rumah Tua mengikuti lebar driveway gerbang dan hanya melintasi bahu/trotoar kanan.
	_buat_balok("AksesRumahTua", Vector3(6.15, -0.08, -472.7), Vector3(4.84, 0.16, 3.24), Color("#343238"), true, null, "res://assets/textures/world/stone_pavers.png")
	_build_residential_alley()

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

			var ruang_persimpangan_gang: bool = z_pos >= -87.0 and z_pos <= -81.0
			if ruang_persimpangan_gang:
				# Sisakan ruang terbuka di mulut gang agar lampu dan rambu tidak berhimpit dengan fasad.
				pass
			elif absf(z_pos) < batas_zona_perumahan:
				# Kavling dibuat sedikit tidak simetris; tiap sisi tetap memiliki ruang hijau,
				# tetapi rumah tidak berulang sebagai pasangan identik di kedua sisi jalan.
				var fase_sisi: int = 0 if sisi < 0.0 else 2
				if posmod(indeks + fase_sisi, 4) == 0:
					_residential_builder.build_tree(sisi, z_pos, indeks)
				else:
					_residential_builder.build_house(sisi, z_pos, indeks)
			else:
				_residential_builder.build_tree(sisi, z_pos, indeks)
				if not _berada_di_area_khusus(z_pos - 4.5, sisi):
					_residential_builder.build_tree(sisi, z_pos - 4.5, indeks + 1)
			if z_pos >= -228.0 and z_pos <= -132.0 and absf(z_pos + 180.0) > 9.0 and sisi < 0.0:
				_residential_builder.build_house(sisi, z_pos, indeks + 40, -42.0)

		var posisi_tiang_z: float = z_pos - jarak_antar_kavling * 0.5
		var dekat_persimpangan_gang := posisi_tiang_z > -97.0 and posisi_tiang_z < -73.0
		if indeks % 2 == 0 and absf(posisi_tiang_z) < panjang_jalan_z - 10.0:
			var sisi_lampu: float = -1.0 if indeks % 4 == 0 else 1.0
			if not _berada_di_area_khusus(posisi_tiang_z, sisi_lampu) and not dekat_persimpangan_gang:
				var jarak_lampu: float = absf(posisi_tiang_z)
				var lampu_perumahan: bool = jarak_lampu < batas_zona_perumahan
				# Di luar permukiman, nyalakan sedikit lampu dengan jarak renggang agar jalan tetap terbaca.
				var lampu_jalur_luar: bool = indeks % 6 == 0 and jarak_lampu > batas_zona_perumahan + 36.0
				var lampu_nyala: bool = lampu_perumahan or lampu_jalur_luar
				var intensitas: float = 1.15 if lampu_jalur_luar and not lampu_perumahan else 2.2
				_infrastructure_builder.build_power_pole(sisi_lampu, posisi_tiang_z, lampu_nyala, false, intensitas)

		z_pos -= jarak_antar_kavling
		indeks += 1

	# Satu lampu khusus menandai mulut Gang Haji Somad dan berkedip tidak teratur.
	_infrastructure_builder.build_power_pole(-1.0, -85.0, true, true)


func _buat_trotoar_tersegmentasi(sisi: float, segmen_index: int, z_min: float, z_max: float) -> void:
	var bukaan: Array[Vector2] = []
	if sisi < 0.0:
		bukaan.append(Vector2(-183.5, -176.5)) # Akses rumah Bu Ratna.
		bukaan.append(Vector2(-31.25, -28.75)) # Gang kecil di antara dua kavling warga.
	else:
		bukaan.append(Vector2(-474.32, -471.08)) # Apron gerbang Rumah Tua.
		bukaan.append(Vector2(-346.0, -334.0)) # Bidang JalanDesa menggantikan trotoar di area ini.

	var posisi_z: float = z_min
	var bagian_index: int = 0
	for interval: Vector2 in bukaan:
		var bukaan_min: float = maxf(z_min, interval.x)
		var bukaan_max: float = minf(z_max, interval.y)
		if bukaan_max <= bukaan_min or bukaan_max <= posisi_z:
			continue
		if bukaan_min > posisi_z:
			_buat_bagian_trotoar(sisi, segmen_index, bagian_index, posisi_z, bukaan_min)
			bagian_index += 1
		posisi_z = maxf(posisi_z, bukaan_max)
	if posisi_z < z_max:
		_buat_bagian_trotoar(sisi, segmen_index, bagian_index, posisi_z, z_max)


func _buat_bagian_trotoar(sisi: float, segmen_index: int, bagian_index: int, z_min: float, z_max: float) -> void:
	var panjang: float = z_max - z_min
	if panjang <= 0.001:
		return
	var sisi_nama: String = "Kiri" if sisi < 0.0 else "Kanan"
	var nama: String = "Trotoar%s_%02d_%02d" % [sisi_nama, segmen_index, bagian_index]
	var x_pos: float = sisi * (lebar_jalan * 0.5 + 1.2)
	var z_pos: float = (z_min + z_max) * 0.5
	_buat_balok(nama, Vector3(x_pos, -0.125, z_pos), Vector3(2.4, 0.25, panjang), Color("#38383d"), true, null, "res://assets/textures/world/stone_pavers.png")


func _build_residential_alley() -> void:
	# Gang 2.5 m melewati bahu/trotoar dan berakhir di ruang bersama di antara kavling.
	# Rumah di z=-24 dan z=-36 menyisakan celah; jalur ini tidak menyentuh collider rumah.
	var start_x: float = -(lebar_jalan * 0.5 + 3.2)
	var end_x: float = -20.0
	var gang_length: float = start_x - end_x
	var gang_center_x: float = (start_x + end_x) * 0.5
	_buat_balok("GangKecilPermukiman", Vector3(gang_center_x, -0.005, -30.0), Vector3(gang_length, 0.05, 2.5), Color("#4b4b49"), false, null, "res://assets/textures/world/stone_pavers.png")
	for side_z: float in [-1.3, 1.3]:
		_buat_visual_box("BatasGangPermukiman_%s" % side_z, Vector3(gang_center_x, 0.015, -30.0 + side_z), Vector3(gang_length, 0.035, 0.08), _buat_material_psx(Color("#66625a"), "res://assets/textures/world/concrete_worn.png"), self)
	_buat_balok("HalamanBersamaGang", Vector3(-19.2, -0.012, -30.0), Vector3(2.2, 0.035, 3.2), Color("#3e443b"), false, null, "res://assets/textures/world/mud_grass.png")


func _berada_di_area_khusus(z_pos: float, sisi: float) -> bool:
	if sisi < 0.0 and z_pos <= -166.0 and z_pos >= -194.0:
		return true
	if z_pos <= -324.0 and z_pos >= -356.0:
		return true
	# Kosongkan rumah tua, jalur escape, dan tepian trigger jalan raya.
	if z_pos <= -466.0 and z_pos >= -510.0:
		return true
	return false


func _buat_material_psx(warna: Color, tex_path: String = "", uv_scale: Vector3 = Vector3.ONE) -> Material:
	return _geometry_factory.create_psx_material(warna, tex_path, uv_scale)


func _buat_balok(nama: String, pos: Vector3, ukuran: Vector3, warna: Color, solid: bool, parent: Node3D = null, tex_path: String = "") -> Node3D:
	return _geometry_factory.create_box(nama, pos, ukuran, warna, solid, parent, tex_path)


func _buat_visual_box(nama: String, pos: Vector3, ukuran: Vector3, material: Material, parent: Node3D, rotasi: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	return _geometry_factory.create_visual_box(nama, pos, ukuran, material, parent, rotasi)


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


func _buat_material(warna: Color, tex_path: String = "", uv_scale: Vector3 = Vector3.ONE) -> StandardMaterial3D:
	return _geometry_factory.create_material(warna, tex_path, uv_scale)
