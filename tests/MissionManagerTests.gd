extends RefCounted

const CATALOG_PATH: String = "res://resources/missions/PrologMissionCatalog.tres"

var _manager: Node
var _current_failures: Array[String] = []
var _observed_stages: Array[int] = []


func run_all(manager: Node) -> Dictionary:
	_manager = manager
	var passed: Array[String] = []
	var failed: Array[Dictionary] = []
	var cases: Array[Dictionary] = [
		{"name": "catalog validates after resource load", "run": Callable(self, "_test_loaded_catalog")},
		{"name": "catalog rejects malformed configurations", "run": Callable(self, "_test_catalog_rejects_invalid_data")},
		{"name": "all seven stages advance in order", "run": Callable(self, "_test_all_stage_transitions")},
		{"name": "out-of-order and duplicate stage completion are rejected", "run": Callable(self, "_test_stage_rejections_are_atomic")},
		{"name": "missing stage and mission lookups stay inactive", "run": Callable(self, "_test_missing_stage_lookup")},
		{"name": "unknown and wrong packages preserve state", "run": Callable(self, "_test_unknown_and_wrong_packages")},
		{"name": "previously delivered packages cannot be handed over again", "run": Callable(self, "_test_previously_delivered_package")},
		{"name": "duplicate hand and cargo inventory is rejected atomically", "run": Callable(self, "_test_duplicate_inventory")},
		{"name": "handover requires the active delivery stage", "run": Callable(self, "_test_handover_stage_gating")},
		{"name": "Ratna handover advances once", "run": Callable(self, "_test_ratna_handover")},
		{"name": "old-house handover activates stage 7 once", "run": Callable(self, "_test_old_house_handover_and_repeat")}
	]

	for test_case: Dictionary in cases:
		_current_failures.clear()
		var test_callable: Callable = test_case["run"]
		test_callable.call()
		if _current_failures.is_empty():
			passed.append(str(test_case["name"]))
		else:
			failed.append({"name": str(test_case["name"]), "failures": _current_failures.duplicate()})
	_manager.call("reset_progress")
	return {"passed": passed, "failed": failed, "total": cases.size()}


func _test_loaded_catalog() -> void:
	var catalog: MissionCatalog = ResourceLoader.load(CATALOG_PATH) as MissionCatalog
	_assert(catalog != null, "MissionCatalog ResourceLoader.load returned null.")
	if catalog == null:
		return
	_assert(catalog.validate_catalog().is_empty(), "The checked-in catalog should validate after load.")
	_assert(bool(_manager.get("_catalog_is_valid")), "MissionManager must validate its preloaded catalog in _ready.")
	_assert(catalog.missions.size() == 7, "The prolog must define exactly stages 1 through 7.")
	for index: int in range(catalog.missions.size()):
		var mission: MissionDefinition = catalog.missions[index]
		_assert(mission.stage_id == index + 1, "Stage IDs must be unique and ordered from 1 to 7.")
		_assert(mission.unlock_after_stage < mission.stage_id, "An unlock prerequisite must precede its stage.")


