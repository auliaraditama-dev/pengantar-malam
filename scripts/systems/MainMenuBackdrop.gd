extends Control

# Main-menu set dressing is intentionally self-contained: it only builds the
# decorative SubViewport world and never touches gameplay scenes or save state.
var _flicker_light: OmniLight3D
var _ghost_body: MeshInstance3D
var _ghost_head: MeshInstance3D
var _elapsed := 0.0
var _ghost_clock := 0.0
var _flicker_clock := 0.0
var _base_energy := 1.85

var _mat_plaster: StandardMaterial3D
var _mat_moss: StandardMaterial3D
var _mat_wood: StandardMaterial3D
var _mat_roof: StandardMaterial3D
var _mat_rust: StandardMaterial3D
var _mat_concrete: StandardMaterial3D
var _mat_ground: StandardMaterial3D
var _mat_pavers: StandardMaterial3D


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_materials()
	_build_scene()
	set_process(true)


func _build_materials() -> void:
	# Reuse the project's established world textures instead of introducing
	# unrelated stock-looking materials or new untracked external assets.
	_mat_plaster = _textured_material(
		"res://assets/textures/world/plaster_moss.png", Color("#756c5d"), Vector3(2.2, 2.2, 2.2)
	)
	_mat_moss = _textured_material(
		"res://assets/textures/world/plaster_moss.png", Color("#465044"), Vector3(1.7, 1.7, 1.7)
	)
	_mat_wood = _textured_material(
		"res://assets/textures/world/weathered_wood.png", Color("#75614d"), Vector3(1.3, 1.3, 1.3)
	)
	_mat_roof = _textured_material(
		"res://assets/textures/world/terracotta_roof.png", Color("#78635a"), Vector3(1.0, 1.0, 1.0)
	)
	_mat_rust = _textured_material(
		"res://assets/textures/world/corrugated_rust.png", Color("#675448"), Vector3(1.2, 1.2, 1.2)
	)
	_mat_concrete = _textured_material(
		"res://assets/textures/world/concrete_worn.png", Color("#66645b"), Vector3(1.5, 1.5, 1.5)
	)
	_mat_ground = _textured_material(
		"res://assets/textures/world/mud_grass.png", Color("#454b3f"), Vector3(2.8, 2.8, 2.8)
	)
	_mat_pavers = _textured_material(
		"res://assets/textures/world/stone_pavers.png", Color("#69645a"), Vector3(1.0, 1.0, 1.0)
	)


func _textured_material(texture_path: String, tint: Color, uv_scale: Vector3) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.albedo_texture = load(texture_path) as Texture2D
	material.roughness = 1.0
	material.metallic = 0.0
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	material.uv1_scale = uv_scale
	return material


func _build_scene() -> void:
	var container := SubViewportContainer.new()
	container.name = "Menu3DViewport"
	container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	container.stretch = true
	add_child(container)

	var viewport := SubViewport.new()
	viewport.name = "Menu3DSubViewport"
	viewport.size = Vector2i(1280, 720)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.handle_input_locally = false
	container.add_child(viewport)

	var world := World3D.new()
	viewport.world_3d = world
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#030608")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#26302e")
	environment.ambient_light_energy = 0.18
	environment.fog_enabled = true
	environment.fog_mode = Environment.FOG_MODE_DEPTH
	environment.fog_light_color = Color("#11191a")
	environment.fog_density = 0.035
	world.environment = environment

	var scene := Node3D.new()
	scene.name = "MenuBackdropWorld"
	viewport.add_child(scene)

	var camera := Camera3D.new()
	camera.name = "MenuCamera"
	camera.position = Vector3(0.0, 4.05, 12.8)
	camera.fov = 44.0
	camera.current = true
	scene.add_child(camera)
	camera.look_at(Vector3(0.0, 3.05, -0.55), Vector3.UP)

	_build_ground(scene)
	_build_tree_line(scene)
	_build_old_house(scene)
	_build_abandoned_yard(scene)
	_build_porch_light(scene)
	_build_apparition(scene)
	_build_foreground(scene)


