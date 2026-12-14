extends "res://scripts/systems/GreyboxLevelBuilder.gd"

func _build_act() -> void:
	_build_village()

func _build_village() -> void:
	_make_box("JalanDesa", Vector3(0, -0.15, 0), Vector3(12, 0.3, 12), Color("#292a2e"))
	_make_box("PanggungPosRonda", Vector3(0, 0.18, -2.4), Vector3(3.4, 0.36, 2.8), Color("#584633"), true, "", "Periksa", null, "res://assets/textures/world/weathered_wood.png")
	_make_visual_box("AtapPosRonda", Vector3(0, 2.45, -2.4), Vector3(4.2, 0.25, 3.4), Color("#382e2b"), null, "res://assets/textures/world/corrugated_rust.png")
	for x_position in [-1.45, 1.45]:
		for z_position in [-3.45, -1.35]:
			_make_box("TiangPos_%s_%s" % [x_position, z_position], Vector3(x_position, 1.25, z_position), Vector3(0.18, 2.2, 0.18), Color("#554838"), true, "", "Periksa", null, "res://assets/textures/world/weathered_wood.png")
		_make_visual_box("KakiTiangPos_%s" % x_position, Vector3(x_position, 0.28, -2.4), Vector3(0.3, 0.22, 0.3), Color("#71604b"))
	_make_visual_box("BalokAtapDepanPos", Vector3(0, 2.24, -0.72), Vector3(4.3, 0.16, 0.18), Color("#5c4837"), null, "res://assets/textures/world/weathered_wood.png")
	_make_visual_box("BalokAtapBelakangPos", Vector3(0, 2.24, -4.08), Vector3(4.3, 0.16, 0.18), Color("#5c4837"), null, "res://assets/textures/world/weathered_wood.png")
	var roof_left := _make_visual_box("AtapMiringKiriPos", Vector3(-1.05, 2.7, -2.4), Vector3(2.3, 0.16, 3.7), Color("#4a3b32"), null, "res://assets/textures/world/corrugated_rust.png")
	roof_left.rotation.z = deg_to_rad(17.0)
	var roof_right := _make_visual_box("AtapMiringKananPos", Vector3(1.05, 2.7, -2.4), Vector3(2.3, 0.16, 3.7), Color("#4a3b32"), null, "res://assets/textures/world/corrugated_rust.png")
	roof_right.rotation.z = deg_to_rad(-17.0)
	_make_visual_box("NokAtapPos", Vector3(0, 3.05, -2.4), Vector3(0.18, 0.18, 3.8), Color("#2f2b2b"), null, "res://assets/textures/world/weathered_wood.png")
	_build_ronda_roof_details()
	_build_ronda_structural_details()
	# Papan desa berdiri pada dua tiang; volume interaksinya tidak menambah mesh kedua.
	var road_sign_pos := Vector3(-4.1, 1.76, 2.22)
	_make_visual_box("PapanJalan", road_sign_pos, Vector3(2.35, 1.22, 0.16), Color("#62472f"))
	for sign_post_x: float in [-5.0, -3.2]:
		_make_box("TiangPapanJalan_%s" % sign_post_x, Vector3(sign_post_x, 1.14, 2.22), Vector3(0.14, 2.28, 0.18), Color("#493a30"), true)
		_make_visual_box("TapakTiangPapanJalan_%s" % sign_post_x, Vector3(sign_post_x, 0.08, 2.22), Vector3(0.3, 0.16, 0.3), Color("#55504a"))
	_make_visual_box("LisPapanJalanAtas", Vector3(-4.1, 2.39, 2.32), Vector3(2.42, 0.08, 0.08), Color("#987b55"))
	var road_sign_interaction := _make_prop("PapanJalanInteract", road_sign_pos, Vector3(1.85, 1.14, 0.18), Color("#5b422e"), "road_sign", "Baca papan desa")
	road_sign_interaction.visible = false
	_make_fixed_label("TulisanPapanJalan", "DESA SUKAMATI\nWILAYAH RAWAN LONGSOR", Vector3(-4.1, 1.82, 2.31), Color("#ecd9af"), 0.0042, 24)
	# Table is now a proper timber table beneath the shelter, with a thin top and four legs.
	_make_visual_box("MejaPosRondaKosong", Vector3(0.0, 0.92, -1.25), Vector3(1.72, 0.14, 0.92), Color("#5b4534"), null, "res://assets/textures/world/weathered_wood.png")
	for leg_x in [-0.72, 0.72]:
		for leg_z in [-1.58, -0.92]:
			_make_visual_box("KakiMejaPosRonda_%s_%s" % [leg_x, leg_z], Vector3(leg_x, 0.605, leg_z), Vector3(0.12, 0.49, 0.12), Color("#46362b"), null, "res://assets/textures/world/weathered_wood.png")
	_make_visual_box("PalangPanjangMejaPos", Vector3(0.0, 0.55, -1.25), Vector3(1.48, 0.08, 0.1), Color("#48362b"))
	_make_visual_box("PalangSampingMejaPos", Vector3(0.0, 0.55, -1.25), Vector3(0.1, 0.08, 0.66), Color("#48362b"))
	for plank_z in [-1.52, -1.25, -0.98]:
		_make_visual_box("SeratPapanMejaPos_%s" % plank_z, Vector3(0.0, 0.997, plank_z), Vector3(1.55, 0.012, 0.018), Color("#382d26"))
	_build_abandoned_village_house()

	# Ronda furniture: a long bench, two handmade chairs and a used coffee table.
	_make_visual_box("BangkuPanjangPos", Vector3(0, 0.54, -3.0), Vector3(2.4, 0.13, 0.42), Color("#644a36"), null, "res://assets/textures/world/weathered_wood.png")
	for leg_x in [-0.95, 0.95]:
		_make_visual_box("KakiBangkuPos_%s" % leg_x, Vector3(leg_x, 0.42, -3.0), Vector3(0.1, 0.12, 0.1), Color("#43372d"))
		_make_visual_box("SandaranBangkuPos_%s" % leg_x, Vector3(leg_x, 0.83, -3.18), Vector3(0.1, 0.52, 0.1), Color("#43372d"))
	_make_visual_box("PapanSandaranBangkuPos", Vector3(0, 0.91, -3.18), Vector3(2.4, 0.12, 0.12), Color("#57412f"))
	for chair_side in [-1.0, 1.0]:
		var chair_x: float = chair_side * 1.32
		var chair_z: float = -1.25
		_make_visual_box("DudukanKursiPos_%s" % int(chair_side), Vector3(chair_x, 0.58, chair_z), Vector3(0.66, 0.13, 0.62), Color("#674d38"), null, "res://assets/textures/world/weathered_wood.png")
		for leg_dx in [-0.24, 0.24]:
			for leg_dz in [-0.22, 0.22]:
				_make_visual_box("KakiKursiPos_%s_%s_%s" % [int(chair_side), leg_dx, leg_dz], Vector3(chair_x + leg_dx, 0.4375, chair_z + leg_dz), Vector3(0.085, 0.155, 0.085), Color("#44352b"))
		_make_visual_box("SandaranKursiPos_%s" % int(chair_side), Vector3(chair_x + chair_side * 0.27, 1.02, chair_z), Vector3(0.12, 0.82, 0.62), Color("#57412f"), null, "res://assets/textures/world/weathered_wood.png")
		_make_visual_box("PalangSandaranKursiPos_%s" % int(chair_side), Vector3(chair_x + chair_side * 0.27, 1.03, chair_z), Vector3(0.14, 0.12, 0.52), Color("#70543b"))
		_make_visual_box("PalangKakiKursiPos_%s" % int(chair_side), Vector3(chair_x, 0.42, chair_z), Vector3(0.52, 0.08, 0.08), Color("#403229"))

	# Thermos and cup rest on the tabletop (table surface Y=0.99).
	var thermos := MeshInstance3D.new()
	thermos.name = "TermosPos"
	var thermos_mesh := CylinderMesh.new()
	thermos_mesh.top_radius = 0.095
	thermos_mesh.bottom_radius = 0.12
	thermos_mesh.height = 0.42
	thermos_mesh.radial_segments = 8
	thermos.mesh = thermos_mesh
	thermos.position = Vector3(-0.42, 1.20, -1.28)
	thermos.material_override = _make_material(Color("#7a4c32"))
	add_child(thermos)
	_make_visual_box("TutupTermosPos", Vector3(-0.42, 1.44, -1.28), Vector3(0.18, 0.06, 0.18), Color("#b2a58f"))
	_make_visual_box("PeganganTermosPos", Vector3(-0.55, 1.22, -1.28), Vector3(0.045, 0.22, 0.19), Color("#b2a58f"))
	_make_visual_box("GelasKopiPos", Vector3(0.24, 1.09, -1.3), Vector3(0.15, 0.18, 0.15), Color("#b6a58c"))
	_make_visual_box("TatakamGelasPos", Vector3(0.24, 1.005, -1.3), Vector3(0.23, 0.025, 0.23), Color("#4c4137"))
	_make_visual_box("BungkusRokokPos", Vector3(0.62, 1.035, -1.48), Vector3(0.2, 0.07, 0.12), Color("#c5bda8"))
	_make_visual_box("BukuPiketPos", Vector3(0.55, 1.035, -0.98), Vector3(0.28, 0.035, 0.2), Color("#6d5543"))
	_build_ronda_radio()
	_make_visual_box("PapanJadwalRonda", Vector3(1.55, 1.75, -1.6), Vector3(0.08, 0.8, 0.9), Color("#3a3832"))
	_make_visual_box("BraketPapanJadwalRondaAtas", Vector3(1.49, 2.06, -1.6), Vector3(0.18, 0.08, 0.72), Color("#655039"))
	_make_visual_box("BraketPapanJadwalRondaBawah", Vector3(1.49, 1.44, -1.6), Vector3(0.18, 0.08, 0.72), Color("#655039"))
	var schedule_label := _make_fixed_label("TulisanPapanJadwalRonda", "JADWAL RONDA\n23.00 - 03.00", Vector3(1.61, 1.78, -1.6), Color("#d6c7a6"), 0.0035, 20)
	schedule_label.rotation.y = PI * 0.5
	_make_visual_box("LampuGantungPos", Vector3(0, 2.05, -2.4), Vector3(0.28, 0.18, 0.28), Color("#e8c58b"))
	var bulb := _make_light(Vector3(0, 1.95, -2.4), 0.55, Color("#f0bc75"), 5.0)
	var flicker := bulb.create_tween().set_loops()
	flicker.tween_property(bulb, "light_energy", 0.25, 0.13)
	flicker.tween_property(bulb, "light_energy", 0.62, 0.16)
	flicker.tween_interval(2.7)
	_make_visual_box("PapanInformasiPos", Vector3(-1.45, 1.72, -3.32), Vector3(0.86, 0.8, 0.07), Color("#39362f"))
	for bracket_y: float in [1.42, 2.02]:
		_make_visual_box("BraketPapanInformasiPos_%s" % bracket_y, Vector3(-1.45, bracket_y, -3.39), Vector3(0.76, 0.08, 0.1), Color("#655039"))
	for screw_x: float in [-1.78, -1.12]:
		for screw_y: float in [1.42, 2.02]:
			_make_visual_box("SekrupPapanInformasiPos_%s_%s" % [screw_x, screw_y], Vector3(screw_x, screw_y, -3.27), Vector3(0.035, 0.035, 0.025), Color("#b19463"))
	_make_fixed_label("TulisanPapanInformasiPos", "DESA SUKAMATI", Vector3(-1.45, 1.78, -3.27), Color("#c9bb9e"), 0.0035, 22)
	# Papan peringatan menghadap jalan dan ditopang kaki yang menjejak tanah.
	_make_visual_box("PapanPeringatanPosRonda", Vector3(-4.0, 1.62, -0.45), Vector3(2.85, 1.86, 0.18), Color("#342e29"), null, "res://assets/textures/world/weathered_wood.png")
	_make_visual_box("BingkaiPapanPeringatanPos", Vector3(-4.0, 1.62, -0.565), Vector3(2.98, 1.98, 0.07), Color("#8b765d"))
	for support_x: float in [-5.25, -2.75]:
		_make_box("TiangPapanPeringatanPos_%s" % support_x, Vector3(support_x, 0.97, -0.54), Vector3(0.16, 1.94, 0.18), Color("#594633"), true)
		_make_visual_box("TapakPapanPeringatanPos_%s" % support_x, Vector3(support_x, 0.07, -0.54), Vector3(0.32, 0.14, 0.3), Color("#56504a"))
	_make_visual_box("PanelMerahPeringatanPos", Vector3(-4.0, 2.28, -0.29), Vector3(2.58, 0.34, 0.035), Color("#71352f"))
	var warning_board_interaction := _make_prop("InteraksiPapanPeringatanPosRonda", Vector3(-4.0, 1.62, -0.25), Vector3(2.75, 1.8, 0.16), Color("#342e29"), "inspect_warning_board", "Baca peringatan longsor")
	warning_board_interaction.visible = false # Keep the board's interaction volume without adding a second visible slab.
	_make_light(Vector3(-3.05, 2.35, 0.12), 0.95, Color("#f0d6b6"), 5.8)
	_make_visual_box("PapanNamaPosRonda", Vector3(0.0, 2.05, -0.62), Vector3(2.55, 0.52, 0.12), Color("#27332f"), null, "res://assets/textures/world/weathered_wood.png")
	for bracket_x: float in [-0.92, 0.92]:
		_make_visual_box("BraketPapanNamaPos_%s" % bracket_x, Vector3(bracket_x, 2.05, -0.72), Vector3(0.14, 0.36, 0.2), Color("#594633"))
	for screw_x: float in [-1.12, 1.12]:
		_make_visual_box("SekrupPapanNamaPos_%s" % screw_x, Vector3(screw_x, 2.05, -0.53), Vector3(0.04, 0.04, 0.025), Color("#b19463"))
	_make_fixed_label("TulisanPapanNamaPos", "POS RONDA  /  SUKAMATI", Vector3(0.0, 2.08, -0.54), Color("#e4d2b4"), 0.0035, 22)
	_make_fixed_label("JudulPeringatanPos", "PERINGATAN  /  DESA SUKAMATI", Vector3(-4.0, 2.29, -0.25), Color("#f0d6b6"), 0.004, 17)
	_make_fixed_label("IsiPeringatanPos", "AREA DIKOSONGKAN\nRUMAH KOSONG DI SAMPING POS\nDILARANG MASUK SENDIRIAN", Vector3(-4.0, 1.61, -0.25), Color("#ddd2bd"), 0.004, 14)
	# Jam dipasang di tiang kiri agar tidak menutupi papan nama pos.
	_make_visual_box("JamDindingPos", Vector3(-1.58, 1.82, -1.18), Vector3(0.62, 0.62, 0.08), Color("#b1a58b"))
	_make_fixed_label("TulisanJamPos", "23:47", Vector3(-1.58, 1.84, -1.13), Color("#29292b"), 0.003, 28)
	_make_visual_box("RakSandalPos", Vector3(2.2, 0.2, 2.4), Vector3(0.72, 0.16, 0.48), Color("#594837"))
	_make_visual_box("SandalKiriPos", Vector3(2.05, 0.12, 2.34), Vector3(0.22, 0.08, 0.42), Color("#24272a"))
	_make_visual_box("SandalKananPos", Vector3(2.34, 0.12, 2.4), Vector3(0.22, 0.08, 0.42), Color("#24272a"))
	_make_light(Vector3(0, 2.6, 1.0), 0.75, Color(0.45, 0.62, 0.78), 12.0)
	_build_sukamati_atmosphere_details()

	roof_ghost = GHOST_SCENE.instantiate() as CharacterBody3D
	roof_ghost.name = "GhostAtap"
	roof_ghost.position = Vector3(4.65, 3.86, -4.55)
	add_child(roof_ghost)
	roof_ghost.visible = true
	roof_ghost.call("_set_visual_layers", 2)
	roof_ghost.set_physics_process(false)
	_build_roof_ghost_backlight()


