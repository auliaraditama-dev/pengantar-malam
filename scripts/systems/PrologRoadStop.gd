extends Area3D

@export_range(1, 5) var expected_progress: int = 3

var _triggered: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if _triggered:
		return
	var world: Node = get_parent()
	if not is_instance_valid(world) or not world.has_method("_on_road_stop_entered"):
		return
	var is_motor: bool = body.is_in_group("motor_vehicle")
	var is_player: bool = body.is_in_group("player")
	if not is_motor and not is_player:
		return
	_triggered = bool(world.call("_on_road_stop_entered", expected_progress, body))
