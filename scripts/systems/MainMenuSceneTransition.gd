class_name MainMenuSceneTransition
extends RefCounted

const GAMEPLAY_SCENE: String = "res://scenes/main/GameWrapper.tscn"

var _menu_root: Control


func configure(menu_root: Control) -> void:
	_menu_root = menu_root


func start_game() -> void:
	if _menu_root == null:
		return
	if not SaveManager.clear_save():
		push_error("Save lama tidak dapat dibersihkan sebelum memulai permainan baru: %s" % SaveManager.last_error)
		return
	GameManager.reset_semua_progres()
	_menu_root.get_tree().change_scene_to_file(GAMEPLAY_SCENE)


func continue_game() -> void:
	if _menu_root == null:
		return
	if not SaveManager.load_game():
		push_warning("Checkpoint tidak dapat dilanjutkan: %s" % SaveManager.last_error)
		return
	_menu_root.get_tree().change_scene_to_file(GAMEPLAY_SCENE)


func quit_game() -> void:
	if _menu_root == null:
		return
	_menu_root.get_tree().quit()
