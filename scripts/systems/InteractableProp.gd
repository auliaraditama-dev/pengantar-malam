extends StaticBody3D

signal interacted(prop: StaticBody3D)

@export var prompt_text: String = "Periksa"
@export var interaction_id: String = ""


func get_interaction_prompt() -> String:
	return "[E] %s" % prompt_text


func interact() -> void:
	interacted.emit(self)
