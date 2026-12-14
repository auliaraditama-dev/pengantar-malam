extends Node3D

## Lightweight procedural animation driver for the visual-only humanoid rig.
## Collision stays on the owning gameplay body.

const BLEND_SPEED: float = 11.0

var animation_state: String = "idle"
var _clock: float = 0.0
var _phase: float = 0.0
var _action: String = ""
var _action_remaining: float = 0.0
var _steering: float = 0.0
var _braking: float = 0.0
var _speed_ratio: float = 0.0
var _look_yaw: float = 0.0
var _watch_player: Node3D
var _noticed_player: bool = false
var _ignore_player_watch: bool = false
var _hand_targets: Dictionary = {}
var _walk_route: Array[Vector3] = []
var _walk_route_index: int = 0
var _walk_route_speed: float = 0.6
var _walk_route_pause: float = 1.0
var _walk_pause_remaining: float = 0.0
var _player_head_pitch: float = 0.0
var _player_head_controlled: bool = false
var _blink_timer: float = 3.0
var _blink_progress: float = -1.0
const BLINK_DURATION: float = 0.17

@onready var rig: Node3D = $Rig
@onready var torso: Node3D = $Rig/TorsoPivot
@onready var hips: Node3D = $Rig/HipPivot
@onready var head: Node3D = $Rig/TorsoPivot/HeadPivot
@onready var left_arm: Node3D = $Rig/TorsoPivot/Shoulder_L/UpperArm
@onready var right_arm: Node3D = $Rig/TorsoPivot/Shoulder_R/UpperArm
@onready var left_elbow: Node3D = $Rig/TorsoPivot/Shoulder_L/UpperArm/Elbow
@onready var right_elbow: Node3D = $Rig/TorsoPivot/Shoulder_R/UpperArm/Elbow
@onready var left_forearm: Node3D = $Rig/TorsoPivot/Shoulder_L/UpperArm/Elbow/ForearmPivot
@onready var right_forearm: Node3D = $Rig/TorsoPivot/Shoulder_R/UpperArm/Elbow/ForearmPivot
@onready var left_wrist: Node3D = $Rig/TorsoPivot/Shoulder_L/UpperArm/Elbow/ForearmPivot/Wrist
@onready var right_wrist: Node3D = $Rig/TorsoPivot/Shoulder_R/UpperArm/Elbow/ForearmPivot/Wrist
@onready var left_leg: Node3D = $Rig/HipPivot/Leg_L
@onready var right_leg: Node3D = $Rig/HipPivot/Leg_R
@onready var left_knee: Node3D = $Rig/HipPivot/Leg_L/Knee
@onready var right_knee: Node3D = $Rig/HipPivot/Leg_R/Knee
@onready var left_lower_leg: Node3D = $Rig/HipPivot/Leg_L/Knee/LowerLegPivot
@onready var right_lower_leg: Node3D = $Rig/HipPivot/Leg_R/Knee/LowerLegPivot
@onready var left_ankle: Node3D = $Rig/HipPivot/Leg_L/Knee/LowerLegPivot/Ankle
@onready var right_ankle: Node3D = $Rig/HipPivot/Leg_R/Knee/LowerLegPivot/Ankle
@onready var held_package: MeshInstance3D = $Rig/TorsoPivot/PaketBawaan
@onready var received_package: MeshInstance3D = $Rig/TorsoPivot/PaketTerima
@onready var left_eyelid: MeshInstance3D = $Rig/TorsoPivot/HeadPivot/Eyelid_L
@onready var right_eyelid: MeshInstance3D = $Rig/TorsoPivot/HeadPivot/Eyelid_R


func _ready() -> void:
	_phase = float(abs(hash(name)) % 1000) * TAU / 1000.0
	_blink_timer = 2.2 + float(abs(hash(name + "_blink")) % 240) / 100.0
	if is_instance_valid(left_eyelid):
		left_eyelid.scale.y = 0.015
	if is_instance_valid(right_eyelid):
		right_eyelid.scale.y = 0.015
	set_process(true)


