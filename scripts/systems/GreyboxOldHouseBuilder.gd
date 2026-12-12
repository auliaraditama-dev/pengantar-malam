extends "res://scripts/systems/GreyboxLevelBuilder.gd"

func _build_act() -> void:
	_build_old_house()

func _build_old_house() -> void:
	# The front yard, room shell and porch share a continuous floor so the house reads as one building.
	_make_box("LantaiRuangTamu", Vector3(0, -0.15, 0.25), Vector3(14.0, 0.3, 10.0), Color("#39343a"), true, "", "Periksa", null, "res://assets/textures/world/stone_pavers.png")
	_make_box("LantaiLorongDapur", Vector3(0, -0.15, -7.7), Vector3(4.6, 0.3, 5.9), Color("#302d32"), true, "", "Periksa", null, "res://assets/textures/world/concrete_worn.png")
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
	_old_gate_body = _make_prop("GerbangGeserRumahTua", Vector3(0.0, 1.42, 8.82), Vector3(7.2, 2.55, 0.22), Color("#30363a"), "open_old_gate", "Geser gerbang beton")
	for slat_index in range(13):
		var slat_x: float = -3.25 + float(slat_index) * 0.54
		_make_visual_box("BilahanGerbang_%02d" % slat_index, Vector3(slat_x, 0.0, -0.13), Vector3(0.075, 2.45, 0.06), Color("#596168"), _old_gate_body)
	_make_visual_box("LisGerbangAtas", Vector3(0.0, 1.18, -0.14), Vector3(7.05, 0.12, 0.06), Color("#8b775e"), _old_gate_body)
	_make_visual_box("LisGerbangBawah", Vector3(0.0, -1.18, -0.14), Vector3(7.05, 0.12, 0.06), Color("#8b775e"), _old_gate_body)
	_make_visual_box("PapanNamaGerbangRumahTua", Vector3(0.0, 3.28, 8.4), Vector3(3.4, 0.48, 0.12), Color("#25292c"), null, "res://assets/textures/world/weathered_wood.png")
	_make_fixed_label("TulisanPapanGerbangRumahTua", "RUMAH UJUNG BUKIT  /  NO. 17", Vector3(0.0, 3.3, 8.49), Color("#e0d0b5"), 0.0036, 28)
	_make_box("JalurMasukGerbang", Vector3(0.0, -0.045, 7.3), Vector3(7.1, 0.09, 3.2), Color("#403e3b"), true, "", "Periksa", null, "res://assets/textures/world/stone_pavers.png")
	_make_box("PelataranParkirMotorRumahTua", Vector3(0.0, -0.035, 11.2), Vector3(6.2, 0.07, 4.2), Color("#35383a"), false, "", "Periksa", null, "res://assets/textures/world/concrete_worn.png")
	for parking_side in [-1.0, 1.0]:
		_make_visual_box("MarkaParkirMotorRumahTua_%s" % int(parking_side), Vector3(parking_side * 2.0, 0.012, 11.2), Vector3(0.075, 0.025, 3.35), Color("#b7aa8b"))
	_make_label("PARKIR TAMU", Vector3(0.0, 0.07, 13.05), Color("#c8bda6"), 0.003)
	_make_box("LorongKiri", Vector3(-2.4, 1.5, -7.6), Vector3(0.2, 3.0, 5.8), Color("#403837"), true, "", "Periksa", null, "res://assets/textures/world/plaster_moss.png")
	_make_box("LorongKanan", Vector3(2.4, 1.5, -7.6), Vector3(0.2, 3.0, 5.8), Color("#403837"), true, "", "Periksa", null, "res://assets/textures/world/plaster_moss.png")
	_make_box("DindingDapurKiri", Vector3(-4.7, 1.5, -10.5), Vector3(4.6, 3.0, 0.2), Color("#423b3a"), true, "", "Periksa", null, "res://assets/textures/world/plaster_moss.png")
	_make_box("DindingDapurKanan", Vector3(4.7, 1.5, -10.5), Vector3(4.6, 3.0, 0.2), Color("#423b3a"), true, "", "Periksa", null, "res://assets/textures/world/plaster_moss.png")
	_make_box("LemariTua", Vector3(4.3, 1.2, -1.2), Vector3(1.2, 2.4, 0.9), Color("#392c2a"))
	_make_box("SofaKain", Vector3(-3.3, 0.55, -1.0), Vector3(2.0, 1.1, 0.9), Color("#aaa69a"), true, "", "Periksa", null, "res://assets/textures/world/weathered_wood.png")
	_make_box("MejaDapur", Vector3(0.0, 0.48, -8.4), Vector3(2.4, 0.96, 1.0), Color("#4a4038"))
	_make_prop("MejaTengah", Vector3(0, 0.42, -0.6), Vector3(1.2, 0.84, 0.8), Color("#67472e"), "place_package", "Taruh paket merah di meja")

	_paket_merah_meja = _make_box("PaketKotakMerah", Vector3(0, 1.05, -0.6), Vector3(0.55, 0.48, 0.55), Color("#8f2424"), false)
	_paket_merah_meja.visible = false

	_make_prop("PintuDapurBelakang", Vector3(0, 1.1, -10.5), Vector3(1.8, 2.2, 0.2), Color("#4c342f"), "break_door", "Dobrak pintu dapur")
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
	_old_front_door_pivot = Node3D.new()
	_old_front_door_pivot.name = "PivotPintuUtamaRumahTua"
	_old_front_door_pivot.position = Vector3(-0.86, 0.0, 5.12)
	add_child(_old_front_door_pivot)
	_make_visual_box("DaunPintuUtamaRumahTua", Vector3(0.86, 1.14, 0.0), Vector3(1.72, 2.28, 0.18), Color("#40302b"), _old_front_door_pivot, "res://assets/textures/world/weathered_wood.png")
	_make_visual_box("PanelPintuMasukTua", Vector3(0.86, 1.14, -0.105), Vector3(1.42, 1.98, 0.035), Color("#604638"), _old_front_door_pivot, "res://assets/textures/world/weathered_wood.png")
	_make_visual_box("GagangPintuUtamaRumahTua", Vector3(1.48, 1.05, -0.13), Vector3(0.07, 0.16, 0.045), Color("#c29b5a"), _old_front_door_pivot)
	var interaksi_pintu_rumah_tua := _make_prop("InteraksiPintuUtamaRumahTua", Vector3(0.0, 1.15, 5.12), Vector3(1.9, 2.25, 0.44), Color("#3c302c"), "open_old_front_door", "Buka pintu rumah")
	interaksi_pintu_rumah_tua.visible = false # Keep its collider, hide the duplicate block over the animated door leaf.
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
	_make_visual_box("FotoKeluargaUsang", Vector3(-6.95, 2.1, 1.8), Vector3(0.08, 0.82, 0.58), Color("#302b2b"))
	_make_visual_box("LukisanKusam", Vector3(6.96, 2.2, -1.5), Vector3(0.08, 0.74, 0.92), Color("#403336"))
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
	_make_light(Vector3(0.0, 2.55, 6.45), 0.8, Color("#dda96e"), 8.0)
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
	_integrate_old_house_visual()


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
	_zona_jalan_belakang = _make_zone("ZonaKeluarJalanUtama", Vector3(finish.x, 1.0, finish.y), Vector3(4.2, 3.0, 4.5), Callable(level_owner, "_on_backyard_exit"))



