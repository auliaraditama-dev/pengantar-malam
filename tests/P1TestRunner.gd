extends Node

const MISSION_TEST_SUITE: Script = preload("res://tests/MissionManagerTests.gd")
const PROLOG_WORLD: PackedScene = preload("res://scenes/levels/PrologWorld.tscn")
const MAIN_MENU_SCENE: PackedScene = preload("res://scenes/main/MainMenu.tscn")
const GHOST_SCENE: PackedScene = preload("res://scenes/entities/GhostStalker.tscn")
const RESOURCE_EXTENSIONS: Array[String] = ["gd", "tscn", "tres", "gdshader", "png", "wav", "ogg", "glb", "ttf", "otf"]

var _passed: int = 0
var _failed: int = 0
var _loaded_resources: int = 0
var _ending_signal_count: int = 0


func _ready() -> void:
	# Regression runs must never write or remove a player's real user:// checkpoint.
	SaveManager.autosave_enabled = false
	call_deferred("_run_suite")


func _run_suite() -> void:
	if not is_instance_valid(MissionManager) or not is_instance_valid(GameManager) or not is_instance_valid(AudioManager) or not is_instance_valid(SaveManager):
		_fail("Project autoloads are available")
		_finish()
		return
	_pass("Project autoloads are available")

	var suite: RefCounted = MISSION_TEST_SUITE.new() as RefCounted
	var summary: Dictionary = suite.call("run_all", MissionManager) as Dictionary
	var passed_cases: Array = summary.get("passed", [])
	var failed_cases: Array = summary.get("failed", [])
	for case_name: String in passed_cases:
		_pass("MissionManager: %s" % case_name)
	for failed_case: Dictionary in failed_cases:
		for failure: String in failed_case.get("failures", []):
			_fail("MissionManager %s: %s" % [failed_case.get("name", "unknown case"), failure])

	_scan_project_resources("res://")
	if _failed == 0:
		_pass("All project resources load (%d resources)." % _loaded_resources)
	await _run_main_menu_smoke_test()
	await _run_ghost_ai_smoke_test()

	MissionManager.call("reset_progress")
	MissionManager.call("start_prolog")
	var world: Node3D = PROLOG_WORLD.instantiate() as Node3D
	if world == null:
		_fail("PrologWorld.tscn instantiates")
		_finish()
		return
	add_child(world)
	await get_tree().process_frame
	await get_tree().process_frame
	_check_warehouse_environment(world.get_node_or_null("Zona1_GudangEkspedisi") as Node3D)
	_check_ratna_environment(world.get_node_or_null("Zona2_GangKontrakan") as Node3D, world)
	_check_neighborhood_build_snapshot(world.get_node("LingkunganJalan"))
	_check(world.get_node_or_null("Player") is CharacterBody3D, "PrologWorld player reference resolves")
	_check(world.get_node_or_null("MotorHonda") is CharacterBody3D, "PrologWorld motorcycle reference resolves")
	_check(world.get_node_or_null("CutsceneMogokArea") is Area3D, "Motor breakdown trigger resolves")
	_check(world.get_node_or_null("Zona4_RumahTua") != null, "Old-house mission zone resolves")
	var active_mission: MissionDefinition = MissionManager.call("get_active_mission_definition") as MissionDefinition
	_check(active_mission != null and active_mission.stage_id == 1, "MissionManager initializes stage 1 in PrologWorld")
	world.queue_free()
	await get_tree().process_frame
	await _run_prolog_escape_integration()
	_finish()


