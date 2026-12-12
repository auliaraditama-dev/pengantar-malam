extends Node3D

var _view_hands_root: Node3D
var _view_handlebar: Node3D
var _view_right_hand: Node3D
var _view_speed_label: Label3D


func _ready() -> void:
	name = "TanganPOVPengendara"
	_view_hands_root = self
	visible = false
	_build_first_person_hands()


func set_riding_visible(riding_visible: bool) -> void:
	visible = riding_visible


func update_speed(speed_kmh: float) -> void:
	if is_instance_valid(_view_speed_label):
		_view_speed_label.text = "%02d" % roundi(speed_kmh)


func update_controls(steering: float, braking: bool, delta: float) -> void:
	var blend: float = clampf(14.0 * delta, 0.0, 1.0)
	if is_instance_valid(_view_handlebar):
		_view_handlebar.rotation.y = lerp_angle(_view_handlebar.rotation.y, steering, blend)
	if is_instance_valid(_view_right_hand):
		_view_right_hand.rotation.x = lerpf(_view_right_hand.rotation.x, -0.18 if braking else 0.0, clampf(10.0 * delta, 0.0, 1.0))

func _build_first_person_hands() -> void:
	_view_hands_root = self
	var jacket := _view_material(Color("#35434a"), 0.92)
	var cuff := _view_material(Color("#9b8765"), 0.84)
	var glove := _view_material(Color("#77766e"), 0.94)
	var metal := _view_material(Color("#50595d"), 0.72, 0.12)
	var grip := _view_material(Color("#242a2d"), 0.96)
	var tank_paint := _view_material(Color("#812d25"), 0.62)
	var body_dark := _view_material(Color("#252b30"), 0.82)
	var screen_material := _view_material(Color("#15292b"), 0.48)
	screen_material.emission_enabled = true
	screen_material.emission = Color("#4baf9a")
	screen_material.emission_energy_multiplier = 0.36

	# Enlarged first-person cowl, fuel tank, and gauge sit along the lower frame.
	_view_box("BodiMotorPOV", Vector3(0.0, -0.7, -1.08), Vector3(0.9, 0.38, 0.66), body_dark)
	_view_box("TangkiMerahPOV", Vector3(0.0, -0.72, -1.34), Vector3(0.7, 0.26, 0.46), tank_paint)
	_view_box("GarisTangkiPOV", Vector3(0.0, -0.585, -1.35), Vector3(0.45, 0.018, 0.34), cuff)
	for side: float in [-1.0, 1.0]:
		_view_box("PanelSampingPOV_%s" % int(side), Vector3(side * 0.48, -0.66, -0.96), Vector3(0.3, 0.32, 0.48), tank_paint, _view_hands_root, Vector3(0.0, 0.0, side * deg_to_rad(8.0)))
	_view_box("DudukanSpeedometerPOV", Vector3(0.0, -0.24, -0.84), Vector3(0.42, 0.22, 0.13), body_dark)
	_view_box("LisSpeedometerPOV", Vector3(0.0, -0.24, -0.765), Vector3(0.35, 0.16, 0.018), cuff)
	_view_box("LayarSpeedometerPOV", Vector3(0.0, -0.24, -0.753), Vector3(0.32, 0.135, 0.012), screen_material)
	_view_speed_label = _view_label("00", Vector3(0.0, -0.218, -0.742), 21, 0.0028, Color("#d6ffed"))
	_view_label("KM/H", Vector3(0.0, -0.278, -0.741), 8, 0.0018, Color("#a8e0ce"))
	_view_box("IndikatorKiriPOV", Vector3(-0.13, -0.175, -0.741), Vector3(0.025, 0.012, 0.008), cuff)
	_view_box("IndikatorKananPOV", Vector3(0.13, -0.175, -0.741), Vector3(0.025, 0.012, 0.008), cuff)

	for side: float in [-1.0, 1.0]:
		var sleeve := _view_box("LenganKamera_%s" % int(side), Vector3(side * 0.47, -0.34, -0.61), Vector3(0.22, 0.23, 0.5), jacket)
		sleeve.rotation = Vector3(deg_to_rad(-6.0), side * deg_to_rad(10.0), -side * deg_to_rad(7.0))
	_view_handlebar = Node3D.new()
	_view_handlebar.name = "StangTanganKamera"
	_view_handlebar.position = Vector3(0.0, -0.43, -0.9)
	_view_hands_root.add_child(_view_handlebar)
	_view_box("PalangStangKamera", Vector3.ZERO, Vector3(0.86, 0.06, 0.075), metal, _view_handlebar)
	for side: float in [-1.0, 1.0]:
		var grip_mesh := _view_box("GripKamera_%s" % int(side), Vector3(side * 0.35, 0.0, 0.0), Vector3(0.25, 0.095, 0.11), grip, _view_handlebar)
		grip_mesh.rotation.z = side * deg_to_rad(8.0)
		var hand := Node3D.new()
		hand.name = "TanganKananKamera" if side > 0.0 else "TanganKiriKamera"
		hand.position = Vector3(side * 0.35, 0.075, -0.015)
		_view_handlebar.add_child(hand)
		_view_box("SarungTangan", Vector3(0.0, 0.0, -0.025), Vector3(0.21, 0.16, 0.22), glove, hand)
		_view_box("MansetJaket", Vector3(0.0, 0.0, 0.13), Vector3(0.22, 0.16, 0.15), cuff, hand)
		for finger_index: int in range(4):
			_view_box("Jari_%d" % finger_index, Vector3(-0.075 + float(finger_index) * 0.05, -0.07, -0.08), Vector3(0.045, 0.07, 0.12), glove, hand)
		_view_box("IbuJari", Vector3(-side * 0.105, 0.015, -0.025), Vector3(0.11, 0.07, 0.09), glove, hand, Vector3(0.0, 0.0, side * deg_to_rad(28.0)))
		if side > 0.0:
			_view_right_hand = hand
	_view_box("TuaspRemKamera", Vector3(0.49, -0.055, 0.045), Vector3(0.22, 0.025, 0.035), metal, _view_handlebar, Vector3(0.0, 0.0, deg_to_rad(-12.0)))
	_view_box("SaklarStangKiri", Vector3(-0.49, 0.04, 0.005), Vector3(0.13, 0.09, 0.12), body_dark, _view_handlebar)
	for mesh_node: Node in _view_hands_root.find_children("*", "VisualInstance3D", true, false):
		var visual := mesh_node as VisualInstance3D
		if is_instance_valid(visual):
			visual.layers = 2


func _view_label(label_text: String, pos: Vector3, font_size: int, pixel_size: float, color: Color) -> Label3D:
	var label := Label3D.new()
	label.text = label_text
	label.position = pos
	label.font_size = font_size
	label.pixel_size = pixel_size
	label.modulate = color
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.layers = 2
	_view_hands_root.add_child(label)
	return label


func _view_material(color: Color, roughness: float, metallic: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	return material


func _view_box(object_name: String, pos: Vector3, size: Vector3, material: Material, parent: Node3D = null, box_rotation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mesh_node := MeshInstance3D.new()
	mesh_node.name = object_name
	var box := BoxMesh.new()
	box.size = size
	mesh_node.mesh = box
	mesh_node.position = pos
	mesh_node.rotation = box_rotation
	mesh_node.material_override = material
	(parent if is_instance_valid(parent) else _view_hands_root).add_child(mesh_node)
	return mesh_node