func _build_abandoned_village_house() -> void:
	# The ambiguous dark placeholder beside the ronda shelter becomes a readable abandoned home.
	var house := Node3D.new()
	house.name = "RumahWargaKosong"
	house.position = Vector3(4.65, 0.0, -4.55)
	add_child(house)

	_make_box("LantaiRumahWargaKosong", Vector3(0.0, -0.06, 0.0), Vector3(4.45, 0.16, 3.9), Color("#393638"), true, "", "Periksa", house, "res://assets/textures/world/concrete_worn.png")
	_make_box("DindingKiriRumahKosong", Vector3(-2.12, 1.42, 0.0), Vector3(0.2, 2.85, 3.8), Color("#57504a"), true, "", "Periksa", house, "res://assets/textures/world/plaster_moss.png")
	_make_box("DindingKananRumahKosong", Vector3(2.12, 1.42, 0.0), Vector3(0.2, 2.85, 3.8), Color("#514b47"), true, "", "Periksa", house, "res://assets/textures/world/plaster_moss.png")
	_make_box("DindingBelakangRumahKosong", Vector3(0.0, 1.42, -1.82), Vector3(4.25, 2.85, 0.2), Color("#4a4642"), true, "", "Periksa", house, "res://assets/textures/world/plaster_moss.png")
	_make_box("DindingDepanKiriRumahKosong", Vector3(-1.48, 1.42, 1.82), Vector3(1.28, 2.85, 0.2), Color("#5b5048"), true, "", "Periksa", house, "res://assets/textures/world/plaster_moss.png")
	_make_box("DindingDepanKananRumahKosong", Vector3(1.48, 1.42, 1.82), Vector3(1.28, 2.85, 0.2), Color("#514942"), true, "", "Periksa", house, "res://assets/textures/world/plaster_moss.png")
	_make_box("AmbangPintuRumahKosong", Vector3(0.0, 2.63, 1.82), Vector3(1.72, 0.36, 0.22), Color("#443832"), true, "", "Periksa", house, "res://assets/textures/world/weathered_wood.png")

	# Closed, visibly boarded entrance communicates that the house is abandoned.
	_make_box("PintuRumahKosong", Vector3(0.0, 1.08, 1.91), Vector3(1.12, 2.12, 0.12), Color("#332824"), true, "inspect_empty_house", "Periksa rumah kosong", house, "res://assets/textures/world/weathered_wood.png")
	for board_index in range(4):
		var board_y: float = 0.48 + float(board_index) * 0.39
		_make_visual_box("PapanPintuRumahKosong_%d" % board_index, Vector3(0.0, board_y, 1.99), Vector3(1.0, 0.075, 0.045), Color("#65503f"), house, "res://assets/textures/world/weathered_wood.png")
	_make_visual_box("PalangPintuDiagonalRumahKosong", Vector3(0.0, 1.12, 2.025), Vector3(1.28, 0.1, 0.05), Color("#49372d"), house, "res://assets/textures/world/weathered_wood.png")
	for window_side in [-1.0, 1.0]:
		var window_x: float = window_side * 1.35
		_make_visual_box("KacaGelapRumahKosong_%s" % int(window_side), Vector3(window_x, 1.78, 1.94), Vector3(0.74, 0.88, 0.035), Color("#111920"), house)
		for frame_x in [-0.42, 0.42]:
			_make_visual_box("KusenJendelaRumahKosong_%s_%s" % [int(window_side), frame_x], Vector3(window_x + frame_x, 1.78, 1.99), Vector3(0.09, 1.02, 0.08), Color("#47382e"), house)
		for plank_index in range(3):
			_make_visual_box("PapanJendelaRumahKosong_%s_%d" % [int(window_side), plank_index], Vector3(window_x, 1.48 + float(plank_index) * 0.28, 2.02), Vector3(0.7, 0.07, 0.035), Color("#5a4739"), house, "res://assets/textures/world/weathered_wood.png")

	var roof_left := _make_visual_box("AtapPelanaRumahKosongKiri", Vector3(-1.05, 3.12, 0.0), Vector3(2.45, 0.18, 4.25), Color("#393537"), house, "res://assets/textures/world/corrugated_rust.png")
	roof_left.rotation.z = deg_to_rad(18.0)
	var roof_right := _make_visual_box("AtapPelanaRumahKosongKanan", Vector3(1.05, 3.12, 0.0), Vector3(2.45, 0.18, 4.25), Color("#393537"), house, "res://assets/textures/world/corrugated_rust.png")
	roof_right.rotation.z = deg_to_rad(-18.0)
	for ridge_index in range(5):
		var left_x: float = -1.92 + float(ridge_index) * 0.34
		var left_y: float = 3.12 + tan(deg_to_rad(18.0)) * (left_x + 1.05) + 0.095
		var left_rib := _make_visual_box("RusukAtapRumahKosongKiri_%d" % ridge_index, Vector3(left_x, left_y, 0.0), Vector3(0.04, 0.03, 4.08), Color("#4a403a"), house)
		left_rib.rotation.z = deg_to_rad(18.0)
		var right_x: float = 0.56 + float(ridge_index) * 0.34
		var right_y: float = 3.12 - tan(deg_to_rad(18.0)) * (right_x - 1.05) + 0.095
		var right_rib := _make_visual_box("RusukAtapRumahKosongKanan_%d" % ridge_index, Vector3(right_x, right_y, 0.0), Vector3(0.04, 0.03, 4.08), Color("#4a403a"), house)
		right_rib.rotation.z = deg_to_rad(-18.0)
	_make_visual_box("NokAtapRumahKosong", Vector3(0.0, 3.72, 0.0), Vector3(0.18, 0.18, 4.4), Color("#29282a"), house, "res://assets/textures/world/weathered_wood.png")
	for fascia_z in [-1.98, 1.98]:
		_make_visual_box("LisAtapRumahKosong_%s" % fascia_z, Vector3(0.0, 2.74, fascia_z), Vector3(4.6, 0.14, 0.15), Color("#4d3e34"), house, "res://assets/textures/world/weathered_wood.png")

	_make_visual_box("PapanNamaRumahKosong", Vector3(0.0, 2.88, 1.97), Vector3(1.95, 0.38, 0.08), Color("#282d2d"), house)
	for plaque_bracket_x: float in [-0.72, 0.72]:
		_make_visual_box("BraketPapanNamaRumahKosong_%s" % plaque_bracket_x, Vector3(plaque_bracket_x, 2.88, 1.89), Vector3(0.14, 0.3, 0.16), Color("#594633"), house)
	for plaque_screw_x: float in [-0.84, 0.84]:
		_make_visual_box("SekrupPapanNamaRumahKosong_%s" % plaque_screw_x, Vector3(plaque_screw_x, 2.88, 2.03), Vector3(0.04, 0.04, 0.025), Color("#b19463"), house)
	_make_fixed_label("TulisanRumahKosong", "RUMAH WARGA  /  KOSONG", Vector3(0.0, 2.9, 2.03), Color("#d8c8aa"), 0.0032, 12, house)
	_make_visual_box("LampuTerasMatiRumahKosong", Vector3(0.0, 2.52, 2.12), Vector3(0.22, 0.16, 0.12), Color("#383333"), house)
	_make_visual_box("KesetKusutRumahKosong", Vector3(0.0, 0.025, 2.3), Vector3(1.25, 0.035, 0.48), Color("#393330"), house)
	_make_visual_box("PapanPagarRumahKosongKiri", Vector3(-2.65, 0.7, 1.55), Vector3(0.12, 1.4, 1.0), Color("#4d4036"), house, "res://assets/textures/world/weathered_wood.png")
	_make_visual_box("PapanPagarRumahKosongKanan", Vector3(2.65, 0.7, 1.55), Vector3(0.12, 1.4, 1.0), Color("#4d4036"), house, "res://assets/textures/world/weathered_wood.png")
	_build_abandoned_house_damage_details(house)
	_build_abandoned_house_weathering(house)


