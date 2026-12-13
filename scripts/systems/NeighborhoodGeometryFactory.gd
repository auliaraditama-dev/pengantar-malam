class_name NeighborhoodGeometryFactory
extends RefCounted

const PSX_SURFACE_SHADER: Shader = preload("res://shaders/psx_surface.gdshader")

var output_root: Node3D


func configure(root: Node3D) -> void:
	output_root = root


func create_psx_material(warna: Color, tex_path: String = "", uv_scale: Vector3 = Vector3.ONE) -> Material:
	if not tex_path.is_empty() and ResourceLoader.exists(tex_path):
		return create_material(warna, tex_path, uv_scale)
	var material := ShaderMaterial.new()
	material.shader = PSX_SURFACE_SHADER
	material.set_shader_parameter("albedo", warna)
	return material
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
	var material := StandardMaterial3D.new()
	material.albedo_color = Color.WHITE.lerp(warna, 0.18) if not tex_path.is_empty() and ResourceLoader.exists(tex_path) else warna
	material.roughness = 1.0
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	material.uv1_scale = uv_scale
	if not tex_path.is_empty() and ResourceLoader.exists(tex_path):
		material.albedo_texture = load(tex_path) as Texture2D
		material.uv1_triplanar = true
	return material
