extends Node


func _ready() -> void:
	var version_info: Dictionary = Engine.get_version_info()
	if int(version_info.get("major", 0)) != 4 or int(version_info.get("minor", 0)) != 7 or int(version_info.get("patch", 0)) != 2:
		push_error("Expected Godot 4.7.2 for the bundled license notice check.")
		get_tree().quit(1)
		return
	var file: FileAccess = FileAccess.open("res://GODOT_COPYRIGHT.txt", FileAccess.READ)
	if file == null:
		push_error("GODOT_COPYRIGHT.txt is missing from the exported project.")
		get_tree().quit(1)
		return
	var notice: String = file.get_as_text()
	file.close()
	var component_entries: int = notice.count("\nComponent:")
	var license_texts: int = notice.count("\nLicense: ")
	var valid_notice: bool = notice.contains("Godot Engine license notices") \
		and notice.contains("Godot Engine — MIT License") \
		and component_entries == 102 \
		and license_texts == 19
	if not valid_notice:
		push_error("Godot notice is incomplete (components=%d, licenses=%d)." % [component_entries, license_texts])
		get_tree().quit(1)
		return
	print("P3_COPYRIGHT_SUMMARY|PASS=1|FAIL=0|components=%d|licenses=%d|bytes=%d" % [component_entries, license_texts, notice.to_utf8_buffer().size()])
	get_tree().quit(0)
