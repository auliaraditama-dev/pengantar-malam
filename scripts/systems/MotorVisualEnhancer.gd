extends Node3D

## Visual model and ride animation for the motorcycle.
## This component never changes the vehicle's physics body or collision shapes.

var _paint_red: StandardMaterial3D
var _metal: StandardMaterial3D
var _dark_metal: StandardMaterial3D
var _rubber: StandardMaterial3D
var _lamp_warm: StandardMaterial3D
var _lamp_red: StandardMaterial3D
var _indicator: StandardMaterial3D
var _suspension_offset: float = 0.0
var _suspension_velocity: float = 0.0
var _ride_time: float = 0.0

@onready var _steering: Node3D = $StangPivot
@onready var _front_wheel: MeshInstance3D = $StangPivot/RodaDepan
@onready var _rear_wheel: MeshInstance3D = $RodaBelakang
@onready var _front_light: SpotLight3D = $StangPivot/LampuDepan


func _ready() -> void:
	_front_light.light_energy = 3.5
	_front_light.spot_range = 22.0
	_create_materials()
	_build_engine_and_frame()
	_build_front_details()
	_build_rear_details()
	_build_wheel_details(_rear_wheel)
	_build_wheel_details(_front_wheel)


func update_ride_pose(steering_angle: float, suspension_pitch: float, speed: float, speed_ratio: float, delta: float) -> void:
	var dt: float = clampf(delta, 0.0, 0.05)
	_steering.rotation.y = lerp_angle(_steering.rotation.y, steering_angle, clampf(14.0 * dt, 0.0, 1.0))
	var lean_target: float = steering_angle * 0.42 * speed_ratio
	rotation.z = lerpf(rotation.z, lean_target, clampf(7.0 * dt, 0.0, 1.0))
	rotation.x = lerpf(rotation.x, suspension_pitch, clampf(6.0 * dt, 0.0, 1.0))
	var suspension_target: float = suspension_pitch * 0.55
	var suspension_acceleration: float = (suspension_target - _suspension_offset) * 42.0 - _suspension_velocity * 9.0
	_suspension_velocity += suspension_acceleration * dt
	_suspension_offset = clampf(_suspension_offset + _suspension_velocity * dt, -0.06, 0.04)
	_ride_time += dt * (18.0 + absf(speed) * 2.2)
	position.y = _suspension_offset + sin(_ride_time) * (0.005 + speed_ratio * 0.012)
	_front_wheel.rotation.x -= speed * dt / 0.28
	_rear_wheel.rotation.x -= speed * dt / 0.28


func update_cutscene_pose(delta: float, speed: float) -> void:
	_ride_time += clampf(delta, 0.0, 0.05) * (22.0 + absf(speed) * 2.2)
	position.y = sin(_ride_time) * 0.008


func reset_ride_pose() -> void:
	position = Vector3.ZERO
	rotation = Vector3.ZERO
	_suspension_offset = 0.0
	_suspension_velocity = 0.0
	_steering.rotation = Vector3.ZERO


func _create_materials() -> void:
	_paint_red = _material(Color("#8c2923"), 0.62, 0.0)
	_metal = _material(Color("#8c9296"), 0.35, 0.62)
	_dark_metal = _material(Color("#292d32"), 0.7, 0.38)
	_rubber = _material(Color("#17191c"), 0.95, 0.0)
	_lamp_warm = _material(Color("#ffe0a2"), 0.25, 0.0, Color("#ffd18a"), 1.4)
	_lamp_red = _material(Color("#9e292a"), 0.3, 0.0, Color("#c83235"), 1.0)
	_indicator = _material(Color("#d68c3d"), 0.35, 0.0, Color("#db8b37"), 0.45)


