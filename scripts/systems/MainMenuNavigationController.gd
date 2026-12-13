class_name MainMenuNavigationController
extends RefCounted

var _menu_root: Control
var _view: MainMenuViewBuilder


func configure(menu_root: Control, view: MainMenuViewBuilder) -> void:
	_menu_root = menu_root
	_view = view


func open_controls() -> void:
	if _view == null:
		return
	_view.controls_overlay.visible = true
	_view.controls_close_button.grab_focus()


func close_controls() -> void:
	if _view == null:
		return
	_view.controls_overlay.visible = false
	_view.controls_button.grab_focus()


func handle_unhandled_input(event: InputEvent) -> void:
	if _view == null or not _view.controls_overlay.visible:
		return
	if event.is_action_pressed("ui_cancel"):
		close_controls()
		_menu_root.get_viewport().set_input_as_handled()
