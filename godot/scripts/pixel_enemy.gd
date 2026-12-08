extends Control
class_name EterPixelEnemy

const ENEMY_ATLAS: Texture2D = preload("res://assets/sprites/enemy_atlas.svg")
const ATLAS_ENEMIES := {
	"Lobo do Crepúsculo": 0,
	"Cavaleiro Oco": 1,
	"Bruxa das Cinzas": 2,
	"Dragão de Wisteria": 3,
	"Sentinela das Cinzas": 4,
	"Aracnídea Carmesim": 5,
	"Colosso de Cristal": 6,
	"Guardião Abissal": 7
}

var enemy_name := "Lobo do Crepúsculo"
var _idle_frame := 0
var _animation_clock := 0.0
var _action_kind := ""
var _action_elapsed := 0.0
const ACTION_DURATION := 0.42

static func has_atlas_enemy(value: String) -> bool:
	return ATLAS_ENEMIES.has(value)

static func atlas_frame_region(value: String, frame: int = 0) -> Rect2:
	if not ATLAS_ENEMIES.has(value):
		return Rect2()
	var index: int = int(ATLAS_ENEMIES[value])
	return Rect2(index * 64 + posmod(frame, 2) * 32, 0, 32, 32)

func play_action(action: String) -> void:
	if action not in ["attack", "skill"]:
		return
	_action_kind = action
	_action_elapsed = 0.0
	queue_redraw()

func is_action_active() -> bool:
	return not _action_kind.is_empty()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	queue_redraw()

func _process(delta: float) -> void:
	if not _action_kind.is_empty():
		_action_elapsed += delta
		if _action_elapsed >= ACTION_DURATION:
			_action_kind = ""
			_action_elapsed = 0.0
		queue_redraw()
	if not ATLAS_ENEMIES.has(enemy_name):
		return
	_animation_clock += delta
	if _animation_clock >= 0.28:
		_animation_clock = fmod(_animation_clock, 0.28)
		_idle_frame = 1 - _idle_frame
		queue_redraw()

func set_enemy(value: String) -> void:
	enemy_name = value
	_idle_frame = 0
	_animation_clock = 0.0
	queue_redraw()

func _draw() -> void:
	var scale_factor := minf(size.x, size.y) / 32.0
	var offset := Vector2((size.x - 32.0 * scale_factor) * 0.5, (size.y - 32.0 * scale_factor) * 0.5)
	if ATLAS_ENEMIES.has(enemy_name):
		draw_texture_rect_region(ENEMY_ATLAS, Rect2(offset, Vector2(32.0 * scale_factor, 32.0 * scale_factor)), atlas_frame_region(enemy_name, _idle_frame))
		_draw_action_overlay()
		return
	draw_set_transform(offset, 0.0, Vector2(scale_factor, scale_factor))
	match enemy_name:
		"Leviatã Sombrio": _draw_shadow_leviathan()
		"Rainha das Geadas": _draw_frost_queen()
		"Arauto do Vazio": _draw_void_herald()
		"Orynth, Último dos Deuses": _draw_orynth()
		_: _draw_wolf()
	draw_set_transform(Vector2.ZERO)
	_draw_action_overlay()

func _draw_action_overlay() -> void:
	if _action_kind.is_empty():
		return
	var progress := clampf(_action_elapsed / ACTION_DURATION, 0.0, 1.0)
	var pulse := sin(progress * PI)
	var accent := Color("#f3c65e") if _action_kind == "attack" else Color("#bd83ff")
	accent.a = 0.35 + pulse * 0.65
	var center := size * 0.5
	var radius := minf(size.x, size.y) * (0.28 + pulse * 0.18)
	draw_line(center + Vector2(radius, -radius), center + Vector2(-radius, radius), accent, maxf(2.0, size.x / 30.0), false)
	draw_line(center + Vector2(radius * 0.75, -radius * 0.8), center + Vector2(radius * 0.2, -radius * 0.25), Color("#fff0bd", accent.a), maxf(1.0, size.x / 48.0), false)

