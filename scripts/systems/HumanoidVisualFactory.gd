extends RefCounted

## Articulated low-poly humanoids. All generated meshes are visual-only;
## gameplay collision stays on the owning CharacterBody3D.

const ANIMATOR_SCRIPT: Script = preload("res://scripts/systems/CharacterAnimator.gd")


static func create_humanoid(
	parent: Node3D,
	character_name: String,
	outfit_color: Color,
	skin_color: Color = Color("#b98768"),
	hair_color: Color = Color("#211d1c"),
	accent_color: Color = Color("#bd9a64"),
	headscarf: bool = false,
	visual_layer: int = 1,
	body_scale: float = 1.0,
	courier: bool = true
) -> Node3D:
	var root := Node3D.new()
	root.name = character_name
	root.scale = Vector3.ONE * body_scale
	var lower_cloth := _material(outfit_color.darkened(0.32), 0.96)
	var cloth := _material(outfit_color, 0.92)
	var cloth_detail := _material(outfit_color.darkened(0.12), 0.94)
	var accent := _material(accent_color, 0.84)
	var skin := _material(skin_color, 0.9)
	var skin_detail := _material(skin_color.darkened(0.08), 0.9)
	var hair := _material(hair_color, 1.0)
	var shoe := _material(Color("#25272a"), 0.98)
	var eye := _material(Color("#171719"), 0.8)
	var eyebrow := _material(hair_color.darkened(0.08), 1.0)
	var parcel := _material(Color("#a77f55"), 1.0)
	var tape := _material(Color("#d6bd8d"), 0.95)

	var rig := Node3D.new()
	rig.name = "Rig"
	root.add_child(rig)
	var hip_pivot := Node3D.new()
	hip_pivot.name = "HipPivot"
	hip_pivot.position.y = 0.82
	rig.add_child(hip_pivot)
	_add_box(hip_pivot, "Pelvis", Vector3(0.0, -0.04, 0.0), Vector3(0.42, 0.23, 0.29), lower_cloth)
	if headscarf:
		_add_cylinder(hip_pivot, "RokPanjang", Vector3(0.0, -0.12, 0.0), 0.265, 0.4, lower_cloth, 8, 0.19)
	else:
		_add_box(hip_pivot, "SabukPinggang", Vector3(0.0, 0.035, -0.004), Vector3(0.47, 0.075, 0.31), lower_cloth)
		_add_box(hip_pivot, "Gesper", Vector3(0.0, 0.035, -0.163), Vector3(0.09, 0.065, 0.025), accent)

	var torso_pivot := Node3D.new()
	torso_pivot.name = "TorsoPivot"
	torso_pivot.position.y = 0.82
	rig.add_child(torso_pivot)
	_add_box(torso_pivot, "Torso", Vector3(0.0, 0.32, 0.0), Vector3(0.49, 0.66, 0.3), cloth)
	_add_box(torso_pivot, "RompiDepan", Vector3(0.0, 0.32, -0.157), Vector3(0.34, 0.5, 0.025), lower_cloth)
	_add_box(torso_pivot, "LisRompi", Vector3(0.0, 0.51, -0.174), Vector3(0.32, 0.035, 0.018), accent)
	_add_box(torso_pivot, "SakuDadaKiri", Vector3(-0.105, 0.39, -0.177), Vector3(0.085, 0.105, 0.018), cloth)
	_add_box(torso_pivot, "SakuDadaKanan", Vector3(0.105, 0.39, -0.177), Vector3(0.085, 0.105, 0.018), cloth)
	_add_box(torso_pivot, "Kancing", Vector3(0.0, 0.31, -0.18), Vector3(0.025, 0.24, 0.014), accent)
	_add_box(torso_pivot, "KerahKiri", Vector3(-0.075, 0.66, -0.155), Vector3(0.12, 0.09, 0.035), lower_cloth, Vector3(0.0, 0.0, -0.28))
	_add_box(torso_pivot, "KerahKanan", Vector3(0.075, 0.66, -0.155), Vector3(0.12, 0.09, 0.035), lower_cloth, Vector3(0.0, 0.0, 0.28))
	_add_cylinder(torso_pivot, "Leher", Vector3(0.0, 0.72, 0.1), 0.075, 0.16, skin, 8)

	var head_pivot := Node3D.new()
	head_pivot.name = "HeadPivot"
	head_pivot.position = Vector3(0.0, 0.98, 0.0)
	torso_pivot.add_child(head_pivot)
	_add_box(head_pivot, "Kepala", Vector3(0.0, 0.0, 0.0), Vector3(0.35, 0.38, 0.32), skin)
	if headscarf:
		_add_box(head_pivot, "KerudungAtas", Vector3(0.0, 0.13, 0.025), Vector3(0.39, 0.19, 0.36), cloth_detail)
		_add_box(head_pivot, "KerudungSisiKiri", Vector3(-0.165, -0.1, 0.02), Vector3(0.09, 0.31, 0.34), cloth_detail)
		_add_box(head_pivot, "KerudungSisiKanan", Vector3(0.165, -0.1, 0.02), Vector3(0.09, 0.31, 0.34), cloth_detail)
		_add_box(head_pivot, "KerudungDada", Vector3(0.0, -0.28, -0.174), Vector3(0.27, 0.3, 0.055), cloth_detail)
		_add_box(head_pivot, "PenitiKerudung", Vector3(0.0, -0.19, -0.21), Vector3(0.045, 0.045, 0.018), accent)
	else:
		_add_box(head_pivot, "RambutAtas", Vector3(0.0, 0.18, 0.025), Vector3(0.38, 0.14, 0.35), hair)
		_add_box(head_pivot, "Poni", Vector3(0.0, 0.12, -0.16), Vector3(0.3, 0.1, 0.045), hair)
		_add_box(head_pivot, "RambutBelakang", Vector3(0.0, -0.08, 0.145), Vector3(0.31, 0.32, 0.09), hair)
	for side: float in [-1.0, 1.0]:
		_add_sphere(head_pivot, "Telinga_%s" % int(side), Vector3(side * 0.178, -0.015, 0.0), 0.045, 0.105, skin_detail, Vector3(0.72, 1.0, 0.82))
		_add_box(head_pivot, "Mata_%s" % int(side), Vector3(side * 0.068, 0.025, -0.165), Vector3(0.035, 0.045, 0.018), eye)
		_add_box(head_pivot, "Alis_%s" % int(side), Vector3(side * 0.068, 0.066, -0.178), Vector3(0.052, 0.016, 0.018), eyebrow, Vector3(0.0, 0.0, -side * 0.08))
		var eyelid := _add_box(head_pivot, "Eyelid_%s" % ("L" if side < 0.0 else "R"), Vector3(side * 0.068, 0.025, -0.185), Vector3(0.041, 0.05, 0.018), skin)
		eyelid.scale.y = 0.015
	_add_box(head_pivot, "Hidung", Vector3(0.0, -0.045, -0.181), Vector3(0.045, 0.055, 0.04), skin_detail)
	_add_box(head_pivot, "Mulut", Vector3(0.0, -0.12, -0.17), Vector3(0.075, 0.018, 0.018), eye)

	# Pak Darto has a distinct kopiah silhouette instead of sharing Raka's hair shape.
	if character_name == "NPC_PakDarto":
		var cap_material := _material(Color("#24282b"), 0.96)
		_add_cylinder(head_pivot, "KopiahPakDarto", Vector3(0.0, 0.205, 0.018), 0.16, 0.12, cap_material, 8, 0.145)
		_add_box(head_pivot, "LisKopiahPakDarto", Vector3(0.0, 0.16, -0.006), Vector3(0.285, 0.022, 0.285), _material(Color("#55504a"), 0.95))
		_add_box(torso_pivot, "CelemekPakDarto", Vector3(0.0, 0.2, -0.181), Vector3(0.3, 0.42, 0.035), _material(Color("#443d34"), 0.98))
		_add_box(torso_pivot, "SakuCelemekPakDarto", Vector3(0.0, 0.22, -0.203), Vector3(0.12, 0.1, 0.018), _material(Color("#75604b"), 0.98))

	for side: float in [-1.0, 1.0]:
		var side_name: String = "L" if side < 0.0 else "R"
		var shoulder := Node3D.new()
		shoulder.name = "Shoulder_%s" % side_name
		shoulder.position = Vector3(side * 0.27, 0.52, 0.0)
		torso_pivot.add_child(shoulder)
		_add_box(shoulder, "ShoulderCap", Vector3(0.0, -0.035, 0.0), Vector3(0.21, 0.17, 0.22), cloth)
		var upper_arm := Node3D.new()
		upper_arm.name = "UpperArm"
		shoulder.add_child(upper_arm)
		_add_box(upper_arm, "LenganAtas", Vector3(0.0, -0.205, 0.0), Vector3(0.18, 0.4, 0.19), cloth)
		var elbow := Node3D.new()
		elbow.name = "Elbow"
		elbow.position.y = -0.39
		upper_arm.add_child(elbow)
		_add_sphere(elbow, "SendiSiku", Vector3.ZERO, 0.082, 0.164, skin)
		var forearm := Node3D.new()
		forearm.name = "ForearmPivot"
		elbow.add_child(forearm)
		_add_box(forearm, "LenganBawah", Vector3(0.0, -0.17, 0.0), Vector3(0.16, 0.34, 0.17), cloth)
		_add_box(forearm, "LisLengan", Vector3(0.0, -0.305, -0.003), Vector3(0.17, 0.055, 0.18), accent)
		var wrist := Node3D.new()
		wrist.name = "Wrist"
		wrist.position.y = -0.34
		forearm.add_child(wrist)
		_add_sphere(wrist, "SendiPergelangan", Vector3.ZERO, 0.055, 0.11, skin)
		_add_box(wrist, "Telapak", Vector3(0.0, -0.07, -0.025), Vector3(0.13, 0.14, 0.17), skin)
		for finger: int in range(3):
			_add_box(wrist, "Jari_%d" % finger, Vector3(-0.038 + float(finger) * 0.038, -0.137, -0.066), Vector3(0.027, 0.075, 0.045), skin)

		var leg := Node3D.new()
		leg.name = "Leg_%s" % side_name
		leg.position = Vector3(side * 0.13, 0.0, 0.0)
		hip_pivot.add_child(leg)
		_add_box(leg, "Paha", Vector3(0.0, -0.18, 0.0), Vector3(0.22, 0.38, 0.23), lower_cloth)
		var knee := Node3D.new()
		knee.name = "Knee"
		knee.position.y = -0.37
		leg.add_child(knee)
		_add_sphere(knee, "SendiLutut", Vector3.ZERO, 0.087, 0.174, lower_cloth)
		var lower_leg := Node3D.new()
		lower_leg.name = "LowerLegPivot"
		knee.add_child(lower_leg)
		_add_box(lower_leg, "Betis", Vector3(0.0, -0.17, 0.0), Vector3(0.19, 0.34, 0.21), lower_cloth)
		var ankle := Node3D.new()
		ankle.name = "Ankle"
		ankle.position.y = -0.34
		lower_leg.add_child(ankle)
		_add_box(ankle, "Sepatu", Vector3(0.0, -0.055, -0.075), Vector3(0.2, 0.13, 0.31), shoe)
		_add_box(ankle, "LisSepatu", Vector3(0.0, -0.018, -0.19), Vector3(0.17, 0.025, 0.05), accent)

	if courier and (character_name.to_lower().contains("raka") or character_name.to_lower().contains("kurir")):
		_add_box(torso_pivot, "TasKurir", Vector3(0.0, 0.3, 0.205), Vector3(0.42, 0.54, 0.23), lower_cloth)
		_add_box(torso_pivot, "PitaReflektifTas", Vector3(0.0, 0.39, 0.326), Vector3(0.36, 0.055, 0.018), accent)
		_add_box(torso_pivot, "LogoTas", Vector3(0.0, 0.2, 0.326), Vector3(0.12, 0.1, 0.02), accent)
		_add_box(torso_pivot, "TaliTasKurir", Vector3(0.0, 0.4, -0.176), Vector3(0.075, 0.72, 0.035), lower_cloth, Vector3(0.0, 0.0, -0.12))
		_add_box(torso_pivot, "IDKurir", Vector3(-0.12, 0.47, -0.181), Vector3(0.16, 0.12, 0.025), accent)
		_add_box(torso_pivot, "RadioKurir", Vector3(0.215, 0.52, -0.19), Vector3(0.11, 0.17, 0.065), shoe)
		_add_box(torso_pivot, "AntenaRadioKurir", Vector3(0.235, 0.635, -0.19), Vector3(0.018, 0.095, 0.018), shoe, Vector3(0.0, 0.0, -0.08))

	var package_node := _build_package(torso_pivot, "PaketBawaan", parcel, tape, Vector3(0.0, 0.16, -0.57), Vector3(0.38, 0.31, 0.3))
	package_node.visible = false
	var received_node := _build_package(torso_pivot, "PaketTerima", parcel, tape, Vector3(0.0, 0.16, -0.39), Vector3(0.38, 0.31, 0.3))
	received_node.visible = false

	root.set_meta("character_id", character_name)
	root.add_to_group("human_visuals")
	if not character_name.to_lower().contains("raka") and not character_name.to_lower().contains("kurir"):
		root.add_to_group("npc_visuals")
	root.set_script(ANIMATOR_SCRIPT)
	_set_layers(root, visual_layer)
	parent.add_child(root)
	return root


