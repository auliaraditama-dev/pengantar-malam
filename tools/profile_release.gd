extends Node

const MAIN_MENU: PackedScene = preload("res://scenes/main/MainMenu.tscn")
const PROLOG_WORLD: PackedScene = preload("res://scenes/levels/PrologWorld.tscn")
const WARMUP_FRAMES: int = 60
const SAMPLE_FRAMES: int = 300

var _scenario_root: Node
var _player: CharacterBody3D
var _move_direction: Vector3 = Vector3.ZERO
var _move_speed: float = 0.0


func _ready() -> void:
	call_deferred("_run_profile")


func _physics_process(delta: float) -> void:
	if is_instance_valid(_player) and _move_speed > 0.0:
		_player.global_position += _move_direction * _move_speed * delta


func _run_profile() -> void:
	var scenario: String = _read_scenario_argument()
	if not ["main_menu", "warehouse", "village", "old_house", "ghost_chase", "escape"].has(scenario):
		push_error("Pass exactly one supported --scenario=<name> argument.")
		get_tree().quit(1)
		return
	if not await _prepare_scenario(scenario):
		get_tree().quit(1)
		return

	for frame_index in range(WARMUP_FRAMES):
		await get_tree().process_frame

	var frame_deltas_msec: Array[float] = []
	var process_samples_msec: Array[float] = []
	var physics_samples_msec: Array[float] = []
	var draw_calls_samples: Array[float] = []
	var render_objects_samples: Array[float] = []
	var render_primitives_samples: Array[float] = []
	var gpu_video_memory_samples: Array[float] = []
	var gpu_texture_memory_samples: Array[float] = []
	var gpu_buffer_memory_samples: Array[float] = []
	var physics_active_samples: Array[float] = []
	var previous_frame_usec: int = Time.get_ticks_usec()
	for frame_index in range(SAMPLE_FRAMES):
		await get_tree().process_frame
		var now_usec: int = Time.get_ticks_usec()
		frame_deltas_msec.append(float(now_usec - previous_frame_usec) / 1000.0)
		previous_frame_usec = now_usec
		process_samples_msec.append(float(Performance.get_monitor(Performance.TIME_PROCESS)) * 1000.0)
		physics_samples_msec.append(float(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)) * 1000.0)
		draw_calls_samples.append(float(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		render_objects_samples.append(float(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)))
		render_primitives_samples.append(float(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
		gpu_video_memory_samples.append(float(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)) / 1048576.0)
		gpu_texture_memory_samples.append(float(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)) / 1048576.0)
		gpu_buffer_memory_samples.append(float(Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED)) / 1048576.0)
		physics_active_samples.append(float(Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS)))

	var counts: Dictionary = {"nodes": 0, "physics_bodies": 0, "static_bodies": 0, "collision_shapes": 0, "mesh_instances": 0, "multimesh_instances": 0}
	_count_scene_nodes(_scenario_root, counts)
	frame_deltas_msec.sort()
	process_samples_msec.sort()
	physics_samples_msec.sort()
	gpu_video_memory_samples.sort()
	gpu_texture_memory_samples.sort()
	gpu_buffer_memory_samples.sort()
	var elapsed_msec: float = _sum(frame_deltas_msec)
	var average_fps: float = float(SAMPLE_FRAMES) * 1000.0 / maxf(0.001, elapsed_msec)
	var maximum_frame_msec: float = frame_deltas_msec.back() if not frame_deltas_msec.is_empty() else 0.0
	var min_fps: float = 1000.0 / maxf(0.001, maximum_frame_msec)
	var output_line: String = "P3_PROFILE|scenario=%s|samples=%d|avg_fps=%.2f|min_fps=%.2f|avg_frame_ms=%.4f|p95_frame_ms=%.4f|max_frame_ms=%.4f|process_mean_ms=%.4f|process_p95_ms=%.4f|physics_mean_ms=%.4f|physics_p95_ms=%.4f|memory_static_mb=%.2f|gpu_video_mem_avg_mb=%.2f|gpu_video_mem_peak_mb=%.2f|gpu_texture_mem_avg_mb=%.2f|gpu_buffer_mem_avg_mb=%.2f|nodes=%d|physics_bodies=%d|static_bodies=%d|collision_shapes=%d|mesh_instances=%d|multimesh_instances=%d|physics_active_avg=%.2f|draw_calls_avg=%.2f|render_objects_avg=%.2f|render_primitives_avg=%.2f" % [
		scenario,
		SAMPLE_FRAMES,
		average_fps,
		min_fps,
		_mean(frame_deltas_msec),
		_percentile_95(frame_deltas_msec),
		maximum_frame_msec,
		_mean(process_samples_msec),
		_percentile_95(process_samples_msec),
		_mean(physics_samples_msec),
		_percentile_95(physics_samples_msec),
		float(Performance.get_monitor(Performance.MEMORY_STATIC)) / 1048576.0,
		_mean(gpu_video_memory_samples),
		gpu_video_memory_samples.back() if not gpu_video_memory_samples.is_empty() else 0.0,
		_mean(gpu_texture_memory_samples),
		_mean(gpu_buffer_memory_samples),
		counts["nodes"],
		counts["physics_bodies"],
		counts["static_bodies"],
		counts["collision_shapes"],
		counts["mesh_instances"],
		counts["multimesh_instances"],
		_mean(physics_active_samples),
		_mean(draw_calls_samples),
		_mean(render_objects_samples),
		_mean(render_primitives_samples)
	]
	print(output_line)
	if DisplayServer.get_name() == "headless":
		print("P3_PROFILE_NOTE|renderer=headless|draw_calls_and_render_counts=unavailable")
	_scenario_root.queue_free()
	await get_tree().process_frame
	get_tree().quit()


