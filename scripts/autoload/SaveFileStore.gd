class_name SaveFileStore
extends RefCounted

const SLOT_IDS: Array[String] = ["a", "b"]

var _directory_path: String = "user://pengantar_malam"
var last_error: String = ""


func configure(directory_path: String) -> bool:
	if not directory_path.begins_with("user://"):
		last_error = "Lokasi save harus berada di user://."
		return false
	_directory_path = directory_path.trim_suffix("/")
	return true


func get_slot_path(slot_id: String) -> String:
	if slot_id not in SLOT_IDS:
		return ""
	return _directory_path.path_join("save_%s.json" % slot_id)


func read_slots() -> Array[Dictionary]:
	var slots: Array[Dictionary] = []
	for slot_id: String in SLOT_IDS:
		var path: String = get_slot_path(slot_id)
		var entry: Dictionary = {"slot": slot_id, "path": path, "exists": FileAccess.file_exists(path), "valid_json": false, "data": {}, "error": ""}
		if not bool(entry["exists"]):
			slots.append(entry)
			continue
		var file: FileAccess = FileAccess.open(path, FileAccess.READ)
		if file == null:
			entry["error"] = "File save tidak dapat dibaca."
			slots.append(entry)
			continue
		var parser := JSON.new()
		var parse_error: Error = parser.parse(file.get_as_text())
		file.close()
		if parse_error != OK or typeof(parser.data) != TYPE_DICTIONARY:
			entry["error"] = "JSON save rusak atau bukan object."
			slots.append(entry)
			continue
		entry["valid_json"] = true
		entry["data"] = parser.data
		slots.append(entry)
	return slots


func write_atomic(data: Dictionary) -> bool:
	last_error = ""
	if not _ensure_directory():
		return false
	var serialized: String = JSON.stringify(data, "\t")
	var parsed_copy := JSON.new()
	if parsed_copy.parse(serialized) != OK or typeof(parsed_copy.data) != TYPE_DICTIONARY:
		last_error = "Data save gagal diverifikasi sebelum ditulis."
		return false
	var target_path: String = _choose_target_path()
	if target_path.is_empty():
		last_error = "Slot save tujuan tidak dapat ditentukan."
		return false
	var temporary_path: String = target_path + ".tmp"
	var write_file: FileAccess = FileAccess.open(temporary_path, FileAccess.WRITE)
	if write_file == null:
		last_error = "File sementara save tidak dapat dibuat."
		return false
	write_file.store_string(serialized)
	write_file.flush()
	var write_error: Error = write_file.get_error()
	write_file.close()
	if write_error != OK:
		last_error = "Penulisan file sementara save tidak selesai."
		return false
	var verify_file: FileAccess = FileAccess.open(temporary_path, FileAccess.READ)
	if verify_file == null:
		last_error = "File sementara save tidak dapat dibaca ulang."
		return false
	var verify_parser := JSON.new()
	var verify_error: Error = verify_parser.parse(verify_file.get_as_text())
	verify_file.close()
	if verify_error != OK or typeof(verify_parser.data) != TYPE_DICTIONARY:
		last_error = "File sementara save gagal diverifikasi setelah ditulis."
		return false
	var target_absolute: String = ProjectSettings.globalize_path(target_path)
	if FileAccess.file_exists(target_path):
		var remove_error: Error = DirAccess.remove_absolute(target_absolute)
		if remove_error != OK:
			last_error = "Slot save lama tidak dapat diganti."
			return false
	var rename_error: Error = DirAccess.rename_absolute(ProjectSettings.globalize_path(temporary_path), target_absolute)
	if rename_error != OK:
		last_error = "File sementara tidak dapat dipindahkan ke slot save."
		return false
	return true


func clear_all() -> bool:
	last_error = ""
	var paths: Array[String] = []
	for slot_id: String in SLOT_IDS:
		var slot_path: String = get_slot_path(slot_id)
		paths.append(slot_path)
		paths.append(slot_path + ".tmp")
	for path: String in paths:
		if not FileAccess.file_exists(path):
			continue
		var remove_error: Error = DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		if remove_error != OK:
			last_error = "Save lama tidak dapat dihapus: %s." % path.get_file()
			return false
	return true


func _ensure_directory() -> bool:
	var absolute_directory: String = ProjectSettings.globalize_path(_directory_path)
	var make_error: Error = DirAccess.make_dir_recursive_absolute(absolute_directory)
	if make_error != OK and make_error != ERR_ALREADY_EXISTS:
		last_error = "Folder user:// untuk save tidak dapat dibuat."
		return false
	return true


func _choose_target_path() -> String:
	var entries: Array[Dictionary] = read_slots()
	var valid_entries: Array[Dictionary] = []
	for entry: Dictionary in entries:
		if bool(entry["valid_json"]):
			valid_entries.append(entry)
	if valid_entries.is_empty():
		for entry: Dictionary in entries:
			if not bool(entry["exists"]):
				return str(entry["path"])
		return str(entries[0]["path"])
	var newest: Dictionary = valid_entries[0]
	var newest_generation: int = _get_generation(newest)
	for candidate: Dictionary in valid_entries.slice(1):
		var candidate_generation: int = _get_generation(candidate)
		if candidate_generation > newest_generation:
			newest = candidate
			newest_generation = candidate_generation
	for entry: Dictionary in entries:
		if str(entry["slot"]) != str(newest["slot"]):
			return str(entry["path"])
	return ""


func _get_generation(entry: Dictionary) -> int:
	var data: Dictionary = entry.get("data", {}) as Dictionary
	var generation: Variant = data.get("generation", 0)
	if typeof(generation) == TYPE_INT:
		return int(generation)
	if typeof(generation) == TYPE_FLOAT:
		var numeric_generation: float = float(generation)
		if absf(numeric_generation) <= 2147483647.0 and floorf(numeric_generation) == numeric_generation:
			return int(numeric_generation)
	return 0
