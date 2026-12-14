extends "res://scripts/systems/GreyboxLevelBuilder.gd"

const BU_RATNA_HOUSE_SETBACK := Vector3(-4.5, 0.0, 0.0)

func _build_act() -> void:
	_build_bu_ratna_zone()

func _build_bu_ratna_zone() -> void:
	# Catat awal objek rumah utama agar hanya rumah dan compound yang digeser.
	# Hierarki node existing sengaja dipertahankan supaya NodePath dan integrasi gameplay tidak berubah.
	var first_house_child_index: int = get_child_count()

	# Rumah hadap ke arah jalan; akses terbuka dari jalan utama tanpa koridor maze.
	_make_box("LantaiRumahBuRatna", Vector3(0.0, -0.06, 0.0), Vector3(8.2, 0.18, 8.2), Color("#4a413c"), true)
	_make_box("DindingBaratBuRatna", Vector3(-4.0, 1.75, 0.0), Vector3(0.2, 3.5, 8.2), Color("#b8aa91"), true, "", "Periksa", null, "res://assets/textures/world/plaster_moss.png")
	_make_box("DindingUtaraBuRatna", Vector3(0.0, 1.75, -4.0), Vector3(8.2, 3.5, 0.2), Color("#b8aa91"), true, "", "Periksa", null, "res://assets/textures/world/plaster_moss.png")
	_make_box("DindingSelatanBuRatna", Vector3(0.0, 1.75, 4.0), Vector3(8.2, 3.5, 0.2), Color("#b8aa91"), true, "", "Periksa", null, "res://assets/textures/world/plaster_moss.png")
	# Dua bagian dinding depan menyisakan bukaan pintu selebar dua meter.
	_make_box("DindingDepanKiriBuRatna", Vector3(4.0, 1.75, -2.5), Vector3(0.2, 3.5, 3.0), Color("#b8aa91"), true, "", "Periksa", null, "res://assets/textures/world/plaster_moss.png")
	_make_box("DindingDepanKananBuRatna", Vector3(4.0, 1.75, 2.5), Vector3(0.2, 3.5, 3.0), Color("#b8aa91"), true, "", "Periksa", null, "res://assets/textures/world/plaster_moss.png")
	# Solid transom and narrow returns close the dark gaps around the entrance while preserving the door opening.
	_make_box("DindingAtasPintuBuRatna", Vector3(4.0, 2.92, 0.0), Vector3(0.22, 1.16, 2.05), Color("#ad9e87"), true, "", "Periksa", null, "res://assets/textures/world/plaster_moss.png")
	_make_visual_box("KusenPintuKiriBuRatna", Vector3(4.16, 1.12, -0.86), Vector3(0.18, 2.28, 0.12), Color("#49362b"), null, "res://assets/textures/world/weathered_wood.png")
	_make_visual_box("KusenPintuKananBuRatna", Vector3(4.16, 1.12, 0.86), Vector3(0.18, 2.28, 0.12), Color("#49362b"), null, "res://assets/textures/world/weathered_wood.png")
	_make_visual_box("LisAtasPintuBuRatna", Vector3(4.16, 2.28, 0.0), Vector3(0.18, 0.16, 1.72), Color("#49362b"), null, "res://assets/textures/world/weathered_wood.png")
	var atap_datar_bu_ratna := _make_box("AtapBuRatna", Vector3(0.0, 3.72, 0.0), Vector3(8.8, 0.42, 8.8), Color("#4b3028"), false, "", "Periksa", null, "res://assets/textures/world/terracotta_roof.png")
	atap_datar_bu_ratna.visible = false # Replaced by the gabled roof panels below.
	_make_box("TerasBuRatna", Vector3(5.0, -0.08, 0.0), Vector3(2.0, 0.16, 4.0), Color("#514844"), true, "", "Periksa", null, "res://assets/textures/world/stone_pavers.png")

	var door_pivot := Node3D.new()
	door_pivot.name = "PintuPivotBuRatna"
	door_pivot.position = Vector3(4.08, 0.0, -0.7)
	add_child(door_pivot)
	var door := _make_box("PintuBuRatna", Vector3(0.0, 1.1, 0.7), Vector3(0.18, 2.2, 1.4), Color("#4a2e1b"), true, "", "Periksa", door_pivot, "res://assets/textures/world/weathered_wood.png")
	door.set_script(DELIVERY_DOOR_SCRIPT)
	door.set("target_name", "Bu Ratna")

	for window_z: float in [-3.0, 3.0]:
		var window := MeshInstance3D.new()
		window.name = "JendelaDepanBuRatna_%s" % str(roundi(window_z))
		var window_mesh := BoxMesh.new()
		window_mesh.size = Vector3(0.06, 1.0, 1.0)
		window.mesh = window_mesh
		window.position = Vector3(4.12, 2.1, window_z)
		var window_material := _make_material(Color("#ffcf70"))
		window_material.emission_enabled = true
		window_material.emission = Color("#ffaa33")
		window_material.emission_energy_multiplier = 1.4
		window.material_override = window_material
		add_child(window)

	_make_visual_box("PapanNamaBuRatna", Vector3(4.2, 2.3, 0.0), Vector3(0.08, 0.52, 1.9), Color("#49362b"))
	for plaque_z: float in [-0.78, 0.78]:
		_make_visual_box("SekrupPapanBuRatna_%s" % plaque_z, Vector3(4.25, 2.3, plaque_z), Vector3(0.035, 0.045, 0.045), Color("#b29464"))
	var papan_tanda := _make_fixed_label("TulisanPapanBuRatna", "NO. 04  |  BU RATNA", Vector3(4.26, 2.3, 0.0), Color("#ffe7b3"), 0.005, 28)
	papan_tanda.rotation.y = PI * 0.5

	var porch_light := OmniLight3D.new()
	porch_light.name = "LampuTerasBuRatna"
	porch_light.position = Vector3(5.2, 2.8, 0.0)
	porch_light.light_color = Color("#ffaa44")
	porch_light.light_energy = 1.15
	porch_light.omni_range = 7.0
	porch_light.shadow_enabled = false
	add_child(porch_light)
	_make_visual_box("PapanGangHajiSomad", Vector3(5.48, 2.3, 3.5), Vector3(0.14, 0.78, 2.9), Color("#39443a"))
	for gang_sign_z: float in [2.45, 4.55]:
		_make_visual_box("TiangPapanGangHajiSomad_%s" % gang_sign_z, Vector3(5.36, 1.15, gang_sign_z), Vector3(0.16, 2.3, 0.16), Color("#493b30"))
		_make_visual_box("TapakPapanGangHajiSomad_%s" % gang_sign_z, Vector3(5.36, 0.08, gang_sign_z), Vector3(0.32, 0.16, 0.32), Color("#55504a"))
	var gang_sign_text := _make_fixed_label("TulisanPapanGangHajiSomad", "GANG HAJI SOMAD\nRUMAH NO. 04", Vector3(5.57, 2.3, 3.5), Color("#e7d6b7"), 0.0045, 22)
	gang_sign_text.rotation.y = PI * 0.5

	# Fasad, kusen, kanopi, dan interior rumah warga; pintu delivery tetap memakai pivot aslinya.
	_make_box("LisBawahRumahBuRatna", Vector3(0.0, 0.18, 0.0), Vector3(8.35, 0.36, 8.35), Color("#6a665b"), false)
	_make_box("KanopiTerasBuRatna", Vector3(5.15, 3.15, 0.0), Vector3(2.6, 0.16, 4.3), Color("#594334"), false)
	for porch_z in [-1.8, 1.8]:
		_make_visual_box("TiangKanopiBuRatna_%s" % porch_z, Vector3(6.18, 1.55, porch_z), Vector3(0.14, 3.1, 0.14), Color("#584435"))
	# Door decoration follows the delivery door pivot so the panel and handle swing with the door.
	_make_visual_box("PintuPanelBuRatna", Vector3(0.13, 1.1, 0.7), Vector3(0.09, 1.8, 1.1), Color("#5e3b28"), door_pivot, "res://assets/textures/world/weathered_wood.png")
	_make_visual_box("GagangPintuBuRatna", Vector3(0.2, 1.05, 0.34), Vector3(0.08, 0.14, 0.08), Color("#c19a58"), door_pivot)
	for window_z: float in [-3.0, 3.0]:
		_make_visual_box("KusenAtasBuRatna_%s" % window_z, Vector3(4.22, 2.66, window_z), Vector3(0.12, 0.12, 1.2), Color("#3d332d"))
		_make_visual_box("KusenBawahBuRatna_%s" % window_z, Vector3(4.22, 1.54, window_z), Vector3(0.12, 0.12, 1.2), Color("#3d332d"))
		_make_visual_box("AmbangJendelaBuRatna_%s" % window_z, Vector3(4.25, 1.48, window_z), Vector3(0.18, 0.16, 1.3), Color("#554339"))
		_make_visual_box("TiraiBuRatna_%s" % window_z, Vector3(4.16, 2.1, window_z), Vector3(0.04, 0.78, 0.72), Color("#7b6655"))
	_make_visual_box("KesetBuRatna", Vector3(5.0, 0.04, -0.72), Vector3(1.15, 0.07, 0.9), Color("#3b433f"))
	var bu_ratna_house_number := _make_fixed_label("NomorRumahBuRatna", "04", Vector3(4.36, 2.58, -0.7), Color("#f1d8a6"), 0.004, 28)
	bu_ratna_house_number.rotation.y = PI * 0.5
	for plant_z in [-2.3, 2.3]:
		_make_box("PotTerasBuRatna_%s" % plant_z, Vector3(6.0, 0.35, plant_z), Vector3(0.58, 0.7, 0.58), Color("#715344"), false)
		var plant := MeshInstance3D.new()
		plant.name = "TanamanTerasBuRatna_%s" % plant_z
		var plant_mesh := SphereMesh.new()
		plant_mesh.radius = 0.42
		plant_mesh.height = 0.72
		plant_mesh.radial_segments = 6
		plant_mesh.rings = 4
		plant.mesh = plant_mesh
		plant.position = Vector3(6.0, 0.86, plant_z)
		plant.material_override = _make_material(Color("#314c37"))
		add_child(plant)
	_make_box("RakSepatuBuRatna", Vector3(2.3, 0.42, 3.25), Vector3(1.2, 0.84, 0.42), Color("#514136"), false)
	_make_box("SofaRuangTamuBuRatna", Vector3(-1.8, 0.5, -1.2), Vector3(2.2, 1.0, 1.0), Color("#65564d"), false)
	_make_box("MejaTVBuRatna", Vector3(-2.5, 0.55, -3.0), Vector3(1.8, 0.9, 0.5), Color("#493a31"), false)
	_make_box("TVBuRatna", Vector3(-2.5, 1.38, -3.0), Vector3(1.4, 0.72, 0.2), Color("#11171b"), false)
	_make_light(Vector3(0.0, 2.8, -1.2), 0.42, Color("#f3c17a"), 6.0)
	_make_light(Vector3(-2.5, 1.5, -2.25), 0.18, Color("#7898c4"), 3.8)

	# Roof silhouette, fascia, rain gutter and downpipe make the house read as a finished village home.
	var roof_left := _make_visual_box("PanelAtapPelanaKiriBuRatna", Vector3(-2.15, 4.12, 0.0), Vector3(4.55, 0.18, 9.0), Color("#704438"), null, "res://assets/textures/world/terracotta_roof.png")
	roof_left.rotation.z = deg_to_rad(15.5)
	var roof_right := _make_visual_box("PanelAtapPelanaKananBuRatna", Vector3(2.15, 4.12, 0.0), Vector3(4.55, 0.18, 9.0), Color("#704438"), null, "res://assets/textures/world/terracotta_roof.png")
	roof_right.rotation.z = deg_to_rad(-15.5)
	for tile_index in range(6):
		var tile_x_left: float = -3.8 + float(tile_index) * 0.7
		var tile_y_left: float = 4.12 + tan(deg_to_rad(15.5)) * (tile_x_left + 2.15) + 0.105
		var left_tile_ridge := _make_visual_box("RusukGentengKiriBuRatna_%d" % tile_index, Vector3(tile_x_left, tile_y_left, 0.0), Vector3(0.045, 0.035, 8.88), Color("#624036"))
		left_tile_ridge.rotation.z = deg_to_rad(15.5)
		var tile_x_right: float = 0.3 + float(tile_index) * 0.7
		var tile_y_right: float = 4.12 - tan(deg_to_rad(15.5)) * (tile_x_right - 2.15) + 0.105
		var right_tile_ridge := _make_visual_box("RusukGentengKananBuRatna_%d" % tile_index, Vector3(tile_x_right, tile_y_right, 0.0), Vector3(0.045, 0.035, 8.88), Color("#624036"))
		right_tile_ridge.rotation.z = deg_to_rad(-15.5)
	_make_visual_box("NokAtapBuRatna", Vector3(0.0, 4.72, 0.0), Vector3(0.2, 0.2, 9.15), Color("#49332d"), null, "res://assets/textures/world/weathered_wood.png")
	for fascia_z in [-4.48, 4.48]:
		_make_visual_box("LisSegitigaAtapBuRatna_%s" % fascia_z, Vector3(0.0, 3.92, fascia_z), Vector3(8.9, 0.2, 0.16), Color("#493b34"), null, "res://assets/textures/world/weathered_wood.png")
	_make_visual_box("TalangAirBuRatna", Vector3(4.38, 3.63, 0.0), Vector3(0.14, 0.12, 8.6), Color("#3c4242"))
	_make_visual_box("PipaAirBuRatna", Vector3(4.37, 1.82, 4.12), Vector3(0.12, 3.5, 0.12), Color("#414849"))
	_make_visual_box("TanggaTerasBuRatna", Vector3(6.12, -0.04, 0.0), Vector3(0.48, 0.12, 2.0), Color("#69645a"), null, "res://assets/textures/world/concrete_worn.png")
	_make_visual_box("PelataranDepanBuRatna", Vector3(6.5, -0.04, 0.0), Vector3(3.0, 0.14, 4.8), Color("#4b4b47"), null, "res://assets/textures/world/stone_pavers.png")
	_make_visual_box("LisFasadAtasBuRatna", Vector3(4.16, 3.42, 0.0), Vector3(0.18, 0.16, 8.15), Color("#5a4638"), null, "res://assets/textures/world/weathered_wood.png")
	_make_visual_box("ListPlafonSampingBuRatna", Vector3(0.0, 3.35, -4.08), Vector3(8.0, 0.14, 0.18), Color("#584638"), null, "res://assets/textures/world/weathered_wood.png")
	_make_visual_box("LampuKapBuRatna", Vector3(5.05, 2.65, -0.7), Vector3(0.32, 0.16, 0.34), Color("#f6d39a"))
	for window_z: float in [-3.0, 3.0]:
		for grille_z in [-0.28, 0.0, 0.28]:
			_make_visual_box("JerujiJendelaBuRatna_%s_%s" % [window_z, grille_z], Vector3(4.27, 2.1, window_z + grille_z), Vector3(0.07, 0.88, 0.045), Color("#55463b"))
		_make_visual_box("PalangJendelaBuRatna_%s" % window_z, Vector3(4.27, 2.1, window_z), Vector3(0.07, 0.045, 1.0), Color("#55463b"))
		for shutter_side: float in [-1.0, 1.0]:
			var shutter_z: float = window_z + shutter_side * 0.25
			_make_visual_box("DaunJendelaTertutupBuRatna_%s_%d" % [window_z, int(shutter_side)], Vector3(4.35, 2.1, shutter_z), Vector3(0.09, 0.96, 0.49), Color("#594235"))
			for slat_index in range(4):
				var shutter_y := 1.76 + float(slat_index) * 0.22
				_make_visual_box("BilahJendelaTertutupBuRatna_%s_%d_%d" % [window_z, int(shutter_side), slat_index], Vector3(4.405, shutter_y, shutter_z), Vector3(0.025, 0.045, 0.45), Color("#76553e"))
		_make_visual_box("KaitJendelaTertutupBuRatna_%s" % window_z, Vector3(4.43, 2.1, window_z), Vector3(0.03, 0.12, 0.06), Color("#b29464"))

	# Bu Ratna stands just inside the front room and becomes visible during the door-opening beat.
	var bu_ratna: Node3D = CHARACTER_FACTORY.create_humanoid(self, "NPC_BuRatna", Color("#6f5949"), Color("#b88367"), Color("#28201c"), Color("#c69c68"), true, 1, 0.95)
	bu_ratna.add_to_group("npc_bu_ratna")
	bu_ratna.position = Vector3(2.25, 0.0, -0.55)
	bu_ratna.rotation.y = deg_to_rad(-90.0)
	var ratna_torso: Node3D = bu_ratna.call("get_torso_pivot") as Node3D
	_make_visual_box("CelemekBuRatna", Vector3(0.0, 0.2, -0.18), Vector3(0.34, 0.48, 0.035), Color("#55473a"), ratna_torso)
	_make_visual_box("SakuCelemekBuRatna", Vector3(0.0, 0.15, -0.204), Vector3(0.18, 0.12, 0.018), Color("#b39b76"), ratna_torso)
	var bu_ratna_name := Label3D.new()
	bu_ratna_name.name = "NamaNPCBuRatna"
	bu_ratna_name.text = "BU RATNA"
	bu_ratna_name.position = Vector3(2.25, 2.15, -0.55)
	bu_ratna_name.pixel_size = 0.003
	bu_ratna_name.font_size = 16
	bu_ratna_name.modulate = Color("#e6d7bf")
	bu_ratna_name.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(bu_ratna_name)

	# Living-room furniture is built from separate visual pieces, not large placeholder blocks.
	_make_visual_box("BantalanSofaBuRatna", Vector3(-1.8, 1.04, -1.2), Vector3(1.55, 0.16, 0.78), Color("#817064"))
	for arm_x in [-2.78, -0.82]:
		_make_visual_box("SandaranLenganSofaBuRatna_%s" % arm_x, Vector3(arm_x, 0.78, -1.2), Vector3(0.22, 0.54, 0.98), Color("#57483f"))
	for foot_x in [-2.58, -1.02]:
		for foot_z in [-1.56, -0.84]:
			_make_visual_box("KakiSofaBuRatna_%s_%s" % [foot_x, foot_z], Vector3(foot_x, 0.12, foot_z), Vector3(0.12, 0.24, 0.12), Color("#382d28"))
	_make_visual_box("BantalSofaKiriBuRatna", Vector3(-2.28, 1.16, -1.3), Vector3(0.46, 0.32, 0.48), Color("#8c7867"))
	_make_visual_box("BantalSofaKananBuRatna", Vector3(-1.35, 1.16, -1.3), Vector3(0.46, 0.32, 0.48), Color("#796b60"))
	_make_visual_box("KarpetRuangTamuBuRatna", Vector3(-0.55, 0.025, 0.55), Vector3(3.2, 0.035, 2.3), Color("#58453f"))
	_make_visual_box("MejaKopiBuRatna", Vector3(-0.45, 0.48, 0.55), Vector3(1.35, 0.12, 0.78), Color("#543d2e"), null, "res://assets/textures/world/weathered_wood.png")
	for table_x in [-0.98, 0.08]:
		for table_z in [0.27, 0.83]:
			_make_visual_box("KakiMejaKopiBuRatna_%s_%s" % [table_x, table_z], Vector3(table_x, 0.24, table_z), Vector3(0.1, 0.48, 0.1), Color("#3f3029"))
	_make_visual_box("MajalahMejaKopiBuRatna", Vector3(-0.62, 0.56, 0.54), Vector3(0.42, 0.025, 0.3), Color("#a18b68"))
	_make_visual_box("RemoteTVBuRatna", Vector3(-0.12, 0.57, 0.62), Vector3(0.2, 0.035, 0.07), Color("#282a2d"))
	var tv_screen := _make_visual_box("LayarTVBuRatna", Vector3(-2.5, 1.38, -2.885), Vector3(1.26, 0.58, 0.018), Color("#526f91"))
	var tv_screen_material := tv_screen.material_override as StandardMaterial3D
	tv_screen_material.emission_enabled = true
	tv_screen_material.emission = Color("#547aa4")
	tv_screen_material.emission_energy_multiplier = 0.55
	_make_visual_box("LampuIndikatorTVBuRatna", Vector3(-2.12, 1.12, -2.86), Vector3(0.035, 0.025, 0.015), Color("#b73e32"))
	for drawer_y in [0.36, 0.66]:
		_make_visual_box("LaciMejaTVBuRatna_%s" % drawer_y, Vector3(-2.5, drawer_y, -2.73), Vector3(1.55, 0.22, 0.035), Color("#604938"))
	_make_visual_box("FotoKeluargaBuRatna", Vector3(-3.84, 2.15, -1.85), Vector3(0.07, 0.72, 0.56), Color("#473a32"))
	_make_visual_box("IsiFotoKeluargaBuRatna", Vector3(-3.79, 2.15, -1.85), Vector3(0.018, 0.58, 0.42), Color("#8d806c"))
	_make_visual_box("JamDindingBuRatna", Vector3(-3.84, 2.65, 1.65), Vector3(0.08, 0.54, 0.54), Color("#52473c"))
	_make_visual_box("PiringJamBuRatna", Vector3(-3.79, 2.65, 1.65), Vector3(0.02, 0.42, 0.42), Color("#d6c7a7"))
	_make_visual_box("SepatuTerasKiriBuRatna", Vector3(2.0, 0.11, 3.2), Vector3(0.28, 0.1, 0.42), Color("#24282a"))
	_make_visual_box("SepatuTerasKananBuRatna", Vector3(2.4, 0.11, 3.2), Vector3(0.28, 0.1, 0.42), Color("#302a27"))
	# Household utility details add lived-in character without changing the house footprint or doorway.
	_make_visual_box("MeteranListrikBuRatna", Vector3(-4.16, 1.28, -2.9), Vector3(0.075, 0.5, 0.34), Color("#555b58"), null, "res://assets/textures/world/concrete_worn.png")
	_make_visual_box("PanelMeteranListrikBuRatna", Vector3(-4.205, 1.3, -2.9), Vector3(0.025, 0.36, 0.24), Color("#252b2c"))
	_make_visual_box("PipaListrikVertikalBuRatna", Vector3(-4.17, 2.05, -2.9), Vector3(0.045, 1.05, 0.045), Color("#353b3a"))
	_make_visual_box("PipaListrikHorizontalBuRatna", Vector3(-4.17, 2.55, -2.9), Vector3(0.045, 0.045, 0.48), Color("#353b3a"))
	_make_visual_box("TatakanGelasMejaBuRatna", Vector3(-0.9, 0.57, 0.81), Vector3(0.48, 0.025, 0.26), Color("#9b8668"))
	_make_visual_box("TekoTehBuRatna", Vector3(-0.99, 0.69, 0.81), Vector3(0.18, 0.22, 0.18), Color("#776b5c"))
	_make_visual_box("GagangTekoTehBuRatna", Vector3(-0.86, 0.7, 0.81), Vector3(0.035, 0.12, 0.12), Color("#574c40"))
	for cup_index in range(2):
		var cup_z: float = 0.76 + float(cup_index) * 0.1
		_make_visual_box("GelasTehBuRatna_%d" % cup_index, Vector3(-0.72, 0.65, cup_z), Vector3(0.08, 0.12, 0.08), Color("#b8a88a"))

	_build_ratna_compound_fence()
	_build_ratna_surface_and_interior_details()

	# Geser semua node 3D tingkat atas yang dibuat untuk rumah utama dan compound.
	# Anak bersarang (pintu pada pivot, dekorasi pada NPC, dan collider pagar) ikut bergerak bersama.
	# Nama dan NodePath lama tetap utuh karena tidak ada reparenting.
	var generated_children: Array[Node] = get_children()
	for child_index in range(first_house_child_index, generated_children.size()):
		var house_piece := generated_children[child_index] as Node3D
		if house_piece == null:
			continue
		# Papan Gang tetap menjadi penanda di mulut akses, bukan ikut masuk ke halaman rumah.
		if house_piece.name == "PapanGangHajiSomad" or house_piece.name == "TulisanPapanGangHajiSomad":
			continue
		if house_piece.name.begins_with("TiangPapanGangHajiSomad_") or house_piece.name.begins_with("TapakPapanGangHajiSomad_"):
			continue
		house_piece.position += BU_RATNA_HOUSE_SETBACK

	# Rumah-rumah kontrakan dan properti gang dibangun setelah offset diterapkan, sehingga tetap di tempat.
	_build_ratna_alley_details()


