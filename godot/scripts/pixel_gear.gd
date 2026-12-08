extends Control
class_name EterPixelGear

var item_id := "iron-sword"
var slot := "weapon"
var rarity := "Comum"

const RARITY_COLORS := {
	"Comum": "#aab4c5",
	"Incomum": "#79c58d",
	"Raro": "#66bce7",
	"Épico": "#b68be8",
	"Lendário": "#f1c46d",
	"Mítico": "#ed8ec8",
	"Secreto": "#f2f0ff"
}

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	queue_redraw()

func set_item(value: String, item_slot: String, item_rarity: String) -> void:
	item_id = value
	slot = item_slot
	rarity = item_rarity
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()

func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	var scale_factor := minf(size.x / 40.0, size.y / 40.0)
	var offset := Vector2((size.x - 40.0 * scale_factor) * 0.5, (size.y - 40.0 * scale_factor) * 0.5)
	draw_set_transform(offset, 0.0, Vector2(scale_factor, scale_factor))
	var accent := Color(RARITY_COLORS.get(rarity, "#aab4c5"))
	draw_rect(Rect2(2, 2, 36, 36), Color("#201a39"))
	draw_rect(Rect2(4, 4, 32, 32), Color(0.3, 0.22, 0.47, 0.3))
	draw_rect(Rect2(4, 4, 32, 2), accent)
	draw_rect(Rect2(4, 34, 32, 2), accent)
	if slot == "weapon":
		_draw_weapon(accent)
	elif slot == "armor":
		_draw_armor(accent)
	else:
		_draw_relic(accent)
	draw_rect(Rect2(18, 4, 4, 2), Color("#fff0bb"))
	draw_set_transform(Vector2.ZERO)

func _draw_weapon(accent: Color) -> void:
	var blade := Color("#e8edf5")
	var variant := absi(item_id.hash()) % 3
	if variant == 0:
		draw_colored_polygon(PackedVector2Array([Vector2(18, 4), Vector2(23, 7), Vector2(19, 27), Vector2(16, 31), Vector2(15, 25)]), blade)
		draw_rect(Rect2(12, 27, 15, 3), Color("#c18b55"))
		draw_rect(Rect2(17, 30, 5, 7), Color("#72445a"))
	elif variant == 1:
		draw_colored_polygon(PackedVector2Array([Vector2(18, 3), Vector2(26, 10), Vector2(20, 25), Vector2(16, 29), Vector2(16, 22)]), accent)
		draw_colored_polygon(PackedVector2Array([Vector2(18, 5), Vector2(22, 10), Vector2(18, 23)]), Color("#fff0c2"))
		draw_rect(Rect2(12, 26, 16, 3), Color("#d89a53"))
		draw_rect(Rect2(18, 29, 4, 7), Color("#58354c"))
	else:
		draw_colored_polygon(PackedVector2Array([Vector2(18, 4), Vector2(22, 7), Vector2(26, 23), Vector2(21, 29), Vector2(17, 23)]), blade)
		draw_rect(Rect2(10, 25, 19, 3), accent)
		draw_rect(Rect2(17, 29, 5, 7), Color("#6c4663"))
	draw_rect(Rect2(15, 12, 7, 2), accent)

func _draw_armor(accent: Color) -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(20, 4), Vector2(33, 10), Vector2(31, 26), Vector2(20, 36), Vector2(9, 26), Vector2(7, 10)]), Color("#39445f"))
	draw_colored_polygon(PackedVector2Array([Vector2(20, 7), Vector2(29, 12), Vector2(27, 24), Vector2(20, 31), Vector2(13, 24), Vector2(11, 12)]), accent)
	draw_colored_polygon(PackedVector2Array([Vector2(20, 9), Vector2(25, 13), Vector2(23, 23), Vector2(20, 27)]), Color("#f0e8d5"))
	draw_rect(Rect2(18, 14, 4, 11), Color("#29304b"))
	draw_rect(Rect2(13, 26, 14, 2), Color("#f2cf78"))

func _draw_relic(accent: Color) -> void:
	var variant := absi(item_id.hash()) % 3
	if variant == 0:
		draw_colored_polygon(PackedVector2Array([Vector2(20, 4), Vector2(31, 16), Vector2(20, 35), Vector2(9, 16)]), accent)
		draw_colored_polygon(PackedVector2Array([Vector2(20, 8), Vector2(25, 16), Vector2(20, 29)]), Color("#f5f2ff"))
		draw_rect(Rect2(17, 15, 6, 3), Color("#30234d"))
	elif variant == 1:
		draw_arc(Vector2(20, 20), 12, 0.0, TAU, 24, accent, 4.0)
		draw_colored_polygon(PackedVector2Array([Vector2(20, 8), Vector2(27, 20), Vector2(20, 32), Vector2(13, 20)]), Color("#d8c5f4"))
		draw_rect(Rect2(18, 17, 5, 5), accent)
	else:
		draw_rect(Rect2(11, 11, 18, 18), accent)
		draw_colored_polygon(PackedVector2Array([Vector2(20, 6), Vector2(27, 20), Vector2(20, 34), Vector2(13, 20)]), Color("#e9e5ff"))
		draw_rect(Rect2(18, 15, 4, 9), Color("#47325f"))
	draw_rect(Rect2(18, 3, 4, 3), Color("#fff0bb"))
