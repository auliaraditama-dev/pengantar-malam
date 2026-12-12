extends Control

var _elapsed := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)


func _process(delta: float) -> void:
	_elapsed += delta
	queue_redraw()


func _draw() -> void:
	var width := size.x
	var height := size.y
	if width <= 0.0 or height <= 0.0:
		return

	# A layered night gradient keeps the menu legible without external art assets.
	for band in range(42):
		var ratio := float(band) / 41.0
		var y := height * float(band) / 42.0
		var color := Color("#070a0c").lerp(Color("#1c2824"), ratio)
		draw_rect(Rect2(0.0, y, width, height / 42.0 + 1.0), color, true)

	# Distant stars and the moon establish the rural night setting.
	for index in range(54):
		var x := fposmod(float(index * 173 + 29), width)
		var y := fposmod(float(index * 67 + 11), height * 0.56)
		var alpha := 0.14 + float(index % 4) * 0.045
		draw_circle(Vector2(x, y), 0.55 + float(index % 3) * 0.22, Color(0.78, 0.80, 0.72, alpha))

	var moon_center := Vector2(width * 0.79, height * 0.27)
	for halo in range(5, 0, -1):
		var radius := height * (0.075 + float(halo) * 0.018)
		draw_circle(moon_center, radius, Color(0.71, 0.76, 0.67, 0.012 + (5.0 - float(halo)) * 0.004))
	draw_circle(moon_center, height * 0.055, Color("#b8b9a7"))
	draw_circle(moon_center + Vector2(-height * 0.012, -height * 0.01), height * 0.048, Color(0.79, 0.80, 0.72, 0.48))

	# Layered hills and tree lines.
	var far_hill := PackedVector2Array([
		Vector2(0.0, height * 0.52),
		Vector2(width * 0.18, height * 0.43),
		Vector2(width * 0.34, height * 0.49),
		Vector2(width * 0.53, height * 0.40),
		Vector2(width * 0.72, height * 0.47),
		Vector2(width, height * 0.42),
		Vector2(width, height),
		Vector2(0.0, height)
	])
	draw_colored_polygon(far_hill, Color("#111b18"))

	var near_hill := PackedVector2Array([
		Vector2(0.0, height * 0.62),
		Vector2(width * 0.16, height * 0.54),
		Vector2(width * 0.32, height * 0.60),
		Vector2(width * 0.48, height * 0.53),
		Vector2(width * 0.67, height * 0.58),
		Vector2(width, height * 0.50),
		Vector2(width, height),
		Vector2(0.0, height)
	])
	draw_colored_polygon(near_hill, Color("#0b1110"))

	for index in range(18):
		var side_x := float(index) / 17.0 * width
		var base_y := height * (0.58 + float(index % 3) * 0.035)
		var tree_scale := 0.45 + float((index * 7) % 8) * 0.12
		var tree_color := Color("#080e0d") if index % 2 == 0 else Color("#0d1512")
		_draw_tree(side_x, base_y, tree_scale * height / 540.0, tree_color)

	# The road narrows into the fog, pointing toward the destination.
	var vanishing := Vector2(width * 0.76, height * 0.50)
	var road := PackedVector2Array([
		vanishing + Vector2(-width * 0.012, 0.0),
		vanishing + Vector2(width * 0.012, 0.0),
		Vector2(width * 0.985, height),
		Vector2(width * 0.49, height)
	])
	draw_colored_polygon(road, Color("#090d0d"))
	draw_line(vanishing + Vector2(-width * 0.012, 0.0), Vector2(width * 0.49, height), Color(0.47, 0.52, 0.46, 0.22), 1.2)
	draw_line(vanishing + Vector2(width * 0.012, 0.0), Vector2(width * 0.985, height), Color(0.47, 0.52, 0.46, 0.18), 1.2)

	for dash in range(7):
		var t := 0.12 + float(dash) * 0.125
		var y := lerpf(height * 0.52, height * 1.04, t)
		var dash_width := lerpf(1.0, width * 0.012, t)
		var center_x := lerpf(vanishing.x, width * 0.74, t)
		draw_line(Vector2(center_x - dash_width, y), Vector2(center_x + dash_width, y), Color(0.70, 0.67, 0.55, 0.16), maxf(1.0, t * 2.0))

	# Slow horizontal fog bands add movement while keeping contrast low.
	for layer in range(4):
		var drift := sin(_elapsed * 0.16 + float(layer) * 1.7) * width * 0.025
		var fog_y := height * (0.57 + float(layer) * 0.075)
		draw_rect(Rect2(drift - width * 0.1, fog_y, width * 1.2, height * 0.035), Color(0.64, 0.70, 0.64, 0.025), true)

	_draw_motorcycle(Vector2(width * 0.83, height * 0.83), height / 540.0)

	# Darken the title side and frame the scene with restrained film-like edges.
	draw_rect(Rect2(0.0, 0.0, width * 0.57, height), Color(0.005, 0.008, 0.008, 0.26), true)
	draw_rect(Rect2(0.0, 0.0, width, height * 0.012), Color(0.0, 0.0, 0.0, 0.22), true)
	draw_rect(Rect2(0.0, height * 0.988, width, height * 0.012), Color(0.0, 0.0, 0.0, 0.38), true)