func _build_ratna_compound_fence() -> void:
	# Pagar mengikuti halaman yang sudah ada; bukaan tengah 2.2 m sejajar pintu dan jalur paving.
	var fence_collision_root := Node3D.new()
	fence_collision_root.name = "CollisionPagarBuRatna"
	add_child(fence_collision_root)
	for side: float in [-1.0, 1.0]:
		var side_z: float = side * 2.85
		_make_visual_box("DindingPagarSampingBuRatna_%s" % side, Vector3(6.675, 0.35, side_z), Vector3(3.35, 0.7, 0.16), Color("#5d5b55"), null, "res://assets/textures/world/concrete_worn.png")
		_add_ratna_fence_collision("CollisionPagarSampingBuRatna_%s" % side, Vector3(6.675, 0.35, side_z), Vector3(3.35, 0.7, 0.16), fence_collision_root)
		for post_x: float in [5.0, 6.675, 8.35]:
			_make_visual_box("PilarPagarSampingBuRatna_%s_%s" % [side, post_x], Vector3(post_x, 0.62, side_z), Vector3(0.2, 1.24, 0.22), Color("#777166"), null, "res://assets/textures/world/concrete_worn.png")
		for bar_index in range(7):
			var bar_x: float = 5.22 + float(bar_index) * 0.48
			_make_visual_box("JerujiPagarSampingBuRatna_%s_%d" % [side, bar_index], Vector3(bar_x, 1.0, side_z), Vector3(0.045, 0.62, 0.045), Color("#393d3e"))
		_make_visual_box("RelAtasPagarSampingBuRatna_%s" % side, Vector3(6.675, 1.31, side_z), Vector3(3.35, 0.07, 0.07), Color("#484b4a"))

	for side: float in [-1.0, 1.0]:
		var segment_z: float = side * 1.975
		_make_visual_box("DindingPagarDepanBuRatna_%s" % side, Vector3(8.35, 0.35, segment_z), Vector3(0.16, 0.7, 1.75), Color("#5d5b55"), null, "res://assets/textures/world/concrete_worn.png")
		_add_ratna_fence_collision("CollisionPagarDepanBuRatna_%s" % side, Vector3(8.35, 0.35, segment_z), Vector3(0.16, 0.7, 1.75), fence_collision_root)
		for bar_index in range(4):
			var bar_z: float = side * (1.25 + float(bar_index) * 0.43)
			_make_visual_box("JerujiPagarDepanBuRatna_%s_%d" % [side, bar_index], Vector3(8.35, 1.0, bar_z), Vector3(0.045, 0.62, 0.045), Color("#393d3e"))
		_make_visual_box("RelAtasPagarDepanBuRatna_%s" % side, Vector3(8.35, 1.31, segment_z), Vector3(0.07, 0.07, 1.75), Color("#484b4a"))
		_make_visual_box("PilarGerbangBuRatna_%s" % side, Vector3(8.35, 0.62, side * 1.1), Vector3(0.22, 1.24, 0.22), Color("#777166"), null, "res://assets/textures/world/concrete_worn.png")
		# Daun gerbang terbuka menempel ke sisi luar bukaan; jalur tengah tidak terhalang.
		var gate_z: float = side * 1.1
		for rail_y: float in [0.18, 1.02]:
			_make_visual_box("RelGerbangBuRatna_%s_%s" % [side, rail_y], Vector3(7.78, rail_y, gate_z), Vector3(1.14, 0.06, 0.06), Color("#45494a"))
		for picket_index in range(5):
			var picket_x: float = 7.25 + float(picket_index) * 0.265
			_make_visual_box("JerujiGerbangBuRatna_%s_%d" % [side, picket_index], Vector3(picket_x, 0.6, gate_z), Vector3(0.045, 0.86, 0.045), Color("#45494a"))
		for hinge_y: float in [0.22, 0.94]:
			_make_visual_box("EngselGerbangBuRatna_%s_%s" % [side, hinge_y], Vector3(8.28, hinge_y, gate_z), Vector3(0.1, 0.12, 0.12), Color("#a18458"))


