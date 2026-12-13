class_name MissionCatalog
extends Resource

@export var missions: Array[MissionDefinition] = []
@export var package_manifest: Array[DeliveryPackageDefinition] = []
@export var delivery_destinations: Array[String] = ["Bu Ratna", "Pos Ronda", "Rumah Tua"]

const WAREHOUSE_DESTINATION: String = "Gudang Ekspedisi"


func validate_catalog() -> PackedStringArray:
	var issues := PackedStringArray()
	if missions.is_empty():
		issues.append("Daftar stage misi kosong.")
	if package_manifest.is_empty():
		issues.append("Manifest paket gudang kosong.")
	if delivery_destinations.is_empty():
		issues.append("Daftar tujuan pengantaran kosong.")
	var known_destinations: Dictionary = {}
	for destination: String in delivery_destinations:
		if destination.strip_edges().is_empty() or known_destinations.has(destination):
			issues.append("Tujuan kosong atau duplikat: '%s'." % destination)
		else:
			known_destinations[destination] = true

	var known_package_ids: Dictionary = {}
	var known_cargo_slots: Dictionary = {}
	for package_definition: DeliveryPackageDefinition in package_manifest:
		if package_definition == null or package_definition.package_id.strip_edges().is_empty():
			issues.append("Manifest memuat definisi paket kosong atau tanpa ID.")
			continue
		if known_package_ids.has(package_definition.package_id):
			issues.append("ID paket duplikat: '%s'." % package_definition.package_id)
		else:
			known_package_ids[package_definition.package_id] = package_definition
		if not known_destinations.has(package_definition.destination):
			issues.append("Paket '%s' menunjuk tujuan yang tidak terdaftar: '%s'." % [package_definition.package_id, package_definition.destination])
		if package_definition.cargo_slot < 0 or known_cargo_slots.has(package_definition.cargo_slot):
			issues.append("Slot motor paket kosong atau duplikat: %d." % package_definition.cargo_slot)
		else:
			known_cargo_slots[package_definition.cargo_slot] = package_definition.package_id

	var known_mission_ids: Dictionary = {}
	var known_stage_ids: Dictionary = {}
	var referenced_package_ids: Dictionary = {}
	var handover_destinations: Dictionary = {}
	for index: int in range(missions.size()):
		var mission: MissionDefinition = missions[index]
		if mission == null:
			issues.append("Definisi stage pada indeks %d kosong." % index)
			continue
		if mission.stage_id != index + 1:
			issues.append("Stage harus berurutan mulai dari 1; indeks %d memuat stage %d." % [index, mission.stage_id])
		if known_stage_ids.has(mission.stage_id):
			issues.append("ID stage duplikat: %d." % mission.stage_id)
		else:
			known_stage_ids[mission.stage_id] = true
		if mission.mission_id.strip_edges().is_empty() or known_mission_ids.has(mission.mission_id):
			issues.append("ID misi kosong atau duplikat: '%s'." % mission.mission_id)
		else:
			known_mission_ids[mission.mission_id] = true
		if mission.title.strip_edges().is_empty() or mission.objective.strip_edges().is_empty():
			issues.append("Stage %d harus memiliki judul dan objective." % mission.stage_id)
		if mission.destination.strip_edges().is_empty():
			issues.append("Stage %d belum memiliki tujuan." % mission.stage_id)
		elif mission.stage_id == 1 and mission.destination != WAREHOUSE_DESTINATION:
			issues.append("Stage 1 harus menunjuk tujuan '%s'." % WAREHOUSE_DESTINATION)
		elif mission.stage_id > 1 and not known_destinations.has(mission.destination):
			issues.append("Stage %d menunjuk tujuan yang tidak terdaftar: '%s'." % [mission.stage_id, mission.destination])
		if mission.required_package_count < 0 or mission.required_package_ids.size() != mission.required_package_count:
			issues.append("Jumlah dan daftar ID paket stage %d tidak cocok." % mission.stage_id)
		if mission.unlock_after_stage < 0 or mission.unlock_after_stage >= mission.stage_id:
			issues.append("unlock_after_stage stage %d harus lebih kecil dari stage itu sendiri." % mission.stage_id)
		elif mission.unlock_after_stage > 0 and not known_stage_ids.has(mission.unlock_after_stage):
			issues.append("Stage %d membuka setelah stage yang tidak tersedia: %d." % [mission.stage_id, mission.unlock_after_stage])
		if mission.stage_id == 1 and mission.accepts_package_handover:
			issues.append("Stage gudang tidak boleh menerima serah-terima paket.")

		var mission_package_ids: Dictionary = {}
		for package_id: String in mission.required_package_ids:
			if package_id.strip_edges().is_empty():
				issues.append("Stage %d mencantumkan ID paket kosong." % mission.stage_id)
				continue
			if mission_package_ids.has(package_id):
				issues.append("Stage %d mencantumkan paket '%s' lebih dari sekali." % [mission.stage_id, package_id])
				continue
			mission_package_ids[package_id] = true
			referenced_package_ids[package_id] = true
			if not known_package_ids.has(package_id):
				issues.append("Stage %d menunjuk paket yang tidak ada: '%s'." % [mission.stage_id, package_id])
				continue
			var package_definition: DeliveryPackageDefinition = known_package_ids[package_id] as DeliveryPackageDefinition
			if mission.accepts_package_handover and package_definition.destination != mission.destination:
				issues.append("Paket '%s' dan stage %d memiliki tujuan berbeda." % [package_id, mission.stage_id])
		if mission.accepts_package_handover and (mission.required_package_count == 0 or not known_destinations.has(mission.destination)):
			issues.append("Stage serah-terima %d harus memiliki tujuan dan paket yang valid." % mission.stage_id)
		if mission.accepts_package_handover:
			if handover_destinations.has(mission.destination):
				issues.append("Tujuan '%s' memiliki lebih dari satu stage serah-terima." % mission.destination)
			handover_destinations[mission.destination] = mission.stage_id

	if missions.size() > 0 and missions[0] != null:
		var warehouse_definition: MissionDefinition = missions[0]
		if warehouse_definition.stage_id != 1 or warehouse_definition.required_package_count != package_manifest.size():
			issues.append("Kebutuhan paket stage gudang tidak cocok dengan manifest.")
		var warehouse_package_ids: Dictionary = {}
		for package_id: String in warehouse_definition.required_package_ids:
			warehouse_package_ids[package_id] = true
		for package_id: String in known_package_ids:
			if not warehouse_package_ids.has(package_id):
				issues.append("Paket manifest '%s' tidak tercantum di stage gudang." % package_id)
	for package_id: String in known_package_ids:
		if not referenced_package_ids.has(package_id):
			issues.append("Paket manifest '%s' tidak dirujuk oleh stage mana pun." % package_id)
		var package_definition: DeliveryPackageDefinition = known_package_ids[package_id] as DeliveryPackageDefinition
		if not handover_destinations.has(package_definition.destination):
			issues.append("Paket '%s' tidak memiliki stage serah-terima untuk tujuan '%s'." % [package_id, package_definition.destination])
	return issues
