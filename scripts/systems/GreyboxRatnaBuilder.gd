extends "res://scripts/systems/GreyboxLevelBuilder.gd"

func _build_act() -> void:
	_build_bu_ratna_zone()

func _build_bu_ratna_zone() -> void:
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
	porch_light.light_energy = 1.8
	porch_light.omni_range = 9.0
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

	# Roof silhouette, fascia, rain gutter and downpipe make the house read as a finished village home.
	var roof_left := _make_visual_box("PanelAtapPelanaKiriBuRatna", Vector3(-2.15, 4.12, 0.0), Vector3(4.55, 0.18, 9.0), Color("#704438"), null, "res://assets/textures/world/terracotta_roof.png")
	roof_left.rotation.z = deg_to_rad(15.5)
	var roof_right := _make_visual_box("PanelAtapPelanaKananBuRatna", Vector3(2.15, 4.12, 0.0), Vector3(4.55, 0.18, 9.0), Color("#704438"), null, "res://assets/textures/world/terracotta_roof.png")
	roof_right.rotation.z = deg_to_rad(-15.5)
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
	var ratna_torso: Node3D = bu_ratna.get_node("Rig/TorsoPivot") as Node3D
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
	_make_visual_box("LayarTVBuRatna", Vector3(-2.5, 1.38, -2.885), Vector3(1.26, 0.58, 0.018), Color("#18232a"))
	_make_visual_box("LampuIndikatorTVBuRatna", Vector3(-2.12, 1.12, -2.86), Vector3(0.035, 0.025, 0.015), Color("#b73e32"))
	for drawer_y in [0.36, 0.66]:
		_make_visual_box("LaciMejaTVBuRatna_%s" % drawer_y, Vector3(-2.5, drawer_y, -2.73), Vector3(1.55, 0.22, 0.035), Color("#604938"))
	_make_visual_box("FotoKeluargaBuRatna", Vector3(-3.84, 2.15, -1.85), Vector3(0.07, 0.72, 0.56), Color("#473a32"))
	_make_visual_box("IsiFotoKeluargaBuRatna", Vector3(-3.79, 2.15, -1.85), Vector3(0.018, 0.58, 0.42), Color("#8d806c"))
	_make_visual_box("JamDindingBuRatna", Vector3(-3.84, 2.65, 1.65), Vector3(0.08, 0.54, 0.54), Color("#52473c"))
	_make_visual_box("PiringJamBuRatna", Vector3(-3.79, 2.65, 1.65), Vector3(0.02, 0.42, 0.42), Color("#d6c7a7"))
	_make_visual_box("SepatuTerasKiriBuRatna", Vector3(2.0, 0.11, 3.2), Vector3(0.28, 0.1, 0.42), Color("#24282a"))
	_make_visual_box("SepatuTerasKananBuRatna", Vector3(2.4, 0.11, 3.2), Vector3(0.28, 0.1, 0.42), Color("#302a27"))