func _build_ronda_structural_details() -> void:
	# Bracing kayu diagonal memperjelas rangka pos tanpa menambah collider.
	for post_x: float in [-1.45, 1.45]:
		for post_z: float in [-3.45, -1.35]:
			var brace := _make_visual_box(
				"PengakuDiagonalPos_%s_%s" % [post_x, post_z],
				Vector3(post_x * 0.82, 2.02, post_z),
				Vector3(0.78, 0.105, 0.11),
				Color("#594633"),
				null,
				"res://assets/textures/world/weathered_wood.png"
			)
			brace.rotation.z = deg_to_rad(-34.0 if post_x < 0.0 else 34.0)

	# Talang seng pada sisi depan dan pipa turun berada di luar jalur duduk.
	var gutter := _make_visual_box(
		"TalangAirPosRonda",
		Vector3(0.0, 2.40, -0.48),
		Vector3(4.38, 0.075, 0.12),
		Color("#55504a"),
		null,
		"res://assets/textures/world/corrugated_rust.png"
	)
	gutter.rotation.x = deg_to_rad(2.0)
	_make_visual_box(
		"PipaTurunTalangPosRonda",
		Vector3(-2.06, 1.18, -0.48),
		Vector3(0.075, 2.25, 0.075),
		Color("#4d4d49"),
		null,
		"res://assets/textures/world/corrugated_rust.png"
	)
	_make_visual_box("KlemPipaTalangPosAtas", Vector3(-2.06, 2.0, -0.48), Vector3(0.16, 0.055, 0.1), Color("#6b6255"))
	_make_visual_box("KlemPipaTalangPosBawah", Vector3(-2.06, 0.52, -0.48), Vector3(0.16, 0.055, 0.1), Color("#6b6255"))

	# Kabel lampu dan kap logam kecil menjadikan fixture lebih terbaca dari bawah atap.
	var lamp_cord := MeshInstance3D.new()
	lamp_cord.name = "KabelLampuGantungPos"
	var cord_mesh := CylinderMesh.new()
	cord_mesh.top_radius = 0.018
	cord_mesh.bottom_radius = 0.018
	cord_mesh.height = 0.34
	cord_mesh.radial_segments = 5
	lamp_cord.mesh = cord_mesh
	lamp_cord.position = Vector3(0.0, 2.24, -2.4)
	lamp_cord.material_override = _make_material(Color("#262629"))
	add_child(lamp_cord)

	var shade := MeshInstance3D.new()
	shade.name = "KapLampuGantungPos"
	var shade_mesh := CylinderMesh.new()
	shade_mesh.top_radius = 0.075
	shade_mesh.bottom_radius = 0.22
	shade_mesh.height = 0.13
	shade_mesh.radial_segments = 8
	shade.mesh = shade_mesh
	shade.position = Vector3(0.0, 2.035, -2.4)
	shade.material_override = _make_material(Color("#776348"))
	add_child(shade)


