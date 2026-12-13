extends "res://scripts/systems/GreyboxLevelBuilder.gd"

func _build_act() -> void:
	_build_warehouse()

func _build_warehouse() -> void:
	_make_box("LantaiGudang", Vector3(0, -0.15, 0), Vector3(6, 0.3, 8), Color("#34323a"), true, "", "Periksa", null, "res://assets/textures/world/concrete_worn.png")
	_make_box("DindingKiriBelakang", Vector3(-3.1, 2.25, -3.25), Vector3(0.2, 4.5, 1.7), Color("#393640"), true, "", "Periksa", null, "res://assets/textures/world/corrugated_rust.png")
	_make_box("DindingKiriDepan", Vector3(-3.1, 2.25, 3.25), Vector3(0.2, 4.5, 1.7), Color("#393640"), true, "", "Periksa", null, "res://assets/textures/world/corrugated_rust.png")
	_make_box("DindingKiriBawahJendela", Vector3(-3.1, 0.55, 0), Vector3(0.2, 1.1, 4.8), Color("#393640"), true, "", "Periksa", null, "res://assets/textures/world/corrugated_rust.png")
	_make_box("DindingKiriAtasJendela", Vector3(-3.1, 4.0, 0), Vector3(0.2, 1.0, 4.8), Color("#393640"), true, "", "Periksa", null, "res://assets/textures/world/corrugated_rust.png")
	_make_box("DindingKananBelakang", Vector3(3.1, 2.25, -3.25), Vector3(0.2, 4.5, 1.7), Color("#393640"), true, "", "Periksa", null, "res://assets/textures/world/corrugated_rust.png")
	_make_box("DindingKananDepan", Vector3(3.1, 2.25, 3.25), Vector3(0.2, 4.5, 1.7), Color("#393640"), true, "", "Periksa", null, "res://assets/textures/world/corrugated_rust.png")
	_make_box("DindingKananBawahJendela", Vector3(3.1, 0.55, 0), Vector3(0.2, 1.1, 4.8), Color("#393640"), true, "", "Periksa", null, "res://assets/textures/world/corrugated_rust.png")
	_make_box("DindingKananAtasJendela", Vector3(3.1, 4.0, 0), Vector3(0.2, 1.0, 4.8), Color("#393640"), true, "", "Periksa", null, "res://assets/textures/world/corrugated_rust.png")

	if prolog_mode:
		# Tutup dinding belakang rapat; jalan keluar-masuk utama menghadap teras motor di +Z
		_make_box("DindingBelakangPenuh", Vector3(0.0, 2.25, -4.1), Vector3(6.2, 4.5, 0.2), Color("#302d36"), true, "", "Periksa", null, "res://assets/textures/world/corrugated_rust.png")
	else:
		_make_box("DindingBelakangKiri", Vector3(-2.15, 2.25, -4.1), Vector3(1.9, 4.5, 0.2), Color("#302d36"), true, "", "Periksa", null, "res://assets/textures/world/plaster_moss.png")
		_make_box("DindingBelakangKanan", Vector3(2.15, 2.25, -4.1), Vector3(1.9, 4.5, 0.2), Color("#302d36"), true, "", "Periksa", null, "res://assets/textures/world/plaster_moss.png")

	_make_box("DindingDepanKiri", Vector3(-2.0, 2.25, 4.1), Vector3(2.2, 4.5, 0.2), Color("#302d36"), true, "", "Periksa", null, "res://assets/textures/world/corrugated_rust.png")
	_make_box("DindingDepanKanan", Vector3(2.0, 2.25, 4.1), Vector3(2.2, 4.5, 0.2), Color("#302d36"), true, "", "Periksa", null, "res://assets/textures/world/corrugated_rust.png")
	_make_box("AmbangAtasPintuGudang", Vector3(0.0, 3.85, 4.1), Vector3(1.8, 1.3, 0.2), Color("#302d36"), true, "", "Periksa", null, "res://assets/textures/world/corrugated_rust.png")

	for side in [-1.0, 1.0]:
		var glass := MeshInstance3D.new()
		glass.name = "KacaBuram_%s" % ("Kiri" if side < 0.0 else "Kanan")
		var glass_mesh := BoxMesh.new()
		glass_mesh.size = Vector3(0.035, 2.1, 2.3)
		glass.mesh = glass_mesh
		glass.position = Vector3(side * 3.0, 2.3, 0.0)
		var glass_material := StandardMaterial3D.new()
		glass_material.albedo_color = Color("#182027")
		glass_material.roughness = 0.8
		glass.material_override = glass_material
		add_child(glass)
		for window_end: float in [-1.0, 1.0]:
			_make_box("DindingSampingJendelaGudang_%s_%s" % [int(side), int(window_end)], Vector3(side * 3.1, 2.3, window_end * 1.825), Vector3(0.2, 2.4, 1.15), Color("#393640"), true, "", "Periksa", null, "res://assets/textures/world/corrugated_rust.png")
		_make_visual_box("DaunJendelaGudang_%s" % ("Kiri" if side < 0.0 else "Kanan"), Vector3(side * 3.23, 2.3, 0.0), Vector3(0.07, 2.4, 2.5), Color("#474b50"), null, "res://assets/textures/world/corrugated_rust.png")
		for louver_index in range(7):
			var louver_y := 1.25 + float(louver_index) * 0.35
			_make_visual_box("BilahanJendelaGudang_%s_%d" % [int(side), louver_index], Vector3(side * 3.275, louver_y, 0.0), Vector3(0.035, 0.065, 2.42), Color("#68645b"))
		for window_frame_z: float in [-1.27, 1.27]:
			_make_visual_box("LisJendelaGudang_%s_%s" % [int(side), window_frame_z], Vector3(side * 3.29, 2.3, window_frame_z), Vector3(0.07, 2.42, 0.07), Color("#806d54"))
		_make_visual_box("KaitJendelaGudang_%s" % int(side), Vector3(side * 3.30, 2.3, 1.08), Vector3(0.06, 0.22, 0.09), Color("#c19a58"))

	_make_box("PlafonGudang", Vector3(0, 4.58, 0), Vector3(6.4, 0.16, 8.4), Color("#29282d"), false, "", "Periksa", null, "res://assets/textures/world/corrugated_rust.png")
	_build_warehouse_storage()
	_build_warehouse_shell_details()
	_build_warehouse_logistics_props()

	var admin_glass := MeshInstance3D.new()
	admin_glass.name = "KacaRuangAdmin"
	var admin_glass_mesh := BoxMesh.new()
	admin_glass_mesh.size = Vector3(0.05, 2.8, 2.5)
	admin_glass.mesh = admin_glass_mesh
	admin_glass.position = Vector3(1.45, 1.65, 2.45)
	var admin_glass_material := StandardMaterial3D.new()
	admin_glass_material.albedo_color = Color(0.62, 0.66, 0.68, 0.3)
	admin_glass_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	admin_glass.material_override = admin_glass_material
	add_child(admin_glass)
	_build_reception_glass_frame()

	_build_reception_desk()
	var neon := _make_visual_box("Neon", Vector3(0, 4.35, -0.5), Vector3(1.7, 0.08, 0.25), Color("#c4c2b4"))
	_set_warehouse_emission(neon, Color("#bdc9c5"), 0.55)
	_make_light(Vector3(0, 3.6, 0), 1.15, Color(0.66, 0.78, 0.82), 9.0)
	_build_warehouse_lighting()

	var prompt_paket := "Ambil paket" if prolog_mode else "Scan paket"
	var package_positions: Array[Vector3] = [
		Vector3(2.46, 0.70, -2.35),
		Vector3(2.46, 0.70, -1.15),
		Vector3(2.46, 0.70, -0.10)
	]
	for index in range(3):
		var color := Color("#8f2424") if index == 2 else Color("#9c7a54")
		var parcel := _make_prop("PaketCOD_%d" % (index + 1), package_positions[index], Vector3(0.48, 0.9, 0.48), color, "paket_%d" % (index + 1), prompt_paket)
		# Detail visual ditempel sebagai child agar collision dan interaksi paket tetap utuh.
		_make_visual_box("PitaAtasPaket_%d" % index, Vector3(0, 0.455, 0), Vector3(0.075, 0.018, 0.49), Color("#c3aa79"), parcel)
		_make_visual_box("PitaDepanPaket_%d" % index, Vector3(0, 0.0, 0.248), Vector3(0.075, 0.84, 0.016), Color("#c3aa79"), parcel)
		_make_visual_box("LabelPaket_%d" % index, Vector3(0.095, 0.14, 0.257), Vector3(0.19, 0.28, 0.012), Color("#d4c6a5"), parcel)
		_make_visual_box("KodePaket_%d" % index, Vector3(0.095, 0.14, 0.266), Vector3(0.105, 0.105, 0.008), Color("#292a2b"), parcel)
		var parcel_label := Label3D.new()
		parcel_label.name = "AlamatPaket_%d" % index
		parcel_label.text = "BU RATNA" if index < 2 else "RUMAH TUA"
		parcel_label.position = Vector3(0.0, -0.18, 0.267)
		parcel_label.font_size = 13
		parcel_label.pixel_size = 0.0028
		parcel_label.modulate = Color("#efe2c4")
		parcel_label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		parcel.add_child(parcel_label)

	if not prolog_mode:
		_make_prop("PintuKeluarGudang", Vector3(0, 1.0, -3.8), Vector3(1.05, 2.0, 0.22), Color("#4a3c36"), "exit_warehouse", "Keluar gudang")

	ghost = GHOST_SCENE.instantiate() as CharacterBody3D
	ghost.name = "GhostLorong"
	ghost.position = Vector3(0.0, 0.0, -2.1)
	add_child(ghost)
	ghost.visible = false

	# Trigger jumpscare ditaruh di jalur pulang menuju pintu depan (+Z = 2.0)
	var z_scare := 2.0 if prolog_mode else -2.8
	warehouse_scare_zone = _make_zone("TriggerJumpscare1", Vector3(0, 1, z_scare), Vector3(2.6, 2.5, 0.7), Callable(level_owner, "_on_warehouse_scare"))
	warehouse_scare_zone.monitoring = false
	_make_box("PapanNamaGudang", Vector3(0, 3.25, 3.61), Vector3(2.55, 0.5, 0.09), Color("#17191e"), false)
	for bracket_x: float in [-0.72, 0.72]:
		_make_visual_box("BraketPapanNamaGudang_%s" % bracket_x, Vector3(bracket_x, 3.25, 3.82), Vector3(0.12, 0.12, 0.38), Color("#786344"))
	_make_fixed_label("TulisanPapanGudang", "GUDANG EKSPEDISI", Vector3(0, 3.25, 3.67), Color("#d8d2c5"), 0.005, 28)
	_make_box("PapanNamaRuangResepsionis", Vector3(2.1, 2.45, 3.93), Vector3(1.8, 0.4, 0.09), Color("#17191e"), false)
	for plaque_x: float in [1.42, 2.78]:
		_make_visual_box("BraketPapanResepsionis_%s" % plaque_x, Vector3(plaque_x, 2.45, 3.97), Vector3(0.08, 0.3, 0.08), Color("#786344"))
	var reception_sign := _make_fixed_label("TulisanPapanResepsionis", "RESEPSIONIS", Vector3(2.1, 2.45, 3.87), Color("#dfcfaa"), 0.0045, 28)
	reception_sign.rotation.y = PI
	if prolog_mode:
		_build_warehouse_door_lock()

	# Detail gudang: rangka baja, zona bongkar muat dan perlengkapan keselamatan.
	for beam_z in [-3.2, -1.1, 1.1, 3.2]:
		_make_visual_box("BalokAtapGudang_%s" % beam_z, Vector3(0, 4.38, beam_z), Vector3(6.0, 0.12, 0.16), Color("#54545a"))
	for beam_x in [-2.8, 2.8]:
		_make_visual_box("RangkaSampingGudang_%s" % beam_x, Vector3(beam_x, 4.25, 0), Vector3(0.12, 0.14, 8.0), Color("#4d4b52"))
	for bay_index in range(3):
		_make_visual_box("GarisZonaPaket_%d" % bay_index, Vector3(-1.7 + float(bay_index) * 1.7, 0.025, -3.72), Vector3(1.25, 0.025, 0.07), Color("#d1a54e"))
	_make_visual_box("PapanKeselamatan", Vector3(-2.95, 2.8, 2.95), Vector3(0.06, 0.8, 1.05), Color("#8b3d32"))
	var safety_sign := _make_fixed_label("TulisanPapanKeselamatan", "APD WAJIB", Vector3(-2.86, 3.0, 2.95), Color("#f1d8ad"), 0.004, 20)
	safety_sign.rotation.y = PI * 0.5
	_make_visual_box("APAR", Vector3(-2.78, 0.85, 2.55), Vector3(0.28, 0.72, 0.2), Color("#8c302b"))
	_make_visual_box("TiangAPAR", Vector3(-2.78, 1.28, 2.55), Vector3(0.12, 0.16, 0.12), Color("#b7afa2"))
	_make_visual_box("JamDindingGudang", Vector3(0, 3.45, -4.0), Vector3(0.7, 0.7, 0.08), Color("#b8ae93"))
	_make_fixed_label("TulisanJamGudang", "23:47", Vector3(0, 3.46, -3.94), Color("#25272a"), 0.003, 28)


