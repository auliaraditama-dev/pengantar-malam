extends Control

@onready var btn_lanjut: Button = $CenterContainer/VBoxContainer/BtnLanjut
@onready var btn_ulang: Button = $CenterContainer/VBoxContainer/BtnUlang
@onready var btn_menu: Button = $CenterContainer/VBoxContainer/BtnMenu

var pause_enabled := true


func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    visible = false
    btn_lanjut.pressed.connect(_on_lanjut_pressed)
    btn_ulang.pressed.connect(_on_ulang_pressed)
    btn_menu.pressed.connect(_on_menu_pressed)


func _unhandled_input(event: InputEvent) -> void:
    if not pause_enabled:
        return
    if event.is_action_pressed("ui_cancel"):
        get_viewport().set_input_as_handled()
        _set_paused(not get_tree().paused)


func set_pause_enabled(enabled: bool) -> void:
    pause_enabled = enabled
    if not pause_enabled and get_tree().paused:
        _set_paused(false)


func _set_paused(paused: bool) -> void:
    get_tree().paused = paused
    visible = paused
    if paused:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif pause_enabled:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _on_lanjut_pressed() -> void:
    _set_paused(false)


func _on_ulang_pressed() -> void:
    if not SaveManager.clear_save():
        push_error("Checkpoint tidak dapat dibersihkan sebelum mengulang: %s" % SaveManager.last_error)
        return
    visible = false
    get_tree().paused = false
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    GameManager.reset_semua_progres()
    get_tree().reload_current_scene()


func _on_menu_pressed() -> void:
    visible = false
    get_tree().paused = false
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    GameManager.reset_semua_progres()
    get_tree().change_scene_to_file("res://scenes/main/MainMenu.tscn")
