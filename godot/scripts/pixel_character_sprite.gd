extends TextureRect
class_name EterPixelCharacterSprite

const ATLAS: Texture2D = preload("res://assets/sprites/hero_atlas_combat_animations.svg")
const TOWER_CATALOG = preload("res://scripts/tower_catalog.gd")
const ATLAS_COLUMNS := 10
const CELL_SIZE := 64
const FRAMES_PER_HERO := 6
const ACTION_FRAME_INTERVAL := 0.12
const ACTION_DURATION := 0.34
const FRAME_INTERVAL := 0.55

var hero_index := -1
var idle_clock := 0.0
var idle_frame := 0
var active_action := ""
var action_elapsed := 0.0
var action_frame := 0
var action_base_frame := 2
var atlas_texture: AtlasTexture

static func hero_ids() -> Array:
	var ids: Array = TOWER_CATALOG.hero_ids()
	ids.sort()
	return ids

static func sprite_index(character_id: String) -> int:
	return hero_ids().find(character_id.to_lower())

static func has_character(character_id: String) -> bool:
	return sprite_index(character_id) >= 0

static func frame_region(character_id: String, frame: int = 0) -> Rect2:
	return frame_region_for_index(sprite_index(character_id), frame)

static func frame_region_for_index(index: int, frame: int = 0) -> Rect2:
	if index < 0:
		return Rect2()
	var safe_frame := clampi(frame, 0, FRAMES_PER_HERO - 1)
	var column := index % ATLAS_COLUMNS
	var hero_row := floori(float(index) / ATLAS_COLUMNS)
	var row := hero_row * FRAMES_PER_HERO + safe_frame
	return Rect2(column * CELL_SIZE, row * CELL_SIZE, CELL_SIZE, CELL_SIZE)

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	set_process(true)

func set_character(character_id: String) -> void:
	hero_index = sprite_index(character_id)
	idle_clock = 0.0
	idle_frame = 0
	active_action = ""
	action_elapsed = 0.0
	action_frame = 0
	if hero_index < 0:
		texture = null
		return
	atlas_texture = AtlasTexture.new()
	atlas_texture.atlas = ATLAS
	texture = atlas_texture
	_update_frame()

func play_action(action: String) -> void:
	if hero_index < 0 or atlas_texture == null:
		return
	if action == "attack":
		action_base_frame = 2
	elif action == "skill":
		action_base_frame = 4
	else:
		return
	active_action = action
	action_elapsed = 0.0
	action_frame = 0
	_update_frame()

func _process(delta: float) -> void:
	if hero_index < 0 or atlas_texture == null:
		return
	if not active_action.is_empty():
		action_elapsed += delta
		if action_elapsed >= ACTION_DURATION:
			active_action = ""
			action_elapsed = 0.0
			idle_clock = 0.0
			idle_frame = 0
			_update_frame()
			return
		var next_action_frame := int(floor(action_elapsed / ACTION_FRAME_INTERVAL)) % 2
		if next_action_frame != action_frame:
			action_frame = next_action_frame
			_update_frame()
		return
	idle_clock += delta
	if idle_clock >= FRAME_INTERVAL:
		idle_clock = fmod(idle_clock, FRAME_INTERVAL)
		idle_frame = 1 - idle_frame
		_update_frame()

func _update_frame() -> void:
	if atlas_texture == null or hero_index < 0:
		return
	var frame := action_base_frame + action_frame if not active_action.is_empty() else idle_frame
	atlas_texture.region = frame_region_for_index(hero_index, frame)