func _p(x: int, y: int, w: int, h: int, color: Color) -> void:
	draw_rect(Rect2(x, y, w, h), color)

func _l(x1: int, y1: int, x2: int, y2: int, color: Color, width: float = 2.0) -> void:
	draw_line(Vector2(x1, y1), Vector2(x2, y2), color, width, false)

func _draw_wolf() -> void:
	var fur := Color("#6e638f")
	var light := Color("#a79ac8")
	var dark := Color("#40395f")
	var shadow := Color("#211d38")
	var eye := Color("#f7c86a")
	_p(8, 2, 6, 8, dark); _p(19, 2, 6, 8, dark)
	_p(10, 5, 5, 4, fur); _p(18, 5, 5, 4, fur)
	_p(8, 9, 16, 12, fur); _p(6, 14, 20, 8, fur)
	_p(10, 19, 12, 8, dark); _p(13, 24, 6, 4, light)
	_p(5, 18, 5, 5, dark); _p(22, 18, 5, 5, dark)
	_p(10, 11, 3, 3, eye); _p(19, 11, 3, 3, eye)
	_p(11, 12, 1, 2, shadow); _p(20, 12, 1, 2, shadow)
	_p(14, 16, 4, 3, light); _p(15, 17, 2, 2, shadow)
	_p(11, 27, 4, 3, shadow); _p(19, 27, 4, 3, shadow)

func _draw_hollow_knight() -> void:
	var steel := Color("#8390a8"); var light := Color("#c6d0df"); var dark := Color("#38445e")
	var gold := Color("#e5bd70"); var void_color := Color("#181a2b")
	_p(10, 3, 4, 6, dark); _p(18, 3, 4, 6, dark)
	_p(8, 8, 16, 11, steel); _p(11, 5, 10, 7, light)
	_p(12, 12, 3, 2, gold); _p(18, 12, 3, 2, gold); _p(14, 15, 4, 3, void_color)
	_p(9, 20, 14, 8, dark); _p(12, 21, 8, 5, steel); _p(14, 22, 4, 3, light)
	_p(7, 21, 4, 7, steel); _p(24, 4, 3, 24, gold); _p(23, 3, 5, 4, light)
	_p(12, 28, 4, 3, void_color); _p(19, 28, 4, 3, void_color)

func _draw_ash_witch() -> void:
	var robe := Color("#51405f"); var hood := Color("#9b617f"); var light := Color("#d28b9b")
	var skin := Color("#e6c0a4"); var ember := Color("#f6a34a"); var dark := Color("#211b32")
	_p(14, 1, 4, 5, ember); _p(12, 5, 8, 4, hood); _p(9, 9, 14, 10, hood)
	_p(11, 10, 10, 8, skin); _p(12, 13, 2, 2, ember); _p(18, 13, 2, 2, ember)
	_p(13, 17, 6, 2, dark); _p(8, 19, 16, 10, robe); _p(11, 23, 10, 5, light)
	_p(25, 5, 2, 24, dark); _p(24, 4, 4, 3, ember); _p(23, 10, 5, 3, light)
	_p(13, 29, 6, 2, dark)

func _draw_wisteria_dragon() -> void:
	var teal := Color("#477e7a"); var light := Color("#85c9aa"); var dark := Color("#254d58")
	var wing := Color("#8b6fa8"); var eye := Color("#f7d36b")
	_p(3, 8, 9, 12, wing); _p(2, 4, 7, 7, wing); _p(20, 8, 9, 12, wing); _p(24, 3, 6, 8, wing)
	_p(9, 10, 14, 12, teal); _p(13, 5, 8, 10, light)
	_p(12, 2, 3, 7, dark); _p(19, 2, 3, 7, dark)
	_p(11, 13, 3, 3, eye); _p(19, 13, 3, 3, eye); _p(14, 18, 5, 3, dark)
	_p(11, 22, 10, 6, dark); _p(14, 25, 5, 5, teal)
	_p(4, 19, 5, 5, dark); _p(24, 19, 5, 5, dark)

