extends Node

signal prolog_stage_completed(stage: int)
signal mission_changed(definition: MissionDefinition)

const MISSION_CATALOG: MissionCatalog = preload("res://resources/missions/PrologMissionCatalog.tres")

var paket_terscan: int = 0
var total_paket_gudang: int = MISSION_CATALOG.warehouse_package_count
var sedang_bawa_paket: bool = false
var jumpscare_gudang_selesai: bool = false
var gudang_sudah_digembok: bool = false
var siap_keluar_gudang: bool = false
var prolog_mode: bool = false
var prolog_progress: int = 0
var antrean_tujuan: Array[String] = ["Bu Ratna", "Pos Ronda", "Rumah Tua"]
var indeks_tujuan: int = 0
var nama_paket_di_tangan: String = ""
var paket_dari_gudang_di_tangan: bool = false
var warna_paket_di_tangan: Color = Color("#9c7a54")
var paket_di_tangan_data: Array[Dictionary] = []
var paket_di_motor: Array[Dictionary] = []
var paket_ids_sudah_diserahkan: Array[String] = []
var paket_tujuan_siap: bool = false
var pos_ronda_event_selesai: bool = false


func reset_progress() -> void:
	paket_terscan = 0
	total_paket_gudang = MISSION_CATALOG.warehouse_package_count
	sedang_bawa_paket = false
	jumpscare_gudang_selesai = false
	gudang_sudah_digembok = false
	siap_keluar_gudang = false
	prolog_mode = false
	prolog_progress = 0
	antrean_tujuan.clear()
	for destination: String in MISSION_CATALOG.delivery_destinations:
		antrean_tujuan.append(destination)
	indeks_tujuan = 0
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


func complete_stage(stage_id: int) -> void:
	if stage_id <= prolog_progress:
		return
	prolog_progress = clampi(stage_id, 0, 6)
	prolog_stage_completed.emit(prolog_progress)
	mission_changed.emit(get_active_mission_definition())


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


func get_active_objective() -> String:
	var definition := get_active_mission_definition()
	return definition.objective if definition != null else "Semua tujuan utama selesai."

func get_tujuan_aktif() -> String:
	if indeks_tujuan < 0 or indeks_tujuan >= antrean_tujuan.size():
		return ""
	return antrean_tujuan[indeks_tujuan]


func mulai_bawa_paket_gudang(paket_id: String) -> bool:
	if sedang_bawa_paket or paket_id.is_empty():
		return false
	if paket_id not in ["paket_1", "paket_2", "paket_3"]:
		return false
	if _paket_id_sudah_dicatat(paket_id):
		return false
	var nomor_paket: int = int(paket_id.get_slice("_", 1))
	paket_dari_gudang_di_tangan = true
	nama_paket_di_tangan = "Bu Ratna" if nomor_paket <= 2 else "Rumah Tua"
	warna_paket_di_tangan = Color("#9c7a54") if nomor_paket <= 2 else Color("#8f2424")
	paket_di_tangan_data = [{
		"id": paket_id,
		"tujuan": nama_paket_di_tangan,
		"warna": warna_paket_di_tangan,
		"slot": nomor_paket - 1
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
		if paket_id.is_empty() or ids_masuk.has(paket_id) or paket_id in paket_ids_sudah_diserahkan:
			return false
		for paket_di_motor_saat_ini: Dictionary in paket_di_motor:
			if str(paket_di_motor_saat_ini.get("id", "")) == paket_id:
				return false
		ids_masuk[paket_id] = true
	for parcel: Dictionary in paket_di_tangan_data:
		paket_di_motor.append(parcel.duplicate(true))
	paket_di_motor.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.get("slot", 0)) < int(b.get("slot", 0)))
	paket_terscan = paket_di_motor.size()
	_clear_package_hand()
	_sinkronkan_tampilan_paket_motor()
	return true


func ambil_paket_untuk_tujuan(nama_tujuan: String) -> bool:
	if not paket_tujuan_siap or sedang_bawa_paket or nama_tujuan != get_tujuan_aktif():
		return false
	if nama_tujuan != "Bu Ratna" and nama_tujuan != "Rumah Tua":
		return false
	paket_di_tangan_data.clear()
	for index in range(paket_di_motor.size() - 1, -1, -1):
		var parcel: Dictionary = paket_di_motor[index]
		if str(parcel.get("tujuan", "")) == nama_tujuan:
			paket_di_tangan_data.push_front(parcel.duplicate(true))
			paket_di_motor.remove_at(index)
	if paket_di_tangan_data.is_empty():
		paket_tujuan_siap = false
		return false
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
	if indeks_tujuan >= antrean_tujuan.size() or paket_terscan <= 0 or sedang_bawa_paket:
		return false
	var tujuan: String = get_tujuan_aktif()
	if tujuan == "Bu Ratna" and prolog_progress < 1:
		return false
	if tujuan == "Pos Ronda":
		return false
	if tujuan == "Rumah Tua" and prolog_progress < 6:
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
	var jumlah_paket_wajib: int = 2 if nama_tujuan == "Bu Ratna" else 1 if nama_tujuan == "Rumah Tua" else 0
	if jumlah_paket_wajib == 0 or paket_di_tangan_data.size() != jumlah_paket_wajib:
		return false
	var paket_id_terlihat: Dictionary = {}
	for parcel: Dictionary in paket_di_tangan_data:
		var paket_id: String = str(parcel.get("id", ""))
		var tujuan_paket: String = str(parcel.get("tujuan", ""))
		if paket_id.is_empty() or paket_id_terlihat.has(paket_id) or tujuan_paket != nama_tujuan:
			return false
		if nama_tujuan == "Bu Ratna" and paket_id not in ["paket_1", "paket_2"]:
			return false
		if nama_tujuan == "Rumah Tua" and paket_id != "paket_3":
			return false
		paket_id_terlihat[paket_id] = true
	for parcel: Dictionary in paket_di_tangan_data:
		paket_ids_sudah_diserahkan.append(str(parcel.get("id", "")))
	_clear_package_hand()
	paket_tujuan_siap = false
	indeks_tujuan += 1
	if nama_tujuan == "Bu Ratna":
		complete_stage(3)
	return true


func catat_event_pos_ronda_selesai() -> void:
	if pos_ronda_event_selesai or prolog_progress < 4 or get_tujuan_aktif() != "Pos Ronda":
		return
	pos_ronda_event_selesai = true
	indeks_tujuan += 1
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
	if is_instance_valid(motor) and motor.has_method("_sync_cargo_display"):
		motor.call("_sync_cargo_display")


func motor_sedang_dikendarai() -> bool:
	var motor := get_tree().get_first_node_in_group("motor_vehicle") as Node
	return is_instance_valid(motor) and motor.get("sedang_dikendarai") == true
