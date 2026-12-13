extends Node

signal prolog_stage_completed(stage: int)
signal mission_changed(definition: MissionDefinition)

const MISSION_CATALOG: MissionCatalog = preload("res://resources/missions/PrologMissionCatalog.tres")

var paket_terscan: int = 0
var total_paket_gudang: int = MISSION_CATALOG.package_manifest.size()
var sedang_bawa_paket: bool = false
var jumpscare_gudang_selesai: bool = false
var gudang_sudah_digembok: bool = false
var siap_keluar_gudang: bool = false
var prolog_mode: bool = false
var prolog_progress: int = 0
var _antrean_tujuan: Array[String] = MISSION_CATALOG.delivery_destinations.duplicate()
var _indeks_tujuan: int = 0
var nama_paket_di_tangan: String = ""
var paket_dari_gudang_di_tangan: bool = false
var warna_paket_di_tangan: Color = Color("#9c7a54")
var paket_di_tangan_data: Array[Dictionary] = []
var paket_di_motor: Array[Dictionary] = []
var paket_ids_sudah_diserahkan: Array[String] = []
var paket_tujuan_siap: bool = false
var pos_ronda_event_selesai: bool = false
var _catalog_is_valid: bool = false


func _ready() -> void:
	var catalog_issues: PackedStringArray = MISSION_CATALOG.validate_catalog()
	for issue: String in catalog_issues:
		push_error("Katalog misi tidak valid: %s" % issue)
	_catalog_is_valid = catalog_issues.is_empty()
	if not _catalog_is_valid:
		return
	var warehouse_definition := _get_mission_for_stage(1)
	if warehouse_definition == null:
		push_error("Katalog misi tidak memiliki definisi stage gudang.")
		return
	total_paket_gudang = warehouse_definition.required_package_count
	if warehouse_definition.required_package_ids.size() != total_paket_gudang or total_paket_gudang != MISSION_CATALOG.package_manifest.size():
		push_error("Manifest paket dan kebutuhan misi gudang tidak cocok.")

func reset_progress() -> void:
	paket_terscan = 0
	var warehouse_definition := _get_mission_for_stage(1)
	total_paket_gudang = warehouse_definition.required_package_count if warehouse_definition != null else MISSION_CATALOG.package_manifest.size()
	sedang_bawa_paket = false
	jumpscare_gudang_selesai = false
	gudang_sudah_digembok = false
	siap_keluar_gudang = false
	prolog_mode = false
	prolog_progress = 0
	_antrean_tujuan.clear()
	for destination: String in MISSION_CATALOG.delivery_destinations:
		_antrean_tujuan.append(destination)
	_indeks_tujuan = 0
	nama_paket_di_tangan = ""
	paket_dari_gudang_di_tangan = false
	warna_paket_di_tangan = Color("#9c7a54")
	paket_di_tangan_data.clear()
	paket_di_motor.clear()
	paket_ids_sudah_diserahkan.clear()
	paket_tujuan_siap = false
	pos_ronda_event_selesai = false
	set_meta("paket_di_tangan_nama", "")
	mission_changed.emit(get_active_mission_definition())


func start_prolog() -> void:
	if not _catalog_is_valid:
		push_error("Prolog tidak dapat dimulai karena katalog misi tidak valid.")
		return
	prolog_mode = true


func mark_warehouse_door_locked() -> void:
	gudang_sudah_digembok = true


func mark_warehouse_scare_complete() -> void:
	jumpscare_gudang_selesai = true


func record_warehouse_scan() -> int:
	if paket_terscan >= total_paket_gudang:
		return paket_terscan
	paket_terscan += 1
	siap_keluar_gudang = paket_terscan >= total_paket_gudang
	return paket_terscan


func can_complete_stage(stage_id: int) -> bool:
	return _catalog_is_valid and stage_id == prolog_progress + 1 and _get_mission_for_stage(stage_id) != null


func complete_stage(stage_id: int) -> bool:
	if not _catalog_is_valid:
		return false
	if stage_id <= prolog_progress:
		return false
	if not can_complete_stage(stage_id):
		push_warning("Transisi misi ditolak: stage %d tidak mengikuti progres %d." % [stage_id, prolog_progress])
		return false
	prolog_progress = stage_id
	prolog_stage_completed.emit(prolog_progress)
	mission_changed.emit(get_active_mission_definition())
	return true


