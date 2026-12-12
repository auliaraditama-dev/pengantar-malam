extends ColorRect

## Stylized close-up horror mask drawn procedurally. No gore or external textures.

func _draw() -> void:
	var face_scale: float = minf(size.x, size.y) / 720.0
	if face_scale <= 0.0:
		return
	draw_set_transform(size * 0.5, 0.0, Vector2(face_scale, face_scale))

	# Dark vignette and offset shadow make the face feel as if it rushes toward the lens.
	draw_circle(Vector2(0.0, 0.0), 330.0, Color(0.015, 0.012, 0.02, 0.92))
	draw_circle(Vector2(0.0, 0.0), 292.0, Color(0.08, 0.025, 0.035, 0.98))
	draw_circle(Vector2(9.0, 18.0), 222.0, Color(0.005, 0.006, 0.009, 1.0))

	# Ragged hood silhouette.
	var hood := PackedVector2Array([
		Vector2(-238.0, 210.0), Vector2(-250.0, 60.0), Vector2(-211.0, -148.0),
		Vector2(-144.0, -238.0), Vector2(-40.0, -272.0), Vector2(78.0, -255.0),
		Vector2(184.0, -197.0), Vector2(240.0, -70.0), Vector2(224.0, 105.0),
		Vector2(178.0, 242.0), Vector2(90.0, 286.0), Vector2(-102.0, 274.0)
	])
	draw_colored_polygon(hood, Color("#090b10"))

	# Long, pale mask with a narrow jaw and uneven outline.
	var mask := PackedVector2Array([
		Vector2(-150.0, -190.0), Vector2(-96.0, -234.0), Vector2(4.0, -246.0),
		Vector2(112.0, -205.0), Vector2(157.0, -108.0), Vector2(145.0, 52.0),
		Vector2(103.0, 186.0), Vector2(42.0, 238.0), Vector2(-40.0, 230.0),
		Vector2(-114.0, 162.0), Vector2(-152.0, 34.0), Vector2(-164.0, -93.0)
	])
	draw_colored_polygon(mask, Color("#bcb8ad"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-135.0, -160.0), Vector2(-68.0, -214.0), Vector2(20.0, -221.0),
		Vector2(104.0, -171.0), Vector2(120.0, -80.0), Vector2(-118.0, -80.0)
	]), Color(0.83, 0.82, 0.77, 0.28))

	# Deep, asymmetric eye sockets.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-143.0, -73.0), Vector2(-91.0, -117.0), Vector2(-29.0, -92.0),
		Vector2(-18.0, -24.0), Vector2(-74.0, 5.0), Vector2(-134.0, -18.0)
	]), Color("#08090d"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(23.0, -93.0), Vector2(85.0, -122.0), Vector2(143.0, -71.0),
		Vector2(132.0, -16.0), Vector2(73.0, 9.0), Vector2(28.0, -27.0)
	]), Color("#08090d"))
	draw_circle(Vector2(-78.0, -47.0), 13.0, Color("#ff3348"))
	draw_circle(Vector2(82.0, -47.0), 11.0, Color("#ff3348"))
	draw_circle(Vector2(-78.0, -47.0), 4.0, Color("#fff1e5"))
	draw_circle(Vector2(82.0, -47.0), 4.0, Color("#fff1e5"))
	draw_line(Vector2(-151.0, -124.0), Vector2(-18.0, -112.0), Color("#17171b"), 17.0, false)
	draw_line(Vector2(20.0, -118.0), Vector2(153.0, -126.0), Color("#17171b"), 18.0, false)

	# Thin nose bridge and a vertical, dark mouth cavity.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-4.0, -34.0), Vector2(20.0, 25.0), Vector2(4.0, 47.0),
		Vector2(-22.0, 26.0)
	]), Color("#77736c"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-49.0, 65.0), Vector2(-22.0, 42.0), Vector2(28.0, 42.0),
		Vector2(53.0, 73.0), Vector2(35.0, 172.0), Vector2(4.0, 197.0),
		Vector2(-31.0, 169.0)
	]), Color("#050609"))
	draw_line(Vector2(-36.0, 77.0), Vector2(38.0, 78.0), Color("#d6d0c2"), 7.0, false)
	draw_line(Vector2(-29.0, 106.0), Vector2(30.0, 108.0), Color("#c5beb0"), 5.0, false)
	draw_line(Vector2(-18.0, 139.0), Vector2(20.0, 141.0), Color("#d6d0c2"), 4.0, false)

	# Hair strands and fine mask fractures frame, rather than cover, the face.
	for side: float in [-1.0, 1.0]:
		draw_line(Vector2(side * 164.0, -214.0), Vector2(side * 193.0, 24.0), Color("#020306"), 23.0, false)
		draw_line(Vector2(side * 151.0, -84.0), Vector2(side * 184.0, 180.0), Color("#030407"), 14.0, false)
	draw_line(Vector2(38.0, -216.0), Vector2(15.0, -161.0), Color("#53504c"), 3.0, false)
	draw_line(Vector2(15.0, -161.0), Vector2(36.0, -119.0), Color("#53504c"), 2.0, false)
	draw_line(Vector2(-116.0, 21.0), Vector2(-88.0, 58.0), Color("#6d6862"), 3.0, false)
	draw_line(Vector2(110.0, 20.0), Vector2(88.0, 66.0), Color("#6d6862"), 3.0, false)

	# Small red scan line at the bottom gives a sharp, brief horror beat.
	draw_line(Vector2(-210.0, 278.0), Vector2(210.0, 278.0), Color(0.7, 0.08, 0.12, 0.8), 2.0, false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED or what == NOTIFICATION_VISIBILITY_CHANGED:
		queue_redraw()