func _build_ronda_radio() -> void:
	# Radio kecil di sisi kiri meja; seluruh bagiannya visual-only.
	var radio := Node3D.new()
	radio.name = "RadioPos"
	radio.position = Vector3(-0.72, 1.0, -1.28)
	add_child(radio)

	var radio_body := MeshInstance3D.new()
	radio_body.name = "Casing"
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(0.34, 0.17, 0.22)
	radio_body.mesh = body_mesh
	radio_body.position = Vector3(0.0, 0.085, 0.0)
	radio_body.material_override = _make_material(Color("#34383a"))
	radio.add_child(radio_body)

	var radio_face := MeshInstance3D.new()
	radio_face.name = "PanelDepan"
	var face_mesh := BoxMesh.new()
	face_mesh.size = Vector3(0.25, 0.075, 0.018)
	radio_face.mesh = face_mesh
	radio_face.position = Vector3(0.0, 0.09, 0.119)
	radio_face.material_override = _make_material(Color("#22272a"))
	radio.add_child(radio_face)

	var display := MeshInstance3D.new()
	display.name = "LayarFrekuensi"
	var display_mesh := BoxMesh.new()
	display_mesh.size = Vector3(0.095, 0.035, 0.009)
	display.mesh = display_mesh
	display.position = Vector3(-0.045, 0.105, 0.133)
	var display_material := _make_material(Color("#9a9a71"))
	display_material.emission_enabled = true
	display_material.emission = Color("#7d9567")
	display_material.emission_energy_multiplier = 0.25
	display.material_override = display_material
	radio.add_child(display)

	for speaker_index in range(3):
		var speaker_slit := MeshInstance3D.new()
		speaker_slit.name = "KisiSpeaker_%d" % speaker_index
		var slit_mesh := BoxMesh.new()
		slit_mesh.size = Vector3(0.075, 0.012, 0.01)
		speaker_slit.mesh = slit_mesh
		speaker_slit.position = Vector3(0.085, 0.055 + float(speaker_index) * 0.025, 0.133)
		speaker_slit.material_override = _make_material(Color("#77716a"))
		radio.add_child(speaker_slit)

	for knob_index in range(2):
		var knob := MeshInstance3D.new()
		knob.name = "Knob_%d" % knob_index
		var knob_mesh := CylinderMesh.new()
		knob_mesh.top_radius = 0.018
		knob_mesh.bottom_radius = 0.018
		knob_mesh.height = 0.02
		knob_mesh.radial_segments = 8
		knob.mesh = knob_mesh
		knob.position = Vector3(-0.095 + float(knob_index) * 0.065, 0.09, 0.14)
		knob.rotation.x = deg_to_rad(90.0)
		knob.material_override = _make_material(Color("#b09a72"))
		radio.add_child(knob)

	var antenna := MeshInstance3D.new()
	antenna.name = "Antena"
	var antenna_mesh := CylinderMesh.new()
	antenna_mesh.top_radius = 0.009
	antenna_mesh.bottom_radius = 0.013
	antenna_mesh.height = 0.31
	antenna_mesh.radial_segments = 5
	antenna.mesh = antenna_mesh
	antenna.position = Vector3(-0.105, 0.31, -0.055)
	antenna.rotation.z = deg_to_rad(-12.0)
	antenna.material_override = _make_material(Color("#686a66"))
	radio.add_child(antenna)


