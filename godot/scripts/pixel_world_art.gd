extends Control
class_name EterPixelWorldArt

# Four hand-authored pixel-art landscapes for the native game.
# Logical canvas is 640x180 and scales with nearest-neighbour rendering.
var region := "wisteria"

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	queue_redraw()

func set_region(value: String) -> void:
	region = value
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()

func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	var scale_x := size.x / 640.0
	var scale_y := size.y / 180.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(scale_x, scale_y))
	match region:
		"ashes": _draw_ashes()
		"ice": _draw_ice()
		"rift": _draw_rift()
		_: _draw_wisteria()
	draw_set_transform(Vector2.ZERO)

func _rect(x: int, y: int, w: int, h: int, color: String) -> void:
	draw_rect(Rect2(x, y, w, h), Color(color))

func _mountain(x: int, y: int, width: int, height: int, base: String, shade: String, light: String) -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(x, y + height), Vector2(x + width / 2, y), Vector2(x + width, y + height)]), Color(base))
	draw_colored_polygon(PackedVector2Array([Vector2(x + width / 2, y), Vector2(x + width * 0.72, y + height * 0.42), Vector2(x + width * 0.38, y + height * 0.42)]), Color(shade))
	draw_colored_polygon(PackedVector2Array([Vector2(x + width / 2, y), Vector2(x + width * 0.62, y + height * 0.25), Vector2(x + width * 0.44, y + height * 0.25)]), Color(light))

func _draw_wisteria() -> void:
	_rect(0, 0, 640, 180, "#17142f")
	_rect(0, 0, 640, 105, "#28244d")
	_rect(0, 92, 640, 34, "#46335f")
	for i in range(26):
		var x := (i * 79 + 17) % 632
		var y := 8 + (i * 31) % 72
		_rect(x, y, 2, 2, "#fff0b1")
		if i % 4 == 0: _rect(x + 3, y - 2, 2, 2, "#c6a6ef")
	_mountain(-25, 44, 220, 86, "#342b54", "#292347", "#79618e")
	_mountain(125, 34, 250, 96, "#40315d", "#30284f", "#8a6ba0")
	_mountain(370, 49, 220, 80, "#352950", "#292245", "#765d91")
	# Temple roof, layered beams and lit windows.
	_rect(218, 82, 205, 65, "#29213f")
	draw_colored_polygon(PackedVector2Array([Vector2(190, 90), Vector2(320, 45), Vector2(450, 90), Vector2(430, 97), Vector2(320, 67), Vector2(210, 97)]), Color("#211a39"))
	_rect(206, 91, 228, 8, "#9c5d58")
	_rect(218, 99, 204, 5, "#e1a45f")
	for x in [235, 276, 365, 406]:
		_rect(x, 103, 13, 42, "#69415b")
		_rect(x + 3, 114, 7, 14, "#f4c86e")
	_rect(294, 106, 52, 39, "#211a39")
	_rect(307, 113, 26, 32, "#6c4c83")
	_rect(313, 119, 14, 26, "#f1c978")
	# Wisteria trunks, hanging blossoms and foreground grass.
	for x in [18, 78, 560, 615]:
		_rect(x + 15, 48, 12, 104, "#34253e")
		_rect(x, 42, 42, 13, "#4f3562")
		_rect(x + 4, 55, 8, 34, "#a77bc7")
		_rect(x + 18, 54, 8, 46, "#c18cda")
		_rect(x + 30, 57, 8, 30, "#8d69b6")
		_rect(x + 3, 86, 4, 24, "#d8a9e8")
		_rect(x + 21, 97, 4, 20, "#d8a9e8")
	_rect(0, 145, 640, 35, "#211d3b")
	_rect(0, 151, 640, 4, "#584168")
	for i in range(32):
		var x := i * 21
		_rect(x, 145 + (i % 3) * 4, 3, 8, "#50745d")
		if i % 2 == 0: _rect(x + 5, 149, 2, 5, "#a77bc7")
	# Foreground lanterns.
	for x in [112, 500]:
		_rect(x, 111, 4, 36, "#5b3d54")
		_rect(x - 7, 118, 18, 19, "#d18b56")
		_rect(x - 4, 121, 12, 12, "#ffe39a")
		_rect(x - 9, 115, 22, 3, "#f2c66d")
	_rect(0, 171, 640, 9, "#15132a")

