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

# A small secondary residential street makes the rear row of houses accessible
# without extending the existing 720 m main road or touching mission landmarks.
const RESIDENTIAL_COLLECTOR_ROAD_X: float = 30.5
const RESIDENTIAL_COLLECTOR_ROAD_WIDTH: float = 4.2
const RESIDENTIAL_COLLECTOR_ROAD_START_Z: float = -122.0
const RESIDENTIAL_COLLECTOR_ROAD_END_Z: float = -238.0
const RESIDENTIAL_COLLECTOR_JUNCTION_NORTH_Z: float = -120.0
const RESIDENTIAL_COLLECTOR_JUNCTION_SOUTH_Z: float = -240.0
const RESIDENTIAL_COLLECTOR_JUNCTION_WIDTH_Z: float = 4.0
const RESIDENTIAL_SECONDARY_HOUSE_X: float = 42.0


func _ready() -> void:
	seed(25014)
	_geometry_factory = NeighborhoodGeometryFactory.new()
	_geometry_factory.configure(self)
	_residential_builder = NeighborhoodResidentialBuilder.new()
	_residential_builder.configure(self, _geometry_factory, lebar_jalan, warna_dinding, tekstur_dinding_path, tekstur_genteng_path, model_pohon_path)
	_infrastructure_builder = NeighborhoodInfrastructureBuilder.new()
	_infrastructure_builder.configure(self, _geometry_factory, lebar_jalan, Callable(self, "_berada_di_area_khusus"))
	_roadside_builder = NeighborhoodRoadsideBuilder.new()
	_roadside_builder.configure(self, _geometry_factory, panjang_jalan_z, lebar_jalan, tekstur_aspal_path, Callable(self, "_on_environment_prop_interacted"), Callable(self, "_berada_di_area_khusus"))
	_atmosphere_builder = NeighborhoodAtmosphereBuilder.new()
	_atmosphere_builder.configure(self)
	_bangun_jalanan_dan_lingkungan()
	_roadside_builder.build_road_surface()
	_infrastructure_builder.connect_power_lines()
	_roadside_builder.build_roadside_stall()
	_roadside_builder.build_environmental_props()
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
				# Reserve two right-side plot slots for 4 m cross streets. This keeps
				# the collector road connected to the main road without cutting through houses.
				var collector_junction_slot: bool = sisi > 0.0 and _is_residential_collector_junction(z_pos)
				if not collector_junction_slot:
					# Kavling sedikit tidak simetris; rumah dan ruang hijau tidak membentuk pasangan identik.
					var fase_sisi: int = 0 if sisi < 0.0 else 2
					var collector_corner_house: bool = sisi > 0.0 and _is_collector_corner_house_lot(z_pos)
					if posmod(indeks + fase_sisi, 4) == 0 and not collector_corner_house:
						_residential_builder.build_tree(sisi, z_pos, indeks)
					else:
						_residential_builder.build_house(sisi, z_pos, indeks)
			else:
				_residential_builder.build_tree(sisi, z_pos, indeks)
				if not _berada_di_area_khusus(z_pos - 4.5, sisi):
					_residential_builder.build_tree(sisi, z_pos - 4.5, indeks + 1)
			# The former far-left row had no street frontage and competed with the
			# Bu Ratna compound. Relocate it to the east side and give it a dedicated road.
			if z_pos >= -228.0 and z_pos <= -132.0 and absf(z_pos + 180.0) > 9.0 and sisi > 0.0:
				var secondary_walkway_end: float = RESIDENTIAL_SECONDARY_HOUSE_X - (RESIDENTIAL_COLLECTOR_ROAD_X + RESIDENTIAL_COLLECTOR_ROAD_WIDTH * 0.5)
				_residential_builder.build_house(sisi, z_pos, indeks + 40, RESIDENTIAL_SECONDARY_HOUSE_X, secondary_walkway_end)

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
				var intensitas: float = 0.78 if lampu_jalur_luar and not lampu_perumahan else 1.45
				_infrastructure_builder.build_power_pole(sisi_lampu, posisi_tiang_z, lampu_nyala, false, intensitas)

		z_pos -= jarak_antar_kavling
		indeks += 1

	# Build the secondary access after house placement so its two junctions can be
	# aligned with deliberately reserved residential frontage slots.
	_build_residential_collector_road()

	# Satu lampu khusus menandai mulut Gang Haji Somad dan berkedip tidak teratur.
	_infrastructure_builder.build_power_pole(-1.0, -85.0, true, true)


func _is_residential_collector_junction(z_pos: float) -> bool:
	return absf(z_pos - RESIDENTIAL_COLLECTOR_JUNCTION_NORTH_Z) < 0.01 or absf(z_pos - RESIDENTIAL_COLLECTOR_JUNCTION_SOUTH_Z) < 0.01


func _is_collector_corner_house_lot(z_pos: float) -> bool:
	return absf(z_pos + 132.0) < 0.01 or absf(z_pos + 228.0) < 0.01


