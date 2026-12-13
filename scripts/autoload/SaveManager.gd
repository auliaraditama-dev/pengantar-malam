extends Node

const SAVE_SCHEMA_VERSION: int = 1
const SAVE_DIRECTORY: String = "user://pengantar_malam"

var autosave_enabled: bool = true
var last_error: String = ""

var _store: SaveFileStore
var _ending_started: bool = false


func _ready() -> void:
	_store = SaveFileStore.new()
	_store.configure(SAVE_DIRECTORY)
	if not MissionManager.prolog_stage_completed.is_connected(_on_prolog_stage_completed):
		MissionManager.prolog_stage_completed.connect(_on_prolog_stage_completed)
	if not GameManager.ending_requested.is_connected(_on_ending_requested):
		GameManager.ending_requested.connect(_on_ending_requested)
	if not GameManager.game_reset.is_connected(_on_game_reset):
		GameManager.game_reset.connect(_on_game_reset)


func configure_storage_for_tests(directory_path: String) -> bool:
	if _store == null:
		_store = SaveFileStore.new()
	return _store.configure(directory_path)


func has_valid_save() -> bool:
	return _resolve_load_candidate().get("status", "") == "valid"


func save_checkpoint() -> bool:
	last_error = ""
	if _store == null:
		_store = SaveFileStore.new()
		_store.configure(SAVE_DIRECTORY)
	if _ending_started or MissionManager.prolog_progress < 1 or MissionManager.prolog_progress > 6:
		last_error = "Tidak ada checkpoint misi yang dapat disimpan saat ini."
		return false
	if _has_unsupported_schema():
		last_error = "Save berasal dari schema yang belum didukung; file dipertahankan tanpa ditimpa."
		return false
	var mission_snapshot: Dictionary = MissionManager.create_checkpoint_save_snapshot()
	if mission_snapshot.is_empty():
		last_error = "State misi bukan checkpoint yang valid dan tidak disimpan."
		return false
	var expected_phone_cracked: bool = int(mission_snapshot["progress"]) >= 5
	if GameManager.hp_retak != expected_phone_cracked:
		last_error = "State HP tidak konsisten dengan checkpoint misi."
		return false
	var generation: int = _highest_generation() + 1
	var save_data: Dictionary = {
		"schema_version": SAVE_SCHEMA_VERSION,
		"generation": generation,
		"saved_at_unix": int(Time.get_unix_time_from_system()),
		"checkpoint": {"stage": int(mission_snapshot["progress"])},
		"mission": mission_snapshot,
		"game": {"hp_cracked": GameManager.hp_retak}
	}
	var validation_error: String = _validate_save_data(save_data)
	if not validation_error.is_empty():
		last_error = validation_error
		return false
	if not _store.write_atomic(save_data):
		last_error = _store.last_error
		return false
	return true


func load_game() -> bool:
	last_error = ""
	var result: Dictionary = _resolve_load_candidate()
	if str(result.get("status", "")) != "valid":
		last_error = str(result.get("error", "Save tidak tersedia atau tidak valid."))
		return false
	var data: Dictionary = result["data"]
	var mission_snapshot: Dictionary = data["mission"]
	# Both state owners validate before either one is changed.
	var mission_issues: PackedStringArray = MissionManager.validate_checkpoint_save_snapshot(mission_snapshot)
	if not mission_issues.is_empty():
		last_error = "Progres misi save tidak valid: %s" % "; ".join(mission_issues)
		return false
	if not MissionManager.restore_checkpoint_save_snapshot(mission_snapshot):
		last_error = "Progres misi tidak dapat dipulihkan."
		return false
	GameManager.set_hp_retak(bool((data["game"] as Dictionary)["hp_cracked"]))
	return true


func clear_save() -> bool:
	last_error = ""
	_ending_started = false
	if _store == null:
		_store = SaveFileStore.new()
		_store.configure(SAVE_DIRECTORY)
	if not _store.clear_all():
		last_error = _store.last_error
		return false
	return true


func _on_prolog_stage_completed(stage_id: int) -> void:
	if not autosave_enabled:
		return
	if stage_id >= 7:
		clear_save()
		_ending_started = true
		return
	call_deferred("_save_completed_stage_checkpoint", stage_id)


func _save_completed_stage_checkpoint(stage_id: int) -> void:
	if not autosave_enabled or _ending_started or MissionManager.prolog_progress != stage_id:
		return
	if not save_checkpoint():
		push_warning("Checkpoint belum tersimpan: %s" % last_error)


func _on_ending_requested() -> void:
	if not autosave_enabled:
		return
	_ending_started = true
	clear_save()
	_ending_started = true


func _on_game_reset() -> void:
	_ending_started = false