func _draw_ashes() -> void:
	_rect(0, 0, 640, 180, "#26172b")
	_rect(0, 0, 640, 105, "#51283a")
	_rect(0, 74, 640, 55, "#773747")
	_rect(0, 122, 640, 58, "#2c1c2c")
	_mountain(-30, 17, 280, 125, "#3c2738", "#2a1c31", "#b34d3e")
	_mountain(170, 2, 330, 142, "#4a2937", "#342033", "#e36c42")
	_mountain(420, 37, 260, 100, "#3b2537", "#2a1c30", "#a9473c")
	_rect(287, 44, 65, 12, "#d94e36")
	_rect(300, 37, 37, 9, "#ffb34f")
	# Broken fortress silhouette.
	_rect(55, 76, 118, 67, "#211a2c")
	_rect(43, 67, 32, 15, "#211a2c")
	_rect(146, 57, 24, 24, "#211a2c")
	_rect(73, 91, 13, 24, "#f0a34f")
	_rect(126, 93, 12, 21, "#e76a42")
	_rect(472, 83, 115, 60, "#241a2c")
	_rect(492, 64, 18, 29, "#241a2c")
	_rect(552, 70, 24, 22, "#241a2c")
	for x in [20, 190, 402, 610]:
		_rect(x, 127, 5, 34, "#4a2935")
		_rect(x - 7, 130, 19, 4, "#e56a3e")
		_rect(x - 3, 135, 11, 5, "#ffbd60")
	for i in range(26):
		var x := (i * 43 + 13) % 640
		var y := 14 + (i * 19) % 115
		_rect(x, y, 3, 3, "#ffb35a" if i % 3 else "#ff6849")
	_rect(0, 160, 640, 20, "#1b1626")
	for x in range(0, 640, 32):
		_rect(x, 160 + (int(x / 32) % 2) * 5, 18, 3, "#8f3f37")
		_rect(x + 5, 170, 8, 3, "#d45a3b")

func _draw_ice() -> void:
	_rect(0, 0, 640, 180, "#15233f")
	_rect(0, 0, 640, 108, "#263f69")
	_rect(0, 92, 640, 43, "#527a9a")
	for i in range(22):
		var x := (i * 61 + 8) % 640
		var y := 8 + (i * 23) % 80
		_rect(x, y, 2, 3, "#d5f4ff")
	_mountain(-40, 34, 240, 100, "#405f83", "#2b466d", "#b9e8f4")
	_mountain(140, 8, 280, 130, "#52799b", "#31577d", "#e0f7fa")
	_mountain(390, 29, 280, 108, "#3a5c82", "#28466c", "#b8e8f4")
	# Ice palace with spires, glass bridges and frozen waterfalls.
	_rect(223, 88, 190, 57, "#2b4771")
	_rect(246, 66, 34, 80, "#7db8d2")
	_rect(286, 48, 27, 98, "#9edce9")
	_rect(329, 63, 36, 83, "#77b5d1")
	_rect(376, 82, 22, 64, "#4c7fa4")
	for x in [251, 293, 338, 381]:
		_rect(x, 78, 8, 15, "#e3fbff")
		_rect(x - 3, 72, 14, 4, "#d0f5ff")
	_rect(0, 143, 640, 37, "#203a60")
	_rect(0, 151, 640, 5, "#8fc6dc")
	for x in range(20, 640, 54):
		_rect(x, 139, 12, 22, "#b4e7f0")
		_rect(x + 3, 132, 6, 9, "#e5fbff")
	_rect(0, 169, 640, 11, "#152944")

func _draw_rift() -> void:
	_rect(0, 0, 640, 180, "#100d28")
	_rect(0, 0, 640, 112, "#211747")
	_rect(0, 89, 640, 50, "#34245f")
	for i in range(48):
		var x := (i * 47 + 19) % 640
		var y := (i * 29 + 7) % 110
		_rect(x, y, 2, 2, "#d9c9ff" if i % 3 else "#75e3ef")
	# Fractured floating landmasses.
	for island in [Vector2(25, 87), Vector2(175, 112), Vector2(430, 91), Vector2(540, 118)]:
		draw_colored_polygon(PackedVector2Array([island, island + Vector2(90, 0), island + Vector2(73, 20), island + Vector2(16, 24)]), Color("#514078"))
		draw_colored_polygon(PackedVector2Array([island + Vector2(16, 24), island + Vector2(73, 20), island + Vector2(53, 52), island + Vector2(31, 45)]), Color("#241c43"))
	# Central dimensional gate.
	_rect(253, 35, 134, 106, "#4e367c")
	_rect(263, 25, 114, 116, "#9d70d2")
	_rect(274, 36, 92, 105, "#21183f")
	_rect(284, 47, 72, 94, "#65c8d3")
	_rect(294, 57, 52, 84, "#1b1640")
	_rect(305, 68, 30, 73, "#b78be7")
	_rect(313, 77, 14, 64, "#e6d4ff")
	for x in [245, 379]:
		_rect(x, 75, 16, 55, "#7651a6")
		_rect(x + 4, 65, 8, 12, "#c89cf1")
	# Floating crystals and foreground rift shards.
	for i in range(11):
		var x := i * 59 + 10
		var y := 117 + (i % 3) * 8
		draw_colored_polygon(PackedVector2Array([Vector2(x, y + 18), Vector2(x + 8, y), Vector2(x + 16, y + 18)]), Color("#8e6bc2"))
		_rect(x + 6, y + 10, 4, 13, "#76d6df")
	_rect(0, 164, 640, 16, "#17132f")
	for x in range(0, 640, 40):
		_rect(x, 164, 18, 3, "#4b3777")
