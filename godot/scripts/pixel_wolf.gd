extends Control

func _ready() -> void:
	custom_minimum_size = Vector2(112, 112)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()

func _draw() -> void:
	var scale_factor := minf(size.x, size.y) / 32.0
	var offset := Vector2((size.x - 32.0 * scale_factor) * 0.5, (size.y - 32.0 * scale_factor) * 0.5)
	draw_set_transform(offset, 0.0, Vector2(scale_factor, scale_factor))
	var fur := Color("#6e638f")
	var fur_light := Color("#a79ac8")
	var fur_dark := Color("#40395f")
	var shadow := Color("#211d38")
	var eye := Color("#f7c86a")
	var pixels := [
		[11, 2, 4, 3, fur_dark], [20, 2, 4, 3, fur_dark],
		[10, 5, 6, 4, fur], [18, 5, 6, 4, fur],
		[8, 9, 16, 10, fur], [6, 13, 20, 9, fur],
		[9, 18, 14, 8, fur_dark], [12, 23, 8, 5, fur_light],
		[5, 18, 5, 5, fur_dark], [22, 18, 5, 5, fur_dark],
		[10, 11, 3, 3, eye], [19, 11, 3, 3, eye],
		[11, 12, 1, 2, shadow], [20, 12, 1, 2, shadow],
		[14, 16, 4, 3, fur_light], [15, 17, 2, 2, shadow],
		[11, 27, 4, 3, shadow], [19, 27, 4, 3, shadow]
	]
	for pixel in pixels:
		draw_rect(Rect2(pixel[0], pixel[1], pixel[2], pixel[3]), pixel[4])
	draw_set_transform(Vector2.ZERO)