func _add_ratna_fence_collision(collision_name: String, pos: Vector3, size: Vector3, parent: Node3D) -> void:
	var body := StaticBody3D.new()
	body.name = collision_name
	body.position = pos
	body.collision_layer = 1
	body.collision_mask = 1
	var shape_node := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	shape_node.shape = shape
	body.add_child(shape_node)
	parent.add_child(body)


func _build_ratna_surface_and_interior_details() -> void:
	# Sambungan paving dan noda dinding hanya mesh visual agar collider lantai/rumah tetap seperti sebelumnya.
	for paver_x: float in [5.75, 6.5, 7.25]:
		_make_visual_box("SambunganPelataranBuRatna_%s" % paver_x, Vector3(paver_x, 0.034, 0.0), Vector3(0.018, 0.008, 4.62), Color("#333638"))
	for stain_z: float in [-3.55, 3.55]:
		_make_visual_box("NodaLembapFasadBuRatna_%s" % stain_z, Vector3(4.115, 0.63, stain_z), Vector3(0.025, 0.46, 0.5), Color("#686657"), null, "res://assets/textures/world/plaster_moss.png")
	for stain_z: float in [-2.0, 0.0, 2.0]:
		_make_visual_box("NodaDindingSampingBuRatna_%s" % stain_z, Vector3(-4.115, 0.58, stain_z), Vector3(0.025, 0.42, 0.62), Color("#626354"), null, "res://assets/textures/world/plaster_moss.png")

	# Membuat sofa yang sudah ada lebih terbaca sebagai furnitur kain tanpa mengubah footprint-nya.
	_make_visual_box("SandaranSofaBuRatna", Vector3(-1.8, 0.94, -0.69), Vector3(1.62, 0.72, 0.2), Color("#67584f"))
	_make_visual_box("BantalanSandaranSofaKiriBuRatna", Vector3(-2.23, 1.0, -0.565), Vector3(0.72, 0.52, 0.08), Color("#817064"))
	_make_visual_box("BantalanSandaranSofaKananBuRatna", Vector3(-1.37, 1.0, -0.565), Vector3(0.72, 0.52, 0.08), Color("#76665c"))
	_make_visual_box("AntenaTVBuRatna_Kiri", Vector3(-2.72, 1.84, -3.08), Vector3(0.035, 0.34, 0.035), Color("#5f6260"))
	_make_visual_box("AntenaTVBuRatna_Kanan", Vector3(-2.28, 1.84, -3.08), Vector3(0.035, 0.34, 0.035), Color("#5f6260"))
	_make_visual_box("PalangAntenaTVBuRatna", Vector3(-2.5, 2.02, -3.08), Vector3(0.5, 0.035, 0.035), Color("#5f6260"))
	for family_member: int in range(3):
		var photo_z: float = -2.03 + float(family_member) * 0.18
		var photo_height: float = 2.24 if family_member == 1 else 2.18
		var head := MeshInstance3D.new()
		head.name = "SiluetFotoKeluargaBuRatna_%d" % family_member
		var head_mesh := SphereMesh.new()
		head_mesh.radius = 0.055
		head_mesh.height = 0.11
		head_mesh.radial_segments = 6
		head_mesh.rings = 3
		head.mesh = head_mesh
		head.position = Vector3(-3.75, photo_height, photo_z)
		head.material_override = _make_material(Color("#433b35"))
		add_child(head)
		_make_visual_box("BadanFotoKeluargaBuRatna_%d" % family_member, Vector3(-3.75, photo_height - 0.12, photo_z), Vector3(0.12, 0.18, 0.08), Color("#51463d"))