func _check_warehouse_environment(warehouse_level: Node3D) -> void:
	_check(warehouse_level != null, "Warehouse mission zone resolves")
	if warehouse_level == null:
		return
	var builder := warehouse_level.get_node_or_null("LevelEnvironmentBuilder") as GreyboxLevelBuilder
	_check(builder != null, "Warehouse environment builder resolves")
	if builder == null:
		return

	var expected_positions: Array[Vector3] = [
		Vector3(2.46, 0.70, -2.35),
		Vector3(2.46, 0.70, -1.15),
		Vector3(2.46, 0.70, -0.10)
	]
	for index in range(expected_positions.size()):
		var package_name := "PaketCOD_%d" % (index + 1)
		var package := builder.get_node_or_null(package_name) as StaticBody3D
		_check(package != null, "%s remains in the warehouse" % package_name)
		if package == null:
			continue
		_check(package.get("interaction_id") == "paket_%d" % (index + 1), "%s keeps its pickup interaction ID" % package_name)
		_check(package.position.is_equal_approx(expected_positions[index]), "%s keeps its original pickup position" % package_name)
		_check(_has_active_collision_shape(package), "%s remains physically targetable" % package_name)
		_check(package.is_connected("interacted", Callable(warehouse_level, "_on_prop_interacted")), "%s remains connected to the mission handler" % package_name)

	var scare_zone := builder.get("warehouse_scare_zone") as Area3D
	_check(scare_zone != null and scare_zone.position.is_equal_approx(Vector3(0.0, 1.0, 2.0)), "Warehouse scare trigger keeps its original prolog position")
	if scare_zone != null:
		_check(scare_zone.is_connected("body_entered", Callable(warehouse_level, "_on_warehouse_scare")), "Warehouse scare trigger keeps its callback")

	var left_door := builder.get_node_or_null("DaunPintuGudangKiri") as StaticBody3D
	var right_door := builder.get_node_or_null("DaunPintuGudangKanan") as StaticBody3D
	var lock_prop := builder.get_node_or_null("KaitGembokPintuGudang") as StaticBody3D
	_check(left_door != null and _has_active_collision_shape(left_door), "Left rolling-door leaf retains its body and collider")
	_check(right_door != null and _has_active_collision_shape(right_door), "Right rolling-door leaf retains its body and collider")
	_check(lock_prop != null and lock_prop.get("interaction_id") == "lock_warehouse", "Warehouse door lock remains interactable")
	if lock_prop != null:
		_check(lock_prop.get_node_or_null("HitboxInteraksiGembok") is CollisionShape3D, "Warehouse lock retains its interaction hitbox")

	for decorative_root_name: String in ["PaletKayuDekoratif", "TroliBesiDekoratif", "KursiPekerjaResepsionis"]:
		var decorative_root := builder.get_node_or_null(decorative_root_name)
		_check(decorative_root != null and not _contains_collision_object(decorative_root), "%s remains visual-only" % decorative_root_name)
	for visual_only_name: String in ["PlafonGudang", "PapanNamaGudang", "PapanNamaRuangResepsionis"]:
		var visual_only_node := builder.get_node_or_null(visual_only_name)
		_check(visual_only_node is MeshInstance3D, "%s is a direct visual mesh without a physics wrapper" % visual_only_name)
		if visual_only_node != null:
			_check(not _contains_collision_object(visual_only_node), "%s remains free of collision objects" % visual_only_name)
	_check(builder.get_node_or_null("SorotNeonRakGudang") is SpotLight3D, "Warehouse rack accent light is present")
	_check(_has_direct_child_with_prefix(builder, "BalokMelintangAtapGudang_", "MeshInstance3D"), "Warehouse steel roof cross-beam is present")
	_check(_has_direct_child_with_prefix(builder, "BatasZonaKerjaGudang_", "MeshInstance3D"), "Warehouse sorting zone remains a visual-only floor marking")


