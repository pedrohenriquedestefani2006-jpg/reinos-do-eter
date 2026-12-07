extends Control
class_name EterPixelBoss

const PALETTE := {
	"D": Color("#17152c"),
	"R": Color("#a9343e"),
	"O": Color("#e76a3c"),
	"Y": Color("#f3c65e"),
	"W": Color("#fff0bd"),
	"P": Color("#7845b5"),
	"V": Color("#b36be0"),
	"B": Color("#315d9d"),
	"C": Color("#67cbd3"),
	"G": Color("#5ca477"),
	"S": Color("#9ca9c8")
}

var boss_id := "elder-dragon"
var pixels: Array[String] = []

const DRAGON: Array[String] = [
	"....D......D....",
	"...DYD....DYD...",
	"..DYYRDRDRDYYD..",
	".DYYRRRRRRRRYYD.",
	".DRRRDORORORRRD.",
	"..DRRRRRRRRRRD..",
	"..DORRRRRRRRRD..",
	".DDORRDRRRDRRDD.",
	"D..DRRRRRRRRD..D",
	"D..DORRRRRROD..D",
	".D.DRRDYYDRRD.D.",
	"..DDRRYWWYRRDD..",
	"...DRRRRRRRRD...",
	"...DORRRRRROD...",
	"..D..D....D..D..",
	".D............D."
]
const MATRIARCH: Array[String] = [
	"....D......D....",
	"...DPP....PPD...",
	"..DPPPD..DPPPD..",
	".DPPPPPPPPPPPPD.",
	".DPPDPPPPPPDPPD.",
	"..DPPPPPPPPPPD..",
	"..DPPDPPPPDPPD..",
	".DDPPPPPPPPPPDD.",
	"D..DPPPPPPPPD..D",
	"D..DPPDPPDPPD..D",
	".D.DPPPPPPPPD.D.",
	"..DDPPDYYDPPDD..",
	"...DPPPPPPPPD...",
	"..D.DPP..PPD.D..",
	".D..D......D..D.",
	"D..............D"
]
const ORYNTH: Array[String] = [
	".......Y........",
	"......DYD.......",
	"...D..Y..D......",
	"..DYYD..DYYD....",
	".DYYYYDDYYYYD...",
	".DYYVYYYYVYYD...",
	"..DYYDDDDYYD....",
	"...DPPPPPPD.....",
	"..DPPDYYDPPD....",
	".DPPPPWWPPPPD...",
	".DPPPPPPPPPPD...",
	"..DPPDPPDPPD....",
	"...DPPPPPPD.....",
	"..D..DPPD..D....",
	".D....DD....D...",
	"......DD........"
]

func set_boss(id: String) -> void:
	boss_id = id
	match boss_id:
		"void-matriarch": pixels = MATRIARCH
		"orynth": pixels = ORYNTH
		_: pixels = DRAGON
	queue_redraw()

func _ready() -> void:
	set_boss(boss_id)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()

func _draw() -> void:
	if pixels.is_empty():
		set_boss(boss_id)
	var cell := minf(size.x, size.y) / 16.0
	var origin := Vector2((size.x - cell * 16.0) * 0.5, (size.y - cell * 16.0) * 0.5)
	draw_rect(Rect2(origin + Vector2(0, cell * 14.5), Vector2(cell * 16.0, cell * 1.5)), Color(0.02, 0.01, 0.04, 0.45))
	for y in range(pixels.size()):
		var row: String = pixels[y]
		for x in range(mini(row.length(), 16)):
			var key: String = row.substr(x, 1)
			if key == ".":
				continue
			var color: Color = PALETTE.get(key, Color.WHITE)
			draw_rect(Rect2(origin + Vector2(x * cell, y * cell), Vector2(cell, cell)), color)