func _get_mission_for_stage(stage_id: int) -> MissionDefinition:
	for definition: MissionDefinition in MISSION_CATALOG.missions:
		if definition != null and definition.stage_id == stage_id:
			return definition
	return null


func get_active_mission_definition() -> MissionDefinition:
	for definition: MissionDefinition in MISSION_CATALOG.missions:
		if definition == null:
			continue
		if definition.stage_id > prolog_progress:
			return definition
	return null


func get_mission_definition(mission_id: String) -> MissionDefinition:
	for definition: MissionDefinition in MISSION_CATALOG.missions:
		if definition == null:
			continue
		if definition.mission_id == mission_id:
			return definition
	return null


func get_delivery_definition(destination: String) -> MissionDefinition:
	for definition: MissionDefinition in MISSION_CATALOG.missions:
		if definition == null or definition.destination != destination:
			continue
		if definition.accepts_package_handover:
			return definition
	return null


func get_package_definition(package_id: String) -> DeliveryPackageDefinition:
	for definition: DeliveryPackageDefinition in MISSION_CATALOG.package_manifest:
		if definition != null and definition.package_id == package_id:
			return definition
	return null


func get_active_objective() -> String:
	var definition := get_active_mission_definition()
	return definition.objective if definition != null else "Semua tujuan utama selesai."

func get_tujuan_aktif() -> String:
	if _indeks_tujuan < 0 or _indeks_tujuan >= _antrean_tujuan.size():
		return ""
	return _antrean_tujuan[_indeks_tujuan]


func create_checkpoint_save_snapshot() -> Dictionary:
	if not _catalog_is_valid or not prolog_mode or prolog_progress < 1 or prolog_progress > 6:
		return {}
	if sedang_bawa_paket or paket_dari_gudang_di_tangan or not paket_di_tangan_data.is_empty() or paket_terscan != paket_di_motor.size():
		return {}
	if not siap_keluar_gudang or not jumpscare_gudang_selesai or not gudang_sudah_digembok or pos_ronda_event_selesai != (prolog_progress >= 5):
		return {}
	var snapshot: Dictionary = {
		"progress": prolog_progress,
		"active_mission_id": "",
		"route_index": _indeks_tujuan,
		"cargo": [],
		"delivered_package_ids": paket_ids_sudah_diserahkan.duplicate()
	}
	var active_mission := get_active_mission_definition()
	if active_mission == null:
		return {}
	snapshot["active_mission_id"] = active_mission.mission_id
	var saved_cargo: Array[Dictionary] = []
	for parcel: Dictionary in paket_di_motor:
		saved_cargo.append({
			"id": str(parcel.get("id", "")),
			"destination": str(parcel.get("tujuan", "")),
			"slot": parcel.get("slot", -1)
		})
	snapshot["cargo"] = saved_cargo
	if not validate_checkpoint_save_snapshot(snapshot).is_empty():
		return {}
	return snapshot