static func create_rider(parent: Node3D, visual_layer: int = 3) -> Node3D:
	var rider: Node3D = create_humanoid(parent, "RakaPengendara", Color("#26313b"), Color("#b98768"), Color("#211d1c"), Color("#d7b77b"), false, visual_layer, 1.0, false)
	var head: Node3D = rider.call("get_head_pivot") as Node3D
	var helmet := _material(Color("#202b34"), 0.65)
	var visor := _material(Color("#61727b"), 0.42, 0.35)
	_add_sphere(head, "HelmPengendara", Vector3(0.0, 0.035, 0.01), 0.225, 0.28, helmet, Vector3(1.08, 0.74, 1.0))
	_add_box(head, "VisorHelm", Vector3(0.0, -0.02, -0.182), Vector3(0.3, 0.13, 0.025), visor)
	_add_box(head, "GarisHelm", Vector3(0.0, 0.13, -0.15), Vector3(0.22, 0.025, 0.018), _material(Color("#d7b77b"), 0.75))
	rider.call("set_animation_state", "ride")
	rider.call("set_hand_target", "left", Vector3(-0.32, 0.14, -0.48), 1.0)
	rider.call("set_hand_target", "right", Vector3(0.32, 0.14, -0.48), 1.0)
	_set_layers(rider, visual_layer)
	return rider


