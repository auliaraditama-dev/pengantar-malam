class_name NeighborhoodGeometryFactory
extends RefCounted

const PSX_SURFACE_SHADER: Shader = preload("res://shaders/psx_surface.gdshader")
const PAVER_TEXTURE_PATH := "res://assets/textures/world/stone_pavers.png"
const ROOF_TEXTURE_PATH := "res://assets/textures/world/terracotta_roof.png"
const PAVER_VARIANT_PATH := "res://assets/textures/world/stone_pavers_weathered.png"
const ROOF_VARIANT_PATH := "res://assets/textures/world/terracotta_roof_weathered.png"

static var _surface_grime_texture: Texture2D

var output_root: Node3D


func configure(root: Node3D) -> void:
	output_root = root


func create_psx_material(warna: Color, tex_path: String = "", uv_scale: Vector3 = Vector3.ONE) -> Material:
	var resolved_texture := resolve_surface_texture(tex_path)
	if not resolved_texture.is_empty() and ResourceLoader.exists(resolved_texture):
		return create_material(warna, resolved_texture, uv_scale)
	var material := ShaderMaterial.new()
	material.shader = PSX_SURFACE_SHADER
	material.set_shader_parameter("albedo", warna)
	return material


static func resolve_surface_texture(texture_path: String) -> String:
	if texture_path.is_empty():
		return texture_path
	var variant_path := ""
	if texture_path.get_file() == PAVER_TEXTURE_PATH.get_file():
		variant_path = PAVER_VARIANT_PATH
	elif texture_path.get_file() == ROOF_TEXTURE_PATH.get_file():
		variant_path = ROOF_VARIANT_PATH
	if not variant_path.is_empty() and ResourceLoader.exists(variant_path):
		return variant_path
	return texture_path


static func apply_surface_wear(material: StandardMaterial3D, source_texture_path: String) -> void:
	var source_file := source_texture_path.get_file()
	if source_file not in [PAVER_TEXTURE_PATH.get_file(), ROOF_TEXTURE_PATH.get_file(), PAVER_VARIANT_PATH.get_file(), ROOF_VARIANT_PATH.get_file()]:
		return
	material.detail_enabled = true
	material.detail_albedo = _get_surface_grime_texture()
	material.detail_blend_mode = BaseMaterial3D.BLEND_MODE_MUL
	material.detail_uv_layer = BaseMaterial3D.DETAIL_UV_1


static func _get_surface_grime_texture() -> Texture2D:
	if _surface_grime_texture != null:
		return _surface_grime_texture
	const texture_size := 64
	var image := Image.create(texture_size, texture_size, false, Image.FORMAT_RGBA8)
	for y in range(texture_size):
		var v := float(y) / float(texture_size)
		for x in range(texture_size):
			var u := float(x) / float(texture_size)
			# Integer-frequency harmonics wrap exactly at every edge, so the grime tile has no seam.
			var broad := sin(TAU * (2.0 * u + v)) * cos(TAU * (u - 2.0 * v))
			var medium := sin(TAU * (11.0 * u + 7.0 * v) + 0.8 * broad)
			var grain := cos(TAU * (23.0 * u - 17.0 * v) + medium)
			var value := clampf(0.84 + broad * 0.12 + medium * 0.065 + grain * 0.035, 0.52, 0.98)
			var stain := clampf(0.18 + (0.5 - broad) * 0.38 + maxf(0.0, -medium) * 0.12, 0.12, 0.46)
			image.set_pixel(x, y, Color(value, value, value, stain))
	_surface_grime_texture = ImageTexture.create_from_image(image)
	return _surface_grime_texture


func create_box(nama: String, pos: Vector3, ukuran: Vector3, warna: Color, solid: bool, parent: Node3D = null, tex_path: String = "") -> Node3D:
	var target_parent := output_root if parent == null else parent
	var mesh_inst := MeshInstance3D.new()
	mesh_inst.name = "Visual" if solid else nama
	var box := BoxMesh.new()
	box.size = ukuran
	mesh_inst.mesh = box
	var texture_scale := Vector3(maxf(1.0, ukuran.x * 0.7), maxf(1.0, ukuran.y * 0.7), maxf(1.0, ukuran.z * 0.7))
	if nama.begins_with("Aspal_") or nama in ["DrivewayGudang", "TerasGudang"]:
		mesh_inst.material_override = create_psx_material(warna, tex_path, texture_scale)
	else:
		mesh_inst.material_override = create_material(warna, tex_path, texture_scale)
	if not solid:
		mesh_inst.position = pos
		target_parent.add_child(mesh_inst)
		return mesh_inst

	var body := StaticBody3D.new()
	body.name = nama
	body.position = pos
	body.add_child(mesh_inst)

	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	var collision_size: Vector3 = ukuran
	if ukuran.y > 0.6:
		collision_size.x = maxf(collision_size.x, 0.35)
		collision_size.z = maxf(collision_size.z, 0.35)
	shape.size = collision_size
	col.shape = shape
	body.add_child(col)

	target_parent.add_child(body)
	return body
func create_visual_box(nama: String, pos: Vector3, ukuran: Vector3, material: Material, parent: Node3D, rotasi: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var visual := MeshInstance3D.new()
	visual.name = nama
	var mesh := BoxMesh.new()
	mesh.size = ukuran
	visual.mesh = mesh
	visual.position = pos
	visual.rotation = rotasi
	visual.material_override = material
	parent.add_child(visual)
	return visual
func create_material(warna: Color, tex_path: String = "", uv_scale: Vector3 = Vector3.ONE) -> StandardMaterial3D:
	var resolved_texture := resolve_surface_texture(tex_path)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color.WHITE.lerp(warna, 0.18) if not resolved_texture.is_empty() and ResourceLoader.exists(resolved_texture) else warna
	material.roughness = 1.0
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	material.uv1_scale = uv_scale
	if not resolved_texture.is_empty() and ResourceLoader.exists(resolved_texture):
		material.albedo_texture = load(resolved_texture) as Texture2D
		material.uv1_triplanar = true
		apply_surface_wear(material, tex_path)
	return material