func _test_catalog_rejects_invalid_data() -> void:
	var source: MissionCatalog = ResourceLoader.load(CATALOG_PATH) as MissionCatalog
	if source == null:
		_assert(false, "Cannot construct malformed catalog fixtures without the source resource.")
		return
	var duplicate_stage_catalog: MissionCatalog = source.duplicate(true) as MissionCatalog
	var duplicate_stage: MissionDefinition = duplicate_stage_catalog.missions[1].duplicate(true) as MissionDefinition
	duplicate_stage.stage_id = 1
	duplicate_stage_catalog.missions[1] = duplicate_stage
	_assert(not duplicate_stage_catalog.validate_catalog().is_empty(), "Duplicate or out-of-order stage IDs must be rejected.")

	var duplicate_mission_catalog: MissionCatalog = source.duplicate(true) as MissionCatalog
	var duplicate_mission: MissionDefinition = duplicate_mission_catalog.missions[1].duplicate(true) as MissionDefinition
	duplicate_mission.mission_id = duplicate_mission_catalog.missions[0].mission_id
	duplicate_mission_catalog.missions[1] = duplicate_mission
	_assert(not duplicate_mission_catalog.validate_catalog().is_empty(), "Duplicate mission IDs must be rejected.")

	var invalid_destination_catalog: MissionCatalog = source.duplicate(true) as MissionCatalog
	var invalid_destination: MissionDefinition = invalid_destination_catalog.missions[1].duplicate(true) as MissionDefinition
	invalid_destination.destination = ""
	invalid_destination_catalog.missions[1] = invalid_destination
	_assert(not invalid_destination_catalog.validate_catalog().is_empty(), "A stage with an empty destination must be rejected.")

	var locked_catalog: MissionCatalog = source.duplicate(true) as MissionCatalog
	var locked_stage: MissionDefinition = locked_catalog.missions[5].duplicate(true) as MissionDefinition
	locked_stage.unlock_after_stage = locked_stage.stage_id
	locked_catalog.missions[5] = locked_stage
	_assert(not locked_catalog.validate_catalog().is_empty(), "A stage unlocked only after itself must be rejected.")

	var unknown_package_catalog: MissionCatalog = source.duplicate(true) as MissionCatalog
	var unknown_package_stage: MissionDefinition = unknown_package_catalog.missions[5].duplicate(true) as MissionDefinition
	unknown_package_stage.required_package_ids[0] = "unknown_package"
	unknown_package_catalog.missions[5] = unknown_package_stage
	_assert(not unknown_package_catalog.validate_catalog().is_empty(), "A stage referencing an unknown package ID must be rejected.")

	var duplicate_package_catalog: MissionCatalog = source.duplicate(true) as MissionCatalog
	var duplicate_package: DeliveryPackageDefinition = duplicate_package_catalog.package_manifest[1].duplicate(true) as DeliveryPackageDefinition
	duplicate_package.package_id = duplicate_package_catalog.package_manifest[0].package_id
	duplicate_package_catalog.package_manifest[1] = duplicate_package
	_assert(not duplicate_package_catalog.validate_catalog().is_empty(), "Duplicate package manifest IDs must be rejected.")

	var duplicate_slot_catalog: MissionCatalog = source.duplicate(true) as MissionCatalog
	var duplicate_slot_package: DeliveryPackageDefinition = duplicate_slot_catalog.package_manifest[1].duplicate(true) as DeliveryPackageDefinition
	duplicate_slot_package.cargo_slot = duplicate_slot_catalog.package_manifest[0].cargo_slot
	duplicate_slot_catalog.package_manifest[1] = duplicate_slot_package
	_assert(not duplicate_slot_catalog.validate_catalog().is_empty(), "Duplicate motorcycle cargo slots must be rejected.")

	var mismatched_manifest_catalog: MissionCatalog = source.duplicate(true) as MissionCatalog
	var warehouse_stage: MissionDefinition = mismatched_manifest_catalog.missions[0].duplicate(true) as MissionDefinition
	warehouse_stage.required_package_ids.remove_at(0)
	warehouse_stage.required_package_count -= 1
	mismatched_manifest_catalog.missions[0] = warehouse_stage
	_assert(not mismatched_manifest_catalog.validate_catalog().is_empty(), "The warehouse stage must reference the complete package manifest.")

	var empty_catalog: MissionCatalog = MissionCatalog.new()
	_assert(not empty_catalog.validate_catalog().is_empty(), "An empty catalog must be rejected.")


