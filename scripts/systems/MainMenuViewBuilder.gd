class_name MainMenuViewBuilder
extends RefCounted

signal start_requested
signal continue_requested
signal controls_requested
signal quit_requested
signal controls_close_requested

var _output_root: Control


func build(root: Control) -> void:
	_output_root = root
	_create_background()
	_create_interface()
	_create_controls_overlay()
	apply_responsive_layout()


const COLOR_BACKGROUND := Color("#050708")
const COLOR_PANEL := Color("#080b0c")
const COLOR_PANEL_LIGHT := Color("#171817")
const COLOR_TEXT := Color("#e6e0d4")
const COLOR_MUTED := Color("#a09b90")
const COLOR_DIM := Color("#67645e")
const COLOR_ACCENT := Color("#7e3028")
const COLOR_ACCENT_HOVER := Color("#a64b3d")
const COLOR_LINE := Color("#38332e")

var start_button: Button
var continue_button: Button
var controls_button: Button
var _quit_button: Button
var controls_overlay: Control
var controls_close_button: Button
var _controls_panel: PanelContainer
var _right_panel: PanelContainer
var _title_label: Label
var _safe_margin: MarginContainer
var _page_layout: VBoxContainer
var _hero_column: VBoxContainer
var _title_gap: Control
var _rule_gap: Control
var _description_gap: Control
var _description_label: Label
var _button_gap: Control
var _bottom_bar: HBoxContainer
var _top_bar: Control
var _middle_space: Control
var _lower_space: Control



func _create_background() -> void:
	var background := Control.new()
	background.name = "Atmosphere"
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.set_script(load("res://scripts/systems/MainMenuBackdrop.gd"))
	_output_root.add_child(background)
	_output_root.move_child(background, 0)

	var shade := ColorRect.new()
	shade.name = "ReadabilityShade"
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.color = Color(0.015, 0.02, 0.02, 0.34)
	_output_root.add_child(shade)


func _create_interface() -> void:
	_safe_margin = MarginContainer.new()
	_safe_margin.name = "SafeMargin"
	_safe_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_safe_margin.add_theme_constant_override("margin_left", 78)
	_safe_margin.add_theme_constant_override("margin_top", 34)
	_safe_margin.add_theme_constant_override("margin_right", 78)
	_safe_margin.add_theme_constant_override("margin_bottom", 30)
	_output_root.add_child(_safe_margin)

	_page_layout = VBoxContainer.new()
	_page_layout.name = "Page"
	_page_layout.add_theme_constant_override("separation", 18)
	_safe_margin.add_child(_page_layout)
	var page := _page_layout

	_top_bar = _build_top_bar()
	page.add_child(_top_bar)

	_middle_space = Control.new()
	_middle_space.custom_minimum_size = Vector2(0, 12)
	page.add_child(_middle_space)

	var main_row := HBoxContainer.new()
	main_row.name = "MainContent"
	main_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_row.add_theme_constant_override("separation", 58)
	page.add_child(main_row)

	main_row.add_child(_build_hero())
	_right_panel = _build_route_panel()
	_right_panel.visible = false

	_lower_space = Control.new()
	_lower_space.custom_minimum_size = Vector2(0, 8)
	page.add_child(_lower_space)
	_bottom_bar = _build_bottom_bar()
	page.add_child(_bottom_bar)


func _build_top_bar() -> Control:
	var bar := HBoxContainer.new()
	bar.name = "TopBar"
	bar.custom_minimum_size = Vector2(0, 30)
	bar.add_theme_constant_override("separation", 12)

	var mark := PanelContainer.new()
	mark.custom_minimum_size = Vector2(32, 28)
	mark.add_theme_stylebox_override("panel", _make_style(COLOR_PANEL_LIGHT, COLOR_LINE, 1, 3))
	var mark_text := _make_label("PM", 12, COLOR_TEXT, true)
	mark_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mark_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mark.add_child(mark_text)
	bar.add_child(mark)

	var brand := _make_label("PENGANTAR MALAM", 11, COLOR_TEXT, true)
	brand.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(brand)

	var divider := _make_label("/", 12, COLOR_DIM)
	divider.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(divider)

	var edition := _make_label("SHIFT TERAKHIR", 10, COLOR_MUTED, true)
	edition.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(edition)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(spacer)

	var build_label := _make_label("ARSIP PERJALANAN   •   SHIFT 01", 9, COLOR_DIM, true)
	build_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(build_label)
	return bar