func _build_warehouse_shell_details() -> void:
	# Lapisan dekoratif berada di sisi dalam dinding; tidak menambah collider.
	for side: float in [-1.0, 1.0]:
		_make_visual_box("PondasiBetonGudang_%s" % side, Vector3(side * 2.99, 0.44, 0.0), Vector3(0.035, 0.82, 7.8), Color("#514e4d"), null, "res://assets/textures/world/concrete_worn.png")
		for seam_index in range(6):
			var seam_z: float = -3.65 + float(seam_index) * 1.46
			_make_visual_box("SambunganSengSamping_%s_%d" % [side, seam_index], Vector3(side * 2.99, 2.45, seam_z), Vector3(0.035, 3.55, 0.045), Color("#575450"))
			for rivet_y: float in [1.0, 3.8]:
				_make_visual_box("PakuSengSamping_%s_%d_%s" % [side, seam_index, rivet_y], Vector3(side * 2.975, rivet_y, seam_z), Vector3(0.028, 0.035, 0.035), Color("#95856e"))
		for stain_index in range(3):
			var stain_z: float = -2.2 + float(stain_index) * 2.2
			_make_visual_box("NodaBetonGudang_%s_%d" % [side, stain_index], Vector3(side * 2.976, 1.1, stain_z), Vector3(0.018, 0.34, 0.42), Color("#39393a"), null, "res://assets/textures/world/concrete_worn.png")

	for segment_x: float in [-2.0, 2.0]:
		_make_visual_box("PondasiBetonDepan_%s" % segment_x, Vector3(segment_x, 0.44, 3.99), Vector3(2.0, 0.82, 0.035), Color("#514e4d"), null, "res://assets/textures/world/concrete_worn.png")
	if prolog_mode:
		_make_visual_box("PondasiBetonBelakang", Vector3(0.0, 0.44, -3.99), Vector3(6.0, 0.82, 0.035), Color("#514e4d"), null, "res://assets/textures/world/concrete_worn.png")
	else:
		for segment_x: float in [-2.15, 2.15]:
			_make_visual_box("PondasiBetonBelakang_%s" % segment_x, Vector3(segment_x, 0.44, -3.99), Vector3(1.82, 0.82, 0.035), Color("#514e4d"), null, "res://assets/textures/world/concrete_worn.png")

	# Rusuk seng tipis di bawah plafon memberi tekstur atap tanpa mengubah ruang kepala.
	for rib_index in range(13):
		var rib_x: float = -2.76 + float(rib_index) * 0.46
		_make_visual_box("RusukSengAtapGudang_%02d" % rib_index, Vector3(rib_x, 4.475, 0.0), Vector3(0.035, 0.035, 8.12), Color("#47464a"))

	# Noda lembap dan genangan kecil hanya berupa decal mesh di atas lantai.
	var wet_positions: Array[Vector3] = [
		Vector3(-0.98, 0.008, -2.55),
		Vector3(0.82, 0.008, -0.85),
		Vector3(-0.42, 0.008, 1.15),
		Vector3(1.1, 0.008, 2.72)
	]
	var wet_sizes: Array[Vector3] = [
		Vector3(0.72, 0.012, 0.32),
		Vector3(0.86, 0.012, 0.24),
		Vector3(0.55, 0.012, 0.3),
		Vector3(0.48, 0.012, 0.64)
	]
	for patch_index in range(wet_positions.size()):
		var patch := _make_visual_box("GenanganLantaiGudang_%d" % patch_index, wet_positions[patch_index], wet_sizes[patch_index], Color("#56534e"), null, "res://assets/textures/world/asphalt_wet.png")
		patch.rotation.y = -0.18 + float(patch_index) * 0.21
		var patch_material := patch.material_override as StandardMaterial3D
		if patch_material != null:
			patch_material.roughness = 0.28
			patch_material.metallic = 0.12

	_make_visual_box("GarisAmbangPintuGudang", Vector3(0.0, 0.018, 3.62), Vector3(1.72, 0.018, 0.075), Color("#aa823e"))
	_make_visual_box("KisiDrainaseGudang", Vector3(-0.95, 0.018, 3.15), Vector3(0.42, 0.018, 0.27), Color("#34383a"))
	for grate_index in range(5):
		_make_visual_box("BatangKisiDrainase_%d" % grate_index, Vector3(-1.12 + float(grate_index) * 0.085, 0.032, 3.15), Vector3(0.025, 0.012, 0.24), Color("#77766f"))


