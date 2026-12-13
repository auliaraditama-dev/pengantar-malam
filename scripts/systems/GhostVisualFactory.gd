class_name GhostVisualFactory
extends RefCounted

var _root: Node3D

func build(root: Node3D) -> void:
	_root = root
	var body_mesh: MeshInstance3D = _root.get_node_or_null("PlaceholderMesh") as MeshInstance3D
	if body_mesh == null:
		body_mesh = MeshInstance3D.new()
		body_mesh.name = "PlaceholderMesh"
		_root.add_child(body_mesh)
	var cloak := CapsuleMesh.new()
	cloak.radius = 0.32
	cloak.height = 1.45
	body_mesh.mesh = cloak
	body_mesh.position = Vector3(0.0, 0.77, 0.0)
	var shadow_material := StandardMaterial3D.new()
	shadow_material.albedo_color = Color("#100d16")
	shadow_material.roughness = 1.0
	shadow_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	body_mesh.material_override = shadow_material

	# A tapered, angular shroud gives the placeholder a readable silhouette at night.
	var robe := MeshInstance3D.new()
	robe.name = "JubahBawah"
	var robe_mesh := CylinderMesh.new()
	robe_mesh.top_radius = 0.19
	robe_mesh.bottom_radius = 0.48
	robe_mesh.height = 1.58
	robe_mesh.radial_segments = 7
	robe.mesh = robe_mesh
	robe.position = Vector3(0.0, 0.8, 0.025)
	robe.material_override = shadow_material
	_root.add_child(robe)

	var shoulder := MeshInstance3D.new()
	shoulder.name = "BahuJubah"
	var shoulder_mesh := SphereMesh.new()
	shoulder_mesh.radius = 0.34
	shoulder_mesh.height = 0.56
	shoulder_mesh.radial_segments = 7
	shoulder_mesh.rings = 4
	shoulder.mesh = shoulder_mesh
	shoulder.scale = Vector3(1.3, 0.75, 0.85)
	shoulder.position = Vector3(0.0, 1.18, 0.02)
	shoulder.material_override = shadow_material
	_root.add_child(shoulder)

	# Ragged hem strips create motion-like edges without expensive skeletal animation.
	for strip_index in range(5):
		var strip := MeshInstance3D.new()
		strip.name = "UjungJubah_%d" % strip_index
		var strip_mesh := BoxMesh.new()
		strip_mesh.size = Vector3(0.13, 0.62 + float(strip_index % 2) * 0.18, 0.045)
		strip.mesh = strip_mesh
		var angle := TAU * float(strip_index) / 5.0
		strip.position = Vector3(cos(angle) * 0.34, 0.45, sin(angle) * 0.34)
		strip.rotation.y = angle
		strip.rotation.z = deg_to_rad(float(strip_index % 2) * 9.0 - 4.5)
		strip.material_override = shadow_material
		_root.add_child(strip)

	var head := MeshInstance3D.new()
	head.name = "SilhouetteHead"
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.23
	head_mesh.height = 0.46
	head_mesh.radial_segments = 6
	head_mesh.rings = 3
	head.mesh = head_mesh
	head.position = Vector3(0.0, 1.58, 0.0)
	head.material_override = shadow_material
	_root.add_child(head)

	for side in [-1.0, 1.0]:
		var arm := MeshInstance3D.new()
		arm.name = "SilhouetteArm_%s" % ("L" if side < 0.0 else "R")
		var arm_mesh := CapsuleMesh.new()
		arm_mesh.radius = 0.1
		arm_mesh.height = 0.82
		arm.mesh = arm_mesh
		arm.position = Vector3(side * 0.38, 0.82, 0.0)
		arm.rotation.z = side * deg_to_rad(16.0)
		arm.material_override = shadow_material
		_root.add_child(arm)

	# A pale, cracked porcelain-like face emerges from the black hood at close range.
	var face_material := StandardMaterial3D.new()
	face_material.albedo_color = Color("#b9b6ad")
	face_material.roughness = 0.96
	face_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	var face := MeshInstance3D.new()
	face.name = "WajahPucat"
	var face_mesh := SphereMesh.new()
	face_mesh.radius = 0.205
	face_mesh.height = 0.42
	face_mesh.radial_segments = 7
	face_mesh.rings = 5
	face.mesh = face_mesh
	face.scale = Vector3(0.92, 1.0, 0.43)
	face.position = Vector3(0.0, 1.59, -0.205)
	face.material_override = face_material
	_root.add_child(face)

	var socket_material := StandardMaterial3D.new()
	socket_material.albedo_color = Color("#08090d")
	socket_material.roughness = 1.0
	for side in [-1.0, 1.0]:
		var socket := MeshInstance3D.new()
		socket.name = "RonggaMata_%s" % ("Kiri" if side < 0.0 else "Kanan")
		var socket_mesh := SphereMesh.new()
		socket_mesh.radius = 0.078
		socket_mesh.height = 0.12
		socket_mesh.radial_segments = 6
		socket_mesh.rings = 3
		socket.mesh = socket_mesh
		socket.scale = Vector3(1.0, 0.72, 0.36)
		socket.position = Vector3(side * 0.092, 1.66, -0.238)
		socket.material_override = socket_material
		_root.add_child(socket)

	var eye_material := StandardMaterial3D.new()
	eye_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	eye_material.albedo_color = Color("#ff6870")
	eye_material.emission_enabled = true
	eye_material.emission = Color("#ff1428")
	eye_material.emission_energy_multiplier = 2.4
	for side in [-1.0, 1.0]:
		var eye := MeshInstance3D.new()
		eye.name = "MataMerah_%s" % ("Kiri" if side < 0.0 else "Kanan")
		var eye_mesh := SphereMesh.new()
		eye_mesh.radius = 0.026
		eye_mesh.height = 0.05
		eye_mesh.radial_segments = 5
		eye_mesh.rings = 3
		eye.mesh = eye_mesh
		eye.position = Vector3(side * 0.092, 1.66, -0.282)
		eye.material_override = eye_material
		_root.add_child(eye)

	var brow_material := StandardMaterial3D.new()
	brow_material.albedo_color = Color("#17151a")
	for side in [-1.0, 1.0]:
		var brow := MeshInstance3D.new()
		brow.name = "AlisGelap_%s" % int(side)
		var brow_mesh := BoxMesh.new()
		brow_mesh.size = Vector3(0.15, 0.035, 0.045)
		brow.mesh = brow_mesh
		brow.position = Vector3(side * 0.092, 1.755, -0.245)
		brow.rotation.z = deg_to_rad(-12.0 * side)
		brow.material_override = brow_material
		_root.add_child(brow)

	var nose := MeshInstance3D.new()
	nose.name = "BayangHidung"
	var nose_mesh := BoxMesh.new()
	nose_mesh.size = Vector3(0.055, 0.12, 0.055)
	nose.mesh = nose_mesh
	nose.position = Vector3(0.0, 1.565, -0.252)
	nose.material_override = face_material
	_root.add_child(nose)
	var mouth := MeshInstance3D.new()
	mouth.name = "MulutHitam"
	var mouth_mesh := SphereMesh.new()
	mouth_mesh.radius = 0.072
	mouth_mesh.height = 0.17
	mouth_mesh.radial_segments = 6
	mouth_mesh.rings = 4
	mouth.mesh = mouth_mesh
	mouth.scale = Vector3(0.72, 1.0, 0.25)
	mouth.position = Vector3(0.0, 1.465, -0.244)
	mouth.material_override = socket_material
	_root.add_child(mouth)

	# Strands of dark hair frame the cheeks and make the head silhouette less generic.
	for side in [-1.0, 1.0]:
		var strand := MeshInstance3D.new()
		strand.name = "RambutMenjuntai_%s" % int(side)
		var strand_mesh := CapsuleMesh.new()
		strand_mesh.radius = 0.042
		strand_mesh.height = 0.62
		strand.mesh = strand_mesh
		strand.position = Vector3(side * 0.205, 1.43, -0.08)
		strand.rotation.z = deg_to_rad(side * 13.0)
		strand.material_override = shadow_material
		_root.add_child(strand)

	var forehead_mark := MeshInstance3D.new()
	forehead_mark.name = "RetakTopengDahi"
	var mark_mesh := BoxMesh.new()
	mark_mesh.size = Vector3(0.018, 0.22, 0.012)
	forehead_mark.mesh = mark_mesh
	forehead_mark.position = Vector3(0.035, 1.82, -0.242)
	forehead_mark.rotation.z = deg_to_rad(18.0)
	forehead_mark.material_override = socket_material
	_root.add_child(forehead_mark)