func validate_checkpoint_save_snapshot(snapshot: Variant) -> PackedStringArray:
	var issues := PackedStringArray()
	if typeof(snapshot) != TYPE_DICTIONARY:
		issues.append("Data misi save harus berupa object.")
		return issues
	var data: Dictionary = snapshot
	var required_keys: Array[String] = ["progress", "active_mission_id", "route_index", "cargo", "delivered_package_ids"]
	if data.size() != required_keys.size():
		issues.append("Field data misi save tidak sesuai schema.")
		return issues
	for key: String in required_keys:
		if not data.has(key):
			issues.append("Field data misi save hilang: %s." % key)
	if not issues.is_empty():
		return issues
	if not _is_integer_value(data["progress"]) or not _is_integer_value(data["route_index"]):
		issues.append("Stage dan indeks rute harus berupa integer.")
		return issues
	var stage_id: int = int(data["progress"])
	if stage_id < 1 or stage_id > 6:
		issues.append("Save checkpoint hanya berlaku untuk stage 1 sampai 6.")
		return issues
	var expected_active_mission := _get_mission_for_stage(stage_id + 1)
	if expected_active_mission == null or typeof(data["active_mission_id"]) != TYPE_STRING or str(data["active_mission_id"]) != expected_active_mission.mission_id:
		issues.append("Misi aktif tidak cocok dengan stage checkpoint.")
	var expected_route_index: int = 0
	if stage_id >= 3:
		expected_route_index = 1
	if stage_id >= 5:
		expected_route_index = 2
	if stage_id >= 6:
		expected_route_index = 3
	if int(data["route_index"]) != expected_route_index:
		issues.append("Indeks rute tidak cocok dengan progres stage.")
	var expected_delivered: Array[String] = _get_delivered_package_ids_for_stage(stage_id)
	if typeof(data["delivered_package_ids"]) != TYPE_ARRAY:
		issues.append("Daftar paket terserahkan harus berupa array.")
	else:
		var delivered_data: Array = data["delivered_package_ids"]
		if delivered_data.size() != expected_delivered.size():
			issues.append("Jumlah paket terserahkan tidak cocok dengan stage.")
		else:
			for index: int in range(expected_delivered.size()):
				if typeof(delivered_data[index]) != TYPE_STRING or str(delivered_data[index]) != expected_delivered[index]:
					issues.append("Paket terserahkan tidak cocok dengan manifest misi.")
					break
	var expected_cargo: Array[Dictionary] = _get_expected_cargo_for_stage(stage_id)
	if typeof(data["cargo"]) != TYPE_ARRAY:
		issues.append("Inventaris motor harus berupa array.")
	else:
		var cargo_data: Array = data["cargo"]
		if cargo_data.size() != expected_cargo.size():
			issues.append("Jumlah paket di motor tidak cocok dengan stage.")
		else:
			for index: int in range(expected_cargo.size()):
				if typeof(cargo_data[index]) != TYPE_DICTIONARY:
					issues.append("Data paket di motor harus berupa object.")
					break
				var cargo_record: Dictionary = cargo_data[index]
				if cargo_record.size() != 3 or not cargo_record.has("id") or not cargo_record.has("destination") or not cargo_record.has("slot"):
					issues.append("Field paket di motor tidak sesuai schema.")
					break
				var expected_record: Dictionary = expected_cargo[index]
				if typeof(cargo_record["id"]) != TYPE_STRING or typeof(cargo_record["destination"]) != TYPE_STRING or not _is_integer_value(cargo_record["slot"]):
					issues.append("Tipe data paket di motor tidak valid.")
					break
				if str(cargo_record["id"]) != str(expected_record["id"]) or str(cargo_record["destination"]) != str(expected_record["destination"]) or int(cargo_record["slot"]) != int(expected_record["slot"]):
					issues.append("Paket di motor tidak cocok dengan manifest misi.")
					break
	return issues


func restore_checkpoint_save_snapshot(snapshot: Variant) -> bool:
	if not validate_checkpoint_save_snapshot(snapshot).is_empty():
		return false
	var data: Dictionary = snapshot
	var stage_id: int = int(data["progress"])
	var restored_cargo: Array[Dictionary] = []
	for saved_record: Dictionary in data["cargo"]:
		var package_id: String = str(saved_record["id"])
		var package_definition := get_package_definition(package_id)
		if package_definition == null:
			return false
		restored_cargo.append({
			"id": package_id,
			"tujuan": package_definition.destination,
			"warna": package_definition.display_color,
			"slot": package_definition.cargo_slot
		})
	prolog_mode = true
	prolog_progress = stage_id
	_indeks_tujuan = int(data["route_index"])
	paket_di_motor = restored_cargo
	paket_ids_sudah_diserahkan.clear()
	for package_id: String in data["delivered_package_ids"]:
		paket_ids_sudah_diserahkan.append(package_id)
	_clear_package_hand()
	paket_terscan = paket_di_motor.size()
	siap_keluar_gudang = true
	jumpscare_gudang_selesai = true
	gudang_sudah_digembok = true
	pos_ronda_event_selesai = stage_id >= 5
	_totalize_checkpoint_state(stage_id)
	_sinkronkan_tampilan_paket_motor()
	mission_changed.emit(get_active_mission_definition())
	return true


func _totalize_checkpoint_state(stage_id: int) -> void:
	# Stage 2 is the only checkpoint where the next delivery pickup is already open.
	paket_tujuan_siap = stage_id == 2


