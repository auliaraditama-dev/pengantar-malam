extends "res://scripts/systems/GreyboxLevelBuilder.gd"

func _build_act() -> void:
	_build_village()

func _build_village() -> void:
	_make_box("JalanDesa", Vector3(0, -0.15, 0), Vector3(12, 0.3, 12), Color("#292a2e"))
	_make_box("PanggungPosRonda", Vector3(0, 0.18, -2.4), Vector3(3.4, 0.36, 2.8), Color("#584633"), true, "", "Periksa", null, "res://assets/textures/world/weathered_wood.png")
	_make_box("AtapPosRonda", Vector3(0, 2.45, -2.4), Vector3(4.2, 0.25, 3.4), Color("#382e2b"), false, "", "Periksa", null, "res://assets/textures/world/corrugated_rust.png")
	for x_position in [-1.45, 1.45]:
		for z_position in [-3.45, -1.35]:
			_make_box("TiangPos_%s_%s" % [x_position, z_position], Vector3(x_position, 1.25, z_position), Vector3(0.18, 2.2, 0.18), Color("#554838"))
		_make_visual_box("KakiTiangPos_%s" % x_position, Vector3(x_position, 0.28, -2.4), Vector3(0.3, 0.22, 0.3), Color("#71604b"))
	_make_visual_box("BalokAtapDepanPos", Vector3(0, 2.24, -0.72), Vector3(4.3, 0.16, 0.18), Color("#5c4837"))
	_make_visual_box("BalokAtapBelakangPos", Vector3(0, 2.24, -4.08), Vector3(4.3, 0.16, 0.18), Color("#5c4837"))
	var roof_left := _make_visual_box("AtapMiringKiriPos", Vector3(-1.05, 2.7, -2.4), Vector3(2.3, 0.16, 3.7), Color("#4a3b32"), null, "res://assets/textures/world/corrugated_rust.png")
	roof_left.rotation.z = deg_to_rad(17.0)
	var roof_right := _make_visual_box("AtapMiringKananPos", Vector3(1.05, 2.7, -2.4), Vector3(2.3, 0.16, 3.7), Color("#4a3b32"), null, "res://assets/textures/world/corrugated_rust.png")
	roof_right.rotation.z = deg_to_rad(-17.0)
	_make_visual_box("NokAtapPos", Vector3(0, 3.05, -2.4), Vector3(0.18, 0.18, 3.8), Color("#2f2b2b"), null, "res://assets/textures/world/weathered_wood.png")
	# Papan desa berdiri pada dua tiang; volume interaksinya tidak menambah mesh kedua.
	var road_sign_pos := Vector3(-4.1, 1.76, 2.22)
	_make_box("PapanJalan", road_sign_pos, Vector3(2.35, 1.22, 0.16), Color("#62472f"), false, "", "Periksa")
	for sign_post_x: float in [-5.0, -3.2]:
		_make_box("TiangPapanJalan_%s" % sign_post_x, Vector3(sign_post_x, 1.14, 2.22), Vector3(0.14, 2.28, 0.18), Color("#493a30"), true)
		_make_visual_box("TapakTiangPapanJalan_%s" % sign_post_x, Vector3(sign_post_x, 0.08, 2.22), Vector3(0.3, 0.16, 0.3), Color("#55504a"))
	_make_visual_box("LisPapanJalanAtas", Vector3(-4.1, 2.39, 2.32), Vector3(2.42, 0.08, 0.08), Color("#987b55"))
	var road_sign_interaction := _make_prop("PapanJalanInteract", road_sign_pos, Vector3(1.85, 1.14, 0.18), Color("#5b422e"), "road_sign", "Baca papan desa")
	road_sign_interaction.visible = false
	_make_fixed_label("TulisanPapanJalan", "DESA SUKAMATI\nWILAYAH RAWAN LONGSOR", Vector3(-4.1, 1.82, 2.31), Color("#ecd9af"), 0.0042, 24)
	# Table is now a proper timber table beneath the shelter, with a thin top and four legs.
	_make_box("MejaPosRondaKosong", Vector3(0.0, 0.92, -1.25), Vector3(1.72, 0.14, 0.92), Color("#5b4534"), false, "", "Periksa", null, "res://assets/textures/world/weathered_wood.png")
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
	_make_visual_box("JamDindingPos", Vector3(0, 2.0, -0.68), Vector3(0.62, 0.62, 0.08), Color("#b1a58b"))
	_make_fixed_label("TulisanJamPos", "23:47", Vector3(0, 2.02, -0.62), Color("#29292b"), 0.003, 28)
	_make_visual_box("RakSandalPos", Vector3(2.2, 0.2, 2.4), Vector3(0.72, 0.16, 0.48), Color("#594837"))
	_make_visual_box("SandalKiriPos", Vector3(2.05, 0.12, 2.34), Vector3(0.22, 0.08, 0.42), Color("#24272a"))
	_make_visual_box("SandalKananPos", Vector3(2.34, 0.12, 2.4), Vector3(0.22, 0.08, 0.42), Color("#24272a"))
	_make_light(Vector3(0, 2.6, 1.0), 0.75, Color(0.45, 0.62, 0.78), 12.0)

	_ghost_atap = GHOST_SCENE.instantiate() as CharacterBody3D
	_ghost_atap.name = "GhostAtap"
	_ghost_atap.position = Vector3(4.65, 3.86, -4.55)
	add_child(_ghost_atap)
	_ghost_atap.visible = true
	_ghost_atap.call("_set_visual_layers", 2)
	_ghost_atap.set_physics_process(false)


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



