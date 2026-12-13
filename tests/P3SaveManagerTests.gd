extends RefCounted

const SAVE_MANAGER_SCRIPT: Script = preload("res://scripts/autoload/SaveManager.gd")
const SAVE_STORE_SCRIPT: Script = preload("res://scripts/autoload/SaveFileStore.gd")
const PROLOG_WORLD: PackedScene = preload("res://scenes/levels/PrologWorld.tscn")
const GHOST_SCENE: PackedScene = preload("res://scenes/entities/GhostStalker.tscn")
const CATALOG: MissionCatalog = preload("res://resources/missions/PrologMissionCatalog.tres")

var _runner: Node
var _saver: Node
var _store: SaveFileStore
var _storage_path: String
var _current_failures: Array[String] = []
var _passed: Array[String] = []
var _failed: Array[Dictionary] = []


func run_all(runner: Node) -> Dictionary:
	_runner = runner
	_saver = SAVE_MANAGER_SCRIPT.new()
	_saver.set("autosave_enabled", false)
	_store = SAVE_STORE_SCRIPT.new() as SaveFileStore
	_storage_path = "user://p3_save_tests_%d" % int(Time.get_unix_time_from_system())
	_assert(bool(_saver.call("configure_storage_for_tests", _storage_path)), "The isolated test save folder should be accepted.")
	_store.configure(_storage_path)
	_run_case("load without a save leaves gameplay state unchanged", Callable(self, "_test_missing_save"))
	_run_case("all stage 1 through 6 checkpoint manifests round trip", Callable(self, "_test_all_checkpoint_variants"))
	_run_case("checkpoint save and load restores mission and HP state", Callable(self, "_test_save_load_checkpoint"))
	_run_case("corrupt save leaves gameplay state unchanged", Callable(self, "_test_corrupt_save"))
	_run_case("unknown schema is rejected without mutation", Callable(self, "_test_unknown_schema"))
	_run_case("invalid cargo inventory is rejected without mutation", Callable(self, "_test_invalid_inventory"))
	_run_case("invalid checkpoint stage is rejected without mutation", Callable(self, "_test_invalid_progress"))
	_run_case("damaged newest slot falls back to the previous checkpoint", Callable(self, "_test_fallback_to_previous_slot"))
	_run_case("slot rotation preserves the newest and previous generations", Callable(self, "_test_slot_rotation"))
	_run_case("unfinished temporary file does not replace the valid checkpoint", Callable(self, "_test_incomplete_temp_file"))
	_run_case("mission data and objective remain consistent after load", Callable(self, "_test_mission_consistency"))
	_current_failures.clear()
	await _test_automatic_checkpoint()
	_record_case("completed mission stage triggers an isolated autosave")
	_current_failures.clear()
	await _test_caught_player_clears_checkpoint()
	_record_case("caught player loses the checkpoint before the reset delay")
	_current_failures.clear()
	await _test_scene_reload()
	_record_case("checkpoint restores the expected scene after reload")
	_saver.call("clear_save")
	_reset_game_state()
	_saver.free()
	return {"passed": _passed, "failed": _failed, "total": _passed.size() + _failed.size()}


func _run_case(case_name: String, test_callable: Callable) -> void:
	_current_failures.clear()
	test_callable.call()
	_record_case(case_name)


func _record_case(case_name: String) -> void:
	if _current_failures.is_empty():
		_passed.append(case_name)
		return
	_failed.append({"name": case_name, "failures": _current_failures.duplicate()})


func _test_missing_save() -> void:
	_saver.call("clear_save")
	_set_checkpoint(3)
	var before: Dictionary = _runtime_snapshot()
	_assert(not bool(_saver.call("load_game")), "Loading without files should return false.")
	_assert(_runtime_snapshot() == before, "Missing save must not alter mission, inventory, or HP state.")


