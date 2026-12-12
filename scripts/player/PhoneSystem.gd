extends Control

@onready var chat_log: RichTextLabel = $PhonePanel/ChatLabel
@onready var crack_label: Label = $PhonePanel/CrackLabel
@onready var compass_label: Label = $PhonePanel/CompassLabel
@onready var phone_panel: Control = $PhonePanel

var _refresh_timer: float = 0.0
var _crack_overlay: Control
var _crack_rng := RandomNumberGenerator.new()
var _crack_size := Vector2.ZERO


func _ready() -> void:
	if not GameManager.phone_open_changed.is_connected(_on_phone_open_changed):
		GameManager.phone_open_changed.connect(_on_phone_open_changed)
	if not GameManager.phone_crack_requested.is_connected(set_efek_retak):
		GameManager.phone_crack_requested.connect(set_efek_retak)
	if not GameManager.game_reset.is_connected(_reset_phone_ui):
		GameManager.game_reset.connect(_reset_phone_ui)
	if not GameManager.phone_flash_cooldown_started.is_connected(_on_flash_cooldown_started):
		GameManager.phone_flash_cooldown_started.connect(_on_flash_cooldown_started)
	phone_panel.resized.connect(_on_phone_panel_resized)
	_apply_phone_theme()
	_build_crack_overlay()
	_on_phone_open_changed(GameManager.phone_is_open)
	set_efek_retak(GameManager.hp_retak)
	_update_compass()


func _exit_tree() -> void:
	if not is_instance_valid(GameManager):
		return
	if GameManager.phone_open_changed.is_connected(_on_phone_open_changed):
		GameManager.phone_open_changed.disconnect(_on_phone_open_changed)
	if GameManager.phone_crack_requested.is_connected(set_efek_retak):
		GameManager.phone_crack_requested.disconnect(set_efek_retak)
	if GameManager.game_reset.is_connected(_reset_phone_ui):
		GameManager.game_reset.disconnect(_reset_phone_ui)
	if GameManager.phone_flash_cooldown_started.is_connected(_on_flash_cooldown_started):
		GameManager.phone_flash_cooldown_started.disconnect(_on_flash_cooldown_started)


func _process(delta: float) -> void:
	if not visible:
		return
	_refresh_timer -= delta
	if _refresh_timer <= 0.0:
		_refresh_timer = 0.2
		_update_compass()


func _on_phone_open_changed(is_open: bool) -> void:
	visible = is_open
	if is_open:
		_update_compass()


func add_message(sender: String, message: String) -> void:
	if not is_instance_valid(chat_log):
		return
	AudioManager.play_sfx("notifikasi_hp.wav")
	if chat_log.text.contains("Belum ada pesan"):
		chat_log.text = "[b]%s:[/b] %s" % [sender, message]
	else:
		chat_log.append_text("\n[b]%s:[/b] %s" % [sender, message])


func set_efek_retak(is_cracked: bool) -> void:
	if is_instance_valid(crack_label):
		crack_label.visible = is_cracked
	if is_instance_valid(_crack_overlay):
		_crack_overlay.visible = is_cracked
		if is_cracked and phone_panel.size != _crack_size:
			_rebuild_crack_pattern()


func _reset_phone_ui() -> void:
	if is_instance_valid(chat_log):
		chat_log.text = "[center][color=#91a5b8]PESAN MASUK  /  CATATAN RUTE[/color][/center]\n\nBelum ada pesan"
	set_efek_retak(false)
	_update_compass()


func _on_flash_cooldown_started(_seconds: float) -> void:
	_update_compass()