func _build_roof_ghost_backlight() -> void:
	# Satu spotlight non-shadow memberi rim light lembut; state GhostAtap tidak disentuh.
	var backlight := SpotLight3D.new()
	backlight.name = "SorotBelakangGhostAtap"
	backlight.position = Vector3(4.65, 4.25, -6.15)
	backlight.rotation = Vector3(deg_to_rad(12.0), PI, 0.0)
	backlight.light_color = Color("#91a5bd")
	backlight.light_energy = 0.38
	backlight.spot_range = 5.4
	backlight.spot_angle = 42.0
	backlight.spot_angle_attenuation = 1.2
	backlight.shadow_enabled = false
	add_child(backlight)


func _build_abandoned_house_weathering(house: Node3D) -> void:
	# Talang dan pipa ditempel pada fasad rumah kosong sebagai mesh dekoratif.
	_make_visual_box("TalangAirRumahKosong", Vector3(0.0, 2.60, 1.94), Vector3(4.42, 0.075, 0.12), Color("#4d4842"), house, "res://assets/textures/world/corrugated_rust.png")
	for side: float in [-1.0, 1.0]:
		_make_visual_box("PipaTalangRumahKosong_%s" % int(side), Vector3(side * 2.08, 1.3, 1.93), Vector3(0.07, 2.75, 0.075), Color("#4e4a43"), house, "res://assets/textures/world/corrugated_rust.png")
		_make_visual_box("KlemPipaRumahKosong_%s" % int(side), Vector3(side * 2.08, 1.05, 1.88), Vector3(0.14, 0.055, 0.11), Color("#75634f"), house)

	# Rumput liar tumbuh hanya di sudut, tidak menutup pintu atau jalur inspeksi.
	for weed_side: float in [-1.0, 1.0]:
		for leaf_index in range(3):
			var weed := _make_visual_box(
				"RumputLiarRumahKosong_%s_%d" % [int(weed_side), leaf_index],
				Vector3(weed_side * (2.28 + float(leaf_index) * 0.08), 0.18 + float(leaf_index) * 0.035, -1.55 + float(leaf_index) * 0.18),
				Vector3(0.055, 0.36 + float(leaf_index) * 0.06, 0.055),
				Color("#394632" if leaf_index % 2 == 0 else "#4a5139"),
				house
			)
			weed.rotation.z = deg_to_rad(-16.0 if weed_side < 0.0 else 16.0)