func _material(color: Color, roughness: float, metallic: float, emission: Color = Color.BLACK, emission_energy: float = 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	mat.metallic = metallic
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	if emission_energy > 0.0:
		mat.emission_enabled = true
		mat.emission = emission
		mat.emission_energy_multiplier = emission_energy
	return mat


func _box(parent: Node3D, object_name: String, pos: Vector3, size: Vector3, material: Material, box_rotation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = object_name
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.position = pos
	instance.rotation = box_rotation
	instance.material_override = material
	parent.add_child(instance)
	return instance


func _cylinder(parent: Node3D, object_name: String, pos: Vector3, radius: float, height: float, material: Material, cylinder_rotation: Vector3 = Vector3.ZERO, sides: int = 8, top_radius: float = -1.0) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = object_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius if top_radius < 0.0 else top_radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = sides
	instance.mesh = mesh
	instance.position = pos
	instance.rotation = cylinder_rotation
	instance.material_override = material
	parent.add_child(instance)
	return instance


func _build_engine_and_frame() -> void:
	# Visible engine case and cooling fins, located below the tank and seat.
	_box(self, "BlokMesin", Vector3(0.0, 0.36, 0.12), Vector3(0.48, 0.34, 0.47), _dark_metal)
	_box(self, "KepalaSilinder", Vector3(0.0, 0.57, -0.06), Vector3(0.36, 0.18, 0.3), _metal)
	for fin in range(4):
		_box(self, "SiripPendingin_%d" % fin, Vector3(0.0, 0.44 + float(fin) * 0.055, -0.065), Vector3(0.43, 0.025, 0.33), _metal)
	_cylinder(self, "TutupMesinKiri", Vector3(-0.255, 0.37, 0.12), 0.16, 0.055, _metal, Vector3(0, 0, PI * 0.5), 10)
	_cylinder(self, "TutupMesinKanan", Vector3(0.255, 0.37, 0.12), 0.16, 0.055, _dark_metal, Vector3(0, 0, PI * 0.5), 10)

	# Frame rails and footrests add recognizable motorcycle structure.
	_cylinder(self, "RangkaBawahKiri", Vector3(-0.23, 0.55, 0.37), 0.035, 0.9, _metal, Vector3(PI * 0.5, 0.1, 0), 6)
	_cylinder(self, "RangkaBawahKanan", Vector3(0.23, 0.55, 0.37), 0.035, 0.9, _metal, Vector3(PI * 0.5, -0.1, 0), 6)
	for side in [-1.0, 1.0]:
		_box(self, "PijakanKaki_%s" % int(side), Vector3(side * 0.38, 0.31, 0.23), Vector3(0.18, 0.08, 0.32), _rubber)
		_cylinder(self, "DudukanPijakan_%s" % int(side), Vector3(side * 0.3, 0.36, 0.23), 0.035, 0.2, _metal, Vector3(0, 0, PI * 0.5), 6)

	# Exhaust pipe and silencer sit on the right side, away from collision hull.
	_cylinder(self, "PipaKnalpot", Vector3(0.27, 0.39, 0.59), 0.045, 0.62, _metal, Vector3(PI * 0.5, 0, 0), 7)
	_cylinder(self, "SilencerKnalpot", Vector3(0.3, 0.43, 0.83), 0.085, 0.58, _dark_metal, Vector3(PI * 0.5, 0, 0), 8, 0.075)
	_cylinder(self, "UjungKnalpot", Vector3(0.3, 0.43, 1.13), 0.07, 0.035, _metal, Vector3(PI * 0.5, 0, 0), 8)


func _build_front_details() -> void:
	var steering := _steering
	if steering == null:
		return
	_box(steering, "RumahLampuDepan", Vector3(0.0, -0.12, -0.30), Vector3(0.44, 0.34, 0.18), _dark_metal)
	_box(steering, "KacaLampuDepan", Vector3(0.0, -0.12, -0.397), Vector3(0.31, 0.22, 0.025), _lamp_warm)
	_box(steering, "BingkaiLampuDepan", Vector3(0.0, -0.12, -0.414), Vector3(0.36, 0.27, 0.018), _metal)
	for side in [-1.0, 1.0]:
		var signal_mesh := MeshInstance3D.new()
		signal_mesh.name = "SeinDepan_%s" % int(side)
		var sphere := SphereMesh.new()
		sphere.radius = 0.075
		sphere.height = 0.12
		sphere.radial_segments = 6
		sphere.rings = 3
		signal_mesh.mesh = sphere
		signal_mesh.position = Vector3(side * 0.43, -0.13, -0.28)
		signal_mesh.material_override = _indicator
		steering.add_child(signal_mesh)
	_box(steering, "RumahSpeedometer", Vector3(0.0, 0.16, 0.1), Vector3(0.27, 0.08, 0.18), _dark_metal)
	_box(steering, "KacaSpeedometer", Vector3(0.0, 0.205, 0.1), Vector3(0.2, 0.018, 0.13), _lamp_warm)


func _build_rear_details() -> void:
	_box(self, "PanelSampingKiri", Vector3(-0.255, 0.59, 0.46), Vector3(0.09, 0.32, 0.62), _paint_red, Vector3(0.0, 0.0, -0.08))
	_box(self, "PanelSampingKanan", Vector3(0.255, 0.59, 0.46), Vector3(0.09, 0.32, 0.62), _paint_red, Vector3(0.0, 0.0, 0.08))
	_box(self, "LampuBelakang", Vector3(0.0, 0.7, 1.12), Vector3(0.3, 0.13, 0.08), _lamp_red)
	_box(self, "DudukanPlatNomor", Vector3(0.0, 0.49, 1.12), Vector3(0.3, 0.26, 0.045), _dark_metal, Vector3(deg_to_rad(-8.0), 0.0, 0.0))
	_box(self, "PlatNomor", Vector3(0.0, 0.49, 1.15), Vector3(0.24, 0.16, 0.018), _material(Color("#d8d5c9"), 0.86, 0.0), Vector3(deg_to_rad(-8.0), 0.0, 0.0))
	for side in [-1.0, 1.0]:
		var signal_mesh := MeshInstance3D.new()
		signal_mesh.name = "SeinBelakang_%s" % int(side)
		var sphere := SphereMesh.new()
		sphere.radius = 0.07
		sphere.height = 0.11
		sphere.radial_segments = 6
		sphere.rings = 3
		signal_mesh.mesh = sphere
		signal_mesh.position = Vector3(side * 0.34, 0.66, 0.98)
		signal_mesh.material_override = _indicator
		add_child(signal_mesh)
	_box(self, "RakPaketBelakang", Vector3(0.0, 0.78, 0.82), Vector3(0.94, 0.08, 0.64), _metal)
	for side in [-1.0, 1.0]:
		_box(self, "RelRakPaket_%s" % int(side), Vector3(side * 0.42, 0.88, 0.82), Vector3(0.05, 0.2, 0.68), _dark_metal)
	for cross_z in [0.55, 1.09]:
		_box(self, "PalangRakPaket_%s" % str(cross_z), Vector3(0.0, 0.835, cross_z), Vector3(0.86, 0.035, 0.055), _metal)


func _build_wheel_details(wheel: MeshInstance3D) -> void:
	if wheel == null:
		return
	for side in [-1.0, 1.0]:
		_cylinder(wheel, "PelekHub_%s" % int(side), Vector3(0.0, side * 0.048, 0.0), 0.175, 0.025, _metal, Vector3.ZERO, 12)
		_cylinder(wheel, "TromolHub_%s" % int(side), Vector3(0.0, side * 0.066, 0.0), 0.065, 0.035, _dark_metal, Vector3.ZERO, 8)
		_cylinder(wheel, "PiringanRem_%s" % int(side), Vector3(0.0, side * 0.035, 0.0), 0.13, 0.012, _metal, Vector3.ZERO, 12)
	for spoke_index in range(8):
		var angle := TAU * float(spoke_index) / 8.0
		var direction := Vector3(cos(angle), 0.0, sin(angle))
		var spoke := _cylinder(wheel, "JariJari_%d" % spoke_index, direction * 0.14, 0.012, 0.28, _metal, Vector3.ZERO, 5)
		spoke.quaternion = Quaternion(Vector3.UP, direction)
