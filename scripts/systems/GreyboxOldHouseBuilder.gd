extends "res://scripts/systems/GreyboxLevelBuilder.gd"

func _build_act() -> void:
	_build_old_house()

func _build_old_house() -> void:
	# The front yard, room shell and porch share a continuous floor so the house reads as one building.
	_make_box("LantaiRuangTamu", Vector3(0, -0.15, 0.25), Vector3(14.0, 0.3, 10.0), Color("#39343a"), true, "", "Periksa", null, "res://assets/textures/world/stone_pavers.png")
	# The kitchen extension floor spans the full closed building footprint and overlaps the main floor slightly to avoid a seam.
	_make_box("LantaiLorongDapur", Vector3(0, -0.15, -7.7), Vector3(14.0, 0.3, 6.05), Color("#302d32"), true, "", "Periksa", null, "res://assets/textures/world/concrete_worn.png")
	_make_box("TerasDepanRumah", Vector3(0, -0.117, 6.3), Vector3(12.0, 0.24, 2.35), Color("#494147"), true, "", "Periksa", null, "res://assets/textures/world/stone_pavers.png")
	var old_roof_block := _make_box("AtapPlafonRumahTua", Vector3(0.0, 3.6, -2.4), Vector3(14.4, 0.35, 17.6), Color("#282629"), false, "", "Periksa", null, "res://assets/textures/world/weathered_wood.png")
	old_roof_block.visible = false

	# Complete front facade: two solid wall wings and a framed, usable entrance instead of black voids.
	_make_box("DindingDepanKiriRumahTua", Vector3(-4.85, 1.5, 5.08), Vector3(4.3, 3.0, 0.22), Color("#453d3b"), true, "", "Periksa", null, "res://assets/textures/world/plaster_moss.png")
	_make_box("DindingDepanKananRumahTua", Vector3(4.85, 1.5, 5.08), Vector3(4.3, 3.0, 0.22), Color("#413938"), true, "", "Periksa", null, "res://assets/textures/world/plaster_moss.png")
	_make_box("AmbangAtasPintuRumahTua", Vector3(0.0, 2.78, 5.08), Vector3(5.4, 0.42, 0.24), Color("#3a302e"), true, "", "Periksa", null, "res://assets/textures/world/weathered_wood.png")
	_make_box("DindingSisiPintuKiriRumahTua", Vector3(-1.78, 1.5, 5.08), Vector3(1.84, 3.0, 0.22), Color("#453d3b"), true, "", "Periksa", null, "res://assets/textures/world/plaster_moss.png")
	_make_box("DindingSisiPintuKananRumahTua", Vector3(1.78, 1.5, 5.08), Vector3(1.84, 3.0, 0.22), Color("#413938"), true, "", "Periksa", null, "res://assets/textures/world/plaster_moss.png")
	_make_box("DindingKiri", Vector3(-7.1, 1.5, 0.25), Vector3(0.2, 3.0, 10.0), Color("#453d3b"), true, "", "Periksa", null, "res://assets/textures/world/plaster_moss.png")
	_make_box("DindingKanan", Vector3(7.1, 1.5, 0.25), Vector3(0.2, 3.0, 10.0), Color("#413938"), true, "", "Periksa", null, "res://assets/textures/world/plaster_moss.png")
	_make_box("DindingBelakangKiri", Vector3(-4.65, 1.5, -4.7), Vector3(4.9, 3.0, 0.2), Color("#423b3a"), true, "", "Periksa", null, "res://assets/textures/world/plaster_moss.png")
	_make_box("DindingBelakangKanan", Vector3(4.65, 1.5, -4.7), Vector3(4.9, 3.0, 0.2), Color("#423b3a"), true, "", "Periksa", null, "res://assets/textures/world/plaster_moss.png")

	# Concrete perimeter and a working lateral sliding gate in front of the porch.
	_make_box("DindingPagarBetonKiri", Vector3(-5.95, 1.05, 8.82), Vector3(4.1, 2.1, 0.34), Color("#55565a"), true, "", "Periksa", null, "res://assets/textures/world/concrete_worn.png")
	_make_box("DindingPagarBetonKanan", Vector3(5.95, 1.05, 8.82), Vector3(4.1, 2.1, 0.34), Color("#55565a"), true, "", "Periksa", null, "res://assets/textures/world/concrete_worn.png")
	for side in [-1.0, 1.0]:
		var gate_post := _make_box("TiangGerbangBeton_%s" % ("Kiri" if side < 0.0 else "Kanan"), Vector3(side * 3.9, 1.55, 8.82), Vector3(0.42, 3.1, 0.52), Color("#68686a"), true, "", "Periksa", null, "res://assets/textures/world/concrete_worn.png")
		_make_visual_box("KepalaTiangGerbang_%s" % int(side), Vector3(side * 3.9, 3.16, 8.82), Vector3(0.62, 0.16, 0.68), Color("#85817a"), gate_post)
	for side in [-1.0, 1.0]:
		for post_index in range(4):
			var fence_z: float = 2.5 + float(post_index) * 2.0
			_make_box("PilarPagarSamping_%s_%d" % [int(side), post_index], Vector3(side * 7.8, 0.92, fence_z), Vector3(0.38, 1.84, 0.38), Color("#5d5d60"), true, "", "Periksa", null, "res://assets/textures/world/concrete_worn.png")
			if post_index < 3:
				_make_box("PanelPagarSamping_%s_%d" % [int(side), post_index], Vector3(side * 7.8, 0.72, fence_z + 1.0), Vector3(0.2, 0.9, 1.65), Color("#4e5053"), true, "", "Periksa", null, "res://assets/textures/world/concrete_worn.png")
	_make_visual_box("RelBawahGerbangGeser", Vector3(0.0, 0.07, 8.82), Vector3(7.6, 0.14, 0.32), Color("#34383b"))
	_make_visual_box("RelAtasGerbangGeser", Vector3(0.0, 2.73, 8.82), Vector3(7.7, 0.12, 0.28), Color("#464b4d"))
	old_gate = _make_prop("GerbangGeserRumahTua", Vector3(0.0, 1.42, 8.82), Vector3(7.2, 2.55, 0.22), Color("#30363a"), "open_old_gate", "Geser gerbang beton")
	for slat_index in range(13):
		var slat_x: float = -3.25 + float(slat_index) * 0.54
		_make_visual_box("BilahanGerbang_%02d" % slat_index, Vector3(slat_x, 0.0, -0.13), Vector3(0.075, 2.45, 0.06), Color("#596168"), old_gate)
	_make_visual_box("LisGerbangAtas", Vector3(0.0, 1.18, -0.14), Vector3(7.05, 0.12, 0.06), Color("#8b775e"), old_gate)
	_make_visual_box("LisGerbangBawah", Vector3(0.0, -1.18, -0.14), Vector3(7.05, 0.12, 0.06), Color("#8b775e"), old_gate)
	_make_visual_box("PapanNamaGerbangRumahTua", Vector3(0.0, 3.28, 8.4), Vector3(3.4, 0.48, 0.12), Color("#25292c"), null, "res://assets/textures/world/weathered_wood.png")
	_make_fixed_label("TulisanPapanGerbangRumahTua", "RUMAH UJUNG BUKIT  /  NO. 17", Vector3(0.0, 3.3, 8.49), Color("#e0d0b5"), 0.0036, 28)
	_make_box("JalurMasukGerbang", Vector3(0.0, -0.045, 7.3), Vector3(7.1, 0.09, 3.2), Color("#403e3b"), true, "", "Periksa", null, "res://assets/textures/world/stone_pavers.png")
	# Batas awal parkiran bertemu persis ujung JalurMasukGerbang pada Z lokal 8.9.
	_make_box("PelataranParkirMotorRumahTua", Vector3(0.0, -0.035, 11.1), Vector3(6.2, 0.07, 4.4), Color("#35383a"), false, "", "Periksa", null, "res://assets/textures/world/concrete_worn.png")
	for parking_side in [-1.0, 1.0]:
		_make_visual_box("MarkaParkirMotorRumahTua_%s" % int(parking_side), Vector3(parking_side * 2.0, 0.012, 11.2), Vector3(0.075, 0.025, 3.35), Color("#b7aa8b"))
	_make_label("PARKIR TAMU", Vector3(0.0, 0.07, 13.05), Color("#c8bda6"), 0.003)
	_make_box("LorongKiri", Vector3(-2.4, 1.5, -7.6), Vector3(0.2, 3.0, 5.8), Color("#403837"), true, "", "Periksa", null, "res://assets/textures/world/plaster_moss.png")
	_make_box("LorongKanan", Vector3(2.4, 1.5, -7.6), Vector3(0.2, 3.0, 5.8), Color("#403837"), true, "", "Periksa", null, "res://assets/textures/world/plaster_moss.png")
	_make_box("DindingDapurKiri", Vector3(-4.7, 1.5, -10.5), Vector3(4.6, 3.0, 0.2), Color("#423b3a"), true, "", "Periksa", null, "res://assets/textures/world/plaster_moss.png")
	_make_box("DindingDapurKanan", Vector3(4.7, 1.5, -10.5), Vector3(4.6, 3.0, 0.2), Color("#423b3a"), true, "", "Periksa", null, "res://assets/textures/world/plaster_moss.png")
	# Close the two side gaps between the main shell and the narrower kitchen corridor.
	# Each 0.40 m-thick connector overlaps the main side wall by 0.10 m and the rear wall by 0.10 m.
	_make_box("DindingEkstensiSampingKiri", Vector3(-7.1, 1.5, -7.575), Vector3(0.4, 3.0, 5.85), Color("#403837"), true, "", "Periksa", null, "res://assets/textures/world/plaster_moss.png")
	_make_box("DindingEkstensiSampingKanan", Vector3(7.1, 1.5, -7.575), Vector3(0.4, 3.0, 5.85), Color("#403837"), true, "", "Periksa", null, "res://assets/textures/world/plaster_moss.png")
	# Tutup celah di kedua sisi daun pintu belakang; sisakan bukaan persis selebar pintu.
	var kitchen_back_fill_left := _make_box("DindingDapurSisiPintuKiri", Vector3(-1.68, 1.5, -10.5), Vector3(1.56, 3.0, 0.2), Color("#423b3a"), true, "", "Periksa", null, "res://assets/textures/world/plaster_moss.png")
	var kitchen_back_fill_right := _make_box("DindingDapurSisiPintuKanan", Vector3(1.68, 1.5, -10.5), Vector3(1.56, 3.0, 0.2), Color("#423b3a"), true, "", "Periksa", null, "res://assets/textures/world/plaster_moss.png")
	var kitchen_back_lintel := _make_box("AmbangAtasPintuDapurBelakang", Vector3(0.0, 2.6, -10.5), Vector3(1.8, 0.8, 0.2), Color("#423b3a"), true, "", "Periksa", null, "res://assets/textures/world/plaster_moss.png")
	_register_old_house_shell_visual(kitchen_back_fill_left)
	_register_old_house_shell_visual(kitchen_back_fill_right)
	_register_old_house_shell_visual(kitchen_back_lintel)
	_make_box("LemariTua", Vector3(4.3, 1.2, -1.2), Vector3(1.2, 2.4, 0.9), Color("#392c2a"))
	_make_box("SofaKain", Vector3(-3.3, 0.55, -1.0), Vector3(2.0, 1.1, 0.9), Color("#aaa69a"), true, "", "Periksa", null, "res://assets/textures/world/weathered_wood.png")
	_make_box("MejaDapur", Vector3(0.0, 0.48, -8.4), Vector3(2.4, 0.96, 1.0), Color("#4a4038"))
	_make_prop("MejaTengah", Vector3(0, 0.42, -0.6), Vector3(1.2, 0.84, 0.8), Color("#67472e"), "place_package", "Taruh paket merah di meja")

	old_house_package_on_table = _make_box("PaketKotakMerah", Vector3(0, 1.05, -0.6), Vector3(0.55, 0.48, 0.55), Color("#8f2424"), false)
	old_house_package_on_table.visible = false

	old_house_back_door = _make_prop("PintuDapurBelakang", Vector3(0, 1.1, -10.5), Vector3(1.8, 2.2, 0.2), Color("#4c342f"), "break_door", "Dobrak pintu dapur")
	_make_label("RUANG TAMU", Vector3(0.0, 2.3, 4.4), Color("#c5b4a0"))
	_build_backyard_escape_path()

	ghost = GHOST_SCENE.instantiate() as CharacterBody3D
	ghost.name = "GhostPenghuni"
	ghost.position = Vector3(0.0, 0.0, -4.0)
	add_child(ghost)
	ghost.visible = false
	ghost.call("_set_visual_layers", 1)
	_make_label("RUMAH TUA", Vector3(0, 2.3, 5.0), Color("#c5b4a0"))
	# Lapisan visual rumah tua: balok kayu, kaca pecah, foto, furnitur dan noda lembap.
	for x_beam in [-6.65, 6.65]:
		_make_visual_box("TiangKayuRumahTua_%s" % x_beam, Vector3(x_beam, 1.55, 0.2), Vector3(0.22, 3.1, 10.2), Color("#3c302c"))
	for wall_z in [-4.58, 4.95]:
		_make_visual_box("BalokDindingRumahTua_%s" % wall_z, Vector3(0, 2.82, wall_z), Vector3(13.8, 0.18, 0.18), Color("#463936"))
	old_front_door_pivot = Node3D.new()
	old_front_door_pivot.name = "PivotPintuUtamaRumahTua"
	old_front_door_pivot.position = Vector3(-0.86, 0.0, 5.12)
	add_child(old_front_door_pivot)
	_make_visual_box("DaunPintuUtamaRumahTua", Vector3(0.86, 1.14, 0.0), Vector3(1.72, 2.28, 0.18), Color("#40302b"), old_front_door_pivot, "res://assets/textures/world/weathered_wood.png")
	_make_visual_box("PanelPintuMasukTua", Vector3(0.86, 1.14, -0.105), Vector3(1.42, 1.98, 0.035), Color("#604638"), old_front_door_pivot, "res://assets/textures/world/weathered_wood.png")
	_make_visual_box("GagangPintuUtamaRumahTua", Vector3(1.48, 1.05, -0.13), Vector3(0.07, 0.16, 0.045), Color("#c29b5a"), old_front_door_pivot)
	old_front_door_interaction = _make_prop("InteraksiPintuUtamaRumahTua", Vector3(0.0, 1.15, 5.12), Vector3(1.9, 2.25, 0.44), Color("#3c302c"), "open_old_front_door", "Buka pintu rumah")
	old_front_door_interaction.visible = false # Keep its collider, hide the duplicate block over the animated door leaf.
	_make_visual_box("JendelaPecahKiri", Vector3(-5.6, 2.0, 5.02), Vector3(1.25, 1.2, 0.08), Color("#172128"))
	_make_visual_box("KusenJendelaPecahKiri", Vector3(-5.6, 2.0, 5.09), Vector3(1.42, 1.37, 0.1), Color("#3e302c"))
	_make_visual_box("PapanJendelaMiring", Vector3(-5.6, 1.82, 5.2), Vector3(1.18, 0.14, 0.08), Color("#594135"), null, "res://assets/textures/world/weathered_wood.png")
	for board_index in range(5):
		var board_y := 1.4 + float(board_index) * 0.29
		_make_visual_box("PapanPenutupJendelaRusak_%d" % board_index, Vector3(-5.6, board_y, 5.27), Vector3(1.3, 0.22, 0.06), Color("#594135"), null, "res://assets/textures/world/weathered_wood.png")
	for board_side in [-1.0, 1.0]:
		_make_visual_box("PapanJendelaRusakSisi_%d" % int(board_side), Vector3(-5.6 + board_side * 0.58, 2.0, 5.3), Vector3(0.12, 1.28, 0.07), Color("#49372e"), null, "res://assets/textures/world/weathered_wood.png")
	for window_x in [-4.7, 4.7]:
		_make_visual_box("KacaJendelaDepanRumahTua_%s" % window_x, Vector3(window_x, 2.05, 5.18), Vector3(1.15, 1.08, 0.045), Color("#151e26"))
		for frame_x in [-0.66, 0.66]:
			_make_visual_box("KusenVertikalRumahTua_%s_%s" % [window_x, frame_x], Vector3(window_x + frame_x, 2.05, 5.25), Vector3(0.12, 1.34, 0.14), Color("#41322e"))
		for frame_y in [1.38, 2.72]:
			_make_visual_box("KusenHorizontalRumahTua_%s_%s" % [window_x, frame_y], Vector3(window_x, frame_y, 5.25), Vector3(1.42, 0.12, 0.14), Color("#41322e"))
		_make_visual_box("PapanKacaJendelaRumahTua_%s" % window_x, Vector3(window_x, 2.05, 5.32), Vector3(0.06, 1.05, 0.05), Color("#574238"))
		for board_index in range(3):
			var board_y := 1.55 + float(board_index) * 0.42
			_make_visual_box("PapanPenutupJendelaRumahTua_%s_%d" % [window_x, board_index], Vector3(window_x, board_y, 5.39), Vector3(1.28, 0.11, 0.06), Color("#594135"), null, "res://assets/textures/world/weathered_wood.png")
	_make_visual_box("BingkaiFotoKeluargaUsang", Vector3(-6.95, 2.1, 1.8), Vector3(0.08, 0.82, 0.58), Color("#302b2b"))
	var family_photo := MeshInstance3D.new()
	family_photo.name = "FotoKeluargaUsang"
	var family_photo_mesh := PlaneMesh.new()
	family_photo_mesh.size = Vector2(0.48, 0.68)
	family_photo.mesh = family_photo_mesh
	family_photo.position = Vector3(-6.89, 2.1, 1.8)
	family_photo.rotation.y = PI * 0.5
	var family_photo_material := StandardMaterial3D.new()
	family_photo_material.albedo_color = Color("#71645a")
	family_photo_material.roughness = 1.0
	family_photo_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	var family_photo_path := "res://assets/textures/local_photos/foto_keluarga_pudar.png"
	if ResourceLoader.exists(family_photo_path):
		family_photo_material.albedo_texture = load(family_photo_path) as Texture2D
	family_photo.material_override = family_photo_material
	add_child(family_photo)
	var family_photo_note := _make_fixed_label("TulisanFotoKeluargaUsang", "KELUARGA / 1998", Vector3(-6.88, 1.6, 1.8), Color("#b7a58b"), 0.0024, 11)
	family_photo_note.rotation.y = PI * 0.5
	_make_visual_box("LukisanKusam", Vector3(6.96, 2.2, -1.5), Vector3(0.08, 0.74, 0.92), Color("#403336"))
	_make_visual_box("KalenderDindingUsang", Vector3(6.94, 2.55, -0.45), Vector3(0.045, 0.82, 0.62), Color("#71654e"))
	var calendar_label := _make_fixed_label("TulisanKalenderRumahTua", "AGUSTUS\n1998", Vector3(6.9, 2.72, -0.45), Color("#d0c1a5"), 0.0027, 15)
	calendar_label.rotation.y = -PI * 0.5
	for calendar_mark in range(5):
		_make_visual_box("KotakKalenderRumahTua_%d" % calendar_mark, Vector3(6.9, 2.22, -0.68 + float(calendar_mark) * 0.11), Vector3(0.018, 0.07, 0.055), Color("#9b5544" if calendar_mark == 4 else "#b5a78d"))
	_make_visual_box("LemariKaca", Vector3(5.7, 1.35, -2.5), Vector3(1.0, 2.7, 0.75), Color("#443431"), null, "res://assets/textures/world/weathered_wood.png")
	_make_visual_box("PintuLemariKaca", Vector3(5.7, 1.45, -2.08), Vector3(0.76, 1.85, 0.035), Color("#1f2528"))
	_make_visual_box("JamDindingTua", Vector3(-6.95, 2.55, -2.4), Vector3(0.08, 0.64, 0.64), Color("#9b8b6d"))
	var old_house_clock_label := _make_fixed_label("TulisanJamRumahTua", "23:47", Vector3(-6.88, 2.56, -2.34), Color("#28282a"), 0.003, 28)
	old_house_clock_label.rotation.y = PI * 0.5
	_make_visual_box("KainSofa", Vector3(-3.3, 1.12, -0.58), Vector3(1.94, 0.22, 0.88), Color("#6a615a"))
	_make_visual_box("BantalSofa", Vector3(-3.6, 1.35, -0.92), Vector3(0.58, 0.4, 0.4), Color("#88796d"))
	_make_visual_box("KursiTerbalik", Vector3(2.4, 0.38, 2.8), Vector3(0.85, 0.12, 0.72), Color("#49372e"))
	for leg_index in range(4):
		var leg_x := -0.32 if leg_index < 2 else 0.32
		var leg_z := -0.25 if leg_index % 2 == 0 else 0.25
		var leg := _make_visual_box("KakiKursiTerbalik_%d" % leg_index, Vector3(2.4 + leg_x, 0.62, 2.8 + leg_z), Vector3(0.1, 0.7, 0.1), Color("#4a382f"))
		leg.rotation.z = deg_to_rad(68.0 if leg_index % 2 == 0 else -68.0)
	_make_visual_box("NodaLembapDinding", Vector3(-6.94, 1.15, -0.5), Vector3(0.06, 1.2, 2.0), Color("#292c2e"), null, "res://assets/textures/world/plaster_moss.png")
	_make_visual_box("KarpetUsang", Vector3(-1.2, 0.02, 1.6), Vector3(3.2, 0.035, 2.4), Color("#51403b"))
	# Larger mansion-like silhouette, a complete gabled roof and a clear front porch.
	var roof_left := _make_visual_box("AtapPelanaRumahTuaKiri", Vector3(-3.35, 3.58, -0.1), Vector3(7.4, 0.22, 12.2), Color("#392f2f"), null, "res://assets/textures/world/corrugated_rust.png")
	roof_left.rotation.z = deg_to_rad(14.0)
	var roof_right := _make_visual_box("AtapPelanaRumahTuaKanan", Vector3(3.35, 3.58, -0.1), Vector3(7.4, 0.22, 12.2), Color("#392f2f"), null, "res://assets/textures/world/corrugated_rust.png")
	roof_right.rotation.z = deg_to_rad(-14.0)
	_make_visual_box("NokAtapRumahTua", Vector3(0.0, 4.48, -0.1), Vector3(0.24, 0.24, 12.4), Color("#292729"), null, "res://assets/textures/world/weathered_wood.png")
	for porch_side in [-1.0, 1.0]:
		_make_visual_box("PilarTerasRumahTua_%s" % int(porch_side), Vector3(porch_side * 5.2, 1.55, 6.4), Vector3(0.3, 3.1, 0.3), Color("#4b3c35"))
		_make_visual_box("KapitalPilarTerasRumahTua_%s" % int(porch_side), Vector3(porch_side * 5.2, 3.12, 6.4), Vector3(0.5, 0.16, 0.5), Color("#746352"))
	_make_visual_box("KanopiTerasRumahTua", Vector3(0.0, 3.05, 6.55), Vector3(11.0, 0.2, 2.7), Color("#3d3533"), null, "res://assets/textures/world/corrugated_rust.png")
	_make_visual_box("LampuTerasRumahTua", Vector3(0.0, 2.83, 6.55), Vector3(0.34, 0.18, 0.3), Color("#f1c78b"))
	_make_light(Vector3(0.0, 2.55, 6.45), 0.48, Color("#dda96e"), 7.0)
	# Pantulan bulan hanya memberi outline teras; bagian dalam tetap mengandalkan flash dan lampu motor.
	_make_light(Vector3(0.0, 2.65, 8.6), 0.18, Color("#7189b7"), 8.5)
	_make_visual_box("AmbangPintuUtamaRumahTua", Vector3(0.0, 2.55, 5.14), Vector3(2.2, 0.18, 0.25), Color("#554238"))
	_make_visual_box("KesetPintuRumahTua", Vector3(0.0, 0.015, 5.65), Vector3(1.5, 0.035, 0.7), Color("#403d3a"))
	_make_visual_box("PapanAlamatRumahTua", Vector3(2.35, 2.35, 5.28), Vector3(1.4, 0.42, 0.08), Color("#262c2d"))
	var old_house_sign := Label3D.new()
	old_house_sign.name = "TulisanAlamatRumahTua"
	old_house_sign.text = "RUMAH UJUNG BUKIT  /  NO. 17"
	old_house_sign.position = Vector3(2.35, 2.37, 5.34)
	old_house_sign.font_size = 13
	old_house_sign.pixel_size = 0.0035
	old_house_sign.modulate = Color("#d9c9a8")
	old_house_sign.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	add_child(old_house_sign)
	# Additional furnishings make the room legible and give the delivery table a clear focal point.
	_make_visual_box("TaplakMejaPaket", Vector3(0.0, 0.86, -0.6), Vector3(1.34, 0.025, 0.9), Color("#463b36"))
	_make_visual_box("LaciMejaPaket", Vector3(0.0, 0.61, -0.6), Vector3(0.92, 0.22, 0.58), Color("#4a3429"))
	for table_leg_x in [-0.48, 0.48]:
		for table_leg_z in [-0.88, -0.32]:
			_make_visual_box("KakiMejaPaket_%s_%s" % [table_leg_x, table_leg_z], Vector3(table_leg_x, 0.2, table_leg_z), Vector3(0.1, 0.4, 0.1), Color("#382c28"))
	_make_visual_box("LampuMejaPaket", Vector3(0.55, 1.38, -0.6), Vector3(0.25, 0.16, 0.25), Color("#d4b17a"))
	_make_light(Vector3(0.55, 1.55, -0.6), 0.3, Color("#e0b77c"), 3.8)
	_make_visual_box("BukuCatatanLama", Vector3(-0.65, 0.89, -0.58), Vector3(0.36, 0.035, 0.26), Color("#8b785a"))
	_make_visual_box("RakDindingRumahTua", Vector3(-6.78, 1.75, -0.8), Vector3(0.42, 0.12, 2.0), Color("#48372f"))
	for shelf_z in [-1.45, -0.75, -0.05]:
		_make_visual_box("BukuRakRumahTua_%s" % shelf_z, Vector3(-6.55, 1.95, shelf_z), Vector3(0.28, 0.36, 0.22), Color("#6e5340"))
	var old_light := _make_light(Vector3(0, 2.4, 1.5), 0.28, Color(0.52, 0.48, 0.43), 6.0)
	var old_flicker := old_light.create_tween().set_loops()
	old_flicker.tween_property(old_light, "light_energy", 0.12, 0.18)
	old_flicker.tween_property(old_light, "light_energy", 0.34, 0.12)
	old_flicker.tween_interval(3.1)
	_build_old_house_architecture_details()
	_integrate_old_house_visual()


