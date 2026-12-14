extends CharacterBody3D

const CHARACTER_FACTORY: Script = preload("res://scripts/systems/HumanoidVisualFactory.gd")

@export var walk_speed: float = 3.5
@export var run_speed: float = 4.5
@export var sprint_speed: float = 5.5
@export var mouse_sensitivity: float = 0.002

var _footstep_timer: float = 0.0
var _paket_bawaan: MeshInstance3D
var _character_visual: Node3D
var _visual_head: Node3D
var _was_carrying_package: bool = false
var _camera_base_position: Vector3 = Vector3.ZERO
var _camera_bob_phase: float = 0.0

@onready var head: Node3D = $Head
@onready var camera_3d: Camera3D = $Head/Camera3D
@onready var interaction_ray: Node = $Head/Camera3D/InteractionRay
@onready var flashlight: SpotLight3D = $Head/Camera3D/Flashlight
@onready var phone_flash_light: SpotLight3D = $Head/Camera3D/PhoneFlashLight


func _ready() -> void:
	add_to_group("player")
	_camera_base_position = camera_3d.position
	camera_3d.cull_mask = 1
	if not is_instance_valid(_character_visual):
		_character_visual = CHARACTER_FACTORY.create_humanoid(self, "RakaCourierVisual", Color("#293846"), Color("#b98768"), Color("#211d1c"), Color("#d5b77d"), false, 3, 1.0)
	_character_visual.add_to_group("player_visual")
	_visual_head = _character_visual.get_node_or_null("Rig/TorsoPivot/HeadPivot") as Node3D
	_paket_bawaan = _character_visual.call("get_held_package") as MeshInstance3D
	_character_visual.call("set_player_head_pitch", head.rotation.x)
	_update_visual_paket_tangan()
	GameManager.set_phone_open(false)
	if not GameManager.phone_flash_requested.is_connected(_on_phone_flash_requested):
		GameManager.phone_flash_requested.connect(_on_phone_flash_requested)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func get_camera_reference() -> Camera3D:
	return camera_3d


func get_head_reference() -> Node3D:
	return head


func get_interaction_ray_reference() -> Node:
	return interaction_ray


func get_character_visual() -> Node3D:
	return _character_visual


func _exit_tree() -> void:
	if is_instance_valid(GameManager) and GameManager.phone_flash_requested.is_connected(_on_phone_flash_requested):
		GameManager.phone_flash_requested.disconnect(_on_phone_flash_requested)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		var mouse_button: InputEventMouseButton = event as InputEventMouseButton
		if mouse_button.button_index == MOUSE_BUTTON_RIGHT:
			GameManager.toggle_phone()
		elif mouse_button.button_index == MOUSE_BUTTON_LEFT:
			GameManager.request_phone_flash()
	elif event.is_action_pressed("phone_toggle"):
		GameManager.toggle_phone()
	elif event.is_action_pressed("phone_flash"):
		GameManager.request_phone_flash()
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var motion: InputEventMouseMotion = event as InputEventMouseMotion
		rotate_y(-motion.relative.x * mouse_sensitivity)
		head.rotate_x(-motion.relative.y * mouse_sensitivity)
		head.rotation.x = clampf(head.rotation.x, deg_to_rad(-80.0), deg_to_rad(80.0))
		if is_instance_valid(_character_visual):
			_character_visual.call("set_player_head_pitch", head.rotation.x)

	if event.is_action_pressed("flashlight"):
		flashlight.visible = not flashlight.visible


func _physics_process(delta: float) -> void:
	camera_3d.set_cull_mask_value(2, GameManager.phone_is_open)
	_update_visual_paket_tangan()
	if not is_on_floor():
		velocity += get_gravity() * delta

	var input_vector: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction: Vector3 = (global_basis * Vector3(input_vector.x, 0.0, input_vector.y)).normalized()
	var sprinting: bool = Input.is_action_pressed("sprint")
	var running: bool = Input.is_action_pressed("run")
	var speed: float = sprint_speed if sprinting else run_speed if running else walk_speed
	if direction.length_squared() > 0.0:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed * delta * 5.0)
		velocity.z = move_toward(velocity.z, 0.0, speed * delta * 5.0)
	move_and_slide()

	var horizontal_speed: float = Vector2(velocity.x, velocity.z).length()
	var moving: bool = input_vector.length_squared() > 0.01 and horizontal_speed > 0.15
	_update_camera_motion(delta, horizontal_speed, moving, running, sprinting)
	var locomotion: String = "idle"
	if moving:
		locomotion = "sprint" if sprinting else "run" if running else "walk"
	if MissionManager.sedang_bawa_paket:
		locomotion = "carry_%s" % locomotion if moving else "carry"
	_character_visual.call("set_animation_state", locomotion)
	_character_visual.call("set_player_head_pitch", head.rotation.x)
	_sync_camera_to_visual_head()
	if is_on_floor() and horizontal_speed > 0.4:
		_footstep_timer -= delta
		if _footstep_timer <= 0.0:
			AudioManager.play_sfx("langkah_kaki.wav")
			_footstep_timer = 0.38 if sprinting else 0.48 if running else 0.58
	else:
		_footstep_timer = 0.0