func _test_all_stage_transitions() -> void:
	_reset_manager()
	var initial_mission: MissionDefinition = _manager.call("get_active_mission_definition") as MissionDefinition
	_assert(initial_mission != null and initial_mission.stage_id == 1, "Stage 1 should be active after reset.")
	for stage_id: int in range(1, 8):
		_assert(bool(_manager.call("can_complete_stage", stage_id)), "The next configured stage should be completable.")
		_assert(bool(_manager.call("complete_stage", stage_id)), "A valid sequential stage should complete.")
		_assert(int(_manager.get("prolog_progress")) == stage_id, "Progress must commit exactly the completed stage.")
		var active_mission: MissionDefinition = _manager.call("get_active_mission_definition") as MissionDefinition
		if stage_id < 7:
			_assert(active_mission != null and active_mission.stage_id == stage_id + 1, "The next stage should become active.")
		else:
			_assert(active_mission == null, "No mission should remain after stage 7.")


func _test_stage_rejections_are_atomic() -> void:
	_reset_manager()
	_observed_stages.clear()
	var completion_callback: Callable = Callable(self, "_on_stage_completed")
	_manager.connect("prolog_stage_completed", completion_callback)
	var before_jump: Dictionary = _snapshot()
	_assert(not bool(_manager.call("complete_stage", 2)), "Stage 2 must not skip stage 1.")
	_assert(_snapshot() == before_jump, "An out-of-order completion must not change progress or inventory.")
	_assert(_observed_stages.is_empty(), "An invalid transition must not emit a completion signal.")
	_assert(bool(_manager.call("complete_stage", 1)), "The next stage should complete once.")
	var after_first: Dictionary = _snapshot()
	_assert(not bool(_manager.call("complete_stage", 1)), "A completed stage must be rejected on repeat.")
	_assert(_snapshot() == after_first, "Repeated completion must not mutate state.")
	_assert(_observed_stages == [1], "Repeated completion must not emit a second signal.")
	_manager.disconnect("prolog_stage_completed", completion_callback)


func _test_missing_stage_lookup() -> void:
	_reset_manager()
	_assert(_manager.call("get_mission_definition", "missing_mission") == null, "Unknown mission IDs must return null.")
	_assert(_manager.call("_get_mission_for_stage", 99) == null, "Unknown stage IDs must return null.")
	_manager.set("prolog_progress", 7)
	var before: Dictionary = _snapshot()
	_assert(_manager.call("get_active_mission_definition") == null, "Completed progress must have no active stage.")
	_assert(not bool(_manager.call("can_complete_stage", 8)), "A missing stage must never be eligible for completion.")
	_assert(not bool(_manager.call("complete_stage", 8)), "A missing stage must not advance progress.")
	_assert(_snapshot() == before, "A missing stage attempt must leave state unchanged.")


func _test_unknown_and_wrong_packages() -> void:
	_prepare_stage6_handover(5, [_parcel("paket_2", "Bu Ratna", 1)])
	var wrong_package_before: Dictionary = _snapshot()
	_assert(not bool(_manager.call("serahkan_paket_tujuan", "Rumah Tua")), "A parcel for another destination must be rejected.")
	_assert(_snapshot() == wrong_package_before, "Rejecting a wrong parcel must preserve all state.")

	_prepare_stage6_handover(5, [_parcel("unknown_package", "Rumah Tua", 2)])
	var unknown_package_before: Dictionary = _snapshot()
	_assert(not bool(_manager.call("serahkan_paket_tujuan", "Rumah Tua")), "An unregistered package ID must be rejected.")
	_assert(_snapshot() == unknown_package_before, "Rejecting an unknown parcel must preserve all state.")


func _test_previously_delivered_package() -> void:
	_prepare_stage6_handover(5, [_parcel("paket_3", "Rumah Tua", 2)])
	var delivered_ids: Array[String] = ["paket_3"]
	_manager.set("paket_ids_sudah_diserahkan", delivered_ids)
	var before: Dictionary = _snapshot()
	_assert(not bool(_manager.call("serahkan_paket_tujuan", "Rumah Tua")), "A parcel already recorded as delivered must be rejected.")
	_assert(_snapshot() == before, "Rejecting a previously delivered parcel must preserve all state.")


