class_name MissionDefinition
extends Resource

@export var stage_id: int = 0
@export var mission_id: String = ""
@export var title: String = ""
@export_multiline var objective: String = ""
@export var destination: String = ""
@export var required_package_count: int = 0
@export var required_package_ids: Array[String] = []
@export_range(0, 6) var unlock_after_stage: int = 0
@export var accepts_package_handover: bool = false