func _test_all_checkpoint_variants() -> void:
	_saver.call("clear_save")
	for stage_id: int in range(1, 7):
		_set_checkpoint(stage_id)
		var snapshot: Dictionary = MissionManager.create_checkpoint_save_snapshot()
		_assert(not snapshot.is_empty(), "Stage %d should produce a canonical checkpoint snapshot." % stage_id)
		_assert(MissionManager.validate_checkpoint_save_snapshot(snapshot).is_empty(), "Stage %d should satisfy the stage, route, and package invariants." % stage_id)
		_assert(bool(_saver.call("save_checkpoint")), "Stage %d should save successfully." % stage_id)
		_reset_game_state()
		_assert(bool(_saver.call("load_game")), "Stage %d should load successfully." % stage_id)
		_assert(int(MissionManager.get("prolog_progress")) == stage_id, "Round trip should keep stage %d." % stage_id)


func _test_save_load_checkpoint() -> void:
	_saver.call("clear_save")
	_set_checkpoint(5)
	_assert(bool(_saver.call("save_checkpoint")), "A valid stage 5 checkpoint should save.")
	_reset_game_state()
	var loaded: bool = bool(_saver.call("load_game"))
	_assert(loaded, "A valid stage 5 checkpoint should load.")
	var snapshot: Dictionary = MissionManager.create_checkpoint_save_snapshot()
	_assert(int(snapshot.get("progress", -1)) == 5, "Loaded checkpoint should restore stage 5.")
	_assert(int(snapshot.get("route_index", -1)) == 2, "Loaded checkpoint should restore the old-house route index.")
	_assert((snapshot.get("delivered_package_ids", []) as Array) == ["paket_1", "paket_2"], "Loaded checkpoint should retain delivered Ratna packages.")
	var cargo: Array = snapshot.get("cargo", [])
	_assert(cargo.size() == 1 and str((cargo[0] as Dictionary).get("id", "")) == "paket_3", "Loaded checkpoint should retain only the red package.")
	_assert(GameManager.hp_retak, "The cracked phone state should persist from the roof event.")


func _test_corrupt_save() -> void:
	_saver.call("clear_save")
	_set_checkpoint(2)
	_assert(bool(_saver.call("save_checkpoint")), "Fixture checkpoint should save before corruption.")
	var active_path: String = _newest_slot_path()
	_write_text(active_path, "{ invalid json")
	_set_checkpoint(4)
	var before: Dictionary = _runtime_snapshot()
	_assert(not bool(_saver.call("load_game")), "A fully corrupt save should not load.")
	_assert(_runtime_snapshot() == before, "A corrupt save must not partially change gameplay state.")


func _test_unknown_schema() -> void:
	_saver.call("clear_save")
	_set_checkpoint(3)
	_assert(bool(_saver.call("save_checkpoint")), "Fixture checkpoint should save before schema mutation.")
	var active_path: String = _newest_slot_path()
	var data: Dictionary = _read_json(active_path)
	data["schema_version"] = 999
	_write_json(active_path, data)
	_set_checkpoint(4)
	var before: Dictionary = _runtime_snapshot()
	_assert(not bool(_saver.call("load_game")), "Unknown schema should not be loaded.")
	_assert(_runtime_snapshot() == before, "Unknown schema must not alter gameplay state.")
	_assert(not bool(_saver.call("save_checkpoint")), "An unknown future schema must not be overwritten by this build.")


func _test_invalid_inventory() -> void:
	_saver.call("clear_save")
	_set_checkpoint(2)
	_assert(bool(_saver.call("save_checkpoint")), "Fixture checkpoint should save before inventory mutation.")
	var active_path: String = _newest_slot_path()
	var data: Dictionary = _read_json(active_path)
	var mission: Dictionary = data["mission"]
	var cargo: Array = mission["cargo"]
	var first_record: Dictionary = cargo[0]
	var second_record: Dictionary = cargo[1]
	second_record["id"] = first_record["id"]
	cargo[1] = second_record
	mission["cargo"] = cargo
	data["mission"] = mission
	_write_json(active_path, data)
	_set_checkpoint(4)
	var before: Dictionary = _runtime_snapshot()
	_assert(not bool(_saver.call("load_game")), "Duplicate package IDs in the inventory must be rejected.")
	_assert(_runtime_snapshot() == before, "Invalid inventory must not mutate current gameplay state.")