func _test_duplicate_inventory() -> void:
	_prepare_stage6_handover(5, [_parcel("paket_3", "Rumah Tua", 2), _parcel("paket_3", "Rumah Tua", 2)])
	var duplicate_hand_before: Dictionary = _snapshot()
	_assert(not bool(_manager.call("serahkan_paket_tujuan", "Rumah Tua")), "Duplicate IDs in the hand inventory must be rejected.")
	_assert(_snapshot() == duplicate_hand_before, "Rejecting duplicate hand inventory must preserve all state.")

	_reset_manager()
	_manager.set("prolog_progress", 5)
	_manager.set("_indeks_tujuan", 2)
	_manager.set("paket_terscan", 2)
	_manager.set("paket_tujuan_siap", true)
	_manager.set("paket_di_motor", _parcels([_parcel("paket_3", "Rumah Tua", 2), _parcel("paket_3", "Rumah Tua", 2)]))
	var duplicate_cargo_before: Dictionary = _snapshot()
	_assert(not bool(_manager.call("ambil_paket_untuk_tujuan", "Rumah Tua")), "Duplicate IDs in motor cargo must be rejected.")
	_assert(_snapshot() == duplicate_cargo_before, "Rejecting duplicate cargo must preserve all state.")


func _test_handover_stage_gating() -> void:
	_prepare_stage6_handover(4, [_parcel("paket_3", "Rumah Tua", 2)])
	var before_inactive: Dictionary = _snapshot()
	_assert(not bool(_manager.call("serahkan_paket_tujuan", "Rumah Tua")), "A stage 6 parcel cannot be handed over before stage 6 is active.")
	_assert(_snapshot() == before_inactive, "An inactive-stage handover must preserve all state.")

	_prepare_stage6_handover(6, [_parcel("paket_3", "Rumah Tua", 2)])
	var before_completed: Dictionary = _snapshot()
	_assert(not bool(_manager.call("serahkan_paket_tujuan", "Rumah Tua")), "A stage 6 handover cannot run after stage 6 is complete.")
	_assert(_snapshot() == before_completed, "A completed-stage handover must preserve all state.")

	_reset_manager()
	_manager.set("prolog_progress", 4)
	_manager.set("_indeks_tujuan", 2)
	_manager.set("paket_terscan", 1)
	_manager.set("paket_tujuan_siap", true)
	_manager.set("paket_di_motor", _parcels([_parcel("paket_3", "Rumah Tua", 2)]))
	var before_pickup: Dictionary = _snapshot()
	_assert(not bool(_manager.call("ambil_paket_untuk_tujuan", "Rumah Tua")), "A package cannot be picked up before its delivery stage is active.")
	_assert(_snapshot() == before_pickup, "An inactive-stage pickup must preserve all state.")


func _test_ratna_handover() -> void:
	_reset_manager()
	_manager.set("prolog_progress", 2)
	_manager.set("_indeks_tujuan", 0)
	_manager.set("sedang_bawa_paket", true)
	_manager.set("nama_paket_di_tangan", "Bu Ratna")
	_manager.set("paket_di_tangan_data", _parcels([_parcel("paket_1", "Bu Ratna", 0), _parcel("paket_2", "Bu Ratna", 1)]))
	_assert(bool(_manager.call("serahkan_paket_tujuan", "Bu Ratna")), "Both valid Bu Ratna parcels should be accepted.")
	_assert(int(_manager.get("prolog_progress")) == 3, "Bu Ratna handover should complete stage 3.")
	_assert(int(_manager.get("_indeks_tujuan")) == 1, "The delivery route should advance once.")
	var after_handover: Dictionary = _snapshot()
	_assert(not bool(_manager.call("serahkan_paket_tujuan", "Bu Ratna")), "A second handover call must not repeat the delivery.")
	_assert(_snapshot() == after_handover, "A repeated handover call must not mutate inventory or route state.")