func _update_compass() -> void:
	if not is_instance_valid(compass_label):
		return
	var cooldown_remaining: float = GameManager.get_flash_cooldown_remaining()
	var cooldown_text: String = "SIAP" if cooldown_remaining <= 0.0 else "%.1fs" % cooldown_remaining
	var active_mission: MissionDefinition = MissionManager.get_active_mission_definition()
	var mission_text: String = "MISI SELESAI"
	if active_mission != null:
		mission_text = "%s\n%s" % [active_mission.title, active_mission.objective]
	var destination: String = MissionManager.get_tujuan_aktif()
	var target_position: Vector3
	var destination_label: String
	match destination:
		"Bu Ratna":
			destination_label = "BU RATNA (NO. 04)"
			target_position = Vector3(-30.0, 0.0, -180.0)
		"Pos Ronda":
			destination_label = "POS RONDA SUKAMATI"
			target_position = Vector3(10.0, 0.0, -340.0)
		"Rumah Tua":
			destination_label = "RUMAH UJUNG BUKIT"
			target_position = Vector3(12.0, 0.0, -468.8)
		_:
			compass_label.text = "%s\nKOMPAS  |  TIDAK ADA TUJUAN AKTIF\nFLASH %s" % [mission_text, cooldown_text]
			return

	var motor: Node3D = get_tree().get_first_node_in_group("motor_vehicle") as Node3D
	var player: Node3D = get_tree().get_first_node_in_group("player") as Node3D
	var origin: Node3D = player
	if is_instance_valid(motor) and motor.get("sedang_dikendarai") == true:
		origin = motor
	if not is_instance_valid(origin):
		compass_label.text = "KOMPAS  |  POSISI PEMAIN TIDAK TERSEDIA\nFLASH %s" % cooldown_text
		return
	var offset: Vector3 = target_position - origin.global_position
	offset.y = 0.0
	var distance: float = offset.length()
	var world_angle: float = atan2(offset.x, -offset.z)
	var relative_angle: float = wrapf(world_angle - origin.global_rotation.y, -PI, PI)
	var degrees: float = rad_to_deg(relative_angle)
	var direction: String = "LURUS"
	if degrees < -22.5:
		direction = "KIRI"
	elif degrees > 22.5:
		direction = "KANAN"
	compass_label.text = "%s\nTUJUAN: %s  |  %.0f m\nARAH %s  |  FLASH %s" % [mission_text, destination_label, distance, direction, cooldown_text]


func _apply_phone_theme() -> void:
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#0b1017", 0.97)
	panel_style.border_color = Color("#536172", 0.9)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(18)
	panel_style.content_margin_left = 18.0
	panel_style.content_margin_right = 18.0
	panel_style.content_margin_top = 16.0
	panel_style.content_margin_bottom = 16.0
	phone_panel.add_theme_stylebox_override("panel", panel_style)

	var title := phone_panel.get_node_or_null("PhoneTitle") as Label
	var scanner := phone_panel.get_node_or_null("ScannerLabel") as Label
	if title != null:
		title.add_theme_font_size_override("font_size", 19)
		title.add_theme_color_override("font_color", Color("#e5edf5"))
		title.add_theme_color_override("font_shadow_color", Color("#000000", 0.8))
		title.add_theme_constant_override("shadow_offset_x", 1)
		title.add_theme_constant_override("shadow_offset_y", 1)
	if scanner != null:
		scanner.add_theme_font_size_override("font_size", 14)
		scanner.add_theme_color_override("font_color", Color("#90c4bb"))
		var scanner_style := StyleBoxFlat.new()
		scanner_style.bg_color = Color("#111c24")
		scanner_style.border_color = Color("#39505a")
		scanner_style.set_border_width_all(1)
		scanner_style.set_corner_radius_all(8)
		scanner.add_theme_stylebox_override("normal", scanner_style)
	if is_instance_valid(compass_label):
		compass_label.add_theme_font_size_override("font_size", 15)
		compass_label.add_theme_color_override("font_color", Color("#d8e0e8"))
		compass_label.add_theme_color_override("font_shadow_color", Color("#000000", 0.9))
		compass_label.add_theme_constant_override("shadow_offset_x", 1)
		compass_label.add_theme_constant_override("shadow_offset_y", 1)
	if is_instance_valid(chat_log):
		chat_log.add_theme_font_size_override("normal_font_size", 14)
		chat_log.add_theme_color_override("default_color", Color("#d6dce3"))
		chat_log.add_theme_color_override("font_selected_color", Color("#ffffff"))
		var chat_style := StyleBoxFlat.new()
		chat_style.bg_color = Color("#111821", 0.96)
		chat_style.border_color = Color("#293a48")
		chat_style.set_border_width_all(1)
		chat_style.set_corner_radius_all(10)
		chat_style.content_margin_left = 12.0
		chat_style.content_margin_right = 12.0
		chat_style.content_margin_top = 10.0
		chat_style.content_margin_bottom = 10.0
		chat_log.add_theme_stylebox_override("normal", chat_style)
	if is_instance_valid(crack_label):
		crack_label.add_theme_font_size_override("font_size", 11)
		crack_label.add_theme_color_override("font_color", Color("#e2a2a2"))