func _build_warehouse_logistics_props() -> void:
	# Palet dan troli hanya visual; jalur tengah serta raycast interaksi tetap bebas.
	var pallet := Node3D.new()
	pallet.name = "PaletKayuDekoratif"
	pallet.position = Vector3(-1.58, 0.0, -3.16)
	add_child(pallet)
	for runner_index in range(3):
		var runner_x: float = -0.34 + float(runner_index) * 0.34
		_make_visual_box("BalokBawahPalet_%d" % runner_index, Vector3(runner_x, 0.065, 0.0), Vector3(0.12, 0.1, 0.78), Color("#493a2e"), pallet, "res://assets/textures/world/weathered_wood.png")
	for board_index in range(5):
		var board_z: float = -0.34 + float(board_index) * 0.17
		_make_visual_box("PapanPalet_%d" % board_index, Vector3(0.0, 0.145, board_z), Vector3(1.0, 0.055, 0.12), Color("#76563b"), pallet, "res://assets/textures/world/weathered_wood.png")
	_make_warehouse_carton("KardusPaletCadangan", Vector3(-1.58, 0.49, -3.16), Vector3(0.58, 0.58, 0.52), Color("#806448"), "SORTIR 07")

	var trolley := Node3D.new()
	trolley.name = "TroliBesiDekoratif"
	trolley.position = Vector3(-1.62, 0.0, -1.3)
	add_child(trolley)
	var trolley_metal := Color("#444a4c")
	_make_visual_box("AlasTroli", Vector3(0.0, 0.21, 0.04), Vector3(0.42, 0.07, 0.56), trolley_metal, trolley)
	_make_visual_box("BibirAlasTroli", Vector3(0.0, 0.34, 0.32), Vector3(0.42, 0.22, 0.06), Color("#55595a"), trolley)
	for handle_side: float in [-1.0, 1.0]:
		_make_visual_box("RangkaTroli_%s" % handle_side, Vector3(handle_side * 0.18, 0.68, -0.22), Vector3(0.045, 1.0, 0.05), trolley_metal, trolley)
		var wheel := MeshInstance3D.new()
		wheel.name = "RodaTroli_%s" % handle_side
		var wheel_mesh := CylinderMesh.new()
		wheel_mesh.top_radius = 0.12
		wheel_mesh.bottom_radius = 0.12
		wheel_mesh.height = 0.065
		wheel_mesh.radial_segments = 8
		wheel.mesh = wheel_mesh
		wheel.position = Vector3(handle_side * 0.24, 0.14, -0.2)
		wheel.rotation.z = PI * 0.5
		wheel.material_override = _make_material(Color("#242729"))
		trolley.add_child(wheel)
	_make_visual_box("PeganganTroli", Vector3(0.0, 1.17, -0.22), Vector3(0.42, 0.05, 0.055), Color("#6b5b47"), trolley)
	_make_visual_box("KardusDiTroli", Vector3(0.0, 0.57, 0.0), Vector3(0.34, 0.42, 0.42), Color("#886747"), trolley)
	_make_visual_box("PitaKardusTroli", Vector3(0.0, 0.79, 0.0), Vector3(0.055, 0.014, 0.43), Color("#c6a873"), trolley)