func set_animation_state(next_state: String) -> void:
	animation_state = next_state.to_lower()
	if animation_state != "ride":
		_steering = 0.0
		_braking = 0.0
		_speed_ratio = 0.0


func set_player_head_pitch(pitch: float) -> void:
	_player_head_pitch = pitch
	_player_head_controlled = true


func play_action(action_name: String, duration: float = 0.8) -> void:
	_action = action_name.to_lower()
	_action_remaining = maxf(duration, 0.0)


func set_hand_target(side: String, target_in_torso_space: Vector3, weight: float = 1.0) -> void:
	var normalized_side: String = side.to_lower()
	if normalized_side not in ["left", "right", "l", "r"]:
		return
	var key: String = "left" if normalized_side in ["left", "l"] else "right"
	_hand_targets[key] = {"position": target_in_torso_space, "weight": clampf(weight, 0.0, 1.0)}


func clear_hand_targets() -> void:
	_hand_targets.clear()


func set_walk_route(points: Array[Vector3], speed: float = 0.6, pause_seconds: float = 1.0) -> void:
	if points.size() < 2:
		return
	_walk_route = points.duplicate()
	_walk_route_index = 1
	_walk_route_speed = maxf(speed, 0.1)
	_walk_route_pause = maxf(pause_seconds, 0.0)
	_walk_pause_remaining = _walk_route_pause
	set_animation_state("talking")


func set_ride_controls(steering: float, braking: float, speed_ratio: float) -> void:
	animation_state = "ride"
	_steering = clampf(steering, -1.0, 1.0)
	_braking = clampf(braking, 0.0, 1.0)
	_speed_ratio = clampf(speed_ratio, 0.0, 1.0)
	var lean: float = _steering * 0.045
	set_hand_target("left", Vector3(-0.32 - _steering * 0.035, 0.14, -0.48), 1.0)
	set_hand_target("right", Vector3(0.32 - _steering * 0.035, 0.14, -0.48), 1.0)
	# Keep the rider's shoulders following the motorcycle without detaching either grip.
	if is_instance_valid(torso):
		torso.rotation.z = lerp_angle(torso.rotation.z, lean, 0.22)


func set_received_package_visible(should_show: bool) -> void:
	if is_instance_valid(received_package):
		received_package.visible = should_show


func get_held_package() -> MeshInstance3D:
	return held_package


func get_received_package() -> MeshInstance3D:
	return received_package


func get_head_pivot() -> Node3D:
	return head


func get_torso_pivot() -> Node3D:
	return torso


func _process(delta: float) -> void:
	_clock += delta
	_update_blink(delta)
	_update_player_reaction()
	_update_walk_route(delta)
	if _action_remaining > 0.0:
		_action_remaining = maxf(0.0, _action_remaining - delta)
		if _action_remaining <= 0.0:
			_action = ""
	_apply_pose(delta)


func _update_blink(delta: float) -> void:
	if _blink_progress < 0.0:
		_blink_timer -= delta
		if _blink_timer <= 0.0:
			_blink_progress = 0.0
			return
		return

	_blink_progress += delta
	var progress: float = clampf(_blink_progress / BLINK_DURATION, 0.0, 1.0)
	var closure: float = sin(progress * PI)
	var lid_scale: float = lerpf(0.015, 1.0, closure)
	if is_instance_valid(left_eyelid):
		left_eyelid.scale.y = lid_scale
	if is_instance_valid(right_eyelid):
		right_eyelid.scale.y = lid_scale
	if progress >= 1.0:
		_blink_progress = -1.0
		_blink_timer = randf_range(2.6, 5.2)
		if is_instance_valid(left_eyelid):
			left_eyelid.scale.y = 0.015
		if is_instance_valid(right_eyelid):
			right_eyelid.scale.y = 0.015