func _build_hero() -> Control:
	_hero_column = VBoxContainer.new()
	_hero_column.name = "HeroColumn"
	_hero_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hero_column.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_hero_column.add_theme_constant_override("separation", 0)
	var hero := _hero_column

	var overline := _make_label("SEBUAH KISAH DARI SUKAMATI", 10, COLOR_ACCENT_HOVER, true)
	hero.add_child(overline)

	_title_gap = Control.new()
	_title_gap.custom_minimum_size = Vector2(0, 14)
	hero.add_child(_title_gap)

	_title_label = _make_label("PENGANTAR MALAM", 58, COLOR_TEXT, false)
	_title_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_title_label.add_theme_constant_override("line_spacing", -8)
	hero.add_child(_title_label)

	var subtitle := _make_label("SHIFT TERAKHIR", 13, COLOR_ACCENT_HOVER, false)
	subtitle.add_theme_constant_override("outline_size", 0)
	hero.add_child(subtitle)

	_rule_gap = Control.new()
	_rule_gap.custom_minimum_size = Vector2(0, 22)
	hero.add_child(_rule_gap)
	hero.add_child(_make_rule(360))

	_description_gap = Control.new()
	_description_gap.custom_minimum_size = Vector2(0, 18)
	hero.add_child(_description_gap)

	_description_label = _make_label(
		"Malam semakin larut.\nTidak semua yang menunggu ingin diantar.",
		15,
		COLOR_MUTED
	)
	_description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_description_label.custom_minimum_size = Vector2(410, 54)
	hero.add_child(_description_label)

	_button_gap = Control.new()
	_button_gap.custom_minimum_size = Vector2(0, 23)
	hero.add_child(_button_gap)

	var actions := VBoxContainer.new()
	actions.name = "MenuActions"
	actions.add_theme_constant_override("separation", 9)
	hero.add_child(actions)

	start_button = _make_menu_text_button("MULAI SHIFT", true, 48)
	start_button.name = "StartButton"
	start_button.pressed.connect(_emit_start_requested)
	actions.add_child(start_button)

	continue_button = _make_menu_text_button("LANJUTKAN SHIFT", false, 44)
	continue_button.name = "ContinueButton"
	continue_button.visible = SaveManager.has_valid_save()
	continue_button.pressed.connect(_emit_continue_requested)
	actions.add_child(continue_button)

	controls_button = _make_menu_text_button("PANDUAN KONTROL", false, 44)
	controls_button.name = "ControlsButton"
	controls_button.pressed.connect(_emit_controls_requested)
	actions.add_child(controls_button)

	_quit_button = _make_menu_text_button("KELUAR", false, 40)
	_quit_button.name = "QuitButton"
	_quit_button.pressed.connect(_emit_quit_requested)
	actions.add_child(_quit_button)

	return hero


