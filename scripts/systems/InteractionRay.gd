extends RayCast3D

var _last_target_id: int = 0
var _last_prompt: String = ""


func _physics_process(_delta: float) -> void:
	if not enabled:
		_clear_prompt()
		return
	force_raycast_update()
	var collider: Object = get_collider()
	var target: Node = _get_interactable_target(collider)
	if not is_instance_valid(target):
		_clear_prompt()
		return
	var prompt: String = _get_prompt(target)
	if prompt.is_empty():
		_clear_prompt()
		return
	var target_id: int = target.get_instance_id()
	if target_id != _last_target_id or prompt != _last_prompt:
		_last_target_id = target_id
		_last_prompt = prompt
		GameManager.interaction_prompt_requested.emit(prompt)
	if Input.is_action_just_pressed("interact"):
		get_viewport().set_input_as_handled()
		target.call("interact")


func _get_interactable_target(collider: Object) -> Node:
	var target: Node = collider as Node
	if not is_instance_valid(target):
		return null
	if target.has_method("interact"):
		return target
	if target is Area3D:
		var parent: Node = target.get_parent()
		if is_instance_valid(parent) and parent.has_method("interact"):
			return parent
	return null


func _get_prompt(target: Node) -> String:
	if target.has_method("get_interaction_prompt"):
		return str(target.call("get_interaction_prompt"))
	return "[E] Interaksi"


func _clear_prompt() -> void:
	if _last_target_id != 0 or not _last_prompt.is_empty():
		_last_target_id = 0
		_last_prompt = ""
		GameManager.interaction_prompt_requested.emit("")


func _exit_tree() -> void:
	if is_instance_valid(GameManager):
		GameManager.interaction_prompt_requested.emit("")