func _build_ronda_roof_details() -> void:
	# Rusuk seng mengikuti kemiringan panel atap yang sudah ada, tanpa menambah collider.
	for rib_index in range(4):
		var left_x: float = -1.85 + float(rib_index) * 0.55
		var left_y: float = 2.7 + tan(deg_to_rad(17.0)) * (left_x + 1.05) + 0.09
		var left_rib := _make_visual_box("RusukSengPosKiri_%d" % rib_index, Vector3(left_x, left_y, -2.4), Vector3(0.045, 0.035, 3.55), Color("#55483d"))
		left_rib.rotation.z = deg_to_rad(17.0)
		var right_x: float = 0.2 + float(rib_index) * 0.55
		var right_y: float = 2.7 - tan(deg_to_rad(17.0)) * (right_x - 1.05) + 0.09
		var right_rib := _make_visual_box("RusukSengPosKanan_%d" % rib_index, Vector3(right_x, right_y, -2.4), Vector3(0.045, 0.035, 3.55), Color("#55483d"))
		right_rib.rotation.z = deg_to_rad(-17.0)
	# Balok kasau terlihat dari bawah dan menegaskan rangka kayu pos.
	for rafter_index in range(4):
		var rafter_z: float = -3.3 + float(rafter_index) * 0.58
		var left_rafter := _make_visual_box("KasauPosKiri_%d" % rafter_index, Vector3(-1.05, 2.57, rafter_z), Vector3(2.35, 0.09, 0.1), Color("#584635"))
		left_rafter.rotation.z = deg_to_rad(17.0)
		var right_rafter := _make_visual_box("KasauPosKanan_%d" % rafter_index, Vector3(1.05, 2.57, rafter_z), Vector3(2.35, 0.09, 0.1), Color("#584635"))
		right_rafter.rotation.z = deg_to_rad(-17.0)

	# Sambungan papan lantai panggung hanya garis mesh tipis di atas dek asli.
	for plank_index in range(7):
		var plank_z: float = -3.62 + float(plank_index) * 0.4
		_make_visual_box("SambunganDekPos_%d" % plank_index, Vector3(0.0, 0.367, plank_z), Vector3(3.22, 0.012, 0.018), Color("#3f332a"))


