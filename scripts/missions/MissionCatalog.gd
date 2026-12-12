class_name MissionCatalog
extends Resource

@export var missions: Array[Resource] = []
@export var delivery_destinations: Array[String] = ["Bu Ratna", "Pos Ronda", "Rumah Tua"]
@export_range(1, 12) var warehouse_package_count: int = 3
