extends Control

@onready var level_container: Node3D = $SubViewportContainer/SubViewport/LevelContainer
@onready var viewport_container: SubViewportContainer = $SubViewportContainer
@onready var ui_layer: CanvasLayer = $UI_CanvasLayer
@onready var subtitle_box: RichTextLabel = $UI_CanvasLayer/SubtitleBox
@onready var prompt_label: Label = $UI_CanvasLayer/InteractPrompt
@onready var jumpscare_rect: ColorRect = $UI_CanvasLayer/JumpscareRect
@onready var fade_overlay: ColorRect = $UI_CanvasLayer/FadeOverlay
@onready var phone_ui: Control = $UI_CanvasLayer/PhoneUI
@onready var pause_menu: Control = $UI_CanvasLayer/PauseMenu

var _subtitle_serial := 0
var _is_changing_level := false
var _transition_serial := 0
var _pending_level: PackedScene
var _jumpscare_tween: Tween
var _jumpscare_serial: int = 0


func _ready() -> void:
  if not GameManager.subtitle_requested.is_connected(_on_subtitle_requested):
    GameManager.subtitle_requested.connect(_on_subtitle_requested)
  if not GameManager.chat_received.is_connected(_on_chat_received):
    GameManager.chat_received.connect(_on_chat_received)
  if not GameManager.level_change_requested.is_connected(_on_level_change_requested):
    GameManager.level_change_requested.connect(_on_level_change_requested)
  if not GameManager.jumpscare_flash_requested.is_connected(_on_jumpscare_requested):
    GameManager.jumpscare_flash_requested.connect(_on_jumpscare_requested)
  if not GameManager.phone_crack_requested.is_connected(_on_phone_crack_requested):
    GameManager.phone_crack_requested.connect(_on_phone_crack_requested)
  if not GameManager.interaction_prompt_requested.is_connected(_on_interaction_prompt_requested):
    GameManager.interaction_prompt_requested.connect(_on_interaction_prompt_requested)
  if not GameManager.ending_requested.is_connected(_on_ending_requested):
    GameManager.ending_requested.connect(_on_ending_requested)
  fade_overlay.color = Color(0.0, 0.0, 0.0, 0.0)
  fade_overlay.visible = true
  jumpscare_rect.visible = false
  prompt_label.visible = false
  call_deferred("_change_level", "res://scenes/levels/PrologWorld.tscn")


func _exit_tree() -> void:
  if not is_instance_valid(GameManager):
    return
  if GameManager.subtitle_requested.is_connected(_on_subtitle_requested):
    GameManager.subtitle_requested.disconnect(_on_subtitle_requested)
  if GameManager.chat_received.is_connected(_on_chat_received):
    GameManager.chat_received.disconnect(_on_chat_received)
  if GameManager.level_change_requested.is_connected(_on_level_change_requested):
    GameManager.level_change_requested.disconnect(_on_level_change_requested)
  if GameManager.jumpscare_flash_requested.is_connected(_on_jumpscare_requested):
    GameManager.jumpscare_flash_requested.disconnect(_on_jumpscare_requested)
  if GameManager.phone_crack_requested.is_connected(_on_phone_crack_requested):
    GameManager.phone_crack_requested.disconnect(_on_phone_crack_requested)
  if GameManager.interaction_prompt_requested.is_connected(_on_interaction_prompt_requested):
    GameManager.interaction_prompt_requested.disconnect(_on_interaction_prompt_requested)
  if GameManager.ending_requested.is_connected(_on_ending_requested):
    GameManager.ending_requested.disconnect(_on_ending_requested)


func _on_level_change_requested(scene_path: String) -> void:
  _change_level(scene_path)


func _change_level(scene_path: String) -> void:
  if _is_changing_level:
    return
  _is_changing_level = true
  _transition_serial += 1
  var serial: int = _transition_serial
  fade_overlay.visible = true
  var fade_out := create_tween()
  fade_out.tween_property(fade_overlay, "color", Color(0.0, 0.0, 0.0, 1.0), 0.8)
  fade_out.finished.connect(_on_level_fade_out_finished.bind(scene_path, serial), CONNECT_ONE_SHOT)