func _check_ratna_environment(ratna_zone: Node3D, world: Node3D) -> void:
	_check(ratna_zone != null, "Bu Ratna mission zone resolves")
	if ratna_zone == null:
		return
	var builder := ratna_zone.get_node_or_null("LevelEnvironmentBuilder") as GreyboxLevelBuilder
	_check(builder != null and builder.act_id == 2, "Bu Ratna environment builder resolves for act 2")
	if builder == null:
		return

	var floor_body := builder.get_node_or_null("LantaiRumahBuRatna") as StaticBody3D
	_check(floor_body != null and floor_body.position.is_equal_approx(Vector3(-4.5, -0.06, 0.0)), "Bu Ratna house floor is set back 4.5 m without changing its footprint")
	_check(builder.get_node_or_null("KontrakanGang03") != null and builder.get_node_or_null("KontrakanGang06") != null, "Neighboring Gang Haji Somad houses remain available at their original placements")
	_check(floor_body != null and _has_active_collision_shape(floor_body), "Bu Ratna house floor keeps its original gameplay collision")
	var floor_visual: MeshInstance3D = null
	if floor_body != null:
		floor_visual = floor_body.get_node_or_null("Visual") as MeshInstance3D
	var floor_mesh: BoxMesh = null
	if floor_visual != null:
		floor_mesh = floor_visual.mesh as BoxMesh
	_check(floor_mesh != null and floor_mesh.size.is_equal_approx(Vector3(8.2, 0.18, 8.2)), "Bu Ratna house footprint remains 8.2 by 8.2 meters")

	var door_pivot := builder.get_node_or_null("PintuPivotBuRatna") as Node3D
	var door := builder.get_node_or_null("PintuPivotBuRatna/PintuBuRatna") as StaticBody3D
	_check(door_pivot != null and door_pivot.position.is_equal_approx(Vector3(-0.42, 0.0, -0.7)), "Bu Ratna delivery-door pivot moves with the set-back house")
	_check(door != null and door.get_script() != null and door.get("target_name") == "Bu Ratna", "Bu Ratna delivery door keeps its script and recipient")
	_check(door != null and _has_active_collision_shape(door), "Bu Ratna delivery door keeps its active collider")

	var npc := builder.get_node_or_null("NPC_BuRatna") as Node3D
	_check(npc != null and npc.is_in_group("npc_bu_ratna"), "Bu Ratna NPC remains registered in the delivery-door lookup group")
	if npc != null:
		_check(npc.position.is_equal_approx(Vector3(-2.25, 0.0, -0.55)), "Bu Ratna NPC moves with the house while retaining her living-room offset")
	_check(builder.get_node_or_null("PapanNamaBuRatna") is MeshInstance3D, "Bu Ratna house identity plaque remains visible geometry")
	_check(builder.get_node_or_null("TulisanPapanBuRatna") is Label3D, "Bu Ratna house number and name remain readable labels")
	_check(builder.get_node_or_null("LampuTerasBuRatna") is OmniLight3D, "Bu Ratna warm porch light remains available")
	var gang_sign := builder.get_node_or_null("PapanGangHajiSomad") as MeshInstance3D
	_check(gang_sign != null and gang_sign.position.is_equal_approx(Vector3(5.48, 2.3, 3.5)), "Gang Haji Somad entrance sign stays at the alley mouth")

	var fence_root := builder.get_node_or_null("CollisionPagarBuRatna") as Node3D
	_check(fence_root != null and fence_root.get_child_count() == 4, "Bu Ratna compound fence preserves its four intended solid fence runs")
	if fence_root != null:
		for fence_body in fence_root.get_children():
			var fence_body_name := fence_body.name
			var fence_static_body := fence_body as StaticBody3D
			_check(fence_static_body != null and _has_active_collision_shape(fence_static_body), "Bu Ratna fence segment keeps a valid collider: %s" % fence_body_name)

	var neighborhood := world.get_node_or_null("LingkunganJalan") as Node3D
	var access: StaticBody3D = null
	if neighborhood != null:
		access = neighborhood.get_node_or_null("AksesBuRatna") as StaticBody3D
	_check(access != null and _has_active_collision_shape(access), "AksesBuRatna retains its continuous physical access surface")
	if access != null:
		_check(access.position.is_equal_approx(Vector3(-16.115, -0.08, -180.0)), "AksesBuRatna shifts toward the set-back house while preserving its road-side endpoint")
		var access_shape := access.get_node_or_null("CollisionShape3D") as CollisionShape3D
		var access_box := access_shape.shape as BoxShape3D if access_shape != null else null
		_check(access_box != null and access_box.size.is_equal_approx(Vector3(24.77, 0.16, 7.0)), "AksesBuRatna extends continuously to the new porch position")

	var alley_house_names: Array[String] = ["KontrakanGang03", "KontrakanGang05", "KontrakanGang06", "KontrakanGang07"]
	var alley_positions: Array[Vector3] = [Vector3(8.5, 0.0, 5.9), Vector3(17.5, 0.0, 5.9), Vector3(10.5, 0.0, -5.9), Vector3(19.5, 0.0, -5.9)]
	for index in range(alley_house_names.size()):
		var house := builder.get_node_or_null(alley_house_names[index]) as Node3D
		_check(house != null, "%s remains part of Gang Haji Somad" % alley_house_names[index])
		if house == null:
			continue
		_check(house.position.is_equal_approx(alley_positions[index]), "%s keeps its original gang placement" % alley_house_names[index])
		var mass := house.get_node_or_null("MassaKontrakan") as StaticBody3D
		_check(mass != null and _has_active_collision_shape(mass), "%s keeps its single intended house-shell collider" % alley_house_names[index])
		for visual_name in ["KanopiTerasKontrakan", "TanggaTerasKontrakan", "UnitACKontrakan", "PotTanamanKontrakan_1"]:
			var visual := house.get_node_or_null(visual_name)
			_check(visual is MeshInstance3D and not _contains_collision_object(visual), "%s/%s is decorative and collision-free" % [alley_house_names[index], visual_name])
		var left_damp_stain := house.get_node_or_null("NodaLembapKontrakan_0") as MeshInstance3D
		var right_damp_stain := house.get_node_or_null("NodaLembapKontrakan_1") as MeshInstance3D
		_check(left_damp_stain != null and left_damp_stain.position.x < -2.3 and not _contains_collision_object(left_damp_stain), "%s keeps left damp detailing clear of the door/window and visual-only" % alley_house_names[index])
		_check(right_damp_stain != null and right_damp_stain.position.x > 2.3 and not _contains_collision_object(right_damp_stain), "%s keeps right damp detailing clear of the door/window and visual-only" % alley_house_names[index])
		_check(house.get_node_or_null("TulisanNomorKontrakan") is Label3D, "%s retains its house-number label" % alley_house_names[index])

	var lit_house := builder.get_node_or_null("KontrakanGang03/CahayaTerasKontrakan") as OmniLight3D
	var dark_house := builder.get_node_or_null("KontrakanGang05/CahayaTerasKontrakan")
	_check(lit_house != null and lit_house.light_energy > 0.0 and not lit_house.shadow_enabled, "Gang Haji Somad uses a restrained warm porch light without added shadow cost")
	_check(dark_house == null, "Residential lighting variation keeps at least one neighboring porch dark")
	_check(builder.get_node_or_null("LampuGangHajiSomad") is OmniLight3D, "Gang Haji Somad keeps its shared alley light")
	_check(builder.get_node_or_null("KabelGang_0A") is MeshInstance3D and builder.get_node_or_null("KabelGang_0B") is MeshInstance3D, "Gang Haji Somad overhead cable segments remain visual-only")
	_check(builder.get_node_or_null("TaliJemuranGangBuRatna") is MeshInstance3D, "Gang Haji Somad clothesline remains visual-only")

	for decorative_name in ["MeteranListrikBuRatna", "PanelMeteranListrikBuRatna", "TekoTehBuRatna", "TatakanGelasMejaBuRatna", "SaluranTepiGangBuRatna_1", "NatPavingGangBuRatna_00"]:
		var decoration := builder.get_node_or_null(decorative_name)
		_check(decoration is MeshInstance3D and not _contains_collision_object(decoration), "%s is a visual-only environment detail" % decorative_name)