func _get_delivered_package_ids_for_stage(stage_id: int) -> Array[String]:
	var delivered: Array[String] = []
	for definition: MissionDefinition in MISSION_CATALOG.missions:
		if definition == null or definition.stage_id > stage_id or not definition.accepts_package_handover:
			continue
		for package_id: String in definition.required_package_ids:
			if package_id not in delivered:
				delivered.append(package_id)
	return delivered


func _get_expected_cargo_for_stage(stage_id: int) -> Array[Dictionary]:
	var delivered: Array[String] = _get_delivered_package_ids_for_stage(stage_id)
	var expected: Array[Dictionary] = []
	for package_definition: DeliveryPackageDefinition in MISSION_CATALOG.package_manifest:
		if package_definition == null or package_definition.package_id in delivered:
			continue
		expected.append({
			"id": package_definition.package_id,
			"destination": package_definition.destination,
			"slot": package_definition.cargo_slot
		})
	return expected


func _is_integer_value(value: Variant) -> bool:
	if typeof(value) == TYPE_INT:
		return true
	if typeof(value) != TYPE_FLOAT:
		return false
	var numeric_value: float = float(value)
	return absf(numeric_value) <= 2147483647.0 and floorf(numeric_value) == numeric_value


func restore_checkpoint_mission_state(stage_id: int) -> void:
	if stage_id == 0:
		paket_terscan = 0
		paket_di_motor.clear()
		paket_ids_sudah_diserahkan.clear()
		_clear_package_hand()
		_indeks_tujuan = 0
		gudang_sudah_digembok = false
		paket_tujuan_siap = false
		siap_keluar_gudang = false
		jumpscare_gudang_selesai = false
		pos_ronda_event_selesai = false
		return
	if stage_id >= 6:
		_indeks_tujuan = _antrean_tujuan.size()
		paket_di_motor.clear()
		paket_terscan = 0
		paket_ids_sudah_diserahkan.clear()
		for definition: DeliveryPackageDefinition in MISSION_CATALOG.package_manifest:
			if definition != null and not definition.package_id.is_empty():
				paket_ids_sudah_diserahkan.append(definition.package_id)
		_clear_package_hand()
		paket_tujuan_siap = false
		_sinkronkan_tampilan_paket_motor()


func mulai_bawa_paket_gudang(paket_id: String) -> bool:
	if sedang_bawa_paket or paket_id.is_empty():
		return false
	if not _is_cargo_inventory_valid():
		return false
	var package_definition := get_package_definition(paket_id)
	if package_definition == null:
		return false
	if _paket_id_sudah_dicatat(paket_id):
		return false
	paket_dari_gudang_di_tangan = true
	nama_paket_di_tangan = package_definition.destination
	warna_paket_di_tangan = package_definition.display_color
	paket_di_tangan_data = [{
		"id": paket_id,
		"tujuan": nama_paket_di_tangan,
		"warna": warna_paket_di_tangan,
		"slot": package_definition.cargo_slot
	}]
	sedang_bawa_paket = true
	set_meta("paket_di_tangan_nama", nama_paket_di_tangan)
	return true


func _paket_id_sudah_dicatat(paket_id: String) -> bool:
	if paket_id in paket_ids_sudah_diserahkan:
		return true
	for paket: Dictionary in paket_di_tangan_data:
		if str(paket.get("id", "")) == paket_id:
			return true
	for paket: Dictionary in paket_di_motor:
		if str(paket.get("id", "")) == paket_id:
			return true
	return false


func _is_package_records_valid(records: Array[Dictionary], reserved_package_ids: Dictionary, expected_destination: String = "") -> bool:
	var known_ids: Dictionary = reserved_package_ids.duplicate()
	for parcel: Dictionary in records:
		var package_id: String = str(parcel.get("id", ""))
		var package_definition: DeliveryPackageDefinition = get_package_definition(package_id)
		var parcel_slot: Variant = parcel.get("slot", -1)
		if package_definition == null or known_ids.has(package_id) or typeof(parcel_slot) != TYPE_INT:
			return false
		if str(parcel.get("tujuan", "")) != package_definition.destination or int(parcel_slot) != package_definition.cargo_slot:
			return false
		if not expected_destination.is_empty() and package_definition.destination != expected_destination:
			return false
		known_ids[package_id] = true
	return true