func _build_route_panel() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.name = "RouteBriefing"
	panel.custom_minimum_size = Vector2(310, 372)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_END
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	panel.add_theme_stylebox_override("panel", _make_style(Color(0.055, 0.07, 0.065, 0.91), COLOR_LINE, 1, 4))

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 25)
	margin.add_theme_constant_override("margin_top", 23)
	margin.add_theme_constant_override("margin_right", 25)
	margin.add_theme_constant_override("margin_bottom", 22)
	panel.add_child(margin)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 0)
	margin.add_child(content)

	var label := _make_label("LEMBAR TUGAS     /     001", 9, COLOR_ACCENT_HOVER, true)
	content.add_child(label)

	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 18)
	content.add_child(gap)

	var destination_tag := _make_label("TUJUAN PENGANTARAN", 9, COLOR_DIM, true)
	content.add_child(destination_tag)

	var destination_gap := Control.new()
	destination_gap.custom_minimum_size = Vector2(0, 5)
	content.add_child(destination_gap)

	var destination := _make_label("RUMAH TUA", 24, COLOR_TEXT, true)
	content.add_child(destination)

	var note := _make_label("Ujung jalur desa", 11, COLOR_MUTED)
	content.add_child(note)

	var rule_gap := Control.new()
	rule_gap.custom_minimum_size = Vector2(0, 22)
	content.add_child(rule_gap)
	content.add_child(_make_rule(250))

	var meta_gap := Control.new()
	meta_gap.custom_minimum_size = Vector2(0, 19)
	content.add_child(meta_gap)

	var meta_grid := GridContainer.new()
	meta_grid.columns = 2
	meta_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	meta_grid.add_theme_constant_override("h_separation", 22)
	meta_grid.add_theme_constant_override("v_separation", 17)
	content.add_child(meta_grid)
	_add_meta_pair(meta_grid, "WAKTU", "MALAM HARI")
	_add_meta_pair(meta_grid, "CUACA", "KABUT TEBAL")
	_add_meta_pair(meta_grid, "VISIBILITAS", "RENDAH")
	_add_meta_pair(meta_grid, "STATUS", "BELUM DIMULAI")

	var warning_gap := Control.new()
	warning_gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	warning_gap.custom_minimum_size = Vector2(0, 18)
	content.add_child(warning_gap)

	var warning := PanelContainer.new()
	warning.add_theme_stylebox_override("panel", _make_style(Color(0.25, 0.10, 0.085, 0.48), Color(0.52, 0.23, 0.18, 0.72), 1, 3))
	content.add_child(warning)

	var warning_margin := MarginContainer.new()
	warning_margin.add_theme_constant_override("margin_left", 12)
	warning_margin.add_theme_constant_override("margin_top", 10)
	warning_margin.add_theme_constant_override("margin_right", 12)
	warning_margin.add_theme_constant_override("margin_bottom", 10)
	warning.add_child(warning_margin)

	var warning_text := _make_label("PERINGATAN\nJangan berhenti di tengah jalan.", 10, COLOR_TEXT, true)
	warning_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	warning_margin.add_child(warning_text)

	return panel


func _build_bottom_bar() -> Control:
	var bar := HBoxContainer.new()
	bar.name = "BottomBar"
	bar.custom_minimum_size = Vector2(0, 24)
	bar.add_theme_constant_override("separation", 14)

	var control_hint := _make_label("W A S D  BERGERAK     •     E  INTERAKSI     •     TAB  PONSEL", 9, COLOR_MUTED, true)
	control_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(control_hint)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(spacer)

	var footer := _make_label("SEBUAH PERJALANAN DI TENGAH MALAM", 8, COLOR_DIM, true)
	footer.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(footer)
	return bar


func _create_controls_overlay() -> void:
	controls_overlay = Control.new()
	controls_overlay.name = "ControlsOverlay"
	controls_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	controls_overlay.visible = false
	controls_overlay.z_index = 20
	_output_root.add_child(controls_overlay)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.008, 0.012, 0.012, 0.91)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	controls_overlay.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.add_theme_constant_override("margin_left", 22)
	center.add_theme_constant_override("margin_right", 22)
	controls_overlay.add_child(center)

	_controls_panel = PanelContainer.new()
	_controls_panel.name = "ControlsPanel"
	_controls_panel.custom_minimum_size = Vector2(610, 520)
	_controls_panel.add_theme_stylebox_override("panel", _make_style(COLOR_PANEL, COLOR_LINE, 1, 5))
	center.add_child(_controls_panel)
	var panel := _controls_panel

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_bottom", 23)
	panel.add_child(margin)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 0)
	margin.add_child(layout)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	layout.add_child(header)

	var heading_group := VBoxContainer.new()
	heading_group.add_theme_constant_override("separation", 5)
	header.add_child(heading_group)
	heading_group.add_child(_make_label("PANDUAN KONTROL", 19, COLOR_TEXT, true))
	heading_group.add_child(_make_label("PENGENDALIAN PERJALANAN", 9, COLOR_ACCENT_HOVER, true))

	var header_spacer := Control.new()
	header_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(header_spacer)

	controls_close_button = _make_button("TUTUP  [ ESC ]", false, 38)
	controls_close_button.custom_minimum_size = Vector2(135, 38)
	controls_close_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	controls_close_button.pressed.connect(_emit_controls_close_requested)
	header.add_child(controls_close_button)

	var header_gap := Control.new()
	header_gap.custom_minimum_size = Vector2(0, 17)
	layout.add_child(header_gap)
	layout.add_child(_make_rule(540))

	var scroll_gap := Control.new()
	scroll_gap.custom_minimum_size = Vector2(0, 12)
	layout.add_child(scroll_gap)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	layout.add_child(scroll)

	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 7)
	scroll.add_child(rows)

	_add_control_row(rows, "W A S D", "Bergerak saat berjalan; mengatur gas, rem, dan arah motor.")
	_add_control_row(rows, "CTRL", "Berlari dengan kecepatan sedang.")
	_add_control_row(rows, "SHIFT", "Sprint saat berjalan kaki.")
	_add_control_row(rows, "MOUSE", "Melihat sekitar; mengarahkan stang saat mengendarai motor.")
	_add_control_row(rows, "E", "Berinteraksi, mengambil atau menaruh paket, naik atau turun motor.")
	_add_control_row(rows, "F", "Menyalakan atau mematikan senter.")
	_add_control_row(rows, "TAB / KLIK KANAN", "Membuka atau menutup ponsel.")
	_add_control_row(rows, "KLIK KIRI", "Menggunakan flash kamera saat ponsel terbuka.")
	_add_control_row(rows, "ESC", "Membuka atau menutup menu jeda saat bermain.")
	_add_control_row(rows, "R", "Memulihkan motor ke posisi aman terakhir.")

	var footer_gap := Control.new()
	footer_gap.custom_minimum_size = Vector2(0, 12)
	layout.add_child(footer_gap)
	layout.add_child(_make_rule(540))

	var footer_label := _make_label("Gunakan mouse untuk melihat sekitar. Tekan ESC untuk kembali.", 9, COLOR_DIM)
	footer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var footer_label_gap := Control.new()
	footer_label_gap.custom_minimum_size = Vector2(0, 12)
	layout.add_child(footer_label_gap)
	layout.add_child(footer_label)


