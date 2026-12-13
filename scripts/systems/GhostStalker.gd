extends CharacterBody3D

const GHOST_CHASE_NAVIGATOR: Script = preload("res://scripts/systems/GhostChaseNavigator.gd")
const GHOST_VISUAL_FACTORY: Script = preload("res://scripts/systems/GhostVisualFactory.gd")

@export var kecepatan_kejar: float = 3.6
@export var jarak_tangkap: float = 0.8
@export var aktif_sejak_awal: bool = false
@export var jarak_cek_rintangan: float = 0.75

var target: CharacterBody3D
var is_chasing: bool = false
var is_stunned: bool = false
var _caught: bool = false
var _stun_serial: int = 0
var _chase_navigator: GhostChaseNavigator
@onready var catch_area: Area3D = get_node_or_null("CatchArea") as Area3D


func _ready() -> void:
	_chase_navigator = GHOST_CHASE_NAVIGATOR.new() as GhostChaseNavigator
	add_to_group("ghosts")
	visible = aktif_sejak_awal
	set_physics_process(aktif_sejak_awal)
	if is_instance_valid(catch_area) and not catch_area.body_entered.is_connected(_on_catch_area_body_entered):
		catch_area.body_entered.connect(_on_catch_area_body_entered)
	if is_instance_valid(catch_area):
		catch_area.monitoring = aktif_sejak_awal
	var model_loaded := false
	var asset_path: String = "res://assets/models/characters/%s.glb" % name
	if ResourceLoader.exists(asset_path):
		var packed_model: PackedScene = load(asset_path) as PackedScene
		if packed_model != null:
			var model: Node3D = packed_model.instantiate() as Node3D
			if model != null:
				model.name = "AssetVisual"
				add_child(model)
				var placeholder: MeshInstance3D = get_node_or_null("PlaceholderMesh") as MeshInstance3D
				if placeholder != null:
					placeholder.visible = false
				model_loaded = true
	if not model_loaded:
		_build_placeholder_figure()
	_set_visual_layers(2)


func _build_placeholder_figure() -> void:
	var visual_factory: RefCounted = GHOST_VISUAL_FACTORY.new() as RefCounted
	visual_factory.call("build", self)


func aktifkan_hantu() -> void:
	aktif_sejak_awal = true
	visible = true
	set_physics_process(is_chasing)


func mulai_mengejar(player_node: CharacterBody3D) -> void:
	if not is_instance_valid(player_node):
		return
	target = player_node
	is_chasing = true
	is_stunned = false
	_caught = false
	visible = true
	_set_visual_layers(1)
	if is_instance_valid(catch_area):
		catch_area.set_deferred("monitoring", true)
	set_physics_process(true)


func percepat_pengejaran(kecepatan_baru: float) -> void:
	if not is_chasing:
		return
	kecepatan_kejar = maxf(kecepatan_kejar, kecepatan_baru)


func hentikan_pengejaran() -> void:
	is_chasing = false
	is_stunned = false
	target = null
	velocity = Vector3.ZERO
	if is_instance_valid(catch_area):
		catch_area.set_deferred("monitoring", false)
	set_physics_process(false)


func kena_flash_hp(duration: float = 2.5) -> void:
	if is_stunned or not is_chasing:
		return
	is_stunned = true
	velocity = Vector3.ZERO
	if is_instance_valid(catch_area):
		catch_area.set_deferred("monitoring", false)
	_stun_serial += 1
	var serial: int = _stun_serial
	get_tree().create_timer(maxf(0.1, duration)).timeout.connect(_lepas_stun.bind(serial), CONNECT_ONE_SHOT)


func _lepas_stun(serial: int) -> void:
	if not is_inside_tree() or serial != _stun_serial:
		return
	is_stunned = false
	if is_chasing and is_instance_valid(catch_area):
		catch_area.set_deferred("monitoring", true)


func _physics_process(delta: float) -> void:
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	if not is_chasing or is_stunned or not is_instance_valid(target) or not target.visible:
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		return
	var direction: Vector3 = target.global_position - global_position
	direction.y = 0.0
	var distance: float = direction.length()
	if distance <= jarak_tangkap:
		_tangkap_pemain()
		return
	if distance > 0.01:
		direction = direction.normalized()
		var chase_direction: Vector3 = _chase_navigator.choose_direction(self, target, direction, kecepatan_kejar, jarak_cek_rintangan, delta)
		velocity.x = chase_direction.x * kecepatan_kejar
		velocity.z = chase_direction.z * kecepatan_kejar
		look_at(Vector3(target.global_position.x, global_position.y, target.global_position.z), Vector3.UP)
	else:
		velocity.x = 0.0
		velocity.z = 0.0
	move_and_slide()


func _on_catch_area_body_entered(body: Node3D) -> void:
	if is_chasing and not is_stunned and body == target:
		_tangkap_pemain()


func _tangkap_pemain() -> void:
	if _caught:
		return
	_caught = true
	is_chasing = false
	velocity = Vector3.ZERO
	if is_instance_valid(catch_area):
		catch_area.set_deferred("monitoring", false)
	set_physics_process(false)
	if not SaveManager.clear_save():
		push_error("Checkpoint tidak dapat dibersihkan saat pemain tertangkap: %s" % SaveManager.last_error)
	GameManager.tampilkan_subtitle("KAMU TERTANGKAP...", 1.5)
	GameManager.picu_jumpscare_layar(0.85)
	get_tree().create_timer(1.5).timeout.connect(_ulang_setelah_tangkap, CONNECT_ONE_SHOT)


func _ulang_setelah_tangkap() -> void:
	if not is_inside_tree():
		return
	GameManager.reset_semua_progres()
	GameManager.minta_ganti_level("res://scenes/levels/PrologWorld.tscn")


func _set_visual_layers(layer_mask: int) -> void:
	for child: Node in find_children("*", "VisualInstance3D", true, false):
		var visual: VisualInstance3D = child as VisualInstance3D
		if is_instance_valid(visual):
			visual.layers = layer_mask