func _has_active_collision_shape(body: CollisionObject3D) -> bool:
	for child: Node in body.get_children():
		if child is CollisionShape3D:
			var shape_node := child as CollisionShape3D
			return shape_node.shape != null and not shape_node.disabled
	return false


func _has_direct_child_with_prefix(parent: Node, prefix: String, expected_class: String) -> bool:
	for child: Node in parent.get_children():
		if child.name.begins_with(prefix) and child.is_class(expected_class):
			return true
	return false


func _contains_collision_object(node: Node) -> bool:
	if node is CollisionObject3D or node is CollisionShape3D:
		return true
	for child: Node in node.get_children():
		if _contains_collision_object(child):
			return true
	return false


func _scan_project_resources(directory_path: String) -> void:
	var directory: DirAccess = DirAccess.open(directory_path)
	if directory == null:
		_fail("Project resource directory opens: %s" % directory_path)
		return
	for child_directory: String in directory.get_directories():
		if child_directory.begins_with("."):
			continue
		_scan_project_resources(directory_path.path_join(child_directory))
	for file_name: String in directory.get_files():
		if file_name.begins_with("."):
			continue
		var extension: String = file_name.get_extension().to_lower()
		if extension not in RESOURCE_EXTENSIONS:
			continue
		var resource_path: String = directory_path.path_join(file_name)
		var loaded_resource: Resource = ResourceLoader.load(resource_path)
		if loaded_resource == null:
			_fail("Resource loads: %s" % resource_path)
		else:
			_loaded_resources += 1