func _test_invalid_progress() -> void:
	_saver.call("clear_save")
	_set_checkpoint(3)
	_assert(bool(_saver.call("save_checkpoint")), "Fixture checkpoint should save before stage mutation.")
	var active_path: String = _newest_slot_path()
	var data: Dictionary = _read_json(active_path)
	var checkpoint: Dictionary = data["checkpoint"]
	checkpoint["stage"] = 6
	data["checkpoint"] = checkpoint
	_write_json(active_path, data)
	_set_checkpoint(4)
	var before: Dictionary = _runtime_snapshot()
	_assert(not bool(_saver.call("load_game")), "A checkpoint stage that disagrees with mission state must be rejected.")
	_assert(_runtime_snapshot() == before, "Invalid progress must not mutate current gameplay state.")


func _test_fallback_to_previous_slot() -> void:
	_saver.call("clear_save")
	_set_checkpoint(3)
	_assert(bool(_saver.call("save_checkpoint")), "First valid checkpoint should save to one slot.")
	_set_checkpoint(5)
	_assert(bool(_saver.call("save_checkpoint")), "Second valid checkpoint should use the other slot.")
	var active_path: String = _newest_slot_path()
	_write_text(active_path, "partial file")
	_reset_game_state()
	_assert(bool(_saver.call("load_game")), "The older valid slot should be available after newest-slot corruption.")
	_assert(int(MissionManager.get("prolog_progress")) == 3, "Fallback should restore the previous stage 3 checkpoint.")
	_assert(not GameManager.hp_retak, "Fallback to stage 3 should restore the uncracked phone state.")


func _test_slot_rotation() -> void:
	_saver.call("clear_save")
	_set_checkpoint(1)
	_assert(bool(_saver.call("save_checkpoint")), "Generation 1 should save.")
	_set_checkpoint(2)
	_assert(bool(_saver.call("save_checkpoint")), "Generation 2 should save to the alternate slot.")
	_set_checkpoint(3)
	_assert(bool(_saver.call("save_checkpoint")), "Generation 3 should replace the older slot.")
	var generation_by_slot: Dictionary = {}
	for entry: Dictionary in _store.read_slots():
		if not bool(entry.get("valid_json", false)):
			continue
		var data: Dictionary = entry.get("data", {}) as Dictionary
		generation_by_slot[str(entry.get("slot", ""))] = int(data.get("generation", 0))
	_assert(int(generation_by_slot.get("a", 0)) == 3 and int(generation_by_slot.get("b", 0)) == 2, "The newest slot should be left untouched while the older slot rotates.")


func _test_incomplete_temp_file() -> void:
	_saver.call("clear_save")
	_set_checkpoint(2)
	_assert(bool(_saver.call("save_checkpoint")), "Valid checkpoint should save before the interrupted-write fixture.")
	var active_path: String = _newest_slot_path()
	_write_text(active_path + ".tmp", "unfinished write")
	_reset_game_state()
	_assert(bool(_saver.call("load_game")), "An incomplete temporary file should be ignored.")
	_assert(int(MissionManager.get("prolog_progress")) == 2, "The verified checkpoint should remain readable.")