func _build_abandoned_house_damage_details(house: Node3D) -> void:
	# Lumut ditempel pada permukaan, sedangkan collision rumah dan ruang kosongnya tetap seperti semula.
	for stain_side: float in [-1.0, 1.0]:
		_make_visual_box("LumutFasadRumahKosong_%s" % stain_side, Vector3(stain_side * 1.88, 0.54, 1.94), Vector3(0.42, 0.62, 0.025), Color("#4e5548"), house, "res://assets/textures/world/plaster_moss.png")
		_make_visual_box("LumutDindingSampingRumahKosong_%s" % stain_side, Vector3(stain_side * 2.235, 0.52, -0.95), Vector3(0.025, 0.58, 0.92), Color("#465044"), house, "res://assets/textures/world/plaster_moss.png")

	for board_index in range(4):
		var board_y: float = 0.48 + float(board_index) * 0.39
		for nail_side: float in [-1.0, 1.0]:
			_make_visual_box("PakuPapanPintuRumahKosong_%d_%s" % [board_index, nail_side], Vector3(nail_side * 0.43, board_y, 2.02), Vector3(0.035, 0.035, 0.018), Color("#8d765b"), house)

	# Dua bidang gelap kecil memberi kesan genteng terangkat tanpa menutup siluet GhostAtap di bubungan.
	var roof_damage_left := _make_visual_box("GentengBocorKiriRumahKosong", Vector3(-1.32, 3.17, 1.02), Vector3(0.52, 0.025, 0.72), Color("#242629"), house)
	roof_damage_left.rotation.z = deg_to_rad(18.0)
	var roof_damage_right := _make_visual_box("GentengBocorKananRumahKosong", Vector3(1.34, 3.17, -1.1), Vector3(0.48, 0.025, 0.68), Color("#242629"), house)
	roof_damage_right.rotation.z = deg_to_rad(-18.0)


