extends Control

# Original pixel-art backdrop for the native game shell.
# Drawn in a 640x360 logical canvas and scaled with the project viewport.

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()

func _draw() -> void:
	var sx := size.x / 640.0
	var sy := size.y / 360.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(sx, sy))
	var sky := Color("#17132e")
	var dusk := Color("#30224d")
	var mountain := Color("#49345e")
	var mountain_dark := Color("#251c3d")
	var stone := Color("#59456b")
	var stone_light := Color("#94718a")
	var gold := Color("#d9ad55")
	var glow := Color("#ffe18a")
	var shadow := Color("#100d20")
	var floor := Color("#302442")
	draw_rect(Rect2(0, 0, 640, 360), sky)
	draw_rect(Rect2(0, 0, 640, 205), dusk)
	# Layered distant ridges.
	draw_colored_polygon(PackedVector2Array([Vector2(0, 174), Vector2(74, 118), Vector2(132, 164), Vector2(214, 102), Vector2(286, 169), Vector2(372, 111), Vector2(452, 170), Vector2(548, 112), Vector2(640, 170), Vector2(640, 250), Vector2(0, 250)]), mountain)
	draw_colored_polygon(PackedVector2Array([Vector2(0, 205), Vector2(108, 158), Vector2(196, 212), Vector2(306, 145), Vector2(402, 214), Vector2(520, 158), Vector2(640, 212), Vector2(640, 270), Vector2(0, 270)]), mountain_dark)
	# Moon and pixel stars.
	draw_rect(Rect2(500, 42, 34, 34), gold)
	draw_rect(Rect2(507, 35, 31, 34), glow)
	draw_rect(Rect2(517, 42, 18, 21), dusk)
	for p in [Vector2(48, 40), Vector2(112, 82), Vector2(188, 31), Vector2(274, 67), Vector2(365, 36), Vector2(438, 89), Vector2(576, 103), Vector2(612, 49)]:
		draw_rect(Rect2(p, Vector2(3, 3)), glow)
		draw_rect(Rect2(p + Vector2(-2, 1), Vector2(7, 1)), gold)
	# Central sanctuary silhouette.
	draw_rect(Rect2(236, 156, 168, 112), shadow)
	draw_rect(Rect2(251, 173, 138, 91), stone)
	draw_rect(Rect2(264, 188, 112, 76), stone_light)
	draw_rect(Rect2(278, 198, 84, 66), stone)
	draw_colored_polygon(PackedVector2Array([Vector2(224, 177), Vector2(320, 112), Vector2(416, 177)]), Color("#251a3c"))
	draw_colored_polygon(PackedVector2Array([Vector2(241, 171), Vector2(320, 119), Vector2(399, 171)]), gold)
	draw_colored_polygon(PackedVector2Array([Vector2(254, 169), Vector2(320, 132), Vector2(386, 169)]), Color("#6e4772"))
	for x in [270, 304, 338, 372]:
		draw_rect(Rect2(x, 184, 8, 80), Color("#342644"))
		draw_rect(Rect2(x + 2, 194, 4, 55), stone_light)
		draw_rect(Rect2(x + 2, 211, 4, 12), glow)
	draw_rect(Rect2(306, 222, 28, 42), shadow)
	draw_rect(Rect2(312, 228, 16, 36), gold)
	# Side pillars, banners and lanterns.
	for x in [54, 126, 446, 518, 22, 590]:
		draw_rect(Rect2(x, 176, 14, 91), shadow)
		draw_rect(Rect2(x + 2, 181, 10, 82), stone)
		draw_rect(Rect2(x - 3, 173, 20, 7), gold)
		draw_rect(Rect2(x + 4, 191, 3, 56), stone_light)
	for x in [92, 208, 432, 548]:
		draw_rect(Rect2(x, 132, 2, 21), shadow)
		draw_rect(Rect2(x - 5, 151, 12, 15), gold)
		draw_rect(Rect2(x - 2, 154, 6, 9), glow)
	# Foreground courtyard and paving.
	draw_rect(Rect2(0, 266, 640, 94), floor)
	draw_rect(Rect2(0, 266, 640, 4), gold)
	for y in [286, 310, 336]:
		draw_rect(Rect2(0, y, 640, 2), Color("#57405f"))
	for x in range(0, 640, 64):
		draw_rect(Rect2(x, 270, 2, 90), Color("#57405f"))
		draw_rect(Rect2(x + 2, 272, 24, 2), Color("#6d4d68"))
	# Subtle foreground silhouettes frame the UI without hiding it.
	for x in [0, 34, 570, 612]:
		draw_rect(Rect2(x, 236, 28, 34), Color("#17132e"))
		draw_rect(Rect2(x + 5, 228, 18, 12), Color("#251b3c"))
	draw_set_transform(Vector2.ZERO)
