extends Control
class_name EterPixelSummonPortal

# Original layered pixel-art summoning gate, drawn at 640x106 logical pixels.
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()

func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	var sx := size.x / 640.0
	var sy := size.y / 106.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(sx, sy))
	var void_color := Color("#17102d")
	var violet := Color("#38245e")
	var purple := Color("#6e438f")
	var lilac := Color("#bd8ce0")
	var gold := Color("#e6bd62")
	var glow := Color("#fff0ae")
	var shadow := Color("#100b20")
	draw_rect(Rect2(0, 0, 640, 106), void_color)
	# Starfield and floating runes.
	for p in [Vector2(18, 17), Vector2(54, 73), Vector2(102, 26), Vector2(151, 83), Vector2(203, 14), Vector2(248, 67), Vector2(396, 22), Vector2(455, 82), Vector2(503, 18), Vector2(558, 71), Vector2(611, 31)]:
		draw_rect(Rect2(p, Vector2(3, 3)), glow)
		draw_rect(Rect2(p + Vector2(-2, 1), Vector2(7, 1)), gold)
	# Ornate portal frame, pillars and stepped arch.
	draw_rect(Rect2(267, 8, 106, 91), shadow)
	draw_rect(Rect2(276, 13, 88, 84), gold)
	draw_rect(Rect2(282, 19, 76, 78), violet)
	draw_rect(Rect2(290, 25, 60, 72), lilac)
	draw_rect(Rect2(296, 31, 48, 66), void_color)
	draw_rect(Rect2(303, 37, 36, 60), purple)
	draw_rect(Rect2(309, 43, 24, 54), Color("#d6a8ed"))
	draw_rect(Rect2(315, 49, 12, 48), Color("#3e245f"))
	# Portal energy rings and center sigil.
	draw_rect(Rect2(294, 31, 52, 3), glow)
	draw_rect(Rect2(288, 37, 3, 48), gold)
	draw_rect(Rect2(349, 37, 3, 48), gold)
	draw_rect(Rect2(299, 88, 42, 3), gold)
	draw_rect(Rect2(311, 55, 18, 18), glow)
	draw_colored_polygon(PackedVector2Array([Vector2(320, 51), Vector2(329, 64), Vector2(320, 77), Vector2(311, 64)]), gold)
	draw_rect(Rect2(317, 59, 6, 10), lilac)
	# Gold corner ornaments and floor plinth.
	for x in [258, 370]:
		draw_rect(Rect2(x, 24, 5, 68), gold)
		draw_rect(Rect2(x - 4, 19, 13, 5), glow)
		draw_rect(Rect2(x - 4, 91, 13, 5), glow)
	draw_rect(Rect2(245, 96, 150, 5), gold)
	draw_rect(Rect2(258, 101, 124, 3), purple)
	# Energy particles converge on the gate.
	for p in [Vector2(224, 47), Vector2(238, 74), Vector2(403, 34), Vector2(418, 67), Vector2(280, 5), Vector2(360, 6)]:
		draw_rect(Rect2(p, Vector2(4, 4)), glow)
		draw_rect(Rect2(p + Vector2(-2, 1), Vector2(8, 1)), lilac)
	draw_set_transform(Vector2.ZERO)
