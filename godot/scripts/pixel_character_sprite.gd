extends TextureRect
class_name EterPixelCharacterSprite

const ATLAS: Texture2D = preload("res://assets/sprites/character_atlas.svg")
const SPRITES := {
	"aether-knight": 0,
	"wisteria-mage": 1,
	"ember-ranger": 2,
	"frost-paladin": 3,
	"void-assassin": 4,
	"sun-priest": 5,
	"twilight-wolf": 6,
	"hollow-knight": 7,
	"ash-witch": 8,
	"crystal-golem": 9,
	"crimson-spider": 10,
	"void-herald": 11,
	# Existing roster aliases keep every current hero portrait compatible.
	"golem": 0,\n\t"crimson": 2,\n\t"jade": 3,\n\t"aqua": 1,\n\t"lion": 2,\n\t"eclipse": 0,\n\t"seraph": 5,\n\t"druid": 1,\n\t"storm": 1,\n\t"ninja": 4,\n\t"skeleton": 7,\n\t"phoenix": 5,
	"raven": 4,
	"titan": 3,
	"blaze": 2,
	"lyra": 5,
	"ghost": 4,
	"echo": 1
}

static func has_character(character_id: String) -> bool:
	return SPRITES.has(character_id.to_lower())

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

func set_character(character_id: String) -> void:
	var index: int = int(SPRITES.get(character_id.to_lower().replace(" ", "-"), 0))
	var atlas_texture := AtlasTexture.new()
	atlas_texture.atlas = ATLAS
	atlas_texture.region = Rect2((index % 4) * 64, floori(index / 4.0) * 64, 64, 64)
	texture = atlas_texture
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
