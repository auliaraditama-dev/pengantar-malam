extends Node

const ENGINE_LOOP: String = "mesin_motor_loop.ogg"
const WORLD_AMBIENCE: String = "malam_jangkrik.ogg"


func start_engine() -> void:
	AudioManager.set_ambience(ENGINE_LOOP)
	AudioManager.set_ambience_pitch_scale(0.85)


func update_engine_speed(speed_ratio: float) -> void:
	AudioManager.set_ambience_pitch_scale(lerpf(0.85, 1.45, clampf(speed_ratio, 0.0, 1.0)))


func stop_engine() -> void:
	AudioManager.set_ambience(WORLD_AMBIENCE)
	AudioManager.set_ambience_pitch_scale(1.0)