func _resolve_load_candidate() -> Dictionary:
	if _store == null:
		_store = SaveFileStore.new()
		_store.configure(SAVE_DIRECTORY)
	var candidates: Array[Dictionary] = []
	var unsupported_generation: int = -1
	for entry: Dictionary in _store.read_slots():
		if not bool(entry.get("exists", false)) or not bool(entry.get("valid_json", false)):
			continue
		var data: Dictionary = entry.get("data", {}) as Dictionary
		var generation: Variant = data.get("generation", -1)
		if not _is_integer_value(generation) or int(generation) < 1:
			continue
		var schema_version: Variant = data.get("schema_version", -1)
		if not _is_integer_value(schema_version) or int(schema_version) != SAVE_SCHEMA_VERSION:
			unsupported_generation = maxi(unsupported_generation, int(generation))
		candidates.append({"generation": int(generation), "data": data, "slot": str(entry.get("slot", ""))})
	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["generation"]) > int(b["generation"]))
	if not candidates.is_empty() and unsupported_generation >= int(candidates[0]["generation"]):
		return {"status": "unsupported", "error": "Versi save tidak dikenal. Mulai baru hanya akan dilakukan bila dipilih secara eksplisit."}
	for candidate: Dictionary in candidates:
		var data: Dictionary = candidate["data"]
		var validation_error: String = _validate_save_data(data)
		if validation_error.is_empty():
			return {"status": "valid", "data": data, "slot": candidate["slot"]}
	return {"status": "invalid", "error": "Tidak ada slot save yang dapat dipulihkan."}


func _validate_save_data(data: Variant) -> String:
	if typeof(data) != TYPE_DICTIONARY:
		return "Data save harus berupa object."
	var save_data: Dictionary = data
	var expected_keys: Array[String] = ["schema_version", "generation", "saved_at_unix", "checkpoint", "mission", "game"]
	if save_data.size() != expected_keys.size():
		return "Field save tidak sesuai schema."
	for key: String in expected_keys:
		if not save_data.has(key):
			return "Field save hilang: %s." % key
	if not _is_integer_value(save_data["schema_version"]) or int(save_data["schema_version"]) != SAVE_SCHEMA_VERSION:
		return "Versi save tidak didukung."
	if not _is_integer_value(save_data["generation"]) or int(save_data["generation"]) < 1:
		return "Nomor generasi save tidak valid."
	if not _is_integer_value(save_data["saved_at_unix"]) or int(save_data["saved_at_unix"]) < 0:
		return "Waktu save tidak valid."
	if typeof(save_data["checkpoint"]) != TYPE_DICTIONARY or typeof(save_data["mission"]) != TYPE_DICTIONARY or typeof(save_data["game"]) != TYPE_DICTIONARY:
		return "Bagian checkpoint, mission, atau game tidak valid."
	var checkpoint: Dictionary = save_data["checkpoint"]
	var mission: Dictionary = save_data["mission"]
	var game: Dictionary = save_data["game"]
	if checkpoint.size() != 1 or not _is_integer_value(checkpoint.get("stage", null)):
		return "Checkpoint save tidak valid."
	if int(checkpoint["stage"]) != int(mission.get("progress", -1)):
		return "Stage checkpoint dan progres misi berbeda."
	if game.size() != 1 or typeof(game.get("hp_cracked", null)) != TYPE_BOOL:
		return "State game save tidak valid."
	var stage_id: int = int(checkpoint["stage"])
	if bool(game["hp_cracked"]) != (stage_id >= 5):
		return "State HP tidak cocok dengan checkpoint."
	var mission_issues: PackedStringArray = MissionManager.validate_checkpoint_save_snapshot(mission)
	if not mission_issues.is_empty():
		return "Progres misi save tidak valid: %s" % "; ".join(mission_issues)
	return ""


func _has_unsupported_schema() -> bool:
	if _store == null:
		return false
	for entry: Dictionary in _store.read_slots():
		if not bool(entry.get("valid_json", false)):
			continue
		var data: Dictionary = entry.get("data", {}) as Dictionary
		var schema_version: Variant = data.get("schema_version", -1)
		if not _is_integer_value(schema_version) or int(schema_version) != SAVE_SCHEMA_VERSION:
			return true
	return false


func _highest_generation() -> int:
	var highest: int = 0
	if _store == null:
		return highest
	for entry: Dictionary in _store.read_slots():
		if not bool(entry.get("valid_json", false)):
			continue
		var generation: Variant = (entry.get("data", {}) as Dictionary).get("generation", 0)
		if _is_integer_value(generation):
			highest = maxi(highest, int(generation))
	return highest


func _is_integer_value(value: Variant) -> bool:
	if typeof(value) == TYPE_INT:
		return true
	if typeof(value) != TYPE_FLOAT:
		return false
	var numeric_value: float = float(value)
	return absf(numeric_value) <= 2147483647.0 and floorf(numeric_value) == numeric_value