func _test_mission_consistency() -> void:
	_saver.call("clear_save")
	_set_checkpoint(2)
	_assert(bool(_saver.call("save_checkpoint")), "Stage 2 checkpoint should save.")
	_reset_game_state()
	_assert(bool(_saver.call("load_game")), "Stage 2 checkpoint should load.")
	var active_mission: MissionDefinition = MissionManager.get_active_mission_definition()
	_assert(active_mission != null and active_mission.stage_id == 3 and active_mission.mission_id == "bu_ratna_handover", "The active objective should be the Bu Ratna package handover.")
	_assert(str(MissionManager.call("get_tujuan_aktif")) == "Bu Ratna", "The delivery route should resume at Bu Ratna.")
	_assert(bool(MissionManager.get("paket_tujuan_siap")), "The already-unlocked package pickup should remain available.")
	_assert((MissionManager.get("paket_di_motor") as Array).size() == 3, "All undelivered packages should remain in the cargo inventory.")


func _test_scene_reload() -> void:
	_saver.call("clear_save")
	_set_checkpoint(2)
	_assert(bool(_saver.call("save_checkpoint")), "Stage 2 checkpoint should save before scene reload.")
	_reset_game_state()
	_assert(bool(_saver.call("load_game")), "Stage 2 checkpoint should restore before creating the world.")
	var world: Node3D = PROLOG_WORLD.instantiate() as Node3D
	if world == null:
		_assert(false, "PrologWorld scene should instantiate for checkpoint restoration.")
		return
	_runner.add_child(world)
	await _runner.get_tree().process_frame
	await _runner.get_tree().process_frame
	var motor: CharacterBody3D = world.get_node_or_null("MotorHonda") as CharacterBody3D
	var player: CharacterBody3D = world.get_node_or_null("Player") as CharacterBody3D
	var ratna_zone: Node = world.get_node_or_null("Zona2_GangKontrakan")
	_assert(int(MissionManager.get("prolog_progress")) == 2, "Loaded mission stage should survive the scene reload.")
	_assert(motor != null and motor.global_position.is_equal_approx(Vector3(-3.0, 0.0, -174.0)), "Motor should return to the stage 2 canonical checkpoint.")
	_assert(player != null and motor != null and player.global_position.distance_to(motor.global_position) < 3.0, "Player should resume beside the parked motorcycle.")
	_assert(ratna_zone != null and bool(ratna_zone.get("_is_active")), "Bu Ratna's delivery area should activate after load.")
	var active_mission: MissionDefinition = MissionManager.get_active_mission_definition()
	_assert(active_mission != null and active_mission.stage_id == 3, "Scene restoration should preserve the next mission objective.")
	world.queue_free()
	await _runner.get_tree().process_frame


func _test_automatic_checkpoint() -> void:
	_saver.call("clear_save")
	SaveManager.autosave_enabled = false
	SaveManager.call("configure_storage_for_tests", _storage_path)
	_set_checkpoint(1)
	SaveManager.autosave_enabled = true
	_assert(bool(MissionManager.complete_stage(2)), "The fixture should complete the next mission stage.")
	await _runner.get_tree().process_frame
	await _runner.get_tree().process_frame
	SaveManager.autosave_enabled = false
	_assert(bool(_saver.call("has_valid_save")), "The completed stage should be written to the isolated test save folder.")
	_reset_game_state()
	_assert(bool(_saver.call("load_game")), "The autosaved stage should load through the regular save path.")
	_assert(int(MissionManager.get("prolog_progress")) == 2, "Autosave should persist the newly completed stage.")
	SaveManager.call("configure_storage_for_tests", "user://pengantar_malam")


func _test_caught_player_clears_checkpoint() -> void:
	_saver.call("clear_save")
	_set_checkpoint(5)
	_assert(bool(_saver.call("save_checkpoint")), "A valid checkpoint should exist before the catch event.")
	SaveManager.autosave_enabled = false
	SaveManager.call("configure_storage_for_tests", _storage_path)
	var ghost: CharacterBody3D = GHOST_SCENE.instantiate() as CharacterBody3D
	if ghost == null:
		_assert(false, "Ghost scene should instantiate for catch-policy validation.")
		SaveManager.call("configure_storage_for_tests", "user://pengantar_malam")
		return
	_runner.add_child(ghost)
	ghost.call("_tangkap_pemain")
	_assert(not bool(_saver.call("has_valid_save")), "Catch should clear the checkpoint immediately before the reset delay.")
	ghost.queue_free()
	await _runner.get_tree().process_frame
	SaveManager.call("configure_storage_for_tests", "user://pengantar_malam")


