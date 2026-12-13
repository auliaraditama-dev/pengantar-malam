extends Control

var _view_builder: MainMenuViewBuilder
var _navigation_controller: MainMenuNavigationController
var _scene_transition: MainMenuSceneTransition


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_view_builder = MainMenuViewBuilder.new()
	_navigation_controller = MainMenuNavigationController.new()
	_scene_transition = MainMenuSceneTransition.new()
	_view_builder.build(self)
	_navigation_controller.configure(self, _view_builder)
	_scene_transition.configure(self)
	_view_builder.start_requested.connect(_scene_transition.start_game)
	_view_builder.continue_requested.connect(_scene_transition.continue_game)
	_view_builder.controls_requested.connect(_navigation_controller.open_controls)
	_view_builder.controls_close_requested.connect(_navigation_controller.close_controls)
	_view_builder.quit_requested.connect(_scene_transition.quit_game)
	get_viewport().size_changed.connect(_view_builder.apply_responsive_layout)
	_view_builder.start_button.call_deferred("grab_focus")


func _unhandled_input(event: InputEvent) -> void:
	_navigation_controller.handle_unhandled_input(event)