func _build_ground(parent: Node3D) -> void:
	_box("WetGround", Vector3(0.0, -0.16, -1.0), Vector3(22.0, 0.3, 24.0), Color.WHITE, parent, _mat_ground)
	# The broken path leads toward the doorway; the pavers are deliberately
	# irregular and interrupted by mud rather than forming a clean showroom path.
	var paver_positions := [
		Vector3(-0.12, 0.015, 1.25), Vector3(0.04, 0.018, 0.55),
		Vector3(-0.08, 0.018, -0.15), Vector3(0.12, 0.017, -0.78)
	]
	for index in range(paver_positions.size()):
		var paver := _box(
			"UnevenPaver_%02d" % index, paver_positions[index],
			Vector3(0.76 + float(index % 2) * 0.12, 0.055, 0.48), Color.WHITE, parent, _mat_pavers
		)
		paver.rotation.y = float(index % 2) * 0.09 - 0.04
		paver.rotation.x = -0.025 if index % 2 == 0 else 0.018

	# Small, dark wet patches catch only a hint of the porch lamp.
	var puddle_material := StandardMaterial3D.new()
	puddle_material.albedo_color = Color("#18211f")
	puddle_material.roughness = 0.24
	puddle_material.metallic = 0.08
	for index in range(4):
		var puddle := _box(
			"WetPatch_%02d" % index,
			Vector3(-2.7 + float(index) * 1.7, 0.012, 1.5 + float(index % 2) * 0.6),
			Vector3(0.9 + float(index % 2) * 0.3, 0.018, 0.36), Color.WHITE, parent, puddle_material
		)
		puddle.rotation.y = float(index) * 0.23


func _build_tree_line(parent: Node3D) -> void:
	# Denser, connected tropical crowns replace the old floating clumps. Every
	# canopy overlaps its trunk and branch structure so the silhouette reads as
	# a rooted tree, not separate balls suspended in the sky.
	var tree_data := [
		Vector4(-9.3, 4.1, -4.1, 1.20), Vector4(-7.6, 3.3, -3.8, 1.02),
		Vector4(-6.0, 4.5, -4.8, 1.28), Vector4(-4.45, 3.5, -4.3, 0.98),
		Vector4(-3.65, 4.2, -4.9, 1.08), Vector4(3.65, 3.9, -4.8, 1.08),
		Vector4(4.75, 4.5, -4.5, 1.25), Vector4(6.45, 3.4, -4.0, 1.02),
		Vector4(8.0, 4.25, -4.7, 1.25), Vector4(9.45, 3.6, -4.1, 1.05)
	]
	for index in range(tree_data.size()):
		var data: Vector4 = tree_data[index]
		var x := data.x
		var height := data.y
		var z := data.z
		var spread := data.w
		var trunk_height := height * 0.94
		var trunk := _cylinder(
			"TreeTrunk_%02d" % index,
			Vector3(x, 0.18 + trunk_height * 0.5, z),
			0.16 + spread * 0.025, trunk_height, Color("#090d0b"), parent, 6
		)
		trunk.rotation.z = -0.035 if index % 2 == 0 else 0.045

		# Forked limbs visibly grow out of the trunk and disappear into foliage.
		var branch_y := height * 0.76
		var branch_span := spread * 1.22
		var branch_left := _box(
			"TreeBranchLeft_%02d" % index,
			Vector3(x - spread * 0.30, branch_y + 0.06, z),
			Vector3(branch_span, 0.15, 0.16), Color("#090d0b"), parent
		)
		branch_left.rotation.z = -0.29
		var branch_right := _box(
			"TreeBranchRight_%02d" % index,
			Vector3(x + spread * 0.30, branch_y + 0.06, z),
			Vector3(branch_span, 0.15, 0.16), Color("#090d0b"), parent
		)
		branch_right.rotation.z = 0.29

		# Overlapping low-poly leaf masses create a single irregular crown.
		var crown_color := Color("#07100c") if index % 2 == 0 else Color("#09110d")
		_sphere(
			"TreeCrownCore_%02d" % index,
			Vector3(x, height * 0.98, z),
			Vector3(spread * 1.55, 1.02, 1.02), crown_color, parent, 7, 4
		)
		_sphere(
			"TreeCrownLeft_%02d" % index,
			Vector3(x - spread * 0.62, height * 0.91, z + 0.04),
			Vector3(spread * 1.02, 0.88, 0.94), Color("#060d0a"), parent, 7, 4
		)
		_sphere(
			"TreeCrownRight_%02d" % index,
			Vector3(x + spread * 0.62, height * 0.92, z - 0.03),
			Vector3(spread * 1.04, 0.90, 0.98), Color("#08100c"), parent, 7, 4
		)
		_sphere(
			"TreeCrownUpper_%02d" % index,
			Vector3(x + spread * 0.10, height * 1.19, z - 0.02),
			Vector3(spread * 0.92, 0.72, 0.86), crown_color, parent, 7, 4
		)
		_sphere(
			"TreeCrownLower_%02d" % index,
			Vector3(x - spread * 0.05, height * 0.77, z + 0.12),
			Vector3(spread * 0.94, 0.68, 0.88), Color("#060c09"), parent, 7, 4
		)