func _on_level_fade_out_finished(scene_path: String, serial: int) -> void:
  if not is_inside_tree() or serial != _transition_serial:
    return
  var packed: PackedScene = load(scene_path) as PackedScene
  if packed == null:
    push_error("Scene tidak ditemukan: %s" % scene_path)
    _is_changing_level = false
    return
  for child in level_container.get_children():
    child.queue_free()
  _pending_level = packed
  get_tree().process_frame.connect(_install_pending_level.bind(serial), CONNECT_ONE_SHOT)


func _install_pending_level(serial: int) -> void:
  if not is_inside_tree() or serial != _transition_serial or _pending_level == null:
    return
  level_container.add_child(_pending_level.instantiate())
  _pending_level = null
  var fade_in := create_tween()
  fade_in.tween_property(fade_overlay, "color", Color(0.0, 0.0, 0.0, 0.0), 0.8)
  fade_in.finished.connect(_on_level_fade_in_finished.bind(serial), CONNECT_ONE_SHOT)


func _on_level_fade_in_finished(serial: int) -> void:
  if not is_inside_tree() or serial != _transition_serial:
    return
  fade_overlay.visible = false
  _is_changing_level = false


func _on_subtitle_requested(text: String, duration: float) -> void:
  _subtitle_serial += 1
  var serial := _subtitle_serial
  subtitle_box.text = "[center]%s[/center]" % text
  subtitle_box.visible = not text.is_empty()
  if text.is_empty() or duration <= 0.0:
    return
  get_tree().create_timer(maxf(duration, 0.1)).timeout.connect(_clear_subtitle_if_current.bind(serial), CONNECT_ONE_SHOT)


func _clear_subtitle_if_current(serial: int) -> void:
  if not is_inside_tree() or serial != _subtitle_serial:
    return
  subtitle_box.text = ""
  subtitle_box.visible = false


func _on_chat_received(sender: String, message: String) -> void:
  if is_instance_valid(phone_ui):
    phone_ui.call("add_message", sender, message)
  _on_subtitle_requested("[Notifikasi HP dari %s - Tekan Klik Kanan/Tab]" % sender, 3.0)


func _on_interaction_prompt_requested(text: String) -> void:
  prompt_label.text = text
  prompt_label.visible = not text.is_empty()


func _on_jumpscare_requested(duration: float) -> void:
  if not is_instance_valid(jumpscare_rect):
    return
  _jumpscare_serial += 1
  var serial: int = _jumpscare_serial
  if is_instance_valid(_jumpscare_tween):
    _jumpscare_tween.kill()
  AudioManager.play_sfx("jumpscare_stinger.ogg")
  jumpscare_rect.pivot_offset = jumpscare_rect.size * 0.5
  jumpscare_rect.scale = Vector2(0.86, 0.86)
  jumpscare_rect.modulate = Color(1.0, 1.0, 1.0, 0.0)
  jumpscare_rect.visible = true
  jumpscare_rect.queue_redraw()
  _jumpscare_tween = create_tween()
  _jumpscare_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
  _jumpscare_tween.tween_property(jumpscare_rect, "modulate:a", 1.0, 0.07)
  _jumpscare_tween.parallel().tween_property(jumpscare_rect, "scale", Vector2(1.045, 1.045), 0.12)
  _jumpscare_tween.tween_property(jumpscare_rect, "scale", Vector2.ONE, 0.08)
  get_tree().create_timer(maxf(duration, 0.1)).timeout.connect(_hide_jumpscare.bind(serial), CONNECT_ONE_SHOT)


func _hide_jumpscare(serial: int) -> void:
  if serial != _jumpscare_serial:
    return
  if is_instance_valid(jumpscare_rect):
    jumpscare_rect.visible = false
    jumpscare_rect.scale = Vector2.ONE


func _on_phone_crack_requested(is_cracked: bool) -> void:
  if is_instance_valid(phone_ui):
    phone_ui.call("set_efek_retak", is_cracked)


func _on_ending_requested() -> void:
  if is_instance_valid(pause_menu):
    pause_menu.call("set_pause_enabled", false)
  viewport_container.visible = false
  ui_layer.visible = false
  var packed := load("res://scenes/ui/EndingScreen.tscn") as PackedScene
  if packed == null:
    push_error("EndingScreen.tscn tidak ditemukan.")
    return
  var ending := packed.instantiate()
  add_child(ending)
  ending.connect("finished", _return_to_menu)


func _return_to_menu() -> void:
  Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
  GameManager.reset_semua_progres()
  get_tree().change_scene_to_file("res://scenes/main/MainMenu.tscn")