func _draw_ash_sentinel() -> void:
	var stone := Color("#71636b"); var light := Color("#b28b75"); var dark := Color("#3b3548")
	var fire := Color("#f28b42"); var hot := Color("#ffd06c")
	_p(12, 1, 8, 5, fire); _p(14, 0, 4, 4, hot); _p(9, 7, 14, 13, stone)
	_p(6, 11, 5, 11, dark); _p(21, 11, 5, 11, dark); _p(11, 10, 4, 4, hot); _p(18, 10, 4, 4, hot)
	_p(13, 16, 6, 3, dark); _p(8, 21, 16, 7, dark); _p(11, 22, 10, 4, light)
	_p(11, 28, 4, 3, fire); _p(18, 28, 4, 3, fire); _p(4, 8, 3, 5, fire); _p(25, 7, 3, 6, fire)

func _draw_crimson_spider() -> void:
	var shell := Color("#9b344f"); var light := Color("#e15c65"); var dark := Color("#4b243f")
	var eye := Color("#ffd16c")
	_l(11, 14, 2, 7, dark, 3); _l(8, 19, 1, 27, dark, 3); _l(13, 18, 8, 28, dark, 3)
	_l(20, 14, 30, 7, dark, 3); _l(23, 19, 31, 27, dark, 3); _l(19, 18, 25, 28, dark, 3)
	_p(10, 7, 12, 13, shell); _p(12, 4, 8, 7, light); _p(13, 10, 3, 3, eye); _p(18, 10, 3, 3, eye)
	_p(14, 15, 4, 3, dark); _p(12, 20, 8, 7, shell); _p(14, 25, 4, 4, light)

func _draw_crystal_colossus() -> void:
	var crystal := Color("#4e8fba"); var light := Color("#a5e5ef"); var dark := Color("#31527f")
	var glow := Color("#f4d77b")
	_p(14, 1, 4, 4, light); _p(11, 5, 10, 4, crystal); _p(8, 9, 16, 5, light)
	_p(5, 14, 22, 6, crystal); _p(8, 20, 16, 5, dark); _p(11, 25, 10, 5, crystal)
	_p(14, 29, 4, 3, light); _p(11, 12, 3, 3, glow); _p(18, 12, 3, 3, glow)
	_p(2, 17, 5, 5, dark); _p(25, 17, 5, 5, dark); _p(14, 15, 4, 5, dark)

func _draw_abyssal_guardian() -> void:
	var deep := Color("#315c75"); var light := Color("#62a9a6"); var dark := Color("#1c354f")
	var eye := Color("#f4d77b"); var tentacle := Color("#6e83a8")
	_p(10, 4, 12, 12, deep); _p(7, 9, 18, 9, light); _p(12, 11, 3, 3, eye); _p(18, 11, 3, 3, eye)
	_p(14, 15, 4, 3, dark); _p(9, 18, 14, 7, deep)
	_l(10, 21, 4, 29, tentacle, 3); _l(13, 23, 11, 31, tentacle, 3)
	_l(19, 23, 21, 31, tentacle, 3); _l(22, 21, 28, 29, tentacle, 3)
	_p(4, 28, 4, 3, light); _p(10, 29, 4, 3, light); _p(19, 29, 4, 3, light); _p(25, 28, 4, 3, light)