func _build_old_house(parent: Node3D) -> void:
	# Two-storey abandoned village house: a heavy lower masonry level,
	# damaged timber upper floor, deep eaves and an uneven tiled gable.
	# The stronger vertical silhouette restores the intended haunted-house read.
	_box("HouseLowerBody", Vector3(0.0, 1.48, -1.25), Vector3(5.45, 2.96, 2.18), Color.WHITE, parent, _mat_plaster)
	_box("HouseUpperBody", Vector3(0.0, 4.18, -1.30), Vector3(5.18, 2.48, 2.12), Color.WHITE, parent, _mat_plaster)
	_box("HouseFoundation", Vector3(0.0, 0.27, -1.18), Vector3(5.72, 0.42, 2.42), Color.WHITE, parent, _mat_concrete)
	_box("FloorDividerTimber", Vector3(0.0, 3.02, -0.12), Vector3(5.62, 0.22, 0.22), Color.WHITE, parent, _mat_wood)
	_box("UpperFloorShadow", Vector3(0.0, 3.14, -0.05), Vector3(5.48, 0.10, 0.18), Color("#111311"), parent)

	# Uneven damp streaks and moss concentrated below leaking roof edges.
	var stain_material := StandardMaterial3D.new()
	stain_material.albedo_color = Color("#242c25")
	stain_material.roughness = 1.0
	var stains := [
		Vector3(-2.35, 1.72, -0.135), Vector3(-1.98, 1.25, -0.132),
		Vector3(2.25, 2.12, -0.132), Vector3(2.48, 1.52, -0.132),
		Vector3(-2.15, 4.02, -0.205), Vector3(2.20, 4.60, -0.205)
	]
	for index in range(stains.size()):
		var stain := _box("RainStain_%02d" % index, stains[index],
			Vector3(0.055 + float(index % 2) * 0.04, 0.62 + float(index % 3) * 0.16, 0.014),
			Color.WHITE, parent, stain_material)
		stain.rotation.z = -0.035 if index % 2 == 0 else 0.025
	_box("LowerMossLeft", Vector3(-2.48, 0.78, -0.125), Vector3(0.40, 0.78, 0.035), Color.WHITE, parent, _mat_moss)
	_box("LowerMossRight", Vector3(2.45, 0.66, -0.125), Vector3(0.38, 0.55, 0.035), Color.WHITE, parent, _mat_moss)
	_box("UpperMossSeam", Vector3(-2.40, 3.48, -0.20), Vector3(0.24, 0.48, 0.025), Color.WHITE, parent, _mat_moss)

	# Main steep roof and crooked ridge; offset planes create a broken silhouette.
	var roof_left := _box("RoofLeft", Vector3(-1.28, 5.72, -1.25), Vector3(3.22, 0.30, 2.75), Color.WHITE, parent, _mat_roof)
	# Godot's positive Z rotation raises the positive-X edge. The left plane
	# therefore uses +pitch and the right plane -pitch so both rise toward the
	# center ridge and fall outward to the eaves (a proper gable, not an inverted V).
	roof_left.rotation.z = 0.48
	var roof_right := _box("RoofRight", Vector3(1.27, 5.72, -1.25), Vector3(3.22, 0.30, 2.75), Color.WHITE, parent, _mat_roof)
	roof_right.rotation.z = -0.48
	# Eave boards run front-to-back; they stay vertical instead of leaning away
	# from the roof edge. Front rake boards trace the two actual roof slopes.
	_box("RoofFasciaLeft", Vector3(-2.57, 4.98, -1.20), Vector3(0.18, 0.22, 2.90), Color.WHITE, parent, _mat_wood)
	_box("RoofFasciaRight", Vector3(2.56, 4.98, -1.20), Vector3(0.18, 0.22, 2.90), Color.WHITE, parent, _mat_wood)
	var front_rake_left := _box("RoofFrontRakeLeft", Vector3(-1.28, 5.72, 0.17), Vector3(3.50, 0.13, 0.16), Color.WHITE, parent, _mat_wood)
	front_rake_left.rotation.z = 0.48
	var front_rake_right := _box("RoofFrontRakeRight", Vector3(1.27, 5.72, 0.17), Vector3(3.50, 0.13, 0.16), Color.WHITE, parent, _mat_wood)
	front_rake_right.rotation.z = -0.48
	var ridge := _cylinder("UnevenRoofRidge", Vector3(0.0, 6.42, -1.25), 0.15, 2.95, Color("#302820"), parent, 7)
	ridge.rotation.x = PI * 0.5
	ridge.rotation.z = 0.02
	# A few broken, uneven terracotta tiles sit directly on the corresponding
	# roof slope. Their orientation follows the plane instead of pointing upward.
	for index in range(6):
		var tile_x := -2.08 + float(index) * 0.83
		var tile_y := 5.72 + sin(0.48) * (1.27 - absf(tile_x))
		var broken := _box("RoofBrokenTile_%02d" % index,
			Vector3(tile_x, tile_y, 0.205),
			Vector3(0.30, 0.05, 0.34), Color("#171714"), parent)
		broken.rotation.z = 0.48 if tile_x < 0.0 else -0.48

	# Ground-floor entrance and mismatched windows.
	_box("DoorFrame", Vector3(0.0, 1.20, -0.095), Vector3(1.12, 2.30, 0.13), Color("#080a0a"), parent)
	_box("DoorShadow", Vector3(0.0, 1.18, -0.015), Vector3(0.94, 2.14, 0.025), Color("#171512"), parent)
	for index in range(7):
		var plank := _box("DoorPlank_%02d" % index,
			Vector3(-0.39 + float(index) * 0.13, 1.17, 0.018),
			Vector3(0.122, 2.04 - float(index % 3) * 0.035, 0.045), Color.WHITE, parent, _mat_wood)
		plank.rotation.z = float(index - 3) * 0.004
	_box("DoorTopRail", Vector3(0.0, 1.91, 0.045), Vector3(0.94, 0.11, 0.06), Color.WHITE, parent, _mat_wood)
	_box("DoorBottomRail", Vector3(0.0, 0.42, 0.045), Vector3(0.94, 0.12, 0.06), Color.WHITE, parent, _mat_wood)
	_sphere("DoorHandle", Vector3(0.34, 1.13, 0.085), Vector3(0.055, 0.055, 0.055), Color("#5a4935"), parent, 6, 3)
	_build_window(parent, -1.68, true)
	_build_window(parent, 1.68, false)

	# Upper storey has a narrow balcony and a dark central opening.
	_build_upper_window(parent, -1.55, true)
	_build_upper_window(parent, 1.48, false)
	_box("UpperDoorBlackness", Vector3(0.0, 4.18, -0.145), Vector3(0.78, 1.72, 0.035), Color("#050707"), parent)
	_box("UpperDoorFrameTop", Vector3(0.0, 5.08, -0.19), Vector3(0.94, 0.12, 0.12), Color.WHITE, parent, _mat_wood)
	_box("BalconySlab", Vector3(0.0, 3.08, 0.48), Vector3(3.05, 0.18, 1.02), Color.WHITE, parent, _mat_concrete)
	for side in [-1.0, 1.0]:
		var balcony_post := _box("BalconyEndPost", Vector3(side * 1.48, 3.67, 0.82), Vector3(0.13, 1.15, 0.13), Color.WHITE, parent, _mat_wood)
		balcony_post.rotation.z = side * 0.025
	for index in range(9):
		var x := -1.32 + float(index) * 0.33
		var baluster := _box("BalconyBaluster_%02d" % index, Vector3(x, 3.52, 0.82),
			Vector3(0.055, 0.78 + float(index % 3) * 0.06, 0.06), Color.WHITE, parent, _mat_wood)
		baluster.rotation.z = float(index % 2) * 0.025 - 0.012
	var balcony_rail := _box("CrookedBalconyRail", Vector3(0.0, 3.97, 0.82), Vector3(3.10, 0.13, 0.16), Color.WHITE, parent, _mat_wood)
	balcony_rail.rotation.z = -0.025

	# Exposed timber framing and one damaged side annex.
	for side in [-1.0, 1.0]:
		_box("LowerCornerPost", Vector3(side * 2.56, 1.50, -0.055), Vector3(0.15, 2.85, 0.13), Color.WHITE, parent, _mat_wood)
		_box("UpperCornerPost", Vector3(side * 2.43, 4.20, -0.12), Vector3(0.16, 2.42, 0.14), Color.WHITE, parent, _mat_wood)
		_box("UpperBrace", Vector3(side * 1.95, 5.05, -0.20), Vector3(1.12, 0.10, 0.10), Color.WHITE, parent, _mat_wood).rotation.z = side * -0.34
	var porch_roof := _box("PorchRoof", Vector3(0.05, 2.72, 0.38), Vector3(2.95, 0.16, 1.16), Color.WHITE, parent, _mat_rust)
	porch_roof.rotation.z = -0.045
	for side in [-1.0, 1.0]:
		var pillar := _box("PorchPillar", Vector3(side * 1.24, 1.35, 0.76), Vector3(0.13, 2.58, 0.13), Color.WHITE, parent, _mat_wood)
		pillar.rotation.z = 0.015 * side
	_box("PorchStep", Vector3(0.0, 0.12, 0.54), Vector3(2.55, 0.20, 0.78), Color.WHITE, parent, _mat_concrete)
	_box("SideAnnexShadow", Vector3(2.94, 0.95, -1.05), Vector3(1.05, 1.9, 1.74), Color("#111513"), parent)
	var annex_wall := _box("SideAnnexRust", Vector3(2.92, 1.18, -0.13), Vector3(1.08, 1.52, 0.055), Color.WHITE, parent, _mat_rust)
	annex_wall.rotation.z = -0.015
	var annex_roof := _box("SideAnnexRoof", Vector3(2.90, 2.02, -0.80), Vector3(1.44, 0.12, 2.0), Color.WHITE, parent, _mat_rust)
	annex_roof.rotation.z = -0.10

	# Old electrical meter and sagging cable remain on the lower facade.
	_box("ElectricMeterBox", Vector3(-2.22, 1.58, -0.08), Vector3(0.26, 0.38, 0.10), Color("#393c35"), parent)
	_box("MeterWindow", Vector3(-2.22, 1.60, -0.015), Vector3(0.12, 0.15, 0.012), Color("#17201e"), parent)
	_box("MeterCableVertical", Vector3(-2.32, 2.18, -0.08), Vector3(0.025, 0.78, 0.022), Color("#090c0b"), parent)
	_box("MeterCableHorizontal", Vector3(-1.70, 2.55, -0.08), Vector3(1.28, 0.025, 0.022), Color("#090c0b"), parent)


