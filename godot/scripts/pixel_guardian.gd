extends Control
class_name EterPixelGuardian

# Original deterministic hero portrait generator.
# Stable ID traits keep a recognizable identity for every catalog entry.
var guardian_id := "golem"
var guardian_role := "Defesa"

static func archetype_for(value: String) -> int:
	return absi(value.hash()) % 8

const PALETTES := [
	["#cf785f", "#7e394b", "#f0b17c", "#f4d27c"],
	["#75a7d8", "#344e87", "#b8e4f4", "#e8d58e"],
	["#9b7bd1", "#4b347a", "#d8b6f5", "#f2d06d"],
	["#6cb89a", "#2d695f", "#b2e5b5", "#f4d27c"],
	["#d4aa62", "#78502f", "#f4d99a", "#fff0a0"],
	["#d17a9c", "#783b68", "#f5bfd3", "#f4d27c"],
	["#8fabb0", "#394f68", "#d5e8dc", "#e8bd62"],
	["#bb765b", "#58374b", "#f1c08a", "#c6e7ff"]
]

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()

func set_guardian(value: String, role: String) -> void:
	guardian_id = value
	guardian_role = role
	queue_redraw()

func _draw_poly(points: Array, color: Color) -> void:
	var vertices := PackedVector2Array()
	for point in points:
		vertices.append(Vector2(point[0], point[1]))
	draw_colored_polygon(vertices, color)

