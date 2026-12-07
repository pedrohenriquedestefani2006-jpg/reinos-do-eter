extends Control
class_name EterPixelGuardian

var guardian_id := "golem"
var guardian_role := "Defesa"

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()

func set_guardian(value: String, role: String) -> void:
	guardian_id = value
	guardian_role = role
	queue_redraw()

func _draw() -> void:
	var scale_factor := minf(size.x / 32.0, size.y / 42.0)
	var offset := Vector2((size.x - 32.0 * scale_factor) * 0.5, (size.y - 42.0 * scale_factor) * 0.5)
	draw_set_transform(offset, 0.0, Vector2(scale_factor, scale_factor))
	var palette := [
		Color("#cf785f"), Color("#75a7d8"), Color("#8c70c8"),
		Color("#6cb89a"), Color("#d4aa62"), Color("#d17a9c")
	]
	var accent: Color = palette[absi(guardian_id.hash()) % palette.size()]
	var dark := accent.darkened(0.48)
	var light := accent.lightened(0.38)
	var skin := Color("#e8c3a2")
	var outline := Color("#201b35")

	# Ground shadow and cloak silhouette.
	draw_rect(Rect2(7, 36, 18, 3), outline)
	draw_rect(Rect2(9, 22, 14, 14), dark)
	draw_rect(Rect2(7, 26, 4, 9), accent)
	draw_rect(Rect2(21, 25, 4, 10), accent)
	draw_rect(Rect2(11, 24, 10, 10), accent)
	draw_rect(Rect2(13, 27, 6, 6), light)

	# Head, hair/helmet and readable face pixels.
	draw_rect(Rect2(10, 7, 12, 12), outline)
	draw_rect(Rect2(11, 8, 10, 10), skin)
	draw_rect(Rect2(9, 5, 14, 5), dark)
	draw_rect(Rect2(11, 3, 10, 4), accent)
	draw_rect(Rect2(12, 12, 2, 2), Color("#33233a"))
	draw_rect(Rect2(18, 12, 2, 2), Color("#33233a"))
	draw_rect(Rect2(14, 16, 4, 1), dark)

	# Role-specific silhouette and equipment.
	match guardian_role:
		"Defesa":
			draw_rect(Rect2(3, 20, 7, 12), light)
			draw_rect(Rect2(4, 22, 5, 8), accent)
			draw_rect(Rect2(23, 21, 6, 11), dark)
			draw_rect(Rect2(24, 23, 4, 7), light)
			draw_rect(Rect2(12, 1, 8, 3), Color("#e9cf8a"))
		"Ataque":
			draw_rect(Rect2(24, 8, 3, 20), Color("#d6d9e8"))
			draw_rect(Rect2(22, 7, 7, 3), light)
			draw_rect(Rect2(23, 27, 5, 2), Color("#e9cf8a"))
			draw_rect(Rect2(5, 24, 4, 9), dark)
		_:
			draw_rect(Rect2(26, 8, 2, 25), Color("#c7a5e8"))
			draw_rect(Rect2(24, 6, 6, 4), light)
			draw_rect(Rect2(12, 1, 8, 2), Color("#e9cf8a"))
			draw_rect(Rect2(5, 20, 4, 10), light)

	# Boots and small class emblem.
	draw_rect(Rect2(10, 35, 5, 4), outline)
	draw_rect(Rect2(18, 35, 5, 4), outline)
	draw_rect(Rect2(15, 22, 3, 3), Color("#f4d27c"))
	draw_set_transform(Vector2.ZERO)