static func _build_package(parent: Node3D, object_name: String, parcel: Material, tape: Material, position: Vector3, size: Vector3) -> MeshInstance3D:
	var package_node := MeshInstance3D.new()
	package_node.name = object_name
	var box := BoxMesh.new()
	box.size = size
	package_node.mesh = box
	package_node.position = position
	package_node.material_override = parcel
	parent.add_child(package_node)
	_add_box(package_node, "PitaAtas", Vector3(0.0, size.y * 0.5 + 0.006, 0.0), Vector3(0.055, 0.012, size.z + 0.012), tape)
	_add_box(package_node, "PitaDepan", Vector3(0.0, 0.0, -size.z * 0.5 - 0.006), Vector3(0.055, size.y * 0.86, 0.012), tape)
	return package_node


static func _material(color: Color, roughness: float, metallic: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	return material


static func _add_box(parent: Node3D, object_name: String, position: Vector3, size: Vector3, material: Material, rotation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = object_name
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.position = position
	instance.rotation = rotation
	instance.material_override = material
	parent.add_child(instance)
	return instance


static func _add_sphere(parent: Node3D, object_name: String, position: Vector3, radius: float, height: float, material: Material, scale: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = object_name
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 7
	mesh.rings = 4
	instance.mesh = mesh
	instance.position = position
	instance.scale = scale
	instance.material_override = material
	parent.add_child(instance)
	return instance


static func _add_cylinder(parent: Node3D, object_name: String, position: Vector3, radius: float, height: float, material: Material, sides: int, top_radius: float = -1.0) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = object_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius if top_radius < 0.0 else top_radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = sides
	instance.mesh = mesh
	instance.position = position
	instance.material_override = material
	parent.add_child(instance)
	return instance


static func _set_layers(root: Node3D, layer: int) -> void:
	for node: Node in root.find_children("*", "VisualInstance3D", true, false):
		var visual := node as VisualInstance3D
		if visual != null:
			visual.layers = layer