func _set_checkpoint(stage_id: int) -> void:
	_reset_game_state()
	MissionManager.start_prolog()
	var snapshot: Dictionary = _snapshot_for_stage(stage_id)
	if not MissionManager.restore_checkpoint_save_snapshot(snapshot):
		_assert(false, "Test fixture stage %d should be accepted by MissionManager." % stage_id)
	GameManager.set_hp_retak(stage_id >= 5)


func _snapshot_for_stage(stage_id: int) -> Dictionary:
	var delivered: Array[String] = []
	for mission: MissionDefinition in CATALOG.missions:
		if mission == null or mission.stage_id > stage_id or not mission.accepts_package_handover:
			continue
		for package_id: String in mission.required_package_ids:
			if package_id not in delivered:
				delivered.append(package_id)
	var cargo: Array[Dictionary] = []
	for package_definition: DeliveryPackageDefinition in CATALOG.package_manifest:
		if package_definition == null or package_definition.package_id in delivered:
			continue
		cargo.append({"id": package_definition.package_id, "destination": package_definition.destination, "slot": package_definition.cargo_slot})
	var route_index: int = 0
	if stage_id >= 3:
		route_index = 1
	if stage_id >= 5:
		route_index = 2
	if stage_id >= 6:
		route_index = 3
	var next_mission: MissionDefinition = null
	for mission: MissionDefinition in CATALOG.missions:
		if mission != null and mission.stage_id == stage_id + 1:
			next_mission = mission
	return {
		"progress": stage_id,
		"active_mission_id": next_mission.mission_id if next_mission != null else "",
		"route_index": route_index,
		"cargo": cargo,
		"delivered_package_ids": delivered
	}


func _reset_game_state() -> void:
	GameManager.reset_semua_progres()
	MissionManager.start_prolog()


func _runtime_snapshot() -> Dictionary:
	var cargo: Array = []
	for parcel: Dictionary in MissionManager.get("paket_di_motor"):
		cargo.append({"id": str(parcel.get("id", "")), "destination": str(parcel.get("tujuan", "")), "slot": int(parcel.get("slot", -1))})
	return {
		"progress": int(MissionManager.get("prolog_progress")),
		"route_index": int(MissionManager.get("_indeks_tujuan")),
		"cargo": cargo,
		"delivered": (MissionManager.get("paket_ids_sudah_diserahkan") as Array).duplicate(),
		"hand": (MissionManager.get("paket_di_tangan_data") as Array).duplicate(true),
		"phone_cracked": GameManager.hp_retak
	}


func _newest_slot_path() -> String:
	var newest_path: String = ""
	var newest_generation: int = -1
	for entry: Dictionary in _store.read_slots():
		if not bool(entry.get("valid_json", false)):
			continue
		var data: Dictionary = entry.get("data", {}) as Dictionary
		var generation: int = int(data.get("generation", 0))
		if generation > newest_generation:
			newest_generation = generation
			newest_path = str(entry.get("path", ""))
	return newest_path


func _read_json(path: String) -> Dictionary:
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parser := JSON.new()
	var parse_error: Error = parser.parse(file.get_as_text())
	file.close()
	return parser.data as Dictionary if parse_error == OK and typeof(parser.data) == TYPE_DICTIONARY else {}


func _write_json(path: String, data: Dictionary) -> void:
	_write_text(path, JSON.stringify(data, "\t"))


func _write_text(path: String, content: String) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		_assert(false, "Test fixture file should be writable: %s" % path.get_file())
		return
	file.store_string(content)
	file.flush()
	file.close()


func _assert(condition: bool, message: String) -> void:
	if not condition:
		_current_failures.append(message)
