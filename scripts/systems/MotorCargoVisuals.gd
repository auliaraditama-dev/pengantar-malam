extends Node3D

## Visual-only package renderer. MotorController and MissionManager own driving and parcel state.

var _package_visuals: Array[MeshInstance3D] = []

@onready var _slots: Array[Marker3D] = [
	$Slot1 as Marker3D,
	$Slot2 as Marker3D,
	$Slot3 as Marker3D
]


func _ready() -> void:
	_slots[0].position = Vector3(-0.245, 0.94, 0.82)
	_slots[1].position = Vector3(0.0, 0.94, 0.82)
	_slots[2].position = Vector3(0.245, 0.94, 0.82)
	_build_package_visuals()
	sync_from_mission()


func _build_package_visuals() -> void:
	var tape_material := _material(Color("#d4b77e"), 0.96)
	var label_material := _material(Color("#e5dcc4"), 1.0)
	var ink_material := _material(Color("#282827"), 1.0)
	var red_seal_material := _material(Color("#e1c58c"), 0.9)
	for index in range(_slots.size()):
		var package_visual := MeshInstance3D.new()
		package_visual.name = "PaketVisual_%d" % (index + 1)
		var package_mesh := BoxMesh.new()
		package_mesh.size = Vector3(0.23, 0.24, 0.34)
		package_visual.mesh = package_mesh
		package_visual.material_override = _material(Color("#8f2424") if index == 2 else Color("#9c7a54"), 1.0)
		_add_detail(package_visual, "PitaAtas", Vector3(0.0, 0.124, 0.0), Vector3(0.045, 0.012, 0.342), tape_material)
		_add_detail(package_visual, "PitaDepan", Vector3(0.0, 0.0, -0.173), Vector3(0.045, 0.22, 0.012), tape_material)
		_add_detail(package_visual, "PitaBelakang", Vector3(0.0, 0.0, 0.173), Vector3(0.045, 0.22, 0.012), tape_material)
		_add_detail(package_visual, "PitaSamping", Vector3(0.118, 0.0, 0.0), Vector3(0.012, 0.22, 0.045), tape_material)
		_add_detail(package_visual, "LabelPengiriman", Vector3(-0.045, 0.025, 0.176), Vector3(0.145, 0.105, 0.008), label_material)
		_add_detail(package_visual, "KodeBarcode", Vector3(-0.045, 0.022, 0.182), Vector3(0.09, 0.035, 0.004), ink_material)
		if index == 2:
			_add_detail(package_visual, "SegelPaketMerah", Vector3(0.0, 0.132, 0.0), Vector3(0.075, 0.008, 0.12), red_seal_material)
			_add_detail(package_visual, "PitaSegelKiri", Vector3(-0.103, 0.0, 0.0), Vector3(0.012, 0.22, 0.34), tape_material)
			_add_detail(package_visual, "PitaSegelKanan", Vector3(0.103, 0.0, 0.0), Vector3(0.012, 0.22, 0.34), tape_material)
			_add_detail(package_visual, "StikerPeringatan", Vector3(0.045, 0.045, 0.183), Vector3(0.06, 0.055, 0.008), red_seal_material)
		var address_label := Label3D.new()
		address_label.name = "AlamatPaket"
		address_label.text = "RUMAH TUA" if index == 2 else "BU RATNA"
		address_label.position = Vector3(0.0, -0.015, 0.19)
		address_label.font_size = 12 if index == 2 else 10
		address_label.pixel_size = 0.0016 if index == 2 else 0.0014
		address_label.modulate = Color("#f1e8d2")
		address_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		package_visual.add_child(address_label)
		package_visual.visible = false
		_slots[index].add_child(package_visual)
		_package_visuals.append(package_visual)


func sync_from_mission() -> void:
	for package_visual: MeshInstance3D in _package_visuals:
		package_visual.visible = false
	for parcel: Dictionary in MissionManager.paket_di_motor:
		var slot_index: int = int(parcel.get("slot", -1))
		if slot_index < 0 or slot_index >= _package_visuals.size():
			continue
		var package_visual: MeshInstance3D = _package_visuals[slot_index]
		var package_material := package_visual.material_override as StandardMaterial3D
		if package_material != null:
			package_material.albedo_color = parcel.get("warna", Color("#9c7a54"))
		package_visual.visible = true


func get_capacity() -> int:
	return _slots.size()


func _material(color: Color, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	return material


func _add_detail(parent: Node3D, object_name: String, local_position: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var detail := MeshInstance3D.new()
	detail.name = object_name
	var detail_mesh := BoxMesh.new()
	detail_mesh.size = size
	detail.mesh = detail_mesh
	detail.position = local_position
	detail.material_override = material
	parent.add_child(detail)
	return detail