func _prepare_scenario(scenario: String) -> bool:
	if scenario == "main_menu":
		_scenario_root = MAIN_MENU.instantiate()
		if _scenario_root == null:
			push_error("Could not instantiate MainMenu.tscn.")
			return false
		add_child(_scenario_root)
		await get_tree().process_frame
		return true

	MissionManager.reset_progress()
	MissionManager.start_prolog()
	match scenario:
		"warehouse":
			MissionManager.prolog_progress = 0
		"village":
			MissionManager.prolog_progress = 1
		"old_house":
			MissionManager.prolog_progress = 5
			MissionManager.set("_indeks_tujuan", 2)
		"ghost_chase", "escape":
			MissionManager.prolog_progress = 6

	_scenario_root = PROLOG_WORLD.instantiate()
	if _scenario_root == null:
		push_error("Could not instantiate PrologWorld.tscn.")
		return false
	add_child(_scenario_root)
	await get_tree().process_frame
	await get_tree().process_frame
	_player = _scenario_root.get_node_or_null("Player") as CharacterBody3D
	if _player == null:
		push_error("PrologWorld player is missing.")
		return false
	var warehouse: Node3D = _scenario_root.get_node("Zona1_GudangEkspedisi") as Node3D
	var village: Node3D = _scenario_root.get_node("Zona2_GangKontrakan") as Node3D
	var old_house: Node3D = _scenario_root.get_node("Zona4_RumahTua") as Node3D
	match scenario:
		"warehouse":
			_player.global_position = warehouse.to_global(Vector3(0.0, 0.0, 2.4))
		"village":
			village.call("activate")
			_player.global_position = village.to_global(Vector3(0.0, 0.0, 5.8))
		"old_house":
			old_house.call("activate")
			_player.global_position = old_house.to_global(Vector3(-0.8, 0.0, -8.2))
			_stop_ghost(old_house)
		"ghost_chase":
			_player.global_position = old_house.to_global(Vector3(-0.8, 0.0, -8.2))
			_configure_chase(old_house, Vector3(0.0, 0.0, 0.0))
			_start_player_run_to_road()
		"escape":
			_player.global_position = old_house.to_global(Vector3(-7.0, 0.0, -15.0))
			_configure_chase(old_house, Vector3(-1.5, 0.0, -6.5))
			_start_player_run_to_road()
	return true


func _configure_chase(old_house: Node3D, ghost_local_position: Vector3) -> void:
	old_house.call("activate")
	var ghost: CharacterBody3D = old_house.get("ghost") as CharacterBody3D
	if not is_instance_valid(ghost):
		return
	ghost.global_position = old_house.to_global(ghost_local_position)
	ghost.call("mulai_mengejar", _player)
	ghost.call("percepat_pengejaran", 5.0)


func _stop_ghost(old_house: Node3D) -> void:
	var ghost: CharacterBody3D = old_house.get("ghost") as CharacterBody3D
	if is_instance_valid(ghost):
		ghost.call("hentikan_pengejaran")


func _start_player_run_to_road() -> void:
	_move_direction = Vector3(-16.0, 0.0, -8.5).normalized()
	_move_speed = 4.2


func _read_scenario_argument() -> String:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--scenario="):
			return argument.trim_prefix("--scenario=")
	return ""


func _count_scene_nodes(node: Node, counts: Dictionary) -> void:
	counts["nodes"] = int(counts["nodes"]) + 1
	if node is PhysicsBody3D:
		counts["physics_bodies"] = int(counts["physics_bodies"]) + 1
	if node is StaticBody3D:
		counts["static_bodies"] = int(counts["static_bodies"]) + 1
	if node is CollisionShape3D or node is CollisionPolygon3D:
		counts["collision_shapes"] = int(counts["collision_shapes"]) + 1
	if node is MeshInstance3D:
		counts["mesh_instances"] = int(counts["mesh_instances"]) + 1
	if node is MultiMeshInstance3D:
		counts["multimesh_instances"] = int(counts["multimesh_instances"]) + 1
	for child: Node in node.get_children():
		_count_scene_nodes(child, counts)


func _sum(samples: Array[float]) -> float:
	var total: float = 0.0
	for sample: float in samples:
		total += sample
	return total


func _mean(samples: Array[float]) -> float:
	return _sum(samples) / float(maxi(1, samples.size()))


func _percentile_95(sorted_samples: Array[float]) -> float:
	if sorted_samples.is_empty():
		return 0.0
	var index: int = clampi(int(ceil(float(sorted_samples.size()) * 0.95)) - 1, 0, sorted_samples.size() - 1)
	return sorted_samples[index]