func _build_ratna_alley_details() -> void:
	# Rumah utama tetap 8,2 x 8,2 m; kontrakan tambahan mengisi gang di sisi jalan akses.
	var unit_names: Array[String] = ["KontrakanGang03", "KontrakanGang05", "KontrakanGang06", "KontrakanGang07"]
	var unit_numbers: Array[String] = ["03", "05", "06", "07"]
	# Posisi lokal dibatasi agar rumah terluar tetap di luar badan jalan dan trotoar utama.
	# Rumah pada x=25.5 sebelumnya berada di world x=-4.5, sehingga massanya memotong aspal.
	var unit_positions: Array[Vector3] = [
		Vector3(8.5, 0.0, 5.9),
		Vector3(17.5, 0.0, 5.9),
		Vector3(10.5, 0.0, -5.9),
		Vector3(19.5, 0.0, -5.9)
	]
	for unit_index in range(unit_positions.size()):
		_build_ratna_alley_house(unit_names[unit_index], unit_numbers[unit_index], unit_positions[unit_index], unit_index)

	# Permukaan jalan gang hanya menerima detail visual; jalur AksesBuRatna dan collider-nya tetap utuh.
	var puddle_positions: Array[Vector3] = [
		Vector3(11.4, 0.013, -0.7),
		Vector3(17.8, 0.013, 0.9),
		Vector3(24.2, 0.013, -0.4)
	]
	for puddle_index in range(puddle_positions.size()):
		var puddle := _make_visual_box("GenanganGangBuRatna_%d" % puddle_index, puddle_positions[puddle_index], Vector3(1.15, 0.012, 0.38), Color("#4d5050"), null, "res://assets/textures/world/asphalt_wet.png")
		puddle.rotation.y = -0.2 + float(puddle_index) * 0.18
		var puddle_material := puddle.material_override as StandardMaterial3D
		if puddle_material != null:
			puddle_material.roughness = 0.26
			puddle_material.metallic = 0.08

	# Thin paving joints and edge drains make the access read as a maintained residential gang.
	for seam_index in range(8):
		var seam_x: float = 9.0 + float(seam_index) * 1.9
		_make_visual_box("NatPavingGangBuRatna_%02d" % seam_index, Vector3(seam_x, 0.018, 0.0), Vector3(0.025, 0.012, 6.5), Color("#323638"))
	# Drains are segmented between porch/step footprints rather than running through resident entrances.
	var drain_sections: Array[Vector3] = [
		Vector3(12.5, 4.0, 1.0),
		Vector3(22.5, 4.0, 1.0),
		Vector3(15.0, 3.0, -1.0),
		Vector3(24.0, 2.0, -1.0)
	]
	for drain_index in range(drain_sections.size()):
		var section: Vector3 = drain_sections[drain_index]
		var drain_z: float = section.z * 3.23
		_make_visual_box("SaluranTepiGangBuRatna_%d" % (drain_index + 1), Vector3(section.x, 0.02, drain_z), Vector3(section.y, 0.025, 0.16), Color("#343a3a"), null, "res://assets/textures/world/concrete_worn.png")
		var grate_count: int = maxi(1, int(floor(section.y / 1.05)))
		for grate_index in range(grate_count):
			var grate_x: float = section.x - section.y * 0.5 + 0.52 + float(grate_index) * 1.05
			_make_visual_box("KisiSaluranGangBuRatna_%d_%d" % [drain_index + 1, grate_index], Vector3(grate_x, 0.038, drain_z), Vector3(0.62, 0.018, 0.12), Color("#202729"))

	# Satu lampu dinding menerangi gang dengan pool cahaya kecil agar tetap terasa malam.
	_make_visual_box("RumahLampuGangHajiSomad", Vector3(21.0, 3.15, 3.66), Vector3(0.26, 0.34, 0.18), Color("#e5bd79"))
	var alley_light := OmniLight3D.new()
	alley_light.name = "LampuGangHajiSomad"
	alley_light.position = Vector3(21.0, 2.9, 2.9)
	alley_light.light_color = Color("#d99a58")
	alley_light.light_energy = 0.48
	alley_light.omni_range = 6.0
	alley_light.shadow_enabled = false
	add_child(alley_light)

	# Kabel melintang dengan sedikit lendut memberi siluet gang permukiman Indonesia.
	for cable_index in range(3):
		var cable_x: float = 10.0 + float(cable_index) * 8.0
		var cable_left := Vector3(cable_x, 5.55, -4.1)
		var cable_center := Vector3(cable_x, 5.12, 0.0)
		var cable_right := Vector3(cable_x, 5.55, 4.1)
		_add_ratna_alley_cable("KabelGang_%dA" % cable_index, cable_left, cable_center)
		_add_ratna_alley_cable("KabelGang_%dB" % cable_index, cable_center, cable_right)

	# Jemuran kecil di sela kontrakan menambah ciri hunian tanpa menjorok ke lintasan.
	_make_visual_box("TaliJemuranGangBuRatna", Vector3(18.7, 2.65, -3.59), Vector3(1.8, 0.025, 0.025), Color("#34383a"))
	var laundry_colors: Array[Color] = [Color("#696354"), Color("#555a5c"), Color("#7a5142")]
	for laundry_index in range(laundry_colors.size()):
		var laundry_x: float = 18.1 + float(laundry_index) * 0.58
		_make_visual_box("KainJemuranGang_%d" % laundry_index, Vector3(laundry_x, 2.28, -3.6), Vector3(0.38, 0.72, 0.035), laundry_colors[laundry_index])


