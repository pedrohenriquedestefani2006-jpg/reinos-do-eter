extends Control
class_name EterPixelDungeonEnemy

var floor_number := 1
var action_kind := ""
var action_elapsed := 0.0
const ACTION_DURATION := 0.42

func play_action(action: String) -> void:
	if action not in ["attack", "skill"]:
		return
	action_kind = action
	action_elapsed = 0.0
	queue_redraw()

func is_action_active() -> bool:
	return not action_kind.is_empty()

func _process(delta: float) -> void:
	if action_kind.is_empty():
		return
	action_elapsed += delta
	if action_elapsed >= ACTION_DURATION:
		action_kind = ""
		action_elapsed = 0.0
	queue_redraw()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()

func set_floor(value: int) -> void:
	floor_number = clampi(value, 1, 5)
	queue_redraw()

func _draw() -> void:
	var scale_factor := minf(size.x, size.y) / 32.0
	var offset := Vector2((size.x - 32.0 * scale_factor) * 0.5, (size.y - 32.0 * scale_factor) * 0.5)
	draw_set_transform(offset, 0.0, Vector2(scale_factor, scale_factor))
	match floor_number:
		1: _draw_echo_wraith()
		2: _draw_blade_sentinel()
		3: _draw_broken_idol()
		4: _draw_devourer()
		5: _draw_abyss_heart()
	draw_set_transform(Vector2.ZERO)
	if not action_kind.is_empty():
		var progress := clampf(action_elapsed / ACTION_DURATION, 0.0, 1.0)
		var pulse := sin(progress * PI)
		var accent := Color("#f3c65e") if action_kind == "attack" else Color("#9e8bff")
		accent.a = 0.3 + pulse * 0.7
		var center := size * 0.5
		var radius := minf(size.x, size.y) * (0.28 + pulse * 0.18)
		draw_line(center + Vector2(radius, -radius), center + Vector2(-radius, radius), accent, maxf(2.0, size.x / 30.0), false)

func _p(x: int, y: int, w: int, h: int, color: Color) -> void:
	draw_rect(Rect2(x, y, w, h), color)

func _l(x1: int, y1: int, x2: int, y2: int, color: Color, width: float = 2.0) -> void:
	draw_line(Vector2(x1, y1), Vector2(x2, y2), color, width, false)

func _draw_echo_wraith() -> void:
	var cloak := Color("#34445e"); var shade := Color("#202a43"); var mist := Color("#7db7c2")
	var bone := Color("#d8d6c8"); var glow := Color("#a5f1df"); var gold := Color("#e5bd70")
	_p(11, 2, 10, 4, shade); _p(8, 6, 16, 12, bone); _p(10, 7, 12, 10, bone)
	_p(11, 11, 3, 3, glow); _p(18, 11, 3, 3, glow); _p(12, 12, 1, 2, shade); _p(19, 12, 1, 2, shade)
	_p(7, 16, 18, 10, cloak); _p(10, 19, 12, 8, shade); _p(4, 20, 5, 6, mist); _p(23, 20, 5, 6, mist)
	_p(9, 27, 5, 3, mist); _p(18, 27, 5, 3, mist); _p(14, 17, 4, 3, gold)
	_l(7, 25, 3, 30, mist, 2); _l(24, 25, 29, 30, mist, 2)

func _draw_blade_sentinel() -> void:
	var steel := Color("#8193aa"); var light := Color("#c7d6e5"); var dark := Color("#35445e")
	var purple := Color("#7454a0"); var gold := Color("#e5bd70"); var edge := Color("#b9e5ef")
	_p(10, 4, 12, 8, steel); _p(12, 2, 8, 5, light); _p(13, 10, 2, 3, gold); _p(18, 10, 2, 3, gold)
	_p(8, 13, 16, 12, dark); _p(11, 15, 10, 8, steel); _p(13, 18, 6, 3, purple)
	_p(4, 13, 4, 12, purple); _p(24, 13, 4, 12, purple); _p(11, 25, 4, 5, dark); _p(18, 25, 4, 5, dark)
	_l(5, 5, 2, 27, edge, 2); _l(27, 5, 30, 27, edge, 2); _p(1, 3, 4, 3, light); _p(27, 3, 4, 3, light)
	_p(3, 26, 4, 3, gold); _p(25, 26, 4, 3, gold)

func _draw_broken_idol() -> void:
	var stone := Color("#786b82"); var light := Color("#b49ab0"); var dark := Color("#413650")
	var jade := Color("#75d1b4"); var gold := Color("#e5bd70"); var crack := Color("#f0d9a2")
	_p(12, 1, 8, 5, gold); _p(9, 6, 14, 5, stone); _p(7, 11, 18, 11, light)
	_p(10, 13, 4, 4, jade); _p(18, 13, 4, 4, jade); _p(11, 17, 10, 4, dark)
	_p(5, 21, 22, 7, dark); _p(9, 23, 14, 4, stone); _p(11, 28, 4, 3, stone); _p(18, 28, 4, 3, stone)
	_l(16, 7, 13, 13, crack, 1); _l(13, 13, 16, 17, crack, 1); _l(16, 17, 14, 22, crack, 1)
	_l(16, 17, 20, 20, crack, 1); _p(2, 12, 4, 4, gold); _p(26, 12, 4, 4, gold)

func _draw_devourer() -> void:
	var shell := Color("#a84b4f"); var light := Color("#e07a62"); var dark := Color("#512c48")
	var eye := Color("#ffd36f"); var tail := Color("#8e65a8"); var claw := Color("#d4b4a0")
	_l(10, 16, 2, 9, dark, 3); _l(8, 20, 1, 29, dark, 3); _l(13, 21, 8, 30, dark, 3)
	_l(21, 16, 30, 8, tail, 3); _l(26, 12, 29, 4, tail, 3); _p(27, 1, 5, 5, claw)
	_p(9, 8, 14, 14, shell); _p(12, 5, 8, 7, light); _p(12, 11, 3, 3, eye); _p(18, 11, 3, 3, eye)
	_p(13, 16, 6, 4, dark); _p(11, 22, 10, 6, shell); _p(13, 25, 6, 4, light)
	_l(9, 17, 2, 22, claw, 2); _l(23, 17, 30, 22, claw, 2); _p(0, 21, 4, 4, claw); _p(28, 21, 4, 4, claw)

func _draw_abyss_heart() -> void:
	var void_color := Color("#39285e"); var shell := Color("#694b9b"); var glow := Color("#e6a9ff")
	var cyan := Color("#86e3df"); var dark := Color("#1c1738"); var gold := Color("#e5bd70")
	_l(9, 15, 2, 6, shell, 3); _l(8, 20, 2, 29, shell, 3); _l(23, 15, 30, 6, shell, 3)
	_l(24, 20, 30, 29, shell, 3); _l(12, 23, 8, 31, glow, 2); _l(20, 23, 24, 31, glow, 2)
	_p(8, 6, 16, 18, void_color); _p(11, 3, 10, 7, shell); _p(13, 10, 6, 9, glow)
	_p(14, 12, 4, 5, dark); _p(15, 13, 2, 3, cyan); _p(12, 21, 8, 6, shell)
	_p(14, 25, 4, 5, gold); _p(2, 4, 4, 4, cyan); _p(26, 4, 4, 4, cyan)
	_p(4, 13, 3, 4, glow); _p(25, 13, 3, 4, glow)