func _is_cargo_inventory_valid() -> bool:
	var reserved_package_ids: Dictionary = {}
	for package_id: String in paket_ids_sudah_diserahkan:
		if get_package_definition(package_id) == null or reserved_package_ids.has(package_id):
			return false
		reserved_package_ids[package_id] = true
	return _is_package_records_valid(paket_di_motor, reserved_package_ids)


func _is_hand_inventory_valid(expected_destination: String = "") -> bool:
	var reserved_package_ids: Dictionary = {}
	for package_id: String in paket_ids_sudah_diserahkan:
		if get_package_definition(package_id) == null or reserved_package_ids.has(package_id):
			return false
		reserved_package_ids[package_id] = true
	if not _is_package_records_valid(paket_di_motor, reserved_package_ids):
		return false
	for parcel: Dictionary in paket_di_motor:
		reserved_package_ids[str(parcel.get("id", ""))] = true
	return _is_package_records_valid(paket_di_tangan_data, reserved_package_ids, expected_destination)


func muat_paket_gudang_ke_motor() -> bool:
	if not sedang_bawa_paket or not paket_dari_gudang_di_tangan or paket_di_tangan_data.is_empty():
		return false
	if not _is_cargo_inventory_valid() or not _is_hand_inventory_valid():
		return false
	for parcel: Dictionary in paket_di_tangan_data:
		paket_di_motor.append(parcel.duplicate(true))
	paket_di_motor.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.get("slot", 0)) < int(b.get("slot", 0)))
	paket_terscan = paket_di_motor.size()
	siap_keluar_gudang = paket_terscan >= total_paket_gudang
	_clear_package_hand()
	_sinkronkan_tampilan_paket_motor()
	return true


func ambil_paket_untuk_tujuan(nama_tujuan: String) -> bool:
	if not paket_tujuan_siap or sedang_bawa_paket or nama_tujuan != get_tujuan_aktif():
		return false
	if not _is_cargo_inventory_valid():
		return false
	var delivery_definition := get_delivery_definition(nama_tujuan)
	if delivery_definition == null or (prolog_mode and not can_complete_stage(delivery_definition.stage_id)):
		return false
	var matching_indices: Array[int] = []
	var found_package_ids: Dictionary = {}
	for index in range(paket_di_motor.size()):
		var parcel: Dictionary = paket_di_motor[index]
		var package_id: String = str(parcel.get("id", ""))
		if package_id in delivery_definition.required_package_ids and str(parcel.get("tujuan", "")) == nama_tujuan and not found_package_ids.has(package_id):
			matching_indices.append(index)
			found_package_ids[package_id] = true
	if matching_indices.size() != delivery_definition.required_package_count:
		return false
	for expected_package_id: String in delivery_definition.required_package_ids:
		if not found_package_ids.has(expected_package_id):
			return false
	var picked_packages: Array[Dictionary] = []
	for index: int in matching_indices:
		picked_packages.append(paket_di_motor[index].duplicate(true))
	matching_indices.reverse()
	for index: int in matching_indices:
		paket_di_motor.remove_at(index)
	paket_di_tangan_data = picked_packages
	paket_di_tangan_data.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.get("slot", 0)) < int(b.get("slot", 0)))
	paket_terscan = paket_di_motor.size()
	paket_dari_gudang_di_tangan = false
	nama_paket_di_tangan = nama_tujuan
	warna_paket_di_tangan = paket_di_tangan_data[0].get("warna", Color("#9c7a54"))
	sedang_bawa_paket = true
	paket_tujuan_siap = false
	set_meta("paket_di_tangan_nama", nama_tujuan)
	_sinkronkan_tampilan_paket_motor()
	return true


func kembalikan_paket_ke_motor() -> bool:
	if not sedang_bawa_paket or paket_di_tangan_data.is_empty():
		return false
	if paket_dari_gudang_di_tangan:
		return muat_paket_gudang_ke_motor()
	if not _is_cargo_inventory_valid() or not _is_hand_inventory_valid():
		return false
	for parcel: Dictionary in paket_di_tangan_data:
		paket_di_motor.append(parcel.duplicate(true))
	paket_di_motor.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.get("slot", 0)) < int(b.get("slot", 0)))
	paket_terscan = paket_di_motor.size()
	paket_tujuan_siap = true
	_clear_package_hand()
	_sinkronkan_tampilan_paket_motor()
	return true


