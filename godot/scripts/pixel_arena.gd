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

	# Wisteria boughs frame the arena without covering combatants.
	var leaf_dark := Color("#343354")
	var leaf_mid := Color("#66507f")
	var leaf_light := Color("#a779a2")
	for side in [0, 1]:
		var bx := 8 if side == 0 else 604
		var direction := 1 if side == 0 else -1
		draw_rect(Rect2(bx, 28, 9, 4), wood)
		draw_rect(Rect2(bx + direction * 6, 32, 5, 28), wood)
		for cluster in range(5):
			var lx := bx + direction * (cluster * 7)
			var ly := 38 + (cluster % 3) * 12
			draw_rect(Rect2(lx, ly, 17, 7), leaf_dark)
			draw_rect(Rect2(lx + direction * 4, ly + 5, 13, 6), leaf_mid)
			draw_rect(Rect2(lx + direction * 7, ly + 9, 8, 5), leaf_light)
			if cluster % 2 == 0:
				draw_rect(Rect2(lx + direction * 10, ly + 14, 4, 8), Color("#9c75a5"))
				draw_rect(Rect2(lx + direction * 10, ly + 21, 4, 3), glow)

	# Three stained-glass shrine windows add depth behind the fighters.
	for wx in [178, 294, 410]:
		draw_rect(Rect2(wx, 48, 48, 58), shadow)
		draw_rect(Rect2(wx + 4, 52, 40, 50), stone_light)
		draw_rect(Rect2(wx + 7, 56, 34, 43), Color("#302a50"))
		draw_rect(Rect2(wx + 10, 60, 12, 35), Color("#725a91"))
		draw_rect(Rect2(wx + 26, 60, 12, 35), Color("#8c668c"))
		draw_rect(Rect2(wx + 22, 56, 4, 43), gold)
		draw_rect(Rect2(wx + 7, 77, 34, 3), gold)
		draw_rect(Rect2(wx + 20, 48, 8, 8), glow)
		draw_rect(Rect2(wx + 16, 44, 16, 4), gold)

	# Purple-and-gold standards mark the sanctuary's battle lanes.
	for bx in [72, 552]:
		draw_rect(Rect2(bx, 40, 3, 72), gold)
		draw_rect(Rect2(bx - 13, 48, 29, 31), Color("#51366f"))
		draw_rect(Rect2(bx - 10, 51, 23, 24), Color("#9a5d8b"))
		draw_rect(Rect2(bx - 7, 55, 17, 16), Color("#382957"))
		draw_rect(Rect2(bx - 3, 58, 9, 9), glow)
		draw_rect(Rect2(bx - 1, 80, 5, 5), gold)
		draw_rect(Rect2(bx - 1, 85, 5, 4), wood_light)

	# Gold-inlaid central seal and lane markings ground the battle sprites.
	draw_rect(Rect2(250, 150, 140, 2), Color("#bd7954"))
	draw_rect(Rect2(266, 154, 108, 2), gold)
	draw_rect(Rect2(282, 158, 76, 2), Color("#bd7954"))
	draw_rect(Rect2(300, 162, 40, 2), glow)
	for rune_x in [270, 286, 302, 318, 334, 350, 366]:
		draw_rect(Rect2(rune_x, 168, 3, 3), gold)
		draw_rect(Rect2(rune_x + 1, 171, 1, 3), glow)
	for edge_x in [24, 592]:
		draw_rect(Rect2(edge_x, 148, 24, 3), Color("#c17a58"))
		draw_rect(Rect2(edge_x + 5, 153, 14, 2), gold)
		draw_rect(Rect2(edge_x + 9, 157, 6, 2), glow)

	# Ember motes and tiny crystal lamps add controlled points of light.
	for mote in [Vector2(142, 92), Vector2(164, 118), Vector2(468, 96), Vector2(492, 116), Vector2(248, 126), Vector2(394, 124)]:
		draw_rect(Rect2(mote, Vector2(2, 3)), glow)
		draw_rect(Rect2(mote + Vector2(1, 3), Vector2(1, 2)), gold)
	draw_set_transform(Vector2.ZERO)