func _register_old_house_shell_visual(wall_body: StaticBody3D) -> void:
	var wall_visual := wall_body.get_node_or_null("Visual") as MeshInstance3D
	if wall_visual != null and not _old_house_model_shell_visuals.has(wall_visual):
		_old_house_model_shell_visuals.append(wall_visual)


func _build_old_house_architecture_details() -> void:
	# Genteng berusuk mengikuti kemiringan atap utama dan tetap bebas collision.
	var roof_pitch: float = deg_to_rad(14.0)
	for rib_index in range(6):
		var left_x: float = -6.25 + float(rib_index) * 1.08
		var left_y: float = 3.58 + tan(roof_pitch) * (left_x + 3.35) + 0.12
		var left_rib := _make_visual_box("RusukGentengRumahTuaKiri_%d" % rib_index, Vector3(left_x, left_y, -0.1), Vector3(0.045, 0.035, 11.95), Color("#493735"))
		left_rib.rotation.z = roof_pitch
		var right_x: float = 0.85 + float(rib_index) * 1.08
		var right_y: float = 3.58 - tan(roof_pitch) * (right_x - 3.35) + 0.12
		var right_rib := _make_visual_box("RusukGentengRumahTuaKanan_%d" % rib_index, Vector3(right_x, right_y, -0.1), Vector3(0.045, 0.035, 11.95), Color("#493735"))
		right_rib.rotation.z = -roof_pitch

	# The kitchen roof now covers the full 14 m rear extension, including both side wings.
	var kitchen_roof_pitch: float = deg_to_rad(-5.6)
	var kitchen_roof := _make_visual_box("AtapDapurBelakang", Vector3(0.0, 3.26, -8.3), Vector3(14.8, 0.16, 5.55), Color("#393333"), null, "res://assets/textures/world/corrugated_rust.png")
	kitchen_roof.rotation.x = kitchen_roof_pitch
	_make_visual_box("LisAtapBelakangDapur", Vector3(0.0, 3.0, -11.03), Vector3(14.85, 0.14, 0.16), Color("#473a35"))
	for roof_edge_x: float in [-7.36, 7.36]:
		_make_visual_box("LisSampingAtapDapur_%s" % roof_edge_x, Vector3(roof_edge_x, 3.26, -8.3), Vector3(0.12, 0.12, 5.5), Color("#4a3b36"))
		_make_visual_box("TalangAtapDapur_%s" % roof_edge_x, Vector3(roof_edge_x, 3.02, -8.3), Vector3(0.18, 0.16, 5.45), Color("#343638"))
	for corrugation_index in range(27):
		var corrugation_x: float = -6.5 + float(corrugation_index) * 0.5
		var corrugation := _make_visual_box("RusukSengAtapDapur_%02d" % corrugation_index, Vector3(corrugation_x, 3.27, -8.3), Vector3(0.035, 0.035, 5.4), Color("#51413b"))
		corrugation.rotation.x = kitchen_roof_pitch
	for rafter_index in range(5):
		var rafter_x: float = -6.0 + float(rafter_index) * 3.0
		var rafter := _make_visual_box("BalokRangkaAtapDapur_%d" % rafter_index, Vector3(rafter_x, 3.12, -8.3), Vector3(0.14, 0.16, 5.25), Color("#3c302c"), null, "res://assets/textures/world/weathered_wood.png")
		rafter.rotation.x = kitchen_roof_pitch

	# Exterior reinforcement and moss follow the new continuous side-wall connectors.
	for wall_side: float in [-1.0, 1.0]:
		for brace_index in range(3):
			var brace_z: float = -5.45 - float(brace_index) * 2.0
			_make_visual_box("BalokPenguatEkstensi_%s_%d" % [int(wall_side), brace_index], Vector3(wall_side * 7.325, 1.5, brace_z), Vector3(0.08, 2.75, 0.14), Color("#392e2a"), null, "res://assets/textures/world/weathered_wood.png")
		for moss_index in range(3):
			var moss_z: float = -5.9 - float(moss_index) * 1.65
			_make_visual_box("LumutEkstensiSamping_%s_%d" % [int(wall_side), moss_index], Vector3(wall_side * 7.315, 0.62, moss_z), Vector3(0.025, 0.72, 0.84), Color("#40463e"), null, "res://assets/textures/world/plaster_moss.png")
		_make_visual_box("PondasiEkstensiSamping_%s" % int(wall_side), Vector3(wall_side * 7.315, 0.28, -7.6), Vector3(0.04, 0.44, 5.72), Color("#514f4b"), null, "res://assets/textures/world/concrete_worn.png")

	# A small threshold bridges the rear door sill to the first escape-path segment.
	_make_box("PijakanKeluarDapurBelakang", Vector3(0.0, -0.055, -11.08), Vector3(3.1, 0.11, 1.25), Color("#3b342b"), true, "", "Periksa", null, "res://assets/textures/world/stone_pavers.png")

	# Beton kusam, balok kayu, dan lembap mempertegas perimeter tanpa mengubah collision aslinya.
	for wall_side: float in [-1.0, 1.0]:
		for stain_index in range(3):
			var stain_z: float = -3.4 + float(stain_index) * 3.4
			_make_visual_box("LumutDindingSampingRumahTua_%s_%d" % [wall_side, stain_index], Vector3(wall_side * 7.215, 0.62, stain_z), Vector3(0.025, 0.72, 0.82), Color("#40463e"), null, "res://assets/textures/world/plaster_moss.png")
		_make_visual_box("PondasiDindingSampingRumahTua_%s" % wall_side, Vector3(wall_side * 7.215, 0.28, 0.25), Vector3(0.035, 0.48, 9.82), Color("#514f4b"), null, "res://assets/textures/world/concrete_worn.png")
		_make_visual_box("BalokSudutRumahTua_%s" % wall_side, Vector3(wall_side * 7.19, 1.55, -4.68), Vector3(0.08, 3.0, 0.22), Color("#392f2b"))

	# Rangka rak dan perlengkapan dinding dapur berada di sisi koridor, jauh dari sumbu escape.
	_make_visual_box("RakPerkakasDapurBelakang", Vector3(-2.27, 2.2, -8.25), Vector3(0.12, 0.12, 1.55), Color("#4b3930"), null, "res://assets/textures/world/weathered_wood.png")
	for utensil_index in range(3):
		var utensil_z: float = -8.75 + float(utensil_index) * 0.5
		_make_visual_box("GantunganPanciDapur_%d" % utensil_index, Vector3(-2.23, 1.83, utensil_z), Vector3(0.045, 0.32, 0.2), Color("#4b4a47"))

	# Meja dapur tetap pada posisi lama; lapisan dan barang kecil hanya memperkaya visual permukaannya.
	_make_visual_box("TopMejaDapurTua", Vector3(0.0, 0.98, -8.4), Vector3(2.32, 0.04, 0.94), Color("#554238"), null, "res://assets/textures/world/weathered_wood.png")
	_make_visual_box("TalenanDapurTua", Vector3(-0.62, 1.015, -8.4), Vector3(0.46, 0.025, 0.34), Color("#806348"))
	_make_visual_box("MangkukDapurTua", Vector3(0.38, 1.04, -8.28), Vector3(0.32, 0.08, 0.28), Color("#817360"))