func _build_upper_window(parent: Node3D, x: float, damaged: bool) -> void:
	_box("UpperWindowFrame", Vector3(x, 4.28, -0.20), Vector3(1.02, 1.12, 0.14), Color.WHITE, parent, _mat_wood)
	_box("UpperWindowVoid", Vector3(x, 4.28, -0.115), Vector3(0.82, 0.92, 0.035), Color("#030506"), parent)
	if damaged:
		for index in range(3):
			var board := _box("UpperBrokenBoard_%02d" % index,
				Vector3(x - 0.24 + float(index) * 0.22, 4.27 + float(index % 2) * 0.06, -0.06),
				Vector3(0.13, 0.98, 0.045), Color.WHITE, parent, _mat_wood)
			board.rotation.z = -0.12 + float(index) * 0.10
	else:
		_box("UpperTornCurtain", Vector3(x, 4.28, -0.055), Vector3(0.72, 0.86, 0.025), Color("#34342e"), parent)
		_box("UpperWindowCross", Vector3(x, 4.28, -0.02), Vector3(0.035, 0.94, 0.035), Color("#302b25"), parent)
	_box("UpperWindowSill", Vector3(x, 3.70, -0.08), Vector3(1.14, 0.09, 0.22), Color.WHITE, parent, _mat_wood)