func _build_reception_glass_frame() -> void:
	var frame_color := Color("#45494a")
	for frame_y: float in [0.24, 3.06]:
		_make_visual_box("RangkaKacaResepsionisHorizontal_%s" % frame_y, Vector3(1.43, frame_y, 2.45), Vector3(0.1, 0.07, 2.66), frame_color)
	for frame_z: float in [1.13, 2.45, 3.77]:
		_make_visual_box("RangkaKacaResepsionisVertikal_%s" % frame_z, Vector3(1.43, 1.65, frame_z), Vector3(0.1, 2.82, 0.065), frame_color)
	var frosted_panel := _make_visual_box("PanelKacaBuramResepsionis", Vector3(1.418, 0.64, 2.45), Vector3(0.018, 0.68, 2.48), Color(0.45, 0.5, 0.51, 0.56))
	var frosted_material := frosted_panel.material_override as StandardMaterial3D
	if frosted_material != null:
		frosted_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		frosted_material.roughness = 0.7


func _build_warehouse_lighting() -> void:
	_add_neon_fixture("NeonRakGudang", Vector3(-1.2, 4.39, -2.35), Color("#c4d0ce"))
	_add_neon_fixture("NeonAreaSortir", Vector3(1.1, 4.39, 1.35), Color("#c3ceca"))
	_make_light(Vector3(-1.2, 3.72, -2.35), 0.52, Color(0.62, 0.72, 0.76), 5.4)
	_make_light(Vector3(1.1, 3.72, 1.35), 0.46, Color(0.62, 0.7, 0.74), 5.0)
	_make_light(Vector3(2.35, 1.95, 2.5), 0.35, Color(1.0, 0.69, 0.43), 3.2)