func buka_tujuan_paket() -> bool:
	if _indeks_tujuan >= _antrean_tujuan.size() or paket_terscan <= 0 or sedang_bawa_paket:
		return false
	if not _is_cargo_inventory_valid():
		return false
	var tujuan: String = get_tujuan_aktif()
	var delivery_definition := get_delivery_definition(tujuan)
	if delivery_definition == null or prolog_progress < delivery_definition.unlock_after_stage:
		return false
	if prolog_mode and not can_complete_stage(delivery_definition.stage_id):
		return false
	var available_package_ids: Dictionary = {}
	for parcel: Dictionary in paket_di_motor:
		available_package_ids[str(parcel.get("id", ""))] = true
	for expected_package_id: String in delivery_definition.required_package_ids:
		if not available_package_ids.has(expected_package_id):
			return false
	paket_tujuan_siap = true
	return true


func ambil_paket_dari_motor() -> bool:
	return ambil_paket_untuk_tujuan(get_tujuan_aktif())


func serahkan_paket_tujuan(nama_tujuan: String) -> bool:
	if not sedang_bawa_paket or nama_paket_di_tangan != nama_tujuan or get_tujuan_aktif() != nama_tujuan:
		return false
	if paket_dari_gudang_di_tangan or paket_di_tangan_data.is_empty():
		return false
	if not _is_cargo_inventory_valid() or not _is_hand_inventory_valid(nama_tujuan):
		return false
	var delivery_definition := get_delivery_definition(nama_tujuan)
	if delivery_definition == null or not delivery_definition.accepts_package_handover or paket_di_tangan_data.size() != delivery_definition.required_package_count:
		return false
	if prolog_mode and not can_complete_stage(delivery_definition.stage_id):
		return false
	var paket_id_terlihat: Dictionary = {}
	for parcel: Dictionary in paket_di_tangan_data:
		var paket_id: String = str(parcel.get("id", ""))
		var tujuan_paket: String = str(parcel.get("tujuan", ""))
		if paket_id.is_empty() or paket_id_terlihat.has(paket_id) or tujuan_paket != nama_tujuan or paket_id not in delivery_definition.required_package_ids:
			return false
		paket_id_terlihat[paket_id] = true
	for expected_package_id: String in delivery_definition.required_package_ids:
		if not paket_id_terlihat.has(expected_package_id):
			return false
	for parcel: Dictionary in paket_di_tangan_data:
		paket_ids_sudah_diserahkan.append(str(parcel.get("id", "")))
	_clear_package_hand()
	paket_tujuan_siap = false
	_indeks_tujuan += 1
	if prolog_mode and not complete_stage(delivery_definition.stage_id):
		push_error("Serah-terima tervalidasi tetapi transaksi stage %d gagal di-commit." % delivery_definition.stage_id)
		return false
	return true


func catat_event_pos_ronda_selesai() -> bool:
	if pos_ronda_event_selesai or prolog_progress < 4 or get_tujuan_aktif() != "Pos Ronda":
		return false
	if prolog_mode and not can_complete_stage(5):
		return false
	pos_ronda_event_selesai = true
	_indeks_tujuan += 1
	return not prolog_mode or complete_stage(5)


func _clear_package_hand() -> void:
	sedang_bawa_paket = false
	paket_dari_gudang_di_tangan = false
	nama_paket_di_tangan = ""
	warna_paket_di_tangan = Color("#9c7a54")
	paket_di_tangan_data.clear()
	set_meta("paket_di_tangan_nama", "")


func _sinkronkan_tampilan_paket_motor() -> void:
	var motor := get_tree().get_first_node_in_group("motor_vehicle") as Node
	if is_instance_valid(motor) and motor.has_method("sync_cargo_display"):
		motor.call("sync_cargo_display")


func motor_sedang_dikendarai() -> bool:
	var motor := get_tree().get_first_node_in_group("motor_vehicle") as Node
	return is_instance_valid(motor) and motor.get("sedang_dikendarai") == true