func _update_camera_motion(delta: float, horizontal_speed: float, moving: bool, running: bool, sprinting: bool) -> void:
	var target_offset := Vector3.ZERO
	if is_on_floor() and moving and horizontal_speed > 0.2:
		var cadence: float = 5.2 if not running and not sprinting else 7.2 if running and not sprinting else 9.4
		var amplitude: float = 0.010 if not running and not sprinting else 0.013 if running and not sprinting else 0.016
		_camera_bob_phase = fposmod(_camera_bob_phase + delta * cadence, TAU)
		target_offset.x = sin(_camera_bob_phase * 0.5) * amplitude * 0.24
		target_offset.y = absf(sin(_camera_bob_phase)) * amplitude
	else:
		_camera_bob_phase = fposmod(_camera_bob_phase + delta * 1.25, TAU)
		target_offset.y = sin(_camera_bob_phase) * 0.002
	var blend: float = clampf(delta * 10.0, 0.0, 1.0)
	camera_3d.position = camera_3d.position.lerp(_camera_base_position + target_offset, blend)


func nyalakan_flash_burst() -> void:
	if not GameManager.phone_is_open or MissionManager.motor_sedang_dikendarai():
		return
	AudioManager.play_sfx("flash_kamera.wav")
	phone_flash_light.visible = true
	get_tree().create_timer(0.2).timeout.connect(_hide_phone_flash_light, CONNECT_ONE_SHOT)
	for ghost: Node in get_tree().get_nodes_in_group("ghosts"):
		var ghost_3d: Node3D = ghost as Node3D
		if not is_instance_valid(ghost_3d) or not ghost.has_method("kena_flash_hp"):
			continue
		if _is_ghost_visible_to_flash(ghost_3d):
			ghost.call("kena_flash_hp", 2.5)


func _is_ghost_visible_to_flash(ghost: Node3D) -> bool:
	if not is_instance_valid(ghost) or not ghost.is_visible_in_tree() or not is_instance_valid(camera_3d) or not is_instance_valid(phone_flash_light):
		return false
	var target_position: Vector3 = ghost.global_position + Vector3.UP * 0.85
	var offset: Vector3 = target_position - camera_3d.global_position
	var distance: float = offset.length()
	if distance <= 0.01 or distance >= 8.0:
		return false
	var direction: Vector3 = offset / distance
	var cone_limit: float = cos(deg_to_rad(phone_flash_light.spot_angle * 0.5))
	if (-camera_3d.global_basis.z).dot(direction) < cone_limit:
		return false
	var excluded: Array[RID] = [get_rid()]
	var query := PhysicsRayQueryParameters3D.create(camera_3d.global_position, target_position, 1, excluded)
	query.collide_with_areas = false
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return true
	var hit_node: Node = hit.get("collider") as Node
	return is_instance_valid(hit_node) and (hit_node == ghost or ghost.is_ancestor_of(hit_node))


func _hide_phone_flash_light() -> void:
	if is_inside_tree() and is_instance_valid(phone_flash_light):
		phone_flash_light.visible = false


func _on_phone_flash_requested() -> void:
	nyalakan_flash_burst()


func _update_visual_paket_tangan() -> void:
	if not is_instance_valid(_paket_bawaan) or not is_instance_valid(_character_visual):
		return
	var is_carrying: bool = MissionManager.sedang_bawa_paket
	_paket_bawaan.visible = is_carrying
	var material: StandardMaterial3D = _paket_bawaan.material_override as StandardMaterial3D
	if material != null:
		material.albedo_color = MissionManager.warna_paket_di_tangan
	if is_carrying:
		_character_visual.call("set_hand_target", "left", Vector3(-0.26, 0.16, -0.57), 1.0)
		_character_visual.call("set_hand_target", "right", Vector3(0.26, 0.16, -0.57), 1.0)
		if not _was_carrying_package:
			_character_visual.call("play_action", "lift_box", 0.75)
	else:
		_character_visual.call("clear_hand_targets")
	_was_carrying_package = is_carrying


func get_package_visual() -> MeshInstance3D:
	return _paket_bawaan


func _sync_camera_to_visual_head() -> void:
	if not is_instance_valid(_visual_head):
		return
	head.global_position = _visual_head.global_position
	# Keep the camera centered on the player's forward axis; only mouse pitch is allowed.
	head.rotation.y = 0.0
	head.rotation.z = 0.0
