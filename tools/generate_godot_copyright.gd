extends SceneTree


func _initialize() -> void:
	var version_info: Dictionary = Engine.get_version_info()
	if int(version_info.get("major", 0)) != 4 or int(version_info.get("minor", 0)) != 7 or int(version_info.get("patch", 0)) != 2:
		push_error("GODOT_COPYRIGHT.txt must be generated with Godot 4.7.2; detected %s." % str(version_info))
		quit(1)
		return

	var sections: PackedStringArray = PackedStringArray()
	sections.append("Godot Engine license notices")
	sections.append("Generated from Godot %s using Engine.get_license_text(), get_copyright_info(), and get_license_info()." % str(version_info.get("string", "4.7.2")))
	sections.append("")
	sections.append("Godot Engine — MIT License")
	sections.append(Engine.get_license_text().strip_edges())
	sections.append("")
	sections.append("Third-party components reported by this Godot build")
	sections.append("The entries below are provided by the exact engine binary used to generate this file.")
	sections.append("")
	var component_count: int = 0
	for component: Dictionary in Engine.get_copyright_info():
		component_count += 1
		sections.append("Component: %s" % str(component.get("name", "Unnamed component")))
		for part: Dictionary in component.get("parts", []):
			var copyrights: Array = part.get("copyright", [])
			var files: Array = part.get("files", [])
			sections.append("  Copyright: %s" % "; ".join(PackedStringArray(copyrights)))
			sections.append("  License: %s" % str(part.get("license", "Unspecified")))
			sections.append("  Files: %s" % ", ".join(PackedStringArray(files)))
		sections.append("")

	sections.append("License texts reported by this Godot build")
	sections.append("")
	var license_info: Dictionary = Engine.get_license_info()
	var license_ids: Array = license_info.keys()
	license_ids.sort()
	for license_id: Variant in license_ids:
		sections.append("License: %s" % str(license_id))
		sections.append(str(license_info[license_id]).strip_edges())
		sections.append("")

	var output_path: String = ProjectSettings.globalize_path("res://GODOT_COPYRIGHT.txt")
	var output_file: FileAccess = FileAccess.open(output_path, FileAccess.WRITE)
	if output_file == null:
		push_error("Cannot write GODOT_COPYRIGHT.txt: %s" % error_string(FileAccess.get_open_error()))
		quit(1)
		return
	output_file.store_string("\n".join(sections) + "\n")
	output_file.close()
	print("GODOT_COPYRIGHT_GENERATED|version=4.7.2|components=%d|licenses=%d|path=%s" % [component_count, license_ids.size(), output_path])
	quit(0)