func _build_sukamati_atmosphere_details() -> void:
	# Genangan dan daun kecil memberi pantulan hujan; semuanya berada di atas jalan, tanpa collider.
	var wet_positions: Array[Vector3] = [
		Vector3(-2.55, 0.012, 4.55),
		Vector3(2.7, 0.012, 4.8),
		Vector3(0.9, 0.012, 0.8),
		Vector3(-1.7, 0.012, -4.85)
	]
	var wet_sizes: Array[Vector3] = [
		Vector3(0.92, 0.012, 0.32),
		Vector3(1.1, 0.012, 0.42),
		Vector3(0.72, 0.012, 0.28),
		Vector3(0.8, 0.012, 0.36)
	]
	for wet_index in range(wet_positions.size()):
		var puddle := _make_visual_box("GenanganAspalDesa_%d" % wet_index, wet_positions[wet_index], wet_sizes[wet_index], Color("#41474a"), null, "res://assets/textures/world/asphalt_wet.png")
		puddle.rotation.y = -0.16 + float(wet_index) * 0.13
		var puddle_material := puddle.material_override as StandardMaterial3D
		if puddle_material != null:
			puddle_material.roughness = 0.24
			puddle_material.metallic = 0.1

	# Lampu kampung diletakkan di sudut luar area supaya tidak memotong jalur atau pandangan ke atap.
	_make_visual_box("TiangLampuJalanDesa", Vector3(-5.35, 1.85, -5.25), Vector3(0.12, 3.7, 0.12), Color("#454746"))
	_make_visual_box("LenganLampuJalanDesa", Vector3(-5.08, 3.55, -5.25), Vector3(0.62, 0.075, 0.075), Color("#454746"))
	var lamp_head := _make_visual_box("KapLampuJalanDesa", Vector3(-4.78, 3.42, -5.25), Vector3(0.34, 0.14, 0.24), Color("#e3bb77"))
	var lamp_material := lamp_head.material_override as StandardMaterial3D
	if lamp_material != null:
		lamp_material.emission_enabled = true
		lamp_material.emission = Color("#d99d55")
		lamp_material.emission_energy_multiplier = 0.32
	_make_light(Vector3(-4.78, 3.3, -5.25), 0.48, Color("#d99d55"), 7.2)

	_add_village_banana_plant("PisangSudutDesa", Vector3(5.25, 0.0, 5.05))
	_add_village_banana_plant("PisangSisiJalanDesa", Vector3(-5.35, 0.0, 5.05))
	for leaf_index in range(7):
		var leaf_x: float = -4.7 + float(leaf_index % 4) * 0.42
		var leaf_z: float = 4.15 - float(leaf_index / 4) * 0.62
		var fallen_leaf := _make_visual_box(
			"DaunKeringDesa_%d" % leaf_index,
			Vector3(leaf_x, 0.022, leaf_z),
			Vector3(0.16, 0.018, 0.055),
			Color("#65533b" if leaf_index % 2 == 0 else "#514735")
		)
		fallen_leaf.rotation.y = deg_to_rad(float((leaf_index * 29) % 75) - 37.0)


func _add_village_banana_plant(plant_name: String, plant_position: Vector3) -> void:
	var plant := Node3D.new()
	plant.name = plant_name
	plant.position = plant_position
	add_child(plant)

	var stem := MeshInstance3D.new()
	stem.name = "Batang"
	var stem_mesh := CylinderMesh.new()
	stem_mesh.top_radius = 0.07
	stem_mesh.bottom_radius = 0.12
	stem_mesh.height = 1.05
	stem_mesh.radial_segments = 6
	stem.mesh = stem_mesh
	stem.position.y = 0.52
	stem.material_override = _make_material(Color("#343c2c"))
	plant.add_child(stem)

	var leaf_colors: Array[Color] = [Color("#263d2a"), Color("#30482e"), Color("#3a4a31")]
	for leaf_index in range(6):
		var angle: float = float(leaf_index) * TAU / 6.0
		var leaf := MeshInstance3D.new()
		leaf.name = "Daun_%d" % leaf_index
		var leaf_mesh := BoxMesh.new()
		leaf_mesh.size = Vector3(0.22, 0.055, 1.45)
		leaf.mesh = leaf_mesh
		leaf.position = Vector3(sin(angle) * 0.38, 0.98 + float(leaf_index % 2) * 0.08, cos(angle) * 0.38)
		leaf.rotation = Vector3(-0.3, angle, sin(angle) * 0.18)
		leaf.material_override = _make_material(leaf_colors[leaf_index % leaf_colors.size()])
		plant.add_child(leaf)