func _apply_pose(delta: float) -> void:
	var t: float = _clock + _phase
	var left_arm_pose := Vector3.ZERO
	var right_arm_pose := Vector3.ZERO
	var left_leg_pose := Vector3.ZERO
	var right_leg_pose := Vector3.ZERO
	var left_elbow_pose := Vector3.ZERO
	var right_elbow_pose := Vector3.ZERO
	var torso_pose := Vector3.ZERO
	var hip_pose := Vector3.ZERO
	var head_pose := Vector3.ZERO
	var left_wrist_pose := Vector3.ZERO
	var right_wrist_pose := Vector3.ZERO
	var left_knee_pose := Vector3.ZERO
	var right_knee_pose := Vector3.ZERO
	var left_lower_pose := Vector3.ZERO
	var right_lower_pose := Vector3.ZERO
	var left_ankle_pose := Vector3.ZERO
	var right_ankle_pose := Vector3.ZERO
	var is_seated: bool = animation_state == "sit" or animation_state == "sitting"
	var movement_scale: float = _movement_scale()
	var carrying: bool = animation_state == "carry" or animation_state == "carrying" or animation_state.begins_with("carry_")

	# Breathing and small gaze shifts keep idle characters from sharing one frozen pose.
	torso_pose.x = sin(t * 1.35) * 0.012
	if movement_scale <= 0.0 and not is_seated and animation_state != "ride":
		torso_pose.z = sin(t * 0.72) * 0.008
		hip_pose.z = sin(t * 0.58) * 0.006
	head_pose.y = 0.0 if _player_head_controlled else sin(t * 0.43) * 0.045 + _look_yaw
	head_pose.x = _player_head_pitch if _player_head_controlled else sin(t * 0.71) * 0.018
	left_arm_pose.z = -0.05
	right_arm_pose.z = 0.05

	if movement_scale > 0.0:
		var gait: float = sin(t * _cycle_rate()) * movement_scale
		var counter_gait: float = -gait
		left_leg_pose.x = gait * _leg_swing()
		right_leg_pose.x = counter_gait * _leg_swing()
		left_arm_pose.x = counter_gait * _arm_swing()
		right_arm_pose.x = gait * _arm_swing()
		left_elbow_pose.x = 0.12 + absf(counter_gait) * 0.24
		right_elbow_pose.x = 0.12 + absf(gait) * 0.24
		torso_pose.x -= _forward_lean()
		hip_pose.x = -gait * 0.018
		hip_pose.z = gait * 0.025
		left_knee_pose.x = maxf(0.0, -gait) * 0.2
		right_knee_pose.x = maxf(0.0, gait) * 0.2
		left_ankle_pose.x = -gait * 0.18
		right_ankle_pose.x = gait * 0.18
	elif is_seated:
		left_leg_pose.x = 1.16
		right_leg_pose.x = 1.16
		left_knee_pose.x = -1.05
		right_knee_pose.x = -1.05
		left_lower_pose.x = 0.08
		right_lower_pose.x = 0.08
		torso_pose.x = -0.045 + sin(t * 1.2) * 0.012
		left_arm_pose.x = 0.12
		right_arm_pose.x = 0.12

	if carrying:
		left_arm_pose.x = 0.48
		right_arm_pose.x = 0.48
		left_arm_pose.z = -0.28
		right_arm_pose.z = 0.28
		left_elbow_pose.x = 0.75
		right_elbow_pose.x = 0.75
		left_wrist_pose.x = -0.16
		right_wrist_pose.x = -0.16
		torso_pose.x -= 0.025

	if animation_state == "ride":
		torso_pose.x = -0.18 + _braking * 0.16 - _speed_ratio * 0.025
		torso_pose.z = -_steering * 0.05
		left_leg_pose.x = 0.92
		right_leg_pose.x = 0.92
		left_knee_pose.x = -0.48
		right_knee_pose.x = -0.48
		left_lower_pose.x = -0.12
		right_lower_pose.x = -0.12
		left_ankle_pose.x = 0.08
		right_ankle_pose.x = 0.08
		left_arm_pose.x = 0.66
		right_arm_pose.x = 0.66
		left_elbow_pose.x = 0.78
		right_elbow_pose.x = 0.78
		left_wrist_pose.x = 0.14
		right_wrist_pose.x = 0.14
		head_pose.y = _steering * 0.12 + sin(t * 0.4) * 0.025
		if _action in ["mount", "dismount"]:
			var transition: float = 1.0 - clampf(_action_remaining / 0.65, 0.0, 1.0)
			right_leg_pose.z = lerpf(-0.32, 0.0, transition)
			right_knee_pose.x = lerpf(-0.72, -0.48, transition)
	elif animation_state in ["talk", "talking"]:
		right_arm_pose.x = 0.22 + sin(t * 3.2) * 0.16
		right_arm_pose.z = 0.22
		right_elbow_pose.x = 0.4
		left_arm_pose.x = 0.12 + sin(t * 2.2) * 0.07
		head_pose.y += sin(t * 1.1) * 0.035

	var action_pose: Array[Vector3] = _apply_action_pose(t, left_arm_pose, right_arm_pose, left_elbow_pose, right_elbow_pose, torso_pose, head_pose, left_wrist_pose, right_wrist_pose)
	left_arm_pose = action_pose[0]
	right_arm_pose = action_pose[1]
	left_elbow_pose = action_pose[2]
	right_elbow_pose = action_pose[3]
	torso_pose = action_pose[4]
	head_pose = action_pose[5]
	left_wrist_pose = action_pose[6]
	right_wrist_pose = action_pose[7]
	if is_instance_valid(torso):
		_blend_rotation(torso, torso_pose, delta)
	if is_instance_valid(hips):
		_blend_rotation(hips, hip_pose, delta)
	if is_instance_valid(head):
		_blend_rotation(head, head_pose, delta)
	_blend_rotation(left_arm, left_arm_pose, delta)
	_blend_rotation(right_arm, right_arm_pose, delta)
	_blend_rotation(left_elbow, left_elbow_pose, delta)
	_blend_rotation(right_elbow, right_elbow_pose, delta)
	_blend_rotation(left_wrist, left_wrist_pose, delta)
	_blend_rotation(right_wrist, right_wrist_pose, delta)
	_blend_rotation(left_leg, left_leg_pose, delta)
	_blend_rotation(right_leg, right_leg_pose, delta)
	_blend_rotation(left_knee, left_knee_pose, delta)
	_blend_rotation(right_knee, right_knee_pose, delta)
	_blend_rotation(left_lower_leg, left_lower_pose, delta)
	_blend_rotation(right_lower_leg, right_lower_pose, delta)
	_blend_rotation(left_ankle, left_ankle_pose, delta)
	_blend_rotation(right_ankle, right_ankle_pose, delta)
	_apply_hand_ik("left", delta)
	_apply_hand_ik("right", delta)


