class_name GreyboxLevelBuilder
extends Node3D

const GHOST_SCENE: PackedScene = preload("res://scenes/entities/GhostStalker.tscn")
const PROP_SCRIPT: Script = preload("res://scripts/systems/InteractableProp.gd")
const DELIVERY_DOOR_SCRIPT: Script = preload("res://scripts/systems/DeliveryDoor.gd")
const CHARACTER_FACTORY: Script = preload("res://scripts/systems/HumanoidVisualFactory.gd")
const OLD_HOUSE_MODEL_PATH := "res://assets/models/environment/timber_framed_house_lod1.glb"
const OLD_HOUSE_MODEL_SHELL_NAMES: Array[String] = [
	"LantaiRuangTamu", "LantaiLorongDapur", "TerasDepanRumah", "AtapPlafonRumahTua",
	"DindingDepanKiriRumahTua", "DindingDepanKananRumahTua", "AmbangAtasPintuRumahTua",
	"DindingKiri", "DindingKanan", "DindingBelakangKiri", "DindingBelakangKanan",
	"LorongKiri", "LorongKanan", "DindingDapurKiri", "DindingDapurKanan",
	"DindingEkstensiSampingKiri", "DindingEkstensiSampingKanan"
]

var level_owner: Node3D
var act_id: int = 1
var prolog_mode: bool = false
var ghost: CharacterBody3D
var roof_ghost: CharacterBody3D
var warehouse_scare_zone: Area3D
var old_house_package_on_table: StaticBody3D
var old_gate: StaticBody3D
var old_front_door_pivot: Node3D
var old_front_door_interaction: StaticBody3D
var old_house_back_door: StaticBody3D
var warehouse_door_left: StaticBody3D
var warehouse_door_right: StaticBody3D
var warehouse_lock_prop: StaticBody3D
var warehouse_lock_visual: Node3D
var _old_house_model_shell_visuals: Array[MeshInstance3D] = []


func build_for_act(level_root: Node3D, requested_act_id: int, is_prolog: bool) -> void:
	level_owner = level_root
	act_id = requested_act_id
	prolog_mode = is_prolog
	if not prolog_mode:
		_make_environment()
	_build_act()


func _build_act() -> void:
	pass

func _make_environment() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#050508")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.32, 0.31, 0.36)
	environment.ambient_light_energy = 0.55
	environment.fog_enabled = true
	environment.fog_light_color = Color("#111018")
	environment.fog_density = 0.075 if act_id != 4 else 0.11

	var world := WorldEnvironment.new()
	world.environment = environment
	add_child(world)


func _make_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	return material


func _level_asset_prefix() -> String:
	match act_id:
		1:
			return "Level1_Gudang"
		2:
			return "Level2_Gang"
		3:
			return "Level3_PosRonda"
		_:
			return "Level4_RumahTua"


func _apply_optional_visual_asset(body: StaticBody3D, placeholder: MeshInstance3D, material: StandardMaterial3D, object_name: String) -> void:
	var level_prefix := _level_asset_prefix()
	var texture_candidates := [
		"res://assets/textures/local_photos/%s_%s.png" % [level_prefix, object_name],
		"res://assets/textures/local_photos/%s.png" % object_name
	]
	for texture_path in texture_candidates:
		if ResourceLoader.exists(texture_path):
			var texture := load(texture_path) as Texture2D
			if texture != null:
				material.albedo_texture = texture
				break

	var model_candidates: Array[String] = []
	for category in ["props", "environment"]:
		model_candidates.append("res://assets/models/%s/%s_%s.glb" % [category, level_prefix, object_name])
		model_candidates.append("res://assets/models/%s/%s.glb" % [category, object_name])
	for model_path in model_candidates:
		if not ResourceLoader.exists(model_path):
			continue
		var packed_model := load(model_path) as PackedScene
		if packed_model == null:
			continue
		var model := packed_model.instantiate()
		model.name = "AssetVisual"
		body.add_child(model)
		placeholder.visible = false
		return