func _build_ratna_alley_house(house_name: String, house_number: String, house_position: Vector3, variation_index: int) -> void:
	var house := Node3D.new()
	house.name = house_name
	house.position = house_position
	# Semua fasad menghadap ke tengah gang, bukan ke luar kavling.
	house.rotation.y = PI if house_position.z > 0.0 else 0.0
	add_child(house)

	var wall_colors: Array[Color] = [Color("#8d8575"), Color("#797d70"), Color("#927e69"), Color("#77736b")]
	var wall_color: Color = wall_colors[variation_index % wall_colors.size()]
	_make_box("MassaKontrakan", Vector3(0.0, 1.6, 0.0), Vector3(5.45, 3.2, 4.35), wall_color, true, "", "Periksa", house, "res://assets/textures/world/plaster_moss.png")
	_make_visual_box("PlintBetonKontrakan", Vector3(0.0, 0.19, 0.0), Vector3(5.62, 0.38, 4.5), Color("#555650"), house, "res://assets/textures/world/concrete_worn.png")

	# Pintu dan jendela hanya dekorasi; rumah set dressing memakai satu collision sederhana pada massa utamanya.
	_make_visual_box("DaunPintuKontrakan", Vector3(0.0, 1.05, 2.22), Vector3(1.02, 2.08, 0.075), Color("#49372d"), house, "res://assets/textures/world/weathered_wood.png")
	for frame_x: float in [-0.58, 0.58]:
		_make_visual_box("KusenPintuKontrakan_%s" % frame_x, Vector3(frame_x, 1.1, 2.27), Vector3(0.12, 2.28, 0.09), Color("#302a27"), house, "res://assets/textures/world/weathered_wood.png")
	_make_visual_box("LisAtasPintuKontrakan", Vector3(0.0, 2.23, 2.27), Vector3(1.28, 0.14, 0.09), Color("#302a27"), house, "res://assets/textures/world/weathered_wood.png")
	_make_visual_box("GagangPintuKontrakan", Vector3(0.34, 1.02, 2.28), Vector3(0.055, 0.14, 0.04), Color("#b28b4e"), house)
	for window_index in range(2):
		var window_x: float = -1.72 + float(window_index) * 3.44
		var glass_material := _make_material(Color("#332c29") if variation_index % 2 == 0 else Color("#171e22"))
		if variation_index % 2 == 0:
			glass_material.emission_enabled = true
			glass_material.emission = Color("#7d5436")
			glass_material.emission_energy_multiplier = 0.22
		var glass := MeshInstance3D.new()
		glass.name = "KacaKontrakan_%d" % window_index
		var glass_mesh := BoxMesh.new()
		glass_mesh.size = Vector3(1.05, 1.05, 0.035)
		glass.mesh = glass_mesh
		glass.position = Vector3(window_x, 1.85, 2.205)
		glass.material_override = glass_material
		house.add_child(glass)
		for frame_side: float in [-1.0, 1.0]:
			_make_visual_box("KusenJendelaKontrakan_%d_%s" % [window_index, frame_side], Vector3(window_x + frame_side * 0.58, 1.85, 2.24), Vector3(0.09, 1.28, 0.08), Color("#40352e"), house)
		_make_visual_box("AmbangJendelaKontrakan_%d" % window_index, Vector3(window_x, 1.2, 2.24), Vector3(1.28, 0.12, 0.08), Color("#514237"), house)
		for grille_offset: float in [-0.24, 0.24]:
			_make_visual_box("JerujiJendelaKontrakan_%d_%s" % [window_index, grille_offset], Vector3(window_x + grille_offset, 1.85, 2.27), Vector3(0.035, 0.98, 0.045), Color("#3f4140"), house)
		_make_visual_box("PalangJendelaKontrakan_%d" % window_index, Vector3(window_x, 1.85, 2.27), Vector3(0.045, 0.035, 0.045), Color("#3f4140"), house)

	var number_plaque := _make_visual_box("PapanNomorKontrakan", Vector3(0.0, 2.62, 2.23), Vector3(0.9, 0.28, 0.05), Color("#383b39"), house)
	var number_material := number_plaque.material_override as StandardMaterial3D
	if number_material != null:
		number_material.emission_enabled = true
		number_material.emission = Color("#8d7250")
		number_material.emission_energy_multiplier = 0.12
	_make_fixed_label("TulisanNomorKontrakan", "KONTRAKAN NO. %s" % house_number, Vector3(0.0, 2.63, 2.265), Color("#cbb99a"), 0.0032, 16, house)

	var roof_angle: float = deg_to_rad(22.0)
	var roof_colors: Array[Color] = [Color("#704439"), Color("#57443e"), Color("#805043"), Color("#654238")]
	var roof_color: Color = roof_colors[variation_index % roof_colors.size()]
	var roof_front := _make_visual_box("AtapGentengDepan", Vector3(0.0, 3.66, 1.0), Vector3(5.8, 0.18, 2.9), roof_color, house, "res://assets/textures/world/terracotta_roof.png")
	roof_front.rotation.x = roof_angle
	var roof_back := _make_visual_box("AtapGentengBelakang", Vector3(0.0, 3.66, -1.0), Vector3(5.8, 0.18, 2.9), roof_color.darkened(0.08), house, "res://assets/textures/world/terracotta_roof.png")
	roof_back.rotation.x = -roof_angle
	_make_visual_box("NokGentengKontrakan", Vector3(0.0, 4.18, 0.0), Vector3(5.95, 0.18, 0.2), Color("#49332d"), house, "res://assets/textures/world/weathered_wood.png")
	for eave_side: float in [-1.0, 1.0]:
		_make_visual_box("LisAtapKontrakan_%s" % eave_side, Vector3(0.0, 3.13, eave_side * 2.25), Vector3(5.82, 0.16, 0.14), Color("#463832"), house)
	for course_index in range(5):
		var front_z: float = 0.12 + float(course_index) * 0.43
		var front_y: float = 3.66 - tan(roof_angle) * (front_z - 1.0) + 0.1
		var front_course := _make_visual_box("GarisGentengDepan_%d" % course_index, Vector3(0.0, front_y, front_z), Vector3(5.62, 0.035, 0.045), Color("#86503e"), house)
		front_course.rotation.x = roof_angle
		var back_z: float = -0.12 - float(course_index) * 0.43
		var back_y: float = 3.66 + tan(roof_angle) * (back_z + 1.0) + 0.1
		var back_course := _make_visual_box("GarisGentengBelakang_%d" % course_index, Vector3(0.0, back_y, back_z), Vector3(5.62, 0.035, 0.045), Color("#80503f"), house)
		back_course.rotation.x = -roof_angle

	_build_ratna_alley_house_details(house, variation_index)