func _apply_action_pose(t: float, left_arm_pose: Vector3, right_arm_pose: Vector3, left_elbow_pose: Vector3, right_elbow_pose: Vector3, torso_pose: Vector3, head_pose: Vector3, left_wrist_pose: Vector3, right_wrist_pose: Vector3) -> Array[Vector3]:
	var active_action: String = _action if not _action.is_empty() else animation_state
	match active_action:
		"greet":
			right_arm_pose.x = lerpf(right_arm_pose.x, -0.58 + sin(t * 5.5) * 0.2, 0.9)
			right_arm_pose.z = lerpf(right_arm_pose.z, 0.55, 0.9)
			right_elbow_pose.x = 0.68
			right_wrist_pose.z = sin(t * 5.5) * 0.24
		"talk":
			right_arm_pose.x = lerpf(right_arm_pose.x, 0.22 + sin(t * 3.2) * 0.16, 0.75)
			right_arm_pose.z = lerpf(right_arm_pose.z, 0.22, 0.75)
			right_elbow_pose.x = 0.4
			left_arm_pose.x = lerpf(left_arm_pose.x, 0.12 + sin(t * 2.2) * 0.07, 0.55)
		"receive":
			left_arm_pose.x = lerpf(left_arm_pose.x, 0.48, 0.95)
			right_arm_pose.x = lerpf(right_arm_pose.x, 0.48, 0.95)
			left_arm_pose.z = -0.28
			right_arm_pose.z = 0.28
			left_elbow_pose.x = 0.72
			right_elbow_pose.x = 0.72
		"pickup", "lift_box":
			left_arm_pose.x = lerpf(left_arm_pose.x, 0.55, 0.95)
			right_arm_pose.x = lerpf(right_arm_pose.x, 0.55, 0.95)
			left_elbow_pose.x = 0.8
			right_elbow_pose.x = 0.8
			torso_pose.x -= 0.08 * sin(clampf(_action_remaining / 0.8, 0.0, 1.0) * PI)
		"hand_over":
			left_arm_pose.x = lerpf(left_arm_pose.x, 0.65, 0.95)
			right_arm_pose.x = lerpf(right_arm_pose.x, 0.65, 0.95)
			left_elbow_pose.x = 0.8
			right_elbow_pose.x = 0.8
		"knock":
			right_arm_pose.x = lerpf(right_arm_pose.x, -0.38 + absf(sin(t * 6.0)) * 0.12, 0.9)
			right_arm_pose.z = 0.2
			right_elbow_pose.x = 0.38
		"react":
			left_arm_pose.x = lerpf(left_arm_pose.x, -0.28, 0.85)
			right_arm_pose.x = lerpf(right_arm_pose.x, -0.28, 0.85)
			head_pose.x = -0.12
			left_wrist_pose.z = -0.18
			right_wrist_pose.z = 0.18
	var result: Array[Vector3] = [left_arm_pose, right_arm_pose, left_elbow_pose, right_elbow_pose, torso_pose, head_pose, left_wrist_pose, right_wrist_pose]
	return result