func _test_old_house_handover_and_repeat() -> void:
	_reset_manager()
	_manager.set("prolog_progress", 5)
	_manager.set("_indeks_tujuan", 2)
	_manager.set("paket_terscan", 1)
	_manager.set("paket_tujuan_siap", true)
	_manager.set("paket_di_motor", _parcels([_parcel("paket_3", "Rumah Tua", 2)]))
	_assert(bool(_manager.call("ambil_paket_untuk_tujuan", "Rumah Tua")), "The red parcel should be picked up from valid motor cargo.")
	_assert((_manager.get("paket_di_motor") as Array).is_empty(), "Successful pickup should remove the parcel from cargo.")
	_assert(bool(_manager.get("sedang_bawa_paket")), "Successful pickup should put the parcel in hand inventory.")
	_assert(bool(_manager.call("serahkan_paket_tujuan", "Rumah Tua")), "The valid red parcel should complete stage 6.")
	_assert(int(_manager.get("prolog_progress")) == 6, "Progress must stop at stage 6 after delivery.")
	var active_mission: MissionDefinition = _manager.call("get_active_mission_definition") as MissionDefinition
	_assert(active_mission != null and active_mission.stage_id == 7, "Stage 7 must become active after delivery.")
	_assert(str(_manager.call("get_tujuan_aktif")).is_empty(), "No package destination should remain during escape.")
	_assert("paket_3" in (_manager.get("paket_ids_sudah_diserahkan") as Array), "The red parcel should be recorded as delivered.")
	var after_handover: Dictionary = _snapshot()
	_assert(not bool(_manager.call("serahkan_paket_tujuan", "Rumah Tua")), "A second red parcel handover must be rejected.")
	_assert(_snapshot() == after_handover, "A repeated red parcel handover must preserve stage 7 state.")
	_assert(bool(_manager.call("complete_stage", 7)), "The safe-zone transition should complete stage 7.")
	var after_escape: Dictionary = _snapshot()
	_assert(not bool(_manager.call("complete_stage", 7)), "Stage 7 completion must be rejected on repeat.")
	_assert(_snapshot() == after_escape, "Repeated stage 7 completion must not emit another state change.")


func _prepare_stage6_handover(progress: int, parcels: Array[Dictionary]) -> void:
	_reset_manager()
	_manager.set("prolog_progress", progress)
	_manager.set("_indeks_tujuan", 2)
	_manager.set("paket_terscan", 1)
	_manager.set("sedang_bawa_paket", true)
	_manager.set("paket_dari_gudang_di_tangan", false)
	_manager.set("nama_paket_di_tangan", "Rumah Tua")
	_manager.set("paket_di_tangan_data", parcels)


func _reset_manager() -> void:
	_manager.call("reset_progress")
	_manager.call("start_prolog")


func _parcel(package_id: String, destination: String, cargo_slot: int) -> Dictionary:
	return {"id": package_id, "tujuan": destination, "slot": cargo_slot}


func _parcels(records: Array[Dictionary]) -> Array[Dictionary]:
	return records.duplicate(true)


func _snapshot() -> Dictionary:
	var hand_inventory: Array = _manager.get("paket_di_tangan_data")
	var motor_inventory: Array = _manager.get("paket_di_motor")
	var delivered_ids: Array = _manager.get("paket_ids_sudah_diserahkan")
	return {
		"progress": int(_manager.get("prolog_progress")),
		"route_index": int(_manager.get("_indeks_tujuan")),
		"destination": str(_manager.call("get_tujuan_aktif")),
		"hand_ready": bool(_manager.get("sedang_bawa_paket")),
		"warehouse_hand": bool(_manager.get("paket_dari_gudang_di_tangan")),
		"hand_name": str(_manager.get("nama_paket_di_tangan")),
		"package_ready": bool(_manager.get("paket_tujuan_siap")),
		"scanned_count": int(_manager.get("paket_terscan")),
		"hand_inventory": hand_inventory.duplicate(true),
		"motor_inventory": motor_inventory.duplicate(true),
		"delivered_ids": delivered_ids.duplicate(true)
	}


func _assert(condition: bool, message: String) -> void:
	if not condition:
		_current_failures.append(message)


func _on_stage_completed(stage_id: int) -> void:
	_observed_stages.append(stage_id)