func _add_neon_fixture(fixture_name: String, pos: Vector3, glow_color: Color) -> void:
	_make_visual_box("Rumah%s" % fixture_name, pos, Vector3(0.2, 0.07, 1.42), Color("#353a3d"))
	var diffuser := _make_visual_box(fixture_name, pos + Vector3(0.0, -0.045, 0.0), Vector3(0.13, 0.025, 1.2), glow_color)
	_set_warehouse_emission(diffuser, glow_color, 0.42)
	for cap_side: float in [-1.0, 1.0]:
		_make_visual_box("Tutup%s_%s" % [fixture_name, cap_side], pos + Vector3(0.0, -0.045, cap_side * 0.64), Vector3(0.17, 0.04, 0.09), Color("#88847a"))


func _set_warehouse_emission(visual: MeshInstance3D, glow_color: Color, energy: float) -> void:
	var material := visual.material_override as StandardMaterial3D
	if material == null:
		return
	material.emission_enabled = true
	material.emission = glow_color
	material.emission_energy_multiplier = energy


func _build_warehouse_storage() -> void:
	for side: float in [-1.0, 1.0]:
		var rack_name := "RakPaketKiri" if side < 0.0 else "RakCODKanan"
		var metal_color := Color("#3e4549")
		var shelf_z_center := -0.68
		var shelf_length := 4.5
		var frame_back_z := -2.88
		var frame_front_z := 1.52
		if side > 0.0:
			shelf_z_center = -1.25
			shelf_length = 3.7
			frame_back_z = -2.95
			frame_front_z = 0.45
		for frame_z: float in [frame_back_z, frame_front_z]:
			for frame_offset_x: float in [-0.36, 0.36]:
				_make_box("%s_Tiang_%s_%s" % [rack_name, frame_z, frame_offset_x], Vector3(side * 2.46 + frame_offset_x, 1.52, frame_z), Vector3(0.09, 3.0, 0.09), metal_color, true)
		for shelf_index in range(3):
			var shelf_y := 0.23 + float(shelf_index) * 1.02
			_make_box("%s_Papan_%d" % [rack_name, shelf_index + 1], Vector3(side * 2.46, shelf_y, shelf_z_center), Vector3(0.82, 0.12, shelf_length), metal_color, true, "", "Periksa", null, "res://assets/textures/world/corrugated_rust.png")
			for rail_offset_x: float in [-0.35, 0.35]:
				_make_visual_box("%s_Penyangga_%d_%s" % [rack_name, shelf_index + 1, rail_offset_x], Vector3(side * 2.46 + rail_offset_x, shelf_y - 0.12, shelf_z_center), Vector3(0.08, 0.12, shelf_length - 0.15), metal_color)
			# Bibir rak menghadap lorong; mesh dekoratif agar dimensi collider rak tetap sama.
			var inward_x: float = side * 2.46 - side * 0.39
			_make_visual_box("%s_BibirBesi_%d" % [rack_name, shelf_index + 1], Vector3(inward_x, shelf_y + 0.015, shelf_z_center), Vector3(0.045, 0.055, shelf_length - 0.12), Color("#626263"))
			for brace_z: float in [frame_back_z + 0.12, frame_front_z - 0.12]:
				_make_visual_box("%s_SikuRak_%d_%s" % [rack_name, shelf_index + 1, brace_z], Vector3(side * 2.46, shelf_y - 0.19, brace_z), Vector3(0.68, 0.035, 0.045), Color("#55585a"))

	# Kardus sortir mengisi rak kiri; rak kanan menjadi lokasi paket COD yang bisa diambil.
	_make_warehouse_carton("KardusSortirKiri_01", Vector3(-2.46, 0.56, -2.08), Vector3(0.48, 0.52, 0.52), Color("#92704d"), "REG 01")
	_make_warehouse_carton("KardusSortirKiri_02", Vector3(-2.46, 0.56, -0.68), Vector3(0.48, 0.52, 0.52), Color("#836344"), "REG 02")
	_make_warehouse_carton("KardusSortirKiri_03", Vector3(-2.46, 1.58, 0.62), Vector3(0.45, 0.48, 0.5), Color("#9c7950"), "RETUR")
	_make_warehouse_carton("KardusCODAtas_01", Vector3(2.46, 1.60, -2.35), Vector3(0.48, 0.54, 0.54), Color("#9b754d"), "COD 04")
	_make_warehouse_carton("KardusCODAtas_02", Vector3(2.46, 1.60, -1.15), Vector3(0.48, 0.54, 0.54), Color("#886544"), "COD 05")
	_make_warehouse_carton("KardusCODAtas_03", Vector3(2.46, 2.62, -0.10), Vector3(0.48, 0.54, 0.54), Color("#9d764d"), "COD 06")
	_make_visual_box("LabelRakKanan", Vector3(2.46, 3.02, 0.34), Vector3(0.58, 0.24, 0.045), Color("#a64b35"))
	_make_fixed_label("TulisanRakPaketCOD", "PAKET COD", Vector3(2.46, 3.04, 0.368), Color("#f0d5a5"), 0.0032, 20)