func _check_neighborhood_build_snapshot(neighborhood: Node) -> void:
	var counts: Dictionary = {
		"nodes": 0,
		"StaticBody3D": 0,
		"CollisionShape3D": 0,
		"MeshInstance3D": 0,
		"OmniLight3D": 0,
		"GPUParticles3D": 0,
		"AudioStreamPlayer3D": 0,
		"Label3D": 0,
		"collisionless_static_bodies": 0
	}
	_count_neighborhood_node_types(neighborhood, counts)
	_check(neighborhood.get_child_count() == 813, "Neighborhood direct-child hierarchy stays unchanged")
	_check(int(counts["nodes"]) == 5229, "Neighborhood removes wrapper nodes from collisionless decorations")
	_check(int(counts["StaticBody3D"]) == 247, "Neighborhood keeps only static bodies that need collision")
	_check(int(counts["CollisionShape3D"]) == 247, "Neighborhood collision-shape count remains unchanged")
	_check(int(counts["MeshInstance3D"]) == 4459, "Neighborhood preserves every visual mesh without collision wrappers")
	_check(int(counts["collisionless_static_bodies"]) == 0, "Neighborhood has no static body without a collision shape")
	var road_marking: MeshInstance3D = neighborhood.get_node_or_null("GarisJalan_00") as MeshInstance3D
	_check(road_marking != null, "Decorative road marking is a visual-only mesh")
	if road_marking != null:
		_check(road_marking.position.is_equal_approx(Vector3(0.0, 0.016, -5.0)), "Road marking position is preserved")
		var road_marking_mesh: BoxMesh = road_marking.mesh as BoxMesh
		_check(road_marking_mesh != null and road_marking_mesh.size.is_equal_approx(Vector3(0.12, 0.025, 3.0)), "Road marking dimensions are preserved")
	_check(int(counts["OmniLight3D"]) == 34, "Neighborhood light count stays unchanged")
	_check(int(counts["GPUParticles3D"]) == 15, "Neighborhood particle count stays unchanged")
	_check(int(counts["AudioStreamPlayer3D"]) == 1, "Neighborhood ambience node count stays unchanged")
	_check(int(counts["Label3D"]) == 39, "Neighborhood 3D label count stays unchanged")
	_check(neighborhood.get_node_or_null("WarungPakDarto") != null, "Roadside stall keeps its expected scene path")
	_check(neighborhood.get_node_or_null("HalamanRumahTua") != null, "Old-house approach keeps its expected scene path")
	var sign_interaction: StaticBody3D = neighborhood.get_node_or_null("Rambu_GANGHAJISOMAD/InteraksiRambu") as StaticBody3D
	_check(sign_interaction != null, "Road sign interaction keeps its expected scene path")
	if sign_interaction != null:
		_check(sign_interaction.is_connected("interacted", Callable(neighborhood, "_on_environment_prop_interacted")), "Roadside interaction remains connected to the world handler")


func _count_neighborhood_node_types(node: Node, counts: Dictionary) -> void:
	counts["nodes"] = int(counts["nodes"]) + 1
	var type_name: String = node.get_class()
	if counts.has(type_name):
		counts[type_name] = int(counts[type_name]) + 1
	if node is StaticBody3D:
		var has_collision_shape: bool = false
		for child: Node in node.get_children():
			if child is CollisionShape3D or child is CollisionPolygon3D:
				has_collision_shape = true
		if not has_collision_shape:
			counts["collisionless_static_bodies"] = int(counts["collisionless_static_bodies"]) + 1
	for child: Node in node.get_children():
		_count_neighborhood_node_types(child, counts)