func _apply_hand_ik(side: String, delta: float) -> void:
	if not _hand_targets.has(side) or not is_instance_valid(torso):
		return
	var target_data: Dictionary = _hand_targets[side]
	var hand_weight: float = float(target_data.get("weight", 1.0))
	var target_local: Vector3 = target_data.get("position", Vector3.ZERO)
	var target_world: Vector3 = torso.to_global(target_local)
	var shoulder: Node3D = left_arm if side == "left" else right_arm
	var elbow: Node3D = left_elbow if side == "left" else right_elbow
	var forearm: Node3D = left_forearm if side == "left" else right_forearm
	if not is_instance_valid(shoulder) or not is_instance_valid(elbow) or not is_instance_valid(forearm):
		return
	var side_sign: float = -1.0 if side == "left" else 1.0
	var shoulder_world: Vector3 = shoulder.global_position
	var reach: Vector3 = target_world - shoulder_world
	var reach_length: float = reach.length()
	if reach_length < 0.001:
		return
	var direction: Vector3 = reach / reach_length
	var upper_length: float = 0.39
	var lower_length: float = 0.35
	var limited_reach: float = clampf(reach_length, 0.12, upper_length + lower_length - 0.015)
	var along: float = (upper_length * upper_length - lower_length * lower_length + limited_reach * limited_reach) / (2.0 * limited_reach)
	var bend_height: float = sqrt(maxf(0.0, upper_length * upper_length - along * along))
	var pole: Vector3 = torso.global_basis * Vector3(side_sign, -0.25, 0.15)
	var perpendicular: Vector3 = (pole - direction * pole.dot(direction)).normalized()
	if perpendicular.length_squared() < 0.001:
		perpendicular = Vector3.UP
	var desired_elbow: Vector3 = shoulder_world + direction * along + perpendicular * bend_height
	var upper_direction: Vector3 = (desired_elbow - shoulder_world).normalized()
	var desired_upper: Quaternion = Quaternion(Vector3.DOWN, upper_direction)
	var blend: float = clampf(BLEND_SPEED * delta * hand_weight, 0.0, 1.0)
	var shoulder_parent: Node3D = shoulder.get_parent() as Node3D
	if not is_instance_valid(shoulder_parent):
		return
	var parent_rotation: Quaternion = shoulder_parent.global_basis.get_rotation_quaternion()
	var desired_upper_local: Quaternion = parent_rotation.inverse() * desired_upper
	shoulder.quaternion = shoulder.quaternion.slerp(desired_upper_local, blend)
	var elbow_world: Vector3 = elbow.global_position
	var lower_direction: Vector3 = (target_world - elbow_world).normalized()
	if lower_direction.length_squared() > 0.001:
		var desired_lower: Quaternion = Quaternion(Vector3.DOWN, lower_direction)
		var forearm_parent: Node3D = forearm.get_parent() as Node3D
		if is_instance_valid(forearm_parent):
			var forearm_parent_rotation: Quaternion = forearm_parent.global_basis.get_rotation_quaternion()
			var desired_lower_local: Quaternion = forearm_parent_rotation.inverse() * desired_lower
			forearm.quaternion = forearm.quaternion.slerp(desired_lower_local, blend)


