class_name MainMenuSceneTransition
extends RefCounted

const GAMEPLAY_SCENE: String = "res://scenes/main/GameWrapper.tscn"

var _menu_root: Control


func configure(menu_root: Control) -> void:
	_menu_root = menu_root


func start_game() -> void:
	if _menu_root == null:
		return
	GameManager.reset_semua_progres()
	_menu_root.get_tree().change_scene_to_file(GAMEPLAY_SCENE)


func quit_game() -> void:
	if _menu_root == null:
		return
	_menu_root.get_tree().quit()