func _run_main_menu_smoke_test() -> void:
	var menu: Control = MAIN_MENU_SCENE.instantiate() as Control
	if menu == null:
		_fail("MainMenu.tscn instantiates")
		return
	add_child(menu)
	await get_tree().process_frame
	await get_tree().process_frame
	var menu_counts: Dictionary = {"nodes": 0, "Button": 0, "Label": 0, "PanelContainer": 0}
	_count_neighborhood_node_types(menu, menu_counts)
	print("MAIN_MENU_BASELINE|root_children=%d|nodes=%d|buttons=%d|labels=%d|panels=%d" % [
		menu.get_child_count(), menu_counts["nodes"], menu_counts["Button"], menu_counts["Label"], menu_counts["PanelContainer"]
	])
	_check(menu.get_child_count() == 4, "Main menu root hierarchy stays unchanged")
	_check(int(menu_counts["nodes"]) == 115, "Main menu adds the continue action without changing the rest of its generated layout")
	_check(int(menu_counts["Button"]) == 5, "Main menu exposes start, continue, controls, close, and quit actions")
	_check(int(menu_counts["Label"]) == 47, "Main menu label count stays unchanged")
	_check(int(menu_counts["PanelContainer"]) == 4, "Main menu panel count stays unchanged")
	var controls_button: Button = menu.find_child("ControlsButton", true, false) as Button
	var controls_overlay: Control = menu.find_child("ControlsOverlay", true, false) as Control
	var start_button: Button = menu.find_child("StartButton", true, false) as Button
	var continue_button: Button = menu.find_child("ContinueButton", true, false) as Button
	var close_button: Button
	var quit_button: Button
	for button_node: Node in menu.find_children("*", "Button", true, false):
		var candidate: Button = button_node as Button
		if candidate != null and "TUTUP" in candidate.text:
			close_button = candidate
		elif candidate != null and "KELUAR" in candidate.text:
			quit_button = candidate
	var view_builder: MainMenuViewBuilder = menu.get("_view_builder") as MainMenuViewBuilder
	var navigation: MainMenuNavigationController = menu.get("_navigation_controller") as MainMenuNavigationController
	var transition: MainMenuSceneTransition = menu.get("_scene_transition") as MainMenuSceneTransition
	_check(menu.find_child("StartButton", true, false) is Button, "Main menu start button exists")
	_check(controls_button != null and controls_overlay != null and close_button != null, "Main menu controls overlay controls exist")
	_check(start_button != null and continue_button != null and view_builder != null and transition != null, "Main menu start and continue action handlers exist")
	if start_button != null and view_builder != null and transition != null:
		_check(start_button.is_connected("pressed", Callable(view_builder, "_emit_start_requested")), "Start button connects to the view action signal")
		_check(view_builder.start_requested.is_connected(Callable(transition, "start_game")), "Start action connects to the scene transition handler")
	if continue_button != null and view_builder != null and transition != null:
		_check(continue_button.visible == SaveManager.has_valid_save(), "Continue button reflects whether a valid checkpoint exists")
		_check(continue_button.is_connected("pressed", Callable(view_builder, "_emit_continue_requested")), "Continue button connects to the view action signal")
		_check(view_builder.continue_requested.is_connected(Callable(transition, "continue_game")), "Continue action connects to the validated load transition")
	_check(quit_button != null and view_builder != null and transition != null, "Main menu quit action handlers exist")
	if quit_button != null and view_builder != null and transition != null:
		_check(quit_button.is_connected("pressed", Callable(view_builder, "_emit_quit_requested")), "Quit button connects to the view action signal")
		_check(view_builder.quit_requested.is_connected(Callable(transition, "quit_game")), "Quit action connects to the scene transition handler")
	_check(navigation != null, "Main menu navigation handler is initialized")
	if controls_button != null and controls_overlay != null and close_button != null:
		controls_button.emit_signal("pressed")
		_check(controls_overlay.visible, "Controls button opens its overlay")
		close_button.emit_signal("pressed")
		_check(not controls_overlay.visible, "Close button closes its overlay")
		controls_button.emit_signal("pressed")
		var cancel_event := InputEventAction.new()
		cancel_event.action = &"ui_cancel"
		cancel_event.pressed = true
		menu.call("_unhandled_input", cancel_event)
		_check(not controls_overlay.visible, "Escape closes the controls overlay")
	_check(menu.get_node_or_null("Atmosphere") != null, "Main menu keeps its backdrop node")
	_check(menu.get_node_or_null("SafeMargin") != null, "Main menu keeps its responsive content root")
	menu.queue_free()
	await get_tree().process_frame


func _run_ghost_ai_smoke_test() -> void:
	var ghost: CharacterBody3D = GHOST_SCENE.instantiate() as CharacterBody3D
	if ghost == null:
		_fail("GhostStalker scene instantiates")
		return
	add_child(ghost)
	await get_tree().process_frame
	var ghost_child_count: int = ghost.get_child_count()
	_check(ghost_child_count == 25, "Ghost visual builder preserves the original articulated silhouette node count")
	_check(ghost.get_node_or_null("JubahBawah") is MeshInstance3D and ghost.get_node_or_null("MataMerah_Kiri") is MeshInstance3D, "Ghost procedural visual details are present")
	_check(not ghost.visible and not ghost.is_physics_processing(), "Dormant ghost starts hidden and does not run physics")
	var catch_area: Area3D = ghost.get_node_or_null("CatchArea") as Area3D
	_check(catch_area != null and not catch_area.monitoring, "Dormant ghost catch detection is disabled")
	var target := CharacterBody3D.new()
	target.name = "GhostAITestTarget"
	target.position = Vector3(0.0, 0.0, -10.0)
	add_child(target)
	ghost.call("mulai_mengejar", target)
	await get_tree().physics_frame
	_check(bool(ghost.get("is_chasing")) and ghost.visible and ghost.is_physics_processing(), "Chase activation enables the ghost and its physics")
	_check(catch_area != null and catch_area.monitoring, "Chase activation enables catch detection")
	var chase_navigator := GhostChaseNavigator.new()
	var direct_direction: Vector3 = chase_navigator.choose_direction(ghost, target, Vector3(0.0, 0.0, -1.0), 3.6, 0.75, 1.0 / 60.0)
	_check(direct_direction.is_equal_approx(Vector3(0.0, 0.0, -1.0)), "Chase navigator preserves direct steering when the route is clear")
	ghost.call("kena_flash_hp", 0.1)
	await get_tree().physics_frame
	_check(bool(ghost.get("is_stunned")) and catch_area != null and not catch_area.monitoring, "Phone flash temporarily stuns the ghost and disables catching")
	await get_tree().create_timer(0.16).timeout
	await get_tree().physics_frame
	_check(not bool(ghost.get("is_stunned")) and catch_area != null and catch_area.monitoring, "Ghost resumes chase and catch detection after stun")
	ghost.call("hentikan_pengejaran")
	await get_tree().physics_frame
	_check(not bool(ghost.get("is_chasing")) and not ghost.is_physics_processing(), "Stopping chase clears the active behavior")
	_check(ghost.get("target") == null and catch_area != null and not catch_area.monitoring, "Stopping chase releases the target and disables catch detection")
	target.queue_free()
	ghost.queue_free()
	await get_tree().process_frame