func _build_window(parent: Node3D, x: float, boarded: bool) -> void:
	_box("WindowOuterFrame", Vector3(x, 1.93, -0.105), Vector3(0.98, 0.92, 0.12), Color.WHITE, parent, _mat_wood)
	_box("WindowDarkness", Vector3(x, 1.93, -0.035), Vector3(0.79, 0.73, 0.035), Color("#050809"), parent)
	if boarded:
		for index in range(4):
			var board := _box(
				"WindowBoard_%02d" % index,
				Vector3(x - 0.29 + float(index) * 0.18, 1.93, 0.012),
				Vector3(0.14, 0.79, 0.045), Color.WHITE, parent, _mat_wood
			)
			board.rotation.z = -0.05 + float(index) * 0.025
	else:
		var curtain := _box("FadedCurtain", Vector3(x, 1.93, 0.012), Vector3(0.70, 0.68, 0.035), Color("#35362f"), parent)
		curtain.rotation.z = 0.018
		_box("WindowCrossV", Vector3(x, 1.93, 0.055), Vector3(0.035, 0.80, 0.04), Color("#40372e"), parent)
		_box("WindowCrossH", Vector3(x, 1.93, 0.055), Vector3(0.84, 0.035, 0.04), Color("#40372e"), parent)
	_box("WindowSill", Vector3(x, 1.45, -0.045), Vector3(1.10, 0.085, 0.22), Color.WHITE, parent, _mat_wood)