func _make_warehouse_carton(object_name: String, pos: Vector3, size: Vector3, color: Color, code: String) -> void:
	var carton := Node3D.new()
	carton.name = object_name
	carton.position = pos
	add_child(carton)
	_make_visual_box("Karton", Vector3.ZERO, size, color, carton)
	_make_visual_box("PitaAtas", Vector3(0.0, size.y * 0.5 + 0.012, 0.0), Vector3(0.07, 0.018, size.z + 0.015), Color("#c6a873"), carton)
	_make_visual_box("PitaDepan", Vector3(0.0, 0.0, size.z * 0.5 + 0.012), Vector3(0.07, size.y * 0.92, 0.018), Color("#c6a873"), carton)
	var label := Label3D.new()
	label.name = "LabelKode"
	label.text = code
	label.position = Vector3(0.0, 0.0, size.z * 0.5 + 0.025)
	label.font_size = 12
	label.pixel_size = 0.004
	label.modulate = Color("#292623")
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	carton.add_child(label)


func _build_reception_desk() -> void:
	_make_box("LemariMejaResepsionis", Vector3(2.25, 0.46, 2.45), Vector3(0.96, 0.82, 1.52), Color("#51443d"), true, "", "Periksa", null, "res://assets/textures/world/weathered_wood.png")
	_make_box("TopMejaResepsionis", Vector3(2.25, 0.91, 2.45), Vector3(1.16, 0.12, 1.78), Color("#7a5c41"), true)
	_make_visual_box("PapanNamaResepsionis", Vector3(2.25, 0.81, 3.25), Vector3(0.62, 0.13, 0.045), Color("#24272a"))
	_make_fixed_label("TulisanPapanMejaResepsionis", "RESEPSIONIS", Vector3(2.25, 0.82, 3.28), Color("#e7d3a9"), 0.003, 18)
	for drawer_index in range(3):
		var drawer_y := 0.28 + float(drawer_index) * 0.19
		_make_visual_box("LaciResepsionis_%d" % drawer_index, Vector3(2.25, drawer_y, 3.23), Vector3(0.72, 0.14, 0.025), Color("#68503e"))
		_make_visual_box("GagangLaciResepsionis_%d" % drawer_index, Vector3(2.25, drawer_y, 3.25), Vector3(0.12, 0.025, 0.025), Color("#b39a72"))
	_make_visual_box("KakiMonitorResepsionis", Vector3(2.0, 1.08, 2.12), Vector3(0.11, 0.18, 0.12), Color("#303438"))
	_make_visual_box("MonitorResepsionis", Vector3(2.0, 1.32, 2.12), Vector3(0.5, 0.3, 0.055), Color("#262b30"))
	_make_visual_box("LayarMonitorResepsionis", Vector3(2.0, 1.32, 2.154), Vector3(0.42, 0.22, 0.012), Color("#4b6b68"))
	_make_visual_box("IndikatorMonitorResepsionis", Vector3(2.17, 1.39, 2.164), Vector3(0.035, 0.025, 0.012), Color("#a7bd83"))
	_make_visual_box("KeyboardResepsionis", Vector3(2.0, 1.0, 2.62), Vector3(0.44, 0.035, 0.18), Color("#353a3c"))
	_make_visual_box("BukuPenerimaanResepsionis", Vector3(2.55, 1.0, 2.61), Vector3(0.34, 0.035, 0.42), Color("#8e7450"))
	_make_visual_box("KertasBukuResepsionis", Vector3(2.55, 1.022, 2.61), Vector3(0.28, 0.012, 0.35), Color("#d2c8ae"))
	_make_visual_box("PulpenResepsionis", Vector3(2.58, 1.045, 2.54), Vector3(0.025, 0.02, 0.26), Color("#303a4b"))
	_make_visual_box("LampuMejaResepsionis", Vector3(2.67, 1.04, 3.02), Vector3(0.23, 0.07, 0.23), Color("#c59a5f"))
	_make_visual_box("TiangLampuResepsionis", Vector3(2.67, 1.16, 3.02), Vector3(0.045, 0.2, 0.045), Color("#8f795b"))
	var lamp_shade := _make_visual_box("KapLampuResepsionis", Vector3(2.67, 1.28, 3.02), Vector3(0.2, 0.1, 0.18), Color("#e6bd79"))
	var shade_material := lamp_shade.material_override as StandardMaterial3D
	if shade_material != null:
		shade_material.emission_enabled = true
		shade_material.emission = Color("#bd8e52")
		shade_material.emission_energy_multiplier = 0.35


