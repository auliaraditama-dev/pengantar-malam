class_name GhostChaseNavigator
extends RefCounted


func choose_direction(ghost: CharacterBody3D, target: Node3D, direction: Vector3, chase_speed: float, obstacle_check_distance: float, delta: float) -> Vector3:
	var candidate_angles: Array[float] = [0.0, -0.75, 0.75, -1.35, 1.35]
	var best_distance: float = INF
	var best_direction := Vector3.ZERO
	var check_distance: float = maxf(obstacle_check_distance, chase_speed * delta * 2.0)
	for angle: float in candidate_angles:
		var candidate: Vector3 = direction.rotated(Vector3.UP, angle).normalized()
		if ghost.test_move(ghost.global_transform, candidate * check_distance):
			continue
		var predicted_position: Vector3 = ghost.global_position + candidate * 0.8
		predicted_position.y = target.global_position.y
		var predicted_distance: float = predicted_position.distance_to(target.global_position)
		if predicted_distance < best_distance:
			best_distance = predicted_distance
			best_direction = candidate
	if best_direction.length_squared() > 0.0:
		return best_direction
	return _choose_recovery_direction(ghost, target.global_position, direction, check_distance)


func _choose_recovery_direction(ghost: CharacterBody3D, target_position: Vector3, direction: Vector3, check_distance: float) -> Vector3:
	# If the short candidates are blocked, search the local circle without bypassing physics.
	var best_score: float = INF
	var best_direction := Vector3.ZERO
	for index in range(16):
		var angle: float = TAU * float(index) / 16.0
		var candidate: Vector3 = direction.rotated(Vector3.UP, angle).normalized()
		if ghost.test_move(ghost.global_transform, candidate * check_distance):
			continue
		var predicted_position: Vector3 = ghost.global_position + candidate * check_distance
		predicted_position.y = target_position.y
		var distance_change: float = predicted_position.distance_to(target_position)
		var turn_penalty: float = (1.0 - direction.dot(candidate)) * 0.35
		var score: float = distance_change + turn_penalty
		if score < best_score:
			best_score = score
			best_direction = candidate
	return best_direction
