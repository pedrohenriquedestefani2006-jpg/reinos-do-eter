extends RefCounted
class_name EterGameState

const SAVE_PATH := "user://reinos_do_eter_save.json"
const BACKUP_PATH := "user://reinos_do_eter_save_backup.json"
const CORRUPT_PATH := "user://reinos_do_eter_save_corrupt.json"
const SAVE_VERSION := 1

var data: Dictionary = {}

func _init() -> void:
	data = fresh_state()

static func fresh_state() -> Dictionary:
	return {
		"schema_version": SAVE_VERSION,
		"gems": 500,
		"gold": 500,
		"tickets": 5,
		"essence": 0,
		"pet_essence": 0,
		"level": 1,
		"xp": 0,
		"wave": 0,
		"clears": 0,
		"team": ["golem", "crimson", "jade"],
		"active_pet": "wisp"
	}

func load_game(path: String = SAVE_PATH, backup_path: String = BACKUP_PATH, corrupt_path: String = CORRUPT_PATH) -> Dictionary:
	if FileAccess.file_exists(path):
		var raw := FileAccess.get_file_as_string(path)
		var parsed: Variant = _parse_json(raw)
		if parsed is Dictionary:
			data = _normalize(parsed)
			return data
		_preserve_corrupt(raw, corrupt_path)

	var recovered := _read_valid(backup_path)
	if not recovered.is_empty():
		data = recovered
		_write_json(path, data)
		return data

	data = fresh_state()
	return data

func save_game(path: String = SAVE_PATH, backup_path: String = BACKUP_PATH) -> bool:
	var previous := _read_valid(path)
	if not previous.is_empty():
		if not _write_json(backup_path, previous):
			return false
	return _write_json(path, _normalize(data))

func _read_valid(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = _parse_json(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		return {}
	return _normalize(parsed)

func _parse_json(raw: String) -> Variant:
	var parser := JSON.new()
	if parser.parse(raw) != OK:
		return null
	return parser.data

func _preserve_corrupt(raw: String, corrupt_path: String) -> void:
	if raw.is_empty() or FileAccess.file_exists(corrupt_path):
		return
	_write_text(corrupt_path, raw)

func _write_json(path: String, value: Dictionary) -> bool:
	return _write_text(path, JSON.stringify(value))

func _write_text(path: String, content: String) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("Não foi possível gravar o save: " + path)
		return false
	file.store_string(content)
	file.close()
	return true

func _normalize(raw: Dictionary) -> Dictionary:
	var result := fresh_state()
	for key in ["gems", "gold", "tickets", "essence", "pet_essence", "xp", "clears", "wave"]:
		result[key] = maxi(0, int(raw.get(key, result[key])))
	for key in ["level"]:
		result[key] = maxi(1, int(raw.get(key, result[key])))
	result["schema_version"] = SAVE_VERSION
	var valid_heroes := ["golem", "crimson", "jade"]
	var team: Array = []
	for hero_id in raw.get("team", result["team"]):
		if hero_id in valid_heroes and not team.has(hero_id) and team.size() < 4:
			team.append(hero_id)
	if team.is_empty():
		team = ["golem", "crimson", "jade"]
	result["team"] = team
	var pet_id := str(raw.get("active_pet", "wisp"))
	result["active_pet"] = pet_id if pet_id in ["wisp", "moss", "fox", "owl", "drake", "celestial", "voidling"] else "wisp"
	return result
