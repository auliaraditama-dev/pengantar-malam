class_name DeliveryPackageDefinition
extends Resource

@export var package_id: String = ""
@export var destination: String = ""
@export var display_color: Color = Color("#9c7a54")
@export_range(0, 11) var cargo_slot: int = 0