func _build_crack_overlay() -> void:
	_crack_overlay = Control.new()
	_crack_overlay.name = "CrackPattern"
	_crack_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_crack_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_crack_overlay.z_index = 10
	_crack_overlay.visible = false
	phone_panel.add_child(_crack_overlay)
	_rebuild_crack_pattern()


func _on_phone_panel_resized() -> void:
	if is_instance_valid(_crack_overlay) and phone_panel.size != _crack_size:
		_rebuild_crack_pattern()


func _rebuild_crack_pattern() -> void:
	if not is_instance_valid(_crack_overlay):
		return
	_crack_size = phone_panel.size
	if _crack_size.x < 2.0 or _crack_size.y < 2.0:
		return
	for old_line: Node in _crack_overlay.get_children():
		_crack_overlay.remove_child(old_line)
		old_line.free()
	_crack_rng.seed = 810247
	# Keep the fracture at the upper-right edge so message and route text stay readable.
	var center := Vector2(_crack_size.x * 0.965, _crack_size.y * 0.055)
	var max_radius: float = minf(_crack_size.x, _crack_size.y) * 0.14
	for ray_index in range(6):
		var angle: float = TAU * float(ray_index) / 6.0 + _crack_rng.randf_range(-0.13, 0.13)
		var ray_length: float = _crack_rng.randf_range(0.32, 0.68) * max_radius
		var direction := Vector2(cos(angle), sin(angle))
		var points := PackedVector2Array([center])
		for segment_index in range(1, 5):
			var fraction: float = float(segment_index) / 4.0
			var jitter: float = _crack_rng.randf_range(-8.0, 8.0)
			var point: Vector2 = center + direction * ray_length * fraction + direction.rotated(PI * 0.5) * jitter
			points.append(point.clamp(Vector2.ZERO, _crack_size))
		_add_crack_line(points, 0.7)
		if ray_index % 3 == 0:
			var branch_start: Vector2 = points[2]
			var branch_direction: Vector2 = direction.rotated(_crack_rng.randf_range(-0.95, 0.95))
			var branch_points := PackedVector2Array([
				branch_start,
				(branch_start + branch_direction * max_radius * 0.15).clamp(Vector2.ZERO, _crack_size),
				(branch_start + branch_direction * max_radius * 0.29 + Vector2(_crack_rng.randf_range(-3.0, 3.0), _crack_rng.randf_range(-3.0, 3.0))).clamp(Vector2.ZERO, _crack_size)
			])
			_add_crack_line(branch_points, 0.48)


func _add_crack_line(points: PackedVector2Array, line_width: float) -> void:
	var crack_line := Line2D.new()
	crack_line.name = "CrackLine"
	crack_line.points = points
	crack_line.width = line_width
	crack_line.default_color = Color(0.72, 0.83, 0.91, 0.30)
	crack_line.antialiased = false
	_crack_overlay.add_child(crack_line)