func _build_abandoned_yard(parent: Node3D) -> void:
	# Broken fence pieces and discarded domestic objects give the place a history.
	var fence_positions := [
		Vector3(-4.2, 0.72, -0.18), Vector3(-3.72, 0.63, -0.18),
		Vector3(4.12, 0.64, -0.38), Vector3(4.56, 0.77, -0.38)
	]
	for index in range(fence_positions.size()):
		var post := _box(
			"FencePost_%02d" % index, fence_positions[index],
			Vector3(0.13, 1.35, 0.14), Color.WHITE, parent, _mat_wood
		)
		post.rotation.z = -0.07 if index % 2 == 0 else 0.045
	var fence_rail_left := _box("BrokenFenceRailLeft", Vector3(-3.98, 0.80, -0.12), Vector3(1.10, 0.10, 0.12), Color.WHITE, parent, _mat_wood)
	fence_rail_left.rotation.z = -0.10
	var fence_rail_right := _box("BrokenFenceRailRight", Vector3(4.34, 0.89, -0.32), Vector3(1.0, 0.10, 0.12), Color.WHITE, parent, _mat_wood)
	fence_rail_right.rotation.z = 0.16
	var fallen_fence := _box("FallenFenceSlat", Vector3(3.84, 0.18, 0.15), Vector3(1.25, 0.08, 0.14), Color.WHITE, parent, _mat_wood)
	fallen_fence.rotation.z = -0.22

	# Cracked clay pot, dry plant, and a pair of old sandals near the porch.
	_cylinder("BrokenClayPot", Vector3(-1.68, 0.28, 0.70), 0.20, 0.38, Color("#574239"), parent, 7)
	for index in range(5):
		var stem := _box(
			"DryPlantStem_%02d" % index,
			Vector3(-1.68 + float(index - 2) * 0.09, 0.62 + float(index % 2) * 0.10, 0.70),
			Vector3(0.035, 0.50, 0.025), Color("#313a2c"), parent
		)
		stem.rotation.z = float(index - 2) * 0.16
	_box("LeftSandal", Vector3(0.43, 0.055, 0.93), Vector3(0.16, 0.045, 0.34), Color("#2d2a25"), parent)
	_box("RightSandal", Vector3(0.70, 0.055, 1.02), Vector3(0.16, 0.045, 0.34), Color("#292721"), parent)

	# Stones and short weeds are irregularly distributed along the yard edge.
	var stone_positions := [
		Vector3(-4.6, 0.12, 1.1), Vector3(-3.25, 0.10, 0.9),
		Vector3(3.25, 0.11, 1.2), Vector3(4.8, 0.13, 0.55),
		Vector3(2.9, 0.08, -0.55), Vector3(-3.4, 0.09, -0.8)
	]
	for index in range(stone_positions.size()):
		var stone := _box(
			"YardStone_%02d" % index, stone_positions[index],
			Vector3(0.25 + float(index % 2) * 0.12, 0.18, 0.22),
			Color("#3c413c"), parent
		)
		stone.rotation.y = float(index) * 0.37
		stone.rotation.z = float(index % 3 - 1) * 0.08
	for index in range(12):
		var x := -4.8 + float(index) * 0.87
		if absf(x) < 2.6:
			continue
		for blade in range(3):
			var grass := _cylinder(
				"YardGrass_%02d_%d" % [index, blade],
				Vector3(x + float(blade - 1) * 0.08, 0.22, 0.48 + float(index % 3) * 0.24),
				0.008, 0.36 + float(blade % 2) * 0.16, Color("#27362b"), parent, 4
			)
			grass.rotation.z = float(blade - 1) * 0.28


