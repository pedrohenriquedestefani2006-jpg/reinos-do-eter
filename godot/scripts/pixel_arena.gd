extends Control
class_name EterPixelArena

# Original pixel-art arena backdrop. Drawn at a fixed logical resolution and
# scaled with the 640x360 project viewport to preserve crisp pixel edges.

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()

func _draw() -> void:
	var sx := size.x / 640.0
	var sy := size.y / 190.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(sx, sy))
	var night := Color("#17172f")
	var sky := Color("#29234b")
	var far := Color("#44345f")
	var mid := Color("#633d57")
	var wood := Color("#7b3d3d")
	var wood_light := Color("#b65b43")
	var gold := Color("#f2c66d")
	var glow := Color("#ffe69a")
	var stone := Color("#3d3157")
	var stone_light := Color("#78608a")
	var floor_color := Color("#633d4a")
	var floor_light := Color("#a85c4c")
	var shadow := Color("#211b38")

	# Deep dusk sky and distant mountain silhouettes.
	draw_rect(Rect2(0, 0, 640, 190), night)
	draw_rect(Rect2(0, 0, 640, 112), sky)
	draw_rect(Rect2(0, 72, 640, 45), far)
	draw_rect(Rect2(0, 91, 640, 27), mid)
	for i in range(13):
		var x := i * 54 - 14
		draw_rect(Rect2(x, 72 + (i % 3) * 7, 36, 27), night)
		draw_rect(Rect2(x + 8, 64 + (i % 3) * 7, 20, 8), far)

	# Floating stars and the moon.
	for star in [Vector2(38, 20), Vector2(91, 42), Vector2(151, 17), Vector2(224, 33), Vector2(310, 14), Vector2(386, 39), Vector2(472, 18), Vector2(558, 31), Vector2(603, 13)]:
		draw_rect(Rect2(star, Vector2(3, 3)), glow)
		draw_rect(Rect2(star + Vector2(1, -2), Vector2(1, 7)), gold)
	draw_rect(Rect2(522, 27, 27, 27), gold)
	draw_rect(Rect2(529, 22, 25, 27), glow)
	draw_rect(Rect2(537, 27, 18, 20), sky)

	# Temple silhouette and roof beams.
	draw_rect(Rect2(0, 104, 640, 20), shadow)
	draw_rect(Rect2(0, 110, 640, 8), wood)
	draw_rect(Rect2(0, 117, 640, 5), wood_light)
	for x in [34, 150, 266, 382, 498, 614]:
		draw_rect(Rect2(x, 44, 15, 75), stone)
		draw_rect(Rect2(x - 5, 42, 25, 7), stone_light)
		draw_rect(Rect2(x + 4, 52, 4, 60), Color("#a18a9d"))
		draw_rect(Rect2(x - 3, 113, 21, 7), wood)
	# Hanging lanterns.
	for x in [88, 208, 432, 552]:
		draw_rect(Rect2(x, 67, 3, 18), shadow)
		draw_rect(Rect2(x - 5, 82, 13, 17), wood)
		draw_rect(Rect2(x - 2, 85, 7, 11), glow)
		draw_rect(Rect2(x - 7, 80, 17, 3), gold)

	# Raised arena rail and support posts.
	draw_rect(Rect2(0, 120, 640, 8), wood)
	draw_rect(Rect2(0, 127, 640, 4), gold)
	for x in range(18, 640, 42):
		draw_rect(Rect2(x, 119, 7, 27), wood_light)
		draw_rect(Rect2(x + 2, 122, 3, 20), wood)

	# Warm stone floor with a perspective-like tiled grid.
	draw_rect(Rect2(0, 132, 640, 58), floor_color)
	draw_rect(Rect2(0, 132, 640, 4), gold)
	for y in [145, 160, 176]:
		draw_rect(Rect2(0, y, 640, 2), Color("#854b4d"))
	for x in range(0, 640, 48):
		draw_rect(Rect2(x, 132, 2, 58), Color("#854b4d"))
		draw_rect(Rect2(x + 2, 133, 18, 2), floor_light)
	# Foreground shadow line gives sprites a clear grounding plane.
	draw_rect(Rect2(0, 184, 640, 6), shadow)
	draw_rect(Rect2(0, 182, 640, 2), floor_light)

	# Small original arcane seals and ember lights.
	for x in [116, 320, 524]:
		draw_rect(Rect2(x - 5, 167, 10, 2), gold)
		draw_rect(Rect2(x - 2, 164, 4, 8), gold)
		draw_rect(Rect2(x - 1, 166, 2, 4), glow)
	draw_rect(Rect2(72, 151, 3, 3), gold)
	draw_rect(Rect2(564, 157, 3, 3), glow)
	draw_set_transform(Vector2.ZERO)
