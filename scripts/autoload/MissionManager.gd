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
var _antrean_tujuan: Array[String] = ["Bu Ratna", "Pos Ronda", "Rumah Tua"]
var _indeks_tujuan: int = 0
var nama_paket_di_tangan: String = ""
var paket_dari_gudang_di_tangan: bool = false
var warna_paket_di_tangan: Color = Color("#9c7a54")
var paket_di_tangan_data: Array[Dictionary] = []
var paket_di_motor: Array[Dictionary] = []
var paket_ids_sudah_diserahkan: Array[String] = []
var paket_tujuan_siap: bool = false
var pos_ronda_event_selesai: bool = false


func _ready() -> void:
	var warehouse_definition := _get_mission_for_stage(1)
	if warehouse_definition == null:
		push_error("Katalog misi tidak memiliki definisi stage gudang.")
		return
	total_paket_gudang = warehouse_definition.required_package_count
	if warehouse_definition.required_package_ids.size() != total_paket_gudang or total_paket_gudang != MISSION_CATALOG.package_manifest.size():
		push_error("Manifest paket dan kebutuhan misi gudang tidak cocok.")
	var known_package_ids: Dictionary = {}
	for package_resource: Resource in MISSION_CATALOG.package_manifest:
		var package_definition := package_resource as DeliveryPackageDefinition
		if package_definition == null or package_definition.package_id.is_empty() or known_package_ids.has(package_definition.package_id):
			push_error("Manifest paket berisi definisi kosong atau ID duplikat.")
			continue
		known_package_ids[package_definition.package_id] = true
	for package_id: String in warehouse_definition.required_package_ids:
		if not known_package_ids.has(package_id):
			push_error("Paket wajib gudang '%s' tidak tersedia pada manifest." % package_id)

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


func complete_stage(stage_id: int) -> void:
	if stage_id <= prolog_progress:
		return
	if stage_id != prolog_progress + 1 or _get_mission_for_stage(stage_id) == null:
		push_warning("Transisi misi ditolak: stage %d tidak mengikuti progres %d." % [stage_id, prolog_progress])
		return
	prolog_progress = stage_id
	prolog_stage_completed.emit(prolog_progress)
	mission_changed.emit(get_active_mission_definition())


func _get_mission_for_stage(stage_id: int) -> MissionDefinition:
	for mission_resource: Resource in MISSION_CATALOG.missions:
		var definition := mission_resource as MissionDefinition
		if definition != null and definition.stage_id == stage_id:
			return definition
	return null


func get_active_mission_definition() -> MissionDefinition:
	for mission_resource: Resource in MISSION_CATALOG.missions:
		var definition := mission_resource as MissionDefinition
		if definition == null:
			continue
		if definition.stage_id > prolog_progress:
			return definition
	return null


func get_mission_definition(mission_id: String) -> MissionDefinition:
	for mission_resource: Resource in MISSION_CATALOG.missions:
		var definition := mission_resource as MissionDefinition
		if definition == null:
			continue
		if definition.mission_id == mission_id:
			return definition
	return null


func get_delivery_definition(destination: String) -> MissionDefinition:
	for mission_resource: Resource in MISSION_CATALOG.missions:
		var definition := mission_resource as MissionDefinition
		if definition == null or definition.destination != destination:
			continue
		if definition.required_package_ids.size() == definition.required_package_count and definition.required_package_count > 0:
			return definition
	return null


func get_package_definition(package_id: String) -> DeliveryPackageDefinition:
	for package_resource: Resource in MISSION_CATALOG.package_manifest:
		var definition := package_resource as DeliveryPackageDefinition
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
		var old_house_index: int = _antrean_tujuan.find("Rumah Tua")
		if old_house_index >= 0:
			_indeks_tujuan = old_house_index
		_clear_package_hand()
		paket_tujuan_siap = false


func mulai_bawa_paket_gudang(paket_id: String) -> bool:
	if sedang_bawa_paket or paket_id.is_empty():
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


func muat_paket_gudang_ke_motor() -> bool:
	if not sedang_bawa_paket or not paket_dari_gudang_di_tangan or paket_di_tangan_data.is_empty():
		return false
	var ids_masuk: Dictionary = {}
	for parcel: Dictionary in paket_di_tangan_data:
		var paket_id: String = str(parcel.get("id", ""))
		var package_definition := get_package_definition(paket_id)
		if package_definition == null or ids_masuk.has(paket_id) or paket_id in paket_ids_sudah_diserahkan:
			return false
		if str(parcel.get("tujuan", "")) != package_definition.destination or int(parcel.get("slot", -1)) != package_definition.cargo_slot:
			return false
		for paket_di_motor_saat_ini: Dictionary in paket_di_motor:
			if str(paket_di_motor_saat_ini.get("id", "")) == paket_id:
				return false
		ids_masuk[paket_id] = true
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
	var delivery_definition := get_delivery_definition(nama_tujuan)
	if delivery_definition == null:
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
	matching_indices.reverse()
	var picked_packages: Array[Dictionary] = []
	for index: int in matching_indices:
		picked_packages.push_front(paket_di_motor[index].duplicate(true))
		paket_di_motor.remove_at(index)
	for expected_package_id: String in delivery_definition.required_package_ids:
		if not found_package_ids.has(expected_package_id):
			return false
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
	var tujuan: String = get_tujuan_aktif()
	var delivery_definition := get_delivery_definition(tujuan)
	if delivery_definition == null or prolog_progress < delivery_definition.unlock_after_stage:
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
	var delivery_definition := get_delivery_definition(nama_tujuan)
	if delivery_definition == null or paket_di_tangan_data.size() != delivery_definition.required_package_count:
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
	complete_stage(delivery_definition.stage_id)
	return true


func catat_event_pos_ronda_selesai() -> void:
	if pos_ronda_event_selesai or prolog_progress < 4 or get_tujuan_aktif() != "Pos Ronda":
		return
	pos_ronda_event_selesai = true
	_indeks_tujuan += 1
	complete_stage(5)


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