func _draw_frost_queen() -> void:
	var ice := Color("#76b6d2"); var light := Color("#c4f0f1"); var dark := Color("#426b9b")
	var hair := Color("#e8f4f2"); var eye := Color("#8cdded")
	_p(7, 7, 18, 7, hair); _p(10, 4, 12, 7, light)
	_p(9, 2, 3, 6, ice); _p(14, 0, 4, 8, eye); _p(20, 2, 3, 6, ice)
	_p(12, 10, 3, 2, dark); _p(18, 10, 3, 2, dark); _p(14, 14, 4, 2, dark)
	_p(8, 16, 16, 10, ice); _p(5, 22, 22, 7, dark); _p(11, 20, 10, 7, light)
	_p(13, 27, 6, 4, hair); _p(3, 17, 4, 6, eye); _p(25, 17, 4, 6, eye)

func _draw_shadow_leviathan() -> void:
	var sea := Color("#34516e"); var light := Color("#6e91ad"); var dark := Color("#1d2e4d")
	var fin := Color("#866aa6"); var eye := Color("#f3c66b")
	_p(4, 11, 8, 8, sea); _p(10, 8, 8, 9, light); _p(16, 13, 8, 8, sea); _p(21, 18, 7, 7, light)
	_p(2, 8, 5, 6, fin); _p(8, 5, 6, 5, fin); _p(15, 9, 5, 5, fin); _p(21, 13, 6, 5, fin)
	_p(25, 18, 5, 5, dark); _p(27, 19, 2, 2, eye); _p(8, 16, 5, 5, dark)
	_p(12, 21, 8, 4, dark); _p(17, 24, 7, 4, sea); _p(23, 27, 5, 3, dark)

func _draw_void_herald() -> void:
	var void_color := Color("#44336f"); var light := Color("#8a6dc2"); var dark := Color("#211b45")
	var glow := Color("#e3a9ff"); var eye := Color("#f8d87c")
	_p(2, 7, 8, 12, light); _p(0, 3, 8, 8, void_color); _p(22, 7, 8, 12, light); _p(24, 3, 8, 8, void_color)
	_p(10, 5, 12, 17, void_color); _p(12, 8, 8, 10, light); _p(13, 10, 6, 6, dark)
	_p(14, 11, 4, 4, eye); _p(15, 12, 2, 2, dark)
	_p(11, 22, 10, 7, void_color); _p(14, 27, 4, 4, glow); _p(7, 19, 5, 4, glow); _p(20, 19, 5, 4, glow)

func _draw_orynth() -> void:
	var robe := Color("#3a2c66"); var light := Color("#876bb9"); var gold := Color("#e8c77a")
	var star := Color("#a8e7ef"); var shadow := Color("#201936")
	_p(8, 8, 16, 16, robe); _p(11, 5, 10, 10, light); _p(13, 8, 2, 2, star); _p(18, 8, 2, 2, star)
	_p(14, 13, 4, 2, shadow); _p(10, 2, 3, 6, gold); _p(14, 0, 4, 8, gold); _p(19, 2, 3, 6, gold)
	_p(4, 18, 7, 10, light); _p(21, 18, 7, 10, light); _p(12, 22, 8, 9, shadow)
	_p(14, 25, 4, 5, star); _p(2, 7, 3, 3, star); _p(27, 5, 3, 3, star); _p(25, 13, 4, 2, gold)
	# Final boss ornamentation: divine halo, layered mantle and chest sigil.
	_p(8, 1, 3, 2, star); _p(21, 1, 3, 2, star)
	_p(5, 4, 3, 2, gold); _p(24, 4, 3, 2, gold)
	_p(4, 10, 4, 8, robe); _p(24, 10, 4, 8, robe)
	_p(2, 17, 8, 5, gold); _p(22, 17, 8, 5, gold)
	_p(5, 20, 5, 5, light); _p(22, 20, 5, 5, light)
	_p(12, 17, 8, 7, gold); _p(13, 18, 6, 5, star)
	_p(14, 19, 4, 3, shadow)
	_p(0, 12, 3, 2, star); _p(29, 11, 3, 2, star)
	_p(6, 27, 5, 3, gold); _p(21, 27, 5, 3, gold)
	_p(13, 30, 6, 2, star)