func _blend_rotation(node: Node3D, target: Vector3, delta: float) -> void:
	if not is_instance_valid(node):
		return
	var weight: float = clampf(BLEND_SPEED * delta, 0.0, 1.0)
	node.rotation = Vector3(
		lerp_angle(node.rotation.x, target.x, weight),
		lerp_angle(node.rotation.y, target.y, weight),
		lerp_angle(node.rotation.z, target.z, weight)
	)


func _movement_scale() -> float:
	match animation_state:
		"walk", "walking", "carry_walk":
			return 0.75
		"run", "running", "carry_run":
			return 1.0
		"sprint", "sprinting", "carry_sprint":
			return 1.25
	return 0.0


func _cycle_rate() -> float:
	match animation_state:
		"walk", "walking", "carry_walk":
			return 5.2
		"run", "running", "carry_run":
			return 7.2
		"sprint", "sprinting", "carry_sprint":
			return 9.4
	return 1.6


func _arm_swing() -> float:
	if animation_state in ["carry_walk", "carry_run", "carry_sprint"]:
		return 0.0
	if animation_state in ["sprint", "sprinting"]:
		return 0.78
	if animation_state in ["run", "running"]:
		return 0.6
	return 0.42


func _leg_swing() -> float:
	if animation_state in ["sprint", "sprinting", "carry_sprint"]:
		return 0.88
	if animation_state in ["run", "running", "carry_run"]:
		return 0.67
	return 0.48


func _forward_lean() -> float:
	if animation_state in ["sprint", "sprinting", "carry_sprint"]:
		return 0.11
	if animation_state in ["run", "running", "carry_run"]:
		return 0.065
	return 0.0


func _update_player_reaction() -> void:
	if animation_state == "ride" or _ignore_player_watch:
		_look_yaw = 0.0
		return
	if not is_instance_valid(_watch_player):
		_watch_player = get_tree().get_first_node_in_group("player") as Node3D
		if is_instance_valid(_watch_player) and (_watch_player == get_parent() or _watch_player.is_ancestor_of(self)):
			_watch_player = null
			_ignore_player_watch = true
	if not is_instance_valid(_watch_player):
		return
	var offset: Vector3 = global_position.direction_to(_watch_player.global_position)
	var distance: float = global_position.distance_to(_watch_player.global_position)
	if distance < 7.0:
		var local_direction: Vector3 = global_basis.inverse() * offset
		_look_yaw = clampf(atan2(-local_direction.x, -local_direction.z), -0.62, 0.62)
		if distance < 4.0 and not _noticed_player:
			play_action("react", 0.7)
			_noticed_player = true
	elif distance > 8.0:
		_noticed_player = false
		_look_yaw = move_toward(_look_yaw, 0.0, 1.4 * get_process_delta_time())


func _update_walk_route(delta: float) -> void:
	if _walk_route.size() < 2:
		return
	if _walk_pause_remaining > 0.0:
		_walk_pause_remaining = maxf(0.0, _walk_pause_remaining - delta)
		set_animation_state("talking")
		return
	var target: Vector3 = _walk_route[_walk_route_index]
	var offset: Vector3 = target - position
	offset.y = 0.0
	if offset.length() <= 0.05:
		position = target
		_walk_route_index = (_walk_route_index + 1) % _walk_route.size()
		_walk_pause_remaining = _walk_route_pause
		set_animation_state("talking")
		return
	set_animation_state("walk")
	var desired_yaw: float = atan2(-offset.x, -offset.z)
	rotation.y = lerp_angle(rotation.y, desired_yaw, clampf(7.0 * delta, 0.0, 1.0))
	position += offset.normalized() * _walk_route_speed * delta