func _draw_tree(x: float, ground_y: float, tree_scale: float, color: Color) -> void:
	var trunk_height := 54.0 * tree_scale
	draw_line(Vector2(x, ground_y), Vector2(x, ground_y - trunk_height), color, maxf(1.0, 3.0 * tree_scale))
	for branch in range(3):
		var branch_y := ground_y - trunk_height * (0.30 + float(branch) * 0.24)
		var spread := trunk_height * (0.30 - float(branch) * 0.045)
		var tip_y := branch_y - trunk_height * 0.34
		var triangle := PackedVector2Array([
			Vector2(x, tip_y),
			Vector2(x - spread, branch_y + trunk_height * 0.10),
			Vector2(x + spread, branch_y + trunk_height * 0.10)
		])
		draw_colored_polygon(triangle, color)


func _draw_motorcycle(center: Vector2, motorcycle_scale: float) -> void:
	var dark := Color("#070a09")
	var outline := Color(0.48, 0.52, 0.45, 0.42)
	var wheel_radius := 11.0 * motorcycle_scale
	var rear := center + Vector2(-27.0 * motorcycle_scale, 7.0 * motorcycle_scale)
	var front := center + Vector2(29.0 * motorcycle_scale, 7.0 * motorcycle_scale)
	draw_circle(rear, wheel_radius, dark)
	draw_circle(front, wheel_radius, dark)
	draw_arc(rear, wheel_radius, 0.0, TAU, 20, outline, maxf(1.0, motorcycle_scale))
	draw_arc(front, wheel_radius, 0.0, TAU, 20, outline, maxf(1.0, motorcycle_scale))
	draw_line(rear, center + Vector2(-7.0 * motorcycle_scale, -6.0 * motorcycle_scale), outline, 2.0 * motorcycle_scale)
	draw_line(center + Vector2(-7.0 * motorcycle_scale, -6.0 * motorcycle_scale), front, outline, 2.0 * motorcycle_scale)
	draw_line(rear, center + Vector2(7.0 * motorcycle_scale, -4.0 * motorcycle_scale), outline, 2.0 * motorcycle_scale)
	draw_line(center + Vector2(7.0 * motorcycle_scale, -4.0 * motorcycle_scale), front, outline, 2.0 * motorcycle_scale)
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-13.0 * motorcycle_scale, -12.0 * motorcycle_scale),
		center + Vector2(7.0 * motorcycle_scale, -16.0 * motorcycle_scale),
		center + Vector2(18.0 * motorcycle_scale, -8.0 * motorcycle_scale),
		center + Vector2(2.0 * motorcycle_scale, -3.0 * motorcycle_scale),
		center + Vector2(-18.0 * motorcycle_scale, -4.0 * motorcycle_scale)
	]), dark)
	draw_line(center + Vector2(11.0 * motorcycle_scale, -16.0 * motorcycle_scale), center + Vector2(22.0 * motorcycle_scale, -23.0 * motorcycle_scale), outline, 2.0 * motorcycle_scale)
	draw_line(center + Vector2(20.0 * motorcycle_scale, -23.0 * motorcycle_scale), center + Vector2(30.0 * motorcycle_scale, -22.0 * motorcycle_scale), outline, 2.0 * motorcycle_scale)