func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	var sx := size.x / 48.0
	var sy := size.y / 56.0
	var scale_factor := minf(sx, sy)
	var offset := Vector2((size.x - 48.0 * scale_factor) * 0.5, (size.y - 56.0 * scale_factor) * 0.5)
	draw_set_transform(offset, 0.0, Vector2(scale_factor, scale_factor))

	var seed := absi(guardian_id.hash())
	var archetype := archetype_for(guardian_id)
	var palette: Array = PALETTES[seed % PALETTES.size()]
	var armor := Color(palette[0])
	var deep := Color(palette[1])
	var light := Color(palette[2])
	var gold := Color(palette[3])
	var outline := Color("#19152c")
	var skin := Color("#e8c3a2")
	var eye := Color("#34213a")
	var helm_style := seed % 5
	var mantle_style := (seed / 5) % 4
	var weapon_style := (seed / 3) % 4
	var crest_style := (seed / 7) % 4
	var is_mystic := guardian_role.to_lower().contains("suporte") or guardian_role.to_lower().contains("mago")

	# Grounding shadow and cape silhouette.
	draw_rect(Rect2(9, 51, 30, 3), outline)
	match mantle_style:
		0:
			draw_colored_polygon(PackedVector2Array([Vector2(13, 27), Vector2(35, 27), Vector2(40, 49), Vector2(8, 49)]), deep)
			draw_rect(Rect2(12, 34, 24, 12), armor)
		1:
			draw_colored_polygon(PackedVector2Array([Vector2(14, 27), Vector2(34, 27), Vector2(44, 48), Vector2(24, 43), Vector2(4, 48)]), deep)
			draw_rect(Rect2(14, 33, 20, 12), armor)
		2:
			draw_rect(Rect2(7, 31, 34, 16), deep)
			draw_rect(Rect2(12, 34, 24, 10), armor)
			draw_rect(Rect2(4, 39, 7, 7), light)
			draw_rect(Rect2(37, 39, 7, 7), light)
		_:
			draw_colored_polygon(PackedVector2Array([Vector2(12, 26), Vector2(36, 26), Vector2(39, 51), Vector2(9, 51)]), armor)
			draw_rect(Rect2(18, 31, 12, 16), deep)
	# Shoulder plates, each with a different offset silhouette.
	draw_rect(Rect2(7, 26, 10, 10), deep)
	draw_rect(Rect2(8, 27, 8, 7), light if seed % 2 == 0 else armor)
	draw_rect(Rect2(31, 26, 10, 10), deep)
	draw_rect(Rect2(33, 27, 7, 7), armor)
	draw_rect(Rect2(11, 45, 10, 7), outline)
	draw_rect(Rect2(27, 45, 10, 7), outline)
	draw_rect(Rect2(12, 46, 7, 3), gold)
	draw_rect(Rect2(29, 46, 7, 3), gold)

	# Weapon silhouette is selected by identity, not a generic class emoji.
	match weapon_style:
		0: # long sword
			draw_rect(Rect2(39, 12, 3, 27), outline)
			draw_colored_polygon(PackedVector2Array([Vector2(39, 13), Vector2(42, 5), Vector2(45, 13), Vector2(42, 30)]), light)
			draw_rect(Rect2(36, 29, 12, 3), gold)
			draw_rect(Rect2(40, 32, 4, 8), deep)
		1: # staff and crystal
			draw_rect(Rect2(40, 13, 3, 33), deep)
			draw_rect(Rect2(38, 7, 7, 7), gold)
			draw_rect(Rect2(40, 4, 3, 3), light)
			draw_rect(Rect2(36, 16, 11, 2), light)
		2: # twin blades
			draw_rect(Rect2(4, 16, 3, 22), outline)
			draw_colored_polygon(PackedVector2Array([Vector2(3, 17), Vector2(7, 6), Vector2(9, 17)]), light)
			draw_rect(Rect2(2, 36, 7, 3), gold)
			draw_rect(Rect2(39, 19, 3, 19), outline)
			draw_colored_polygon(PackedVector2Array([Vector2(38, 20), Vector2(42, 10), Vector2(44, 20)]), light)
		3: # polearm
			draw_rect(Rect2(41, 8, 2, 39), outline)
			draw_colored_polygon(PackedVector2Array([Vector2(38, 12), Vector2(42, 3), Vector2(46, 12), Vector2(42, 17)]), light)
			draw_rect(Rect2(37, 17, 10, 2), gold)

	# Face and hair/helmet.
	draw_rect(Rect2(14, 8, 20, 20), outline)
	draw_rect(Rect2(16, 11, 16, 15), skin)
	draw_rect(Rect2(13, 7, 22, 7), deep)
	match helm_style:
		0:
			draw_rect(Rect2(15, 5, 18, 6), armor)
			draw_rect(Rect2(18, 2, 12, 4), gold)
		1:
			draw_colored_polygon(PackedVector2Array([Vector2(14, 12), Vector2(17, 2), Vector2(22, 8), Vector2(27, 1), Vector2(34, 12)]), armor)
			draw_rect(Rect2(19, 5, 11, 3), light)
		2:
			draw_rect(Rect2(12, 9, 24, 7), deep)
			draw_rect(Rect2(14, 11, 20, 3), gold)
			draw_rect(Rect2(11, 14, 5, 9), armor)
		3:
			draw_rect(Rect2(15, 3, 18, 8), armor)
			draw_rect(Rect2(10, 7, 6, 13), deep)
			draw_rect(Rect2(32, 7, 6, 13), deep)
		4:
			draw_rect(Rect2(13, 5, 22, 6), light)
			draw_rect(Rect2(17, 1, 4, 7), armor)
			draw_rect(Rect2(28, 1, 4, 7), armor)

	# Expression, eye glow and face markings.
	draw_rect(Rect2(19, 17, 3, 3), eye)
	draw_rect(Rect2(27, 17, 3, 3), eye)
	if seed % 3 == 0:
		draw_rect(Rect2(18, 16, 5, 2), gold)
		draw_rect(Rect2(26, 16, 5, 2), gold)
	draw_rect(Rect2(22, 22, 5, 2), deep)
	if seed % 4 == 0:
		draw_rect(Rect2(16, 20, 2, 5), gold)
	# Crest, horns, halo or crown.
	match crest_style:
		0:
			draw_rect(Rect2(21, 0, 7, 3), gold)
			draw_rect(Rect2(23, 2, 3, 5), light)
		1:
			draw_colored_polygon(PackedVector2Array([Vector2(16, 9), Vector2(11, 0), Vector2(20, 6)]), gold)
			draw_colored_polygon(PackedVector2Array([Vector2(30, 6), Vector2(38, 0), Vector2(33, 10)]), gold)
		2:
			draw_rect(Rect2(17, 0, 14, 2), light)
			draw_rect(Rect2(19, 2, 10, 2), gold)
		3:
			draw_rect(Rect2(20, 0, 8, 2), gold)
			draw_rect(Rect2(17, 3, 14, 2), armor)
	# Chest emblem and class-specific ornament.
	draw_rect(Rect2(21, 31, 7, 7), deep)
	draw_rect(Rect2(23, 32, 3, 4), gold)
	if is_mystic:
		draw_rect(Rect2(19, 39, 11, 2), light)
		draw_rect(Rect2(23, 36, 3, 9), gold)
	else:
		draw_rect(Rect2(15, 38, 18, 2), gold)
		draw_rect(Rect2(21, 40, 6, 3), light)
	# Eight creature/armor archetypes add recognizable silhouettes beyond palette swaps.
	match archetype:
		0: # Sylvan elf — long ears, leaf mantle and emerald brooch.
			_draw_poly([[15, 15], [5, 10], [12, 21]], gold)
			_draw_poly([[33, 15], [43, 10], [36, 21]], gold)
			draw_rect(Rect2(11, 31, 5, 9), Color("#477d68"))
			draw_rect(Rect2(32, 31, 5, 9), Color("#477d68"))
			draw_rect(Rect2(23, 29, 3, 3), Color("#b9e58b"))
		1: # Infernal — curved horns and ember cracks.
			_draw_poly([[16, 9], [9, 1], [11, 13]], Color("#a94a45"))
			_draw_poly([[32, 9], [39, 1], [37, 13]], Color("#a94a45"))
			draw_rect(Rect2(12, 36, 3, 7), Color("#f07a48"))
			draw_rect(Rect2(33, 36, 3, 7), Color("#f07a48"))
			draw_rect(Rect2(23, 34, 3, 6), Color("#ffbd62"))
	2: # Aether wing — broad feathered pauldrons.
			_draw_poly([[13, 30], [2, 22], [5, 34], [12, 40], [19, 36]], light)
			_draw_poly([[35, 30], [46, 22], [43, 34], [36, 40], [29, 36]], light)
			draw_rect(Rect2(5, 29, 7, 2), gold)
			draw_rect(Rect2(36, 29, 7, 2), gold)
	3: # Beastkin — pointed ears, fur collar and claw guards.
			_draw_poly([[16, 12], [8, 0], [10, 17]], armor)
			_draw_poly([[32, 12], [40, 0], [38, 17]], armor)
			draw_rect(Rect2(8, 31, 8, 5), light)
			draw_rect(Rect2(32, 31, 8, 5), light)
			draw_rect(Rect2(7, 37, 3, 5), gold)
			draw_rect(Rect2(38, 37, 3, 5), gold)
	4: # Astral oracle — halo, star mantle and luminous shoulder gems.
			draw_rect(Rect2(17, 0, 14, 2), gold)
			draw_rect(Rect2(14, 2, 2, 3), light)
			draw_rect(Rect2(32, 2, 2, 3), light)
			draw_rect(Rect2(8, 29, 4, 4), Color("#9bd8e5"))
			draw_rect(Rect2(36, 29, 4, 4), Color("#9bd8e5"))
			draw_rect(Rect2(23, 35, 3, 3), Color("#fff0b1"))
	5: # Stone guardian — heavy pauldrons and carved runes.
			draw_rect(Rect2(3, 27, 12, 11), Color("#59667b"))
			draw_rect(Rect2(33, 27, 12, 11), Color("#59667b"))
			draw_rect(Rect2(5, 29, 8, 2), light)
			draw_rect(Rect2(35, 29, 8, 2), light)
			draw_rect(Rect2(8, 34, 2, 3), gold)
			draw_rect(Rect2(38, 34, 2, 3), gold)
	6: # Dragon-blood — scales, dorsal spikes and plated gauntlets.
			for spike_x in [13, 19, 25, 31]:
				_draw_poly([[spike_x, 30], [spike_x + 3, 23], [spike_x + 6, 31]], gold)
			draw_rect(Rect2(5, 36, 8, 5), armor)
			draw_rect(Rect2(35, 36, 8, 5), armor)
			draw_rect(Rect2(7, 37, 4, 2), light)
			draw_rect(Rect2(37, 37, 4, 2), light)
	7: # Veil warden — hood shadow, spectral scarf and floating rune.
			draw_rect(Rect2(11, 7, 26, 4), deep)
			draw_rect(Rect2(9, 12, 4, 16), deep)
			draw_rect(Rect2(35, 12, 4, 16), deep)
			draw_rect(Rect2(17, 41, 14, 3), Color("#8c6fc4"))
			draw_rect(Rect2(22, 45, 4, 4), Color("#9fe5ee"))
	# Fine pixel highlights: armor seams, belt studs and floating identity sparkles.
	for x in [14, 19, 29, 34]:
		draw_rect(Rect2(x, 35, 2, 2), gold)
	draw_rect(Rect2(8, 47, 3, 2), light)
	draw_rect(Rect2(37, 47, 3, 2), light)
	draw_rect(Rect2(4, 5, 2, 2), gold if archetype % 2 == 0 else light)
	draw_rect(Rect2(42, 7, 2, 2), light if archetype % 2 == 0 else gold)
	draw_set_transform(Vector2.ZERO)