func _run_prolog_escape_integration() -> void:
	GameManager.call("reset_semua_progres")
	MissionManager.call("start_prolog")
	MissionManager.set("prolog_progress", 5)
	MissionManager.set("_indeks_tujuan", 2)
	MissionManager.set("paket_terscan", 1)
	var red_parcel_cargo: Array[Dictionary] = [{"id": "paket_3", "tujuan": "Rumah Tua", "slot": 2}]
	MissionManager.set("paket_di_motor", red_parcel_cargo)
	var world: Node3D = PROLOG_WORLD.instantiate() as Node3D
	if world == null:
		_fail("Stage 6 integration scene instantiates")
		return
	add_child(world)
	await get_tree().process_frame
	await get_tree().process_frame

	var player: CharacterBody3D = world.get_node("Player") as CharacterBody3D
	var motor: CharacterBody3D = world.get_node("MotorHonda") as CharacterBody3D
	var breakdown_area: Area3D = world.get_node("CutsceneMogokArea") as Area3D
	var old_house: Node3D = world.get_node("Zona4_RumahTua") as Node3D
	var ending_callback: Callable = Callable(self, "_on_ending_requested")
	_ending_signal_count = 0
	GameManager.ending_requested.connect(ending_callback)
	motor.set("sedang_dikendarai", true)
	motor.set("sedang_transisi", false)
	motor.set("sedang_cutscene_jalan", true)
	motor.global_position = old_house.to_global(Vector3(0.0, 0.0, 11.2))
	player.global_position = old_house.to_global(Vector3(0.0, 0.0, 0.0))

	var delivery_area_signal: Signal = Signal(breakdown_area, "delivery_area_ready")
	breakdown_area.call("_selesaikan", motor)
	await delivery_area_signal
	# Dismount applies the production interaction cooldown; wait for it to expire
	# before simulating the player's next E-key press.
	await get_tree().create_timer(0.65).timeout
	_check(int(MissionManager.get("prolog_progress")) == 5, "Motor breakdown does not complete stage 6")
	_check(motor.get("sedang_dikendarai") == false, "Breakdown cutscene completes the motorcycle dismount")
	_check(motor.has_meta("motor_mogok"), "Breakdown cutscene marks the motorcycle as stalled")
	_check(bool(MissionManager.get("paket_tujuan_siap")), "Dismount opens the red-parcel pickup")
	_check(bool(old_house.get("_is_active")), "Dismount activates the old-house zone")
	_check(bool(motor.call("_boleh_ambil_paket_tujuan")), "Broken motorcycle allows package pickup only at progress 5")

	motor.call("interact")
	_check(bool(MissionManager.get("sedang_bawa_paket")), "Motor interaction moves the red parcel into hand inventory")
	_check((MissionManager.get("paket_di_motor") as Array).is_empty(), "Successful pickup removes the red parcel from motor cargo")
	_check(int(MissionManager.get("prolog_progress")) == 5, "Picking up the red parcel does not complete stage 6")

	var gate: StaticBody3D = old_house.get_node("LevelEnvironmentBuilder/GerbangGeserRumahTua") as StaticBody3D
	var front_door: StaticBody3D = old_house.get_node("LevelEnvironmentBuilder/InteraksiPintuUtamaRumahTua") as StaticBody3D
	var delivery_table: StaticBody3D = old_house.get_node("LevelEnvironmentBuilder/MejaTengah") as StaticBody3D
	old_house.call("_on_prop_interacted", gate)
	old_house.call("_on_prop_interacted", front_door)
	old_house.call("_on_prop_interacted", delivery_table)
	_check(int(MissionManager.get("prolog_progress")) == 6, "Only red-parcel handover completes stage 6")
	var escape_mission: MissionDefinition = MissionManager.call("get_active_mission_definition") as MissionDefinition
	_check(escape_mission != null and escape_mission.stage_id == 7, "Package handover activates stage 7")

	var kitchen_door: StaticBody3D = old_house.get_node("LevelEnvironmentBuilder/PintuDapurBelakang") as StaticBody3D
	old_house.call("_on_prop_interacted", kitchen_door)
	old_house.call("_on_prop_interacted", kitchen_door)
	old_house.call("_on_prop_interacted", kitchen_door)
	var ghost: CharacterBody3D = old_house.get("ghost") as CharacterBody3D
	_check(int(old_house.get("jumlah_dobrakan")) == 3, "Three door hits unlock the escape route")
	_check(bool(old_house.get("_boleh_akhiri_di_jalan")), "Escape route enables the road safe zone")
	_check(ghost != null and bool(ghost.get("is_chasing")), "The ghost keeps chasing during the escape")
	_check(int(MissionManager.get("prolog_progress")) == 6, "Breaking the kitchen door cannot skip stage 7")

	old_house.call("_on_backyard_exit", player)
	_check(int(MissionManager.get("prolog_progress")) == 7, "Road safe zone completes stage 7")
	_check(bool(GameManager.get("_ending_started")), "Ending starts after reaching the road")
	_check(_ending_signal_count == 1, "Ending signal emits once at the safe zone")
	old_house.call("_on_backyard_exit", player)
	_check(_ending_signal_count == 1, "Repeated safe-zone callback does not trigger ending twice")
	GameManager.ending_requested.disconnect(ending_callback)
	world.queue_free()
	await get_tree().process_frame

	GameManager.call("reset_semua_progres")
	MissionManager.call("start_prolog")
	MissionManager.set("prolog_progress", 6)
	var restored_world: Node3D = PROLOG_WORLD.instantiate() as Node3D
	if restored_world == null:
		_fail("Stage 6 restore scene instantiates")
		return
	add_child(restored_world)
	await get_tree().process_frame
	await get_tree().process_frame
	var restored_house: Node3D = restored_world.get_node("Zona4_RumahTua") as Node3D
	var restored_ghost: CharacterBody3D = restored_house.get("ghost") as CharacterBody3D
	_check(bool(restored_house.get("_boleh_akhiri_di_jalan")), "Restored stage 6 arms the escape safe zone")
	_check(restored_ghost != null and bool(restored_ghost.get("is_chasing")), "Restored stage 6 resumes the ghost chase")
	_check(restored_house.get_node_or_null("LevelEnvironmentBuilder/PintuDapurBelakang") == null, "Restored escape keeps the kitchen door open")
	_check(str(MissionManager.call("get_tujuan_aktif")).is_empty(), "Restored escape keeps the delivery route closed")
	_check(int(MissionManager.get("prolog_progress")) == 6, "Restoring escape does not complete stage 7")
	var restored_player: CharacterBody3D = restored_world.get_node("Player") as CharacterBody3D
	GameManager.reset_semua_progres()
	MissionManager.start_prolog()
	MissionManager.set("prolog_progress", 6)
	# Restore the manager state again after reset, then run the same safe-zone completion path.
	MissionManager.call("restore_checkpoint_mission_state", 6)
	restored_house.call("_on_backyard_exit", restored_player)
	_check(int(MissionManager.get("prolog_progress")) == 7, "Restored escape still completes stage 7 at the road")
	_check(bool(GameManager.get("_ending_started")), "Restored escape starts ending only at the road")
	restored_world.queue_free()
	await get_tree().process_frame
	GameManager.call("reset_semua_progres")


func _on_ending_requested() -> void:
	_ending_signal_count += 1


func _check(condition: bool, description: String) -> void:
	if condition:
		_pass(description)
	else:
		_fail(description)


func _pass(description: String) -> void:
	_passed += 1
	print("PASS | %s" % description)


func _fail(description: String) -> void:
	_failed += 1
	push_error("FAIL | %s" % description)


func _finish() -> void:
	print("P1_SUMMARY|PASS=%d|FAIL=%d|NOT_TESTED=0" % [_passed, _failed])
	get_tree().quit(0 if _failed == 0 else 1)
