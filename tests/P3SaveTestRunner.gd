extends Node

const SAVE_TEST_SUITE: Script = preload("res://tests/P3SaveManagerTests.gd")

var _failed: int = 0


func _ready() -> void:
	# Keep normal user:// data isolated from automated state mutation.
	SaveManager.autosave_enabled = false
	call_deferred("_run_suite")


func _run_suite() -> void:
	var suite: RefCounted = SAVE_TEST_SUITE.new() as RefCounted
	var summary: Dictionary = await suite.call("run_all", self) as Dictionary
	for case_name: String in summary.get("passed", []):
		print("PASS | SaveManager: %s" % case_name)
	for failed_case: Dictionary in summary.get("failed", []):
		_failed += 1
		for failure: String in failed_case.get("failures", []):
			push_error("FAIL | SaveManager %s: %s" % [failed_case.get("name", "unknown case"), failure])
	print("P3_SAVE_SUMMARY|PASS=%d|FAIL=%d|NOT_TESTED=0" % [summary.get("passed", []).size(), _failed])
	AudioManager.stop_all()
	await get_tree().create_timer(0.25).timeout
	get_tree().quit(0 if _failed == 0 else 1)