func _integrate_old_house_visual() -> void:
	if not ResourceLoader.exists(OLD_HOUSE_MODEL_PATH):
		return
	var packed_model := load(OLD_HOUSE_MODEL_PATH) as PackedScene
	if packed_model == null:
		return
	var visual_root := Node3D.new()
	visual_root.name = "AssetVisualRumahTua"
	visual_root.set_meta("asset_source", "https://tevy.dev/models/timber-frame-house")
	visual_root.set_meta("asset_license", "CC0-1.0")
	visual_root.set_meta("asset_lod", "LOD1, 10946 triangles")
	var model := packed_model.instantiate()
	model.name = "TimberFramedHouseLOD1"
	visual_root.add_child(model)
	add_child(visual_root)

	# Model menjadi visual bangunan. Collision, paket, pintu, trigger, dan prop lama tetap aktif.
	for placeholder: MeshInstance3D in _old_house_model_shell_visuals:
		if is_instance_valid(placeholder):
			placeholder.visible = false


func _build_backyard_escape_path() -> void:
	var start := Vector2(0.0, -11.5)
	var finish := Vector2(-16.0, -20.0)
	var delta_path: Vector2 = finish - start
	var forward: Vector2 = delta_path.normalized()
	var side := Vector2(-forward.y, forward.x)
	var panjang_segmen: float = delta_path.length() / 6.0
	var yaw: float = atan2(delta_path.x, delta_path.y)
	for index in range(6):
		var t: float = (float(index) + 0.5) / 6.0
		var center: Vector2 = start.lerp(finish, t)
		var y_center: float = -0.04 - 0.015 * float(index)
		var pos_center := Vector3(center.x, y_center, center.y)
		var lantai_ruangan := _make_box("JalanSetapakBelakang_%d" % index, pos_center, Vector3(4.4, 0.14, panjang_segmen + 0.16), Color("#3b342b"), true)
		lantai_ruangan.rotation.y = yaw
		for side_sign in [-1.0, 1.0]:
			var fence_pos: Vector2 = center + side * (side_sign * 2.45)
			var fence := _make_box("PagarJalanSetapak_%d_%d" % [index, int(side_sign)], Vector3(fence_pos.x, 0.55, fence_pos.y), Vector3(0.14, 1.1, panjang_segmen + 0.12), Color("#4b3828"), true)
			fence.rotation.y = yaw
	# Pertahankan posisi node landmark, tetapi pusat volume aman berada di jalan raya (X=0).
	_make_zone(
		"ZonaKeluarJalanUtama",
		Vector3(finish.x, 1.0, finish.y),
		Vector3(12.0, 3.0, 8.0),
		Callable(level_owner, "_on_backyard_exit"),
		Vector3(4.0, 0.0, 0.0)
	)
