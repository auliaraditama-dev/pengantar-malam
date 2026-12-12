extends Area3D

signal scare_triggered(body: Node3D)

@export var one_shot: bool = true

var has_triggered: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if one_shot and has_triggered:
		return
	if not body.is_in_group("player") or not body.visible:
		return
	var motor: Node3D = get_tree().get_first_node_in_group("motor_vehicle") as Node3D
	if is_instance_valid(motor) and motor.get("sedang_dikendarai") == true:
		return
	has_triggered = true
	scare_triggered.emit(body)