func _add_meta_pair(grid: GridContainer, heading: String, value: String) -> void:
	var group := VBoxContainer.new()
	group.add_theme_constant_override("separation", 4)
	var label := _make_label(heading, 8, COLOR_DIM, true)
	var detail := _make_label(value, 10, COLOR_TEXT, true)
	group.add_child(label)
	group.add_child(detail)
	grid.add_child(group)


func _add_control_row(container: VBoxContainer, key_text: String, description: String) -> void:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(0, 38)
	row.add_theme_constant_override("separation", 18)
	container.add_child(row)

	var key := _make_label(key_text, 10, COLOR_ACCENT_HOVER, true)
	key.custom_minimum_size = Vector2(138, 0)
	key.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(key)

	var detail := _make_label(description, 10, COLOR_MUTED)
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(detail)


func _make_label(text: String, font_size: int, color: Color, bold: bool = false) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.35))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	if bold:
		label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.4))
		label.add_theme_constant_override("outline_size", 1)
	return label


func _make_menu_text_button(text: String, primary: bool, height: float) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(330, height)
	button.size_flags_horizontal = Control.SIZE_FILL
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_size_override("font_size", 19)
	button.add_theme_color_override("font_color", COLOR_TEXT if primary else COLOR_MUTED)
	button.add_theme_color_override("font_hover_color", COLOR_ACCENT_HOVER)
	button.add_theme_color_override("font_pressed_color", COLOR_TEXT)
	button.add_theme_color_override("font_focus_color", COLOR_ACCENT_HOVER)
	button.add_theme_color_override("font_disabled_color", COLOR_DIM)

	# Main-menu actions are text-only: no fill, border, rounded panel, or focus frame.
	var empty_style := StyleBoxEmpty.new()
	button.add_theme_stylebox_override("normal", empty_style)
	button.add_theme_stylebox_override("hover", empty_style)
	button.add_theme_stylebox_override("pressed", empty_style)
	button.add_theme_stylebox_override("focus", empty_style)
	button.add_theme_stylebox_override("disabled", empty_style)
	return button