func _build_warehouse_door_lock() -> void:
	warehouse_door_left = _make_box("DaunPintuGudangKiri", Vector3(-1.34, 1.56, 4.22), Vector3(0.88, 3.0, 0.13), Color("#41464a"), true, "", "Periksa", null, "res://assets/textures/world/corrugated_rust.png")
	warehouse_door_right = _make_box("DaunPintuGudangKanan", Vector3(1.34, 1.56, 4.22), Vector3(0.88, 3.0, 0.13), Color("#41464a"), true, "", "Periksa", null, "res://assets/textures/world/corrugated_rust.png")
	for door: StaticBody3D in [warehouse_door_left, warehouse_door_right]:
		door.collision_layer = 0
		door.collision_mask = 0
		# Rusuk horizontal membuat daun pintu terbaca sebagai panel rolling seng.
		for slat_index in range(14):
			var slat_y: float = -1.32 + float(slat_index) * 0.203
			var slat_color: Color = Color("#565b5d") if slat_index % 2 == 0 else Color("#494e51")
			_make_visual_box("PanelSengHorizontal_%02d" % slat_index, Vector3(0.0, slat_y, 0.083), Vector3(0.84, 0.035, 0.024), slat_color, door)
		for rib_index in range(5):
			var rib_x := -0.34 + float(rib_index) * 0.17
			_make_visual_box("LisPintu_%d" % rib_index, Vector3(rib_x, 0.0, 0.075), Vector3(0.035, 2.84, 0.018), Color("#5c6263"), door)
		_make_visual_box("LisBawahPintu", Vector3(0.0, -1.4, 0.08), Vector3(0.82, 0.07, 0.025), Color("#a17443"), door)
	_make_visual_box("RumahRollerPintuGudang", Vector3(0.0, 3.18, 4.26), Vector3(2.5, 0.24, 0.28), Color("#424648"))
	_make_visual_box("AksenRumahRollerPintu", Vector3(0.0, 3.07, 4.275), Vector3(2.36, 0.035, 0.3), Color("#786b52"))
	warehouse_lock_prop = _make_prop("KaitGembokPintuGudang", Vector3(2.0, 1.3, 4.21), Vector3(0.24, 0.52, 0.12), Color("#353a3d"), "lock_warehouse", "Gembok pintu gudang")
	# Keep the visual button compact, but let the ray hit a forgiving area clear of the wall face.
	warehouse_lock_prop.collision_layer = 2
	warehouse_lock_prop.collision_mask = 0
	var lock_hitbox := CollisionShape3D.new()
	lock_hitbox.name = "HitboxInteraksiGembok"
	var lock_hitbox_shape := BoxShape3D.new()
	lock_hitbox_shape.size = Vector3(0.82, 1.0, 0.38)
	lock_hitbox.shape = lock_hitbox_shape
	lock_hitbox.position = Vector3(0.0, 0.0, 0.19)
	warehouse_lock_prop.add_child(lock_hitbox)
	_make_visual_box("PelatKaitGembok", Vector3(0.0, 0.0, 0.078), Vector3(0.21, 0.44, 0.018), Color("#b18b50"), warehouse_lock_prop)
	_make_visual_box("TombolKaitGembok", Vector3(0.0, 0.0, 0.09), Vector3(0.09, 0.09, 0.025), Color("#d2b477"), warehouse_lock_prop)
	warehouse_lock_visual = Node3D.new()
	warehouse_lock_visual.name = "GembokTerkunciVisual"
	warehouse_lock_visual.position = Vector3(0.0, 1.42, 4.30)
	warehouse_lock_visual.visible = false
	add_child(warehouse_lock_visual)
	_make_visual_box("BadanGembok", Vector3(0.0, 0.0, 0.0), Vector3(0.36, 0.3, 0.09), Color("#c79b4f"), warehouse_lock_visual)
	for shackle_side: float in [-0.105, 0.105]:
		_make_visual_box("BelengguGembokSisi_%s" % shackle_side, Vector3(shackle_side, 0.22, 0.0), Vector3(0.045, 0.2, 0.05), Color("#c4c9c9"), warehouse_lock_visual)
	_make_visual_box("BelengguGembokAtas", Vector3(0.0, 0.32, 0.0), Vector3(0.25, 0.045, 0.05), Color("#c4c9c9"), warehouse_lock_visual)