func _make_box(
		object_name: String,
		pos: Vector3,
		box_size: Vector3,
		color: Color,
		solid: bool = true,
		interaction_id: String = "",
		prompt: String = "Periksa",
		parent: Node3D = null,
		material_path: String = ""
	) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = object_name
	body.position = pos
	body.collision_layer = 1
	body.collision_mask = 1

	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = "Visual"
	var mesh := BoxMesh.new()
	mesh.size = box_size
	mesh_instance.mesh = mesh
	var material := _make_material(color)
	var resolved_material_path := NeighborhoodGeometryFactory.resolve_surface_texture(material_path)
	if not resolved_material_path.is_empty() and ResourceLoader.exists(resolved_material_path):
		material.albedo_color = Color.WHITE.lerp(color, 0.18)
		material.albedo_texture = load(resolved_material_path) as Texture2D
		material.uv1_triplanar = true
		material.uv1_scale = Vector3(maxf(1.0, box_size.x * 0.7), maxf(1.0, box_size.y * 0.7), maxf(1.0, box_size.z * 0.7))
		NeighborhoodGeometryFactory.apply_surface_wear(material, material_path)
	mesh_instance.material_override = material
	_apply_optional_visual_asset(body, mesh_instance, material, object_name)
	body.add_child(mesh_instance)
	if act_id == 4 and (object_name in OLD_HOUSE_MODEL_SHELL_NAMES or object_name.begins_with("TiangGerbangBeton_")):
		_old_house_model_shell_visuals.append(mesh_instance)

	if solid:
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		var collision_size: Vector3 = box_size
		if box_size.y > 0.6:
			collision_size.x = maxf(collision_size.x, 0.35)
			collision_size.z = maxf(collision_size.z, 0.35)
		shape.size = collision_size
		collision.shape = shape
		body.add_child(collision)

	if not interaction_id.is_empty():
		body.set_script(PROP_SCRIPT)
		body.set("interaction_id", interaction_id)
		body.set("prompt_text", prompt)
		body.set_meta("interaction_id", interaction_id)
		body.connect("interacted", Callable(level_owner, "_on_prop_interacted"))

	var target_parent: Node3D = self if parent == null else parent
	target_parent.add_child(body)
	return body


func _make_prop(
		object_name: String,
		pos: Vector3,
		box_size: Vector3,
		color: Color,
		interaction_id: String,
		prompt: String
	) -> StaticBody3D:
	return _make_box(object_name, pos, box_size, color, true, interaction_id, prompt)


func _make_light(pos: Vector3, energy: float, color: Color, radius: float = 9.0) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.position = pos
	light.light_energy = energy
	light.light_color = color
	light.omni_range = radius
	add_child(light)
	return light


func _make_visual_box(object_name: String, pos: Vector3, size: Vector3, color: Color, parent: Node3D = null, material_path: String = "") -> MeshInstance3D:
	var visual := MeshInstance3D.new()
	visual.name = object_name
	var mesh := BoxMesh.new()
	mesh.size = size
	visual.mesh = mesh
	visual.position = pos
	var material := _make_material(color)
	var resolved_material_path := NeighborhoodGeometryFactory.resolve_surface_texture(material_path)
	if not resolved_material_path.is_empty() and ResourceLoader.exists(resolved_material_path):
		material.albedo_color = Color.WHITE.lerp(color, 0.18)
		material.albedo_texture = load(resolved_material_path) as Texture2D
		material.uv1_triplanar = true
		material.uv1_scale = Vector3(0.65, 0.65, 0.65)
		NeighborhoodGeometryFactory.apply_surface_wear(material, material_path)
	visual.material_override = material
	var target_parent: Node3D = self if parent == null else parent
	target_parent.add_child(visual)
	return visual


func _make_zone(
	zone_name: String,
	pos: Vector3,
	zone_size: Vector3,
	callback: Callable,
	collision_position: Vector3 = Vector3.ZERO
) -> Area3D:
	var zone := Area3D.new()
	zone.name = zone_name
	zone.position = pos
	zone.collision_layer = 0
	zone.collision_mask = 1
	var collision := CollisionShape3D.new()
	collision.position = collision_position
	var shape := BoxShape3D.new()
	shape.size = zone_size
	collision.shape = shape
	zone.add_child(collision)
	zone.body_entered.connect(callback)
	add_child(zone)
	return zone


func _make_label(text: String, pos: Vector3, color: Color = Color(0.85, 0.84, 0.75), pixel_size: float = 0.005) -> void:
	var label := Label3D.new()
	label.text = text
	label.position = pos
	label.pixel_size = pixel_size
	label.font_size = 28
	label.modulate = color
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(label)


func _make_fixed_label(object_name: String, text: String, pos: Vector3, color: Color, pixel_size: float, font_size: int, parent: Node3D = null) -> Label3D:
	var label := Label3D.new()
	label.name = object_name
	label.text = text
	label.position = pos
	label.pixel_size = pixel_size
	label.font_size = font_size
	label.modulate = color
	label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	var target_parent: Node3D = self if parent == null else parent
	target_parent.add_child(label)
	return label