func _build_porch_light(parent: Node3D) -> void:
	_flicker_light = OmniLight3D.new()
	_flicker_light.name = "UnstablePorchLamp"
	_flicker_light.position = Vector3(-0.05, 2.9, 0.22)
	_flicker_light.light_color = Color("#d5b58a")
	_flicker_light.light_energy = _base_energy
	_flicker_light.omni_range = 7.0
	_flicker_light.shadow_enabled = false
	parent.add_child(_flicker_light)

	var lamp_mount := _box(
		"PorchLampMount", Vector3(-0.05, 2.96, 0.12), Vector3(0.46, 0.10, 0.20),
		Color.WHITE, parent, _mat_wood
	)
	lamp_mount.rotation.z = -0.02
	var bulb := _box("PorchBulb", Vector3(-0.05, 2.86, 0.18), Vector3(0.25, 0.06, 0.08), Color("#b99a72"), parent)
	var bulb_material := StandardMaterial3D.new()
	bulb_material.albedo_color = Color("#b99a72")
	bulb_material.emission_enabled = true
	bulb_material.emission = Color("#c49a68")
	bulb_material.emission_energy_multiplier = 0.65
	bulb.material_override = bulb_material
	_box("LampShade", Vector3(-0.05, 3.00, 0.16), Vector3(0.38, 0.09, 0.14), Color("#34312b"), parent)