func _build_ratna_alley_house_details(house: Node3D, variation_index: int) -> void:
	# Compact porch detailing is mirrored automatically by the house's existing Y rotation.
	_make_visual_box("KanopiTerasKontrakan", Vector3(0.0, 3.03, 2.61), Vector3(2.35, 0.13, 0.86), Color("#554238"), house, "res://assets/textures/world/weathered_wood.png")
	for bracket_side: float in [-1.0, 1.0]:
		var bracket := _make_visual_box("SikuKanopiKontrakan_%s" % int(bracket_side), Vector3(bracket_side * 0.91, 2.82, 2.34), Vector3(0.09, 0.42, 0.09), Color("#49372e"), house)
		bracket.rotation.x = deg_to_rad(-24.0)
	_make_visual_box("TanggaTerasKontrakan", Vector3(0.0, 0.08, 2.48), Vector3(1.62, 0.16, 0.48), Color("#62615a"), house, "res://assets/textures/world/concrete_worn.png")
	_make_visual_box("KesetTerasKontrakan", Vector3(0.0, 0.025, 2.82), Vector3(0.82, 0.035, 0.34), Color("#3b403d"), house)

	# Small planters sit to the sides of the door and leave the center approach clear.
	for plant_side: float in [-1.0, 1.0]:
		var pot_x: float = plant_side * 1.58
		_make_visual_box("PotTanamanKontrakan_%s" % int(plant_side), Vector3(pot_x, 0.24, 2.53), Vector3(0.42, 0.48, 0.42), Color("#765545"), house)
		var foliage := MeshInstance3D.new()
		foliage.name = "DaunPotKontrakan_%s" % int(plant_side)
		var foliage_mesh := SphereMesh.new()
		foliage_mesh.radius = 0.31
		foliage_mesh.height = 0.48
		foliage_mesh.radial_segments = 6
		foliage_mesh.rings = 4
		foliage.mesh = foliage_mesh
		foliage.position = Vector3(pot_x, 0.64, 2.53)
		foliage.material_override = _make_material(Color("#304b37") if variation_index % 2 == 0 else Color("#3b5038"))
		house.add_child(foliage)

	# Curtain panels sit behind the glass; they do not cover the existing window grilles.
	for window_index in range(2):
		var window_x: float = -1.72 + float(window_index) * 3.44
		for curtain_side: float in [-1.0, 1.0]:
			_make_visual_box("TiraiKontrakan_%d_%s" % [window_index, int(curtain_side)], Vector3(window_x + curtain_side * 0.31, 1.83, 2.235), Vector3(0.34, 0.88, 0.025), Color("#665548") if variation_index % 2 == 0 else Color("#4c4f4b"), house)
		_make_visual_box("RelTiraiKontrakan_%d" % window_index, Vector3(window_x, 2.36, 2.235), Vector3(1.08, 0.035, 0.035), Color("#4a4038"), house)

	# A compact wall lantern and restrained point lights create deliberately varied occupancy.
	var lantern := _make_visual_box("LampuTerasKontrakan", Vector3(1.03, 2.68, 2.29), Vector3(0.22, 0.28, 0.14), Color("#c39a60"), house)
	var lantern_material := lantern.material_override as StandardMaterial3D
	if lantern_material != null and variation_index in [0, 3]:
		lantern_material.emission_enabled = true
		lantern_material.emission = Color("#ffbd72")
		lantern_material.emission_energy_multiplier = 0.65
	if variation_index in [0, 3]:
		var porch_light := OmniLight3D.new()
		porch_light.name = "CahayaTerasKontrakan"
		porch_light.position = Vector3(1.03, 2.58, 2.52)
		porch_light.light_color = Color("#eab77b")
		porch_light.light_energy = 0.28 if variation_index == 0 else 0.2
		porch_light.omni_range = 4.0
		porch_light.shadow_enabled = false
		house.add_child(porch_light)

	# Electrical meter, conduit and side-mounted AC unit add believable residential services.
	_make_visual_box("MeteranKontrakan", Vector3(-2.79, 1.42, 1.25), Vector3(0.12, 0.42, 0.34), Color("#515754"), house)
	_make_visual_box("PanelMeteranKontrakan", Vector3(-2.86, 1.43, 1.25), Vector3(0.035, 0.28, 0.23), Color("#282e2f"), house)
	_make_visual_box("PipaListrikKontrakan", Vector3(-2.79, 1.91, 1.25), Vector3(0.045, 0.62, 0.045), Color("#3b4140"), house)
	var ac_side: float = 1.0 if variation_index % 2 == 0 else -1.0
	_make_visual_box("UnitACKontrakan", Vector3(ac_side * 2.79, 2.0, -0.72), Vector3(0.52, 0.55, 0.78), Color("#777b76"), house, "res://assets/textures/world/concrete_worn.png")
	_make_visual_box("KisiACKontrakan", Vector3(ac_side * 3.055, 2.0, -0.72), Vector3(0.035, 0.34, 0.52), Color("#3e4543"), house)
	for ac_slit in range(4):
		var slit_y: float = 1.86 + float(ac_slit) * 0.09
		_make_visual_box("BilahACKontrakan_%d" % ac_slit, Vector3(ac_side * 3.08, slit_y, -0.72), Vector3(0.018, 0.025, 0.44), Color("#92948d"), house)

	# Damp marks stay on the outer facade corners, clear of the door and both window openings.
	var stain_positions: Array[Vector2] = [Vector2(-2.5, 0.62), Vector2(2.5, 0.86)]
	for stain_index in range(stain_positions.size()):
		var stain_position: Vector2 = stain_positions[stain_index]
		_make_visual_box("NodaLembapKontrakan_%d" % stain_index, Vector3(stain_position.x, stain_position.y, 2.205), Vector3(0.26, 0.42, 0.018), Color("#62665a"), house, "res://assets/textures/world/plaster_moss.png")
	for gutter_side: float in [-1.0, 1.0]:
		_make_visual_box("TalangKontrakan_%s" % int(gutter_side), Vector3(0.0, 3.19, gutter_side * 2.43), Vector3(5.88, 0.085, 0.09), Color("#454947"), house)
		_make_visual_box("PipaTalangKontrakan_%s" % int(gutter_side), Vector3(gutter_side * 2.72, 1.82, gutter_side * 2.34), Vector3(0.085, 2.72, 0.085), Color("#454947"), house)


func _add_ratna_alley_cable(cable_name: String, start: Vector3, finish: Vector3) -> void:
	var cable := MeshInstance3D.new()
	cable.name = cable_name
	var cable_mesh := BoxMesh.new()
	cable_mesh.size = Vector3(0.022, 0.022, start.distance_to(finish))
	cable.mesh = cable_mesh
	cable.position = (start + finish) * 0.5
	cable.basis = Basis.looking_at((finish - start).normalized(), Vector3.UP)
	cable.material_override = _make_material(Color("#25282b"))
	add_child(cable)



