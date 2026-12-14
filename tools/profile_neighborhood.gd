extends Node

const PROLOG_WORLD: PackedScene = preload("res://scenes/levels/PrologWorld.tscn")
const WARMUP_FRAMES: int = 30
const SAMPLE_FRAMES: int = 120


func _ready() -> void:
	call_deferred("_run_probe")


func _run_probe() -> void:
	var build_started_usec: int = Time.get_ticks_usec()
	var world: Node3D = PROLOG_WORLD.instantiate() as Node3D
	if world == null:
		push_error("Could not instantiate PrologWorld for performance probe.")
		get_tree().quit(1)
		return
	get_tree().root.add_child(world)
	var build_msec: float = float(Time.get_ticks_usec() - build_started_usec) / 1000.0
	for frame_index in range(WARMUP_FRAMES):
		await get_tree().process_frame
	var process_samples_msec: Array[float] = []
	var physics_samples_msec: Array[float] = []
	for frame_index in range(SAMPLE_FRAMES):
		await get_tree().process_frame
		process_samples_msec.append(float(Performance.get_monitor(Performance.TIME_PROCESS)) * 1000.0)
		physics_samples_msec.append(float(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)) * 1000.0)
	process_samples_msec.sort()
	physics_samples_msec.sort()
	var environment: Node3D = world.get_node_or_null("LingkunganJalan") as Node3D
	var counts: Dictionary = {"nodes": 0, "static_bodies": 0, "collision_shapes": 0, "mesh_instances": 0, "multimesh_instances": 0, "collisionless_static_bodies": 0}
	if environment != null:
		_count_environment(environment, counts)
	print("P2_PROFILE|build_ms=%.3f|process_mean_ms=%.4f|process_p95_ms=%.4f|physics_mean_ms=%.4f|physics_p95_ms=%.4f|nodes=%d|static_bodies=%d|collision_shapes=%d|meshes=%d|multimesh_instances=%d|collisionless_static_bodies=%d" % [
		build_msec,
		_mean(process_samples_msec),
		_percentile_95(process_samples_msec),
		_mean(physics_samples_msec),
		_percentile_95(physics_samples_msec),
		counts["nodes"],
		counts["static_bodies"],
		counts["collision_shapes"],
		counts["mesh_instances"],
		counts["multimesh_instances"],
		counts["collisionless_static_bodies"]
	])
	world.free()
	await get_tree().process_frame
	get_tree().quit()


func _count_environment(node: Node, counts: Dictionary) -> void:
	counts["nodes"] = int(counts["nodes"]) + 1
	if node is StaticBody3D:
		counts["static_bodies"] = int(counts["static_bodies"]) + 1
		var has_collision_shape: bool = false
		for child: Node in node.get_children():
			if child is CollisionShape3D or child is CollisionPolygon3D:
				has_collision_shape = true
		if not has_collision_shape:
			counts["collisionless_static_bodies"] = int(counts["collisionless_static_bodies"]) + 1
	if node is CollisionShape3D:
		counts["collision_shapes"] = int(counts["collision_shapes"]) + 1
	if node is MeshInstance3D:
		counts["mesh_instances"] = int(counts["mesh_instances"]) + 1
	if node is MultiMeshInstance3D:
		counts["multimesh_instances"] = int(counts["multimesh_instances"]) + 1
	for child: Node in node.get_children():
		_count_environment(child, counts)


func _mean(samples: Array[float]) -> float:
	var total: float = 0.0
	for sample: float in samples:
		total += sample
	return total / float(maxi(1, samples.size()))


func _percentile_95(sorted_samples: Array[float]) -> float:
	if sorted_samples.is_empty():
		return 0.0
	var index: int = clampi(int(ceil(float(sorted_samples.size()) * 0.95)) - 1, 0, sorted_samples.size() - 1)
	return sorted_samples[index]