func _make_button(text: String, primary: bool, height: float) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(330, height)
	button.size_flags_horizontal = Control.SIZE_FILL
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_size_override("font_size", 19)
	button.add_theme_color_override("font_color", COLOR_TEXT if primary else COLOR_MUTED)
	button.add_theme_color_override("font_hover_color", COLOR_TEXT)
	button.add_theme_color_override("font_pressed_color", COLOR_TEXT)
	button.add_theme_color_override("font_focus_color", COLOR_TEXT)
	button.add_theme_stylebox_override("focus", _make_style(Color(0.0, 0.0, 0.0, 0.0), COLOR_ACCENT_HOVER, 2, 3))
	if primary:
		button.add_theme_stylebox_override("normal", _make_style(COLOR_ACCENT, COLOR_ACCENT, 1, 3))
		button.add_theme_stylebox_override("hover", _make_style(COLOR_ACCENT_HOVER, COLOR_ACCENT_HOVER, 1, 3))
		button.add_theme_stylebox_override("pressed", _make_style(Color("#853a30"), Color("#853a30"), 1, 3))
	else:
		button.add_theme_stylebox_override("normal", _make_style(Color("#151b18"), COLOR_LINE, 1, 3))
		button.add_theme_stylebox_override("hover", _make_style(Color("#222a25"), Color("#68766b"), 1, 3))
		button.add_theme_stylebox_override("pressed", _make_style(Color("#101512"), COLOR_ACCENT, 1, 3))
	return button


func _make_style(background: Color, border: Color, border_width: int, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.border_width_left = border_width
	style.border_width_top = border_width
	style.border_width_right = border_width
	style.border_width_bottom = border_width
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.content_margin_left = 18.0
	style.content_margin_top = 8.0
	style.content_margin_right = 18.0
	style.content_margin_bottom = 8.0
	return style


func _make_rule(width: float) -> ColorRect:
	var rule := ColorRect.new()
	rule.custom_minimum_size = Vector2(width, 1)
	rule.color = COLOR_LINE
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rule


func apply_responsive_layout() -> void:
	if not is_instance_valid(_safe_margin):
		return
	var viewport_size := _output_root.get_viewport_rect().size
	var compact := viewport_size.x < 1050.0 or viewport_size.y < 650.0
	var short_view := viewport_size.y < 500.0
	_safe_margin.add_theme_constant_override("margin_left", 22 if viewport_size.x < 760.0 else (42 if compact else 78))
	_safe_margin.add_theme_constant_override("margin_right", 22 if viewport_size.x < 760.0 else (42 if compact else 78))
	_safe_margin.add_theme_constant_override("margin_top", 10 if short_view else (22 if viewport_size.y < 650.0 else 34))
	_safe_margin.add_theme_constant_override("margin_bottom", 10 if short_view else (20 if viewport_size.y < 650.0 else 30))
	_page_layout.add_theme_constant_override("separation", 5 if short_view else (12 if compact else 18))
	_top_bar.visible = not short_view
	_middle_space.visible = not short_view
	_lower_space.visible = not short_view
	_bottom_bar.visible = viewport_size.x >= 560.0
	if is_instance_valid(_right_panel):
		_right_panel.visible = false
	if is_instance_valid(_title_label):
		_title_label.add_theme_font_size_override("font_size", 43 if short_view else (58 if compact else 70))
		_title_label.add_theme_constant_override("line_spacing", -6 if short_view else -8)
	_title_gap.custom_minimum_size = Vector2(0, 5 if short_view else (9 if compact else 14))
	_rule_gap.custom_minimum_size = Vector2(0, 9 if short_view else (14 if compact else 22))
	_description_gap.custom_minimum_size = Vector2(0, 7 if short_view else (11 if compact else 18))
	_button_gap.custom_minimum_size = Vector2(0, 8 if short_view else (14 if compact else 23))
	_description_label.custom_minimum_size = Vector2(360, 34 if short_view else 54)
	start_button.custom_minimum_size = Vector2(330, 38 if short_view else 48)
	continue_button.custom_minimum_size = Vector2(330, 36 if short_view else 44)
	controls_button.custom_minimum_size = Vector2(330, 36 if short_view else 44)
	_quit_button.custom_minimum_size = Vector2(330, 34 if short_view else 40)
	_bottom_bar.custom_minimum_size = Vector2(0, 18 if short_view else 24)
	if is_instance_valid(_controls_panel):
		_controls_panel.custom_minimum_size = Vector2(
			minf(610.0, maxf(320.0, viewport_size.x - 36.0)),
			minf(520.0, maxf(300.0, viewport_size.y - 28.0))
		)

func _emit_start_requested() -> void:
	start_requested.emit()


func _emit_continue_requested() -> void:
	continue_requested.emit()


func _emit_controls_requested() -> void:
	controls_requested.emit()


func _emit_quit_requested() -> void:
	quit_requested.emit()


func _emit_controls_close_requested() -> void:
	controls_close_requested.emit()