func _build_residential_collector_road() -> void:
	# Road segment joins the two reserved cross streets with a full-width edge
	# connection. All surfaces share the main road top elevation (Y=0).
	var lane_length: float = absf(RESIDENTIAL_COLLECTOR_ROAD_END_Z - RESIDENTIAL_COLLECTOR_ROAD_START_Z)
	var lane_center_z: float = (RESIDENTIAL_COLLECTOR_ROAD_START_Z + RESIDENTIAL_COLLECTOR_ROAD_END_Z) * 0.5
	_buat_balok(
		"Aspal_KolektorPermukiman",
		Vector3(RESIDENTIAL_COLLECTOR_ROAD_X, -0.1, lane_center_z),
		Vector3(RESIDENTIAL_COLLECTOR_ROAD_WIDTH, 0.2, lane_length),
		Color("#292b2d"),
		true,
		null,
		tekstur_aspal_path
	)

	var main_road_edge_x: float = lebar_jalan * 0.5
	var collector_east_edge_x: float = RESIDENTIAL_COLLECTOR_ROAD_X + RESIDENTIAL_COLLECTOR_ROAD_WIDTH * 0.5
	var connector_length_x: float = collector_east_edge_x - main_road_edge_x
	var connector_center_x: float = (collector_east_edge_x + main_road_edge_x) * 0.5
	var connector_width_z: float = RESIDENTIAL_COLLECTOR_JUNCTION_WIDTH_Z
	for junction_z: float in [RESIDENTIAL_COLLECTOR_JUNCTION_NORTH_Z, RESIDENTIAL_COLLECTOR_JUNCTION_SOUTH_Z]:
		var suffix: String = "Utara" if junction_z == RESIDENTIAL_COLLECTOR_JUNCTION_NORTH_Z else "Selatan"
		_buat_balok(
			"Aspal_PenghubungPermukiman_%s" % suffix,
			Vector3(connector_center_x, -0.1, junction_z),
			Vector3(connector_length_x, 0.2, connector_width_z),
			Color("#292b2d"),
			true,
			null,
			tekstur_aspal_path
		)

	# Edge paint remains visual-only and outside the motorcycle wheel path.
	var edge_material := _buat_material_psx(Color("#77746b"), "res://assets/textures/world/concrete_worn.png")
	for edge_side: float in [-1.0, 1.0]:
		_buat_visual_box(
			"GarisTepiKolektor_%s" % int(edge_side),
			Vector3(RESIDENTIAL_COLLECTOR_ROAD_X + edge_side * (RESIDENTIAL_COLLECTOR_ROAD_WIDTH * 0.5 - 0.12), 0.014, lane_center_z),
			Vector3(0.055, 0.025, lane_length),
			edge_material,
			self
		)

	# Two low-output lamps make the inner street readable without adding shadow maps.
	for lamp_index in range(2):
		var lamp_z: float = lerpf(-150.0, -210.0, float(lamp_index))
		_build_collector_street_light(lamp_index, lamp_z)


func _build_collector_street_light(index: int, z_pos: float) -> void:
	var lamp_root := Node3D.new()
	lamp_root.name = "LampuKolektorPermukiman_%02d" % index
	lamp_root.position = Vector3(27.0, 0.0, z_pos)
	add_child(lamp_root)
	var pole_material := _buat_material(Color("#48494b"))
	var lamp_material := _buat_material(Color("#ffbd72"))
	_buat_visual_box("TiangLampu", Vector3(0.0, 2.0, 0.0), Vector3(0.12, 4.0, 0.12), pole_material, lamp_root)
	_buat_visual_box("LenganLampu", Vector3(0.48, 3.8, 0.0), Vector3(1.0, 0.08, 0.08), pole_material, lamp_root)
	_buat_visual_box("KapLampu", Vector3(0.92, 3.68, 0.0), Vector3(0.34, 0.14, 0.22), lamp_material, lamp_root)
	var light := OmniLight3D.new()
	light.name = "CahayaJalan"
	light.position = Vector3(0.92, 3.55, 0.0)
	light.light_color = Color("#ffbd72")
	light.light_energy = 0.72
	light.omni_range = 7.5
	light.shadow_enabled = false
	lamp_root.add_child(light)


func _buat_trotoar_tersegmentasi(sisi: float, segmen_index: int, z_min: float, z_max: float) -> void:
	var bukaan: Array[Vector2] = []
	if sisi < 0.0:
		bukaan.append(Vector2(-183.5, -176.5)) # Akses rumah Bu Ratna.
		bukaan.append(Vector2(-31.25, -28.75)) # Gang kecil di antara dua kavling warga.
	else:
		bukaan.append(Vector2(-122.0, -118.0)) # Sambungan jalan kolektor utara.
		bukaan.append(Vector2(-242.0, -238.0)) # Sambungan jalan kolektor selatan.
		bukaan.append(Vector2(-346.0, -334.0)) # Bidang JalanDesa menggantikan trotoar di area ini.
		bukaan.append(Vector2(-474.32, -471.08)) # Apron gerbang Rumah Tua.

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