func _build_apparition(parent: Node3D) -> void:
	# Kept low-contrast and brief: it should be noticed on a second look, not
	# read as a bright mascot or dominate the menu composition.
	var ghost_material := StandardMaterial3D.new()
	ghost_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ghost_material.albedo_color = Color(0.66, 0.72, 0.68, 0.0)
	ghost_material.roughness = 1.0
	ghost_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ghost_material.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	_ghost_body = MeshInstance3D.new()
	_ghost_body.name = "DistantApparitionBody"
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.24
	body_mesh.height = 1.72
	_ghost_body.mesh = body_mesh
	_ghost_body.material_override = ghost_material
	_ghost_body.position = Vector3(1.48, 4.10, -0.02)
	_ghost_body.scale = Vector3(0.84, 1.0, 0.78)
	parent.add_child(_ghost_body)

	_ghost_head = MeshInstance3D.new()
	_ghost_head.name = "DistantApparitionHead"
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.20
	head_mesh.height = 0.40
	head_mesh.radial_segments = 7
	head_mesh.rings = 4
	_ghost_head.mesh = head_mesh
	_ghost_head.material_override = ghost_material
	_ghost_head.position = Vector3(1.48, 5.13, -0.02)
	parent.add_child(_ghost_head)


func _build_foreground(parent: Node3D) -> void:
	# Near-black tree silhouettes frame the screen while leaving the title and
	# menu actions readable. Their shape is deliberately uneven.
	for side in [-1.0, 1.0]:
		var foreground := _box(
			"ForegroundSilhouette", Vector3(side * 7.0, 2.1, 2.2),
			Vector3(1.8, 5.2, 0.8), Color("#050809"), parent
		)
		foreground.rotation.z = side * -0.12
		var branch := _box(
			"ForegroundBranch", Vector3(side * 6.5, 3.55, 1.9),
			Vector3(2.1, 0.13, 0.20), Color("#040707"), parent
		)
		branch.rotation.z = side * 0.34


func _box(
	node_name: String,
	position_3d: Vector3,
	dimensions: Vector3,
	color: Color,
	parent: Node3D,
	material_override: StandardMaterial3D = null
) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	instance.mesh = mesh
	if material_override != null:
		instance.material_override = material_override
	else:
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.roughness = 1.0
		material.metallic = 0.0
		instance.material_override = material
	instance.position = position_3d
	parent.add_child(instance)
	return instance


func _sphere(
	node_name: String,
	position_3d: Vector3,
	dimensions: Vector3,
	color: Color,
	parent: Node3D,
	radial_segments: int = 8,
	rings: int = 4
) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := SphereMesh.new()
	mesh.radial_segments = radial_segments
	mesh.rings = rings
	mesh.radius = 0.5
	mesh.height = 1.0
	instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	instance.material_override = material
	instance.position = position_3d
	instance.scale = dimensions
	parent.add_child(instance)
	return instance


func _cylinder(
	node_name: String,
	position_3d: Vector3,
	radius: float,
	height: float,
	color: Color,
	parent: Node3D,
	radial_segments: int = 7
) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius * 0.92
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = radial_segments
	instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	instance.material_override = material
	instance.position = position_3d
	parent.add_child(instance)
	return instance


func _process(delta: float) -> void:
	_elapsed += delta
	_flicker_clock += delta
	_ghost_clock += delta

	if is_instance_valid(_flicker_light) and _flicker_clock >= 0.075:
		_flicker_clock = 0.0
		var pulse := 0.92 + 0.08 * sin(_elapsed * 2.3)
		if randf() < 0.055:
			pulse *= randf_range(0.12, 0.48)
		_flicker_light.light_energy = _base_energy * pulse

	if is_instance_valid(_ghost_body) and is_instance_valid(_ghost_head):
		var cycle := fposmod(_ghost_clock, 12.0)
		var alpha := 0.0
		if cycle > 5.2 and cycle < 8.4:
			var fade_in := clampf((cycle - 5.2) / 0.8, 0.0, 1.0)
			var fade_out := clampf((8.4 - cycle) / 1.0, 0.0, 1.0)
			alpha = minf(fade_in, fade_out) * 0.20
			alpha *= 0.82 + 0.18 * sin(_elapsed * 7.0)
		var material := _ghost_body.material_override as StandardMaterial3D
		if material != null:
			material.albedo_color.a = alpha
		_ghost_body.position.x = 1.48 + sin(_elapsed * 0.42) * 0.045
		_ghost_head.position.x = _ghost_body.position.x
