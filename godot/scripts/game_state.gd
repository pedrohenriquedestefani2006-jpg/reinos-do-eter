extends RefCounted
class_name EterGameState

const SAVE_PATH := "user://reinos_do_eter_save.json"
const BACKUP_PATH := "user://reinos_do_eter_save_backup.json"
const CORRUPT_PATH := "user://reinos_do_eter_save_corrupt.json"
const SAVE_VERSION := 8
const EquipmentCatalog = preload("res://scripts/equipment_catalog.gd")
const INITIAL_TEAM := ["golem", "crimson", "jade"]
const INITIAL_PETS := ["wisp"]

var data: Dictionary = {}

func _init() -> void:
	data = fresh_state()

static func fresh_state() -> Dictionary:
	return {
		"schema_version": SAVE_VERSION,
		"gems": 500,
		"gold": 500,
		"tickets": 5,
		"pity": 0,
		"web_import_snapshot_json": "",
		"web_import_source_schema": 0,
		"equipment": [],
		"equipped": {},
		"inventory": [],
		"essence": 0,
		"pet_essence": 0,
		"level": 1,
		"xp": 0,
		"wave": 0,
		"stage": 1,
		"dungeon": {"day": "", "entries": 0, "floor": 1},
		"clears": 0,
		"boss_wins": 0,
		"boss_clears": [],
		"team": INITIAL_TEAM.duplicate(),
		"owned": [
			{"id": "golem", "level": 1, "stars": 0, "ascension": 0},
			{"id": "crimson", "level": 1, "stars": 0, "ascension": 0},
			{"id": "jade", "level": 1, "stars": 0, "ascension": 0}
		],
		"pets": INITIAL_PETS.duplicate(),
		"active_pet": "wisp",
		"pet_progress": {"wisp": {"level": 1, "stars": 0}}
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
	if not previous.is_empty() and not _write_json(backup_path, previous):
		return false
	data = _normalize(data)
	return _write_json(path, data)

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
	var error := file.get_error()
	file.close()
	if error != OK:
		push_error("Falha ao concluir gravação do save: " + path)
		return false
	return true

func _normalize(raw: Dictionary) -> Dictionary:
	var result := fresh_state()
	for key in ["gems", "gold", "tickets", "pity", "essence", "pet_essence", "xp", "clears", "wave", "boss_wins"]:
		result[key] = clampi(int(raw.get(key, result[key])), 0, 49) if key == "pity" else maxi(0, int(raw.get(key, result[key])))
	result["level"] = maxi(1, int(raw.get("level", result["level"])))
	result["stage"] = clampi(int(raw.get("stage", result["stage"])), 1, 13)
	var raw_dungeon: Variant = raw.get("dungeon", {})
	var dungeon: Dictionary = raw_dungeon if raw_dungeon is Dictionary else {}
	result["dungeon"] = {
		"day": str(dungeon.get("day", "")),
		"entries": clampi(int(dungeon.get("entries", 0)), 0, 3),
		"floor": clampi(int(dungeon.get("floor", 1)), 1, 6)
	}
	var raw_boss_clears: Variant = raw.get("boss_clears", [])
	var boss_clears: Array = []
	if raw_boss_clears is Array:
		for boss_id in raw_boss_clears:
			if ["elder-dragon", "void-matriarch", "orynth"].has(str(boss_id)) and not boss_clears.has(str(boss_id)):
				boss_clears.append(str(boss_id))
	result["boss_clears"] = boss_clears
	result["schema_version"] = SAVE_VERSION
	result["web_import_snapshot_json"] = str(raw.get("web_import_snapshot_json", ""))
	result["web_import_source_schema"] = clampi(int(raw.get("web_import_source_schema", 0)), 0, 9)
	var valid_equipment := EquipmentCatalog.ITEMS
	var raw_equipment: Variant = raw.get("equipment", [])
	var equipment: Array = []
	var used_uids: Dictionary = {}
	var used_item_ids: Dictionary = {}
	if raw_equipment is Array:
		for entry in raw_equipment:
			if not entry is Dictionary:
				continue
			var item_id := str(entry.get("itemId", ""))
			var uid := str(entry.get("uid", ""))
			if not valid_equipment.has(item_id) or uid.is_empty() or used_uids.has(uid) or used_item_ids.has(item_id):
				continue
			used_uids[uid] = true
			used_item_ids[item_id] = true
			equipment.append({"uid":uid,"itemId":item_id,"level":clampi(int(entry.get("level", 1)), 1, 20)})
	result["equipment"] = equipment

	# Migra saves v1 (que não tinham catálogo/ownership) sem perder a equipe antiga.
	var valid_heroes := EterTowerCatalog.hero_ids()
	var raw_owned: Variant = raw.get("owned", [])
	var owned: Array = []
	if raw_owned is Array:
		for entry in raw_owned:
			if not entry is Dictionary:
				continue
			var hero_id := str(entry.get("id", ""))
			var already_owned := false
			for owned_entry in owned:
				if str(owned_entry["id"]) == hero_id:
					already_owned = true
					break
			if not valid_heroes.has(hero_id) or already_owned:
				continue
			owned.append({
				"id": hero_id,
				"level": clampi(int(entry.get("level", 1)), 1, 10000),
				"stars": clampi(int(entry.get("stars", 0)), 0, 5),
				"ascension": clampi(int(entry.get("ascension", 0)), 0, 3)
			})
	if owned.is_empty():
		for hero_id in INITIAL_TEAM:
			owned.append({"id": hero_id, "level": 1, "stars": 0, "ascension": 0})
	result["owned"] = owned

	var owned_ids: Array = owned.map(func(item): return item["id"])
	var raw_equipped: Variant = raw.get("equipped", {})
	var equipped: Dictionary = {}
	var equipped_uids: Dictionary = {}
	if raw_equipped is Dictionary:
		for hero_id in raw_equipped.keys():
			if not valid_heroes.has(str(hero_id)) or not owned_ids.has(str(hero_id)) or not raw_equipped[hero_id] is Dictionary:
				continue
			var valid_slots: Dictionary = {}
			for slot in EquipmentCatalog.SLOTS:
				var uid := str(raw_equipped[hero_id].get(slot, ""))
				var gear: Dictionary = {}
				for entry in equipment:
					if str(entry["uid"]) == uid:
						gear = entry
						break
				var definition: Dictionary = valid_equipment.get(str(gear.get("itemId", "")), {})
				if not gear.is_empty() and str(definition.get("slot", "")) == slot and not equipped_uids.has(uid):
					valid_slots[slot] = uid
					equipped_uids[uid] = true
			if not valid_slots.is_empty():
				equipped[str(hero_id)] = valid_slots
	result["equipped"] = equipped
	var raw_inventory: Variant = raw.get("inventory", [])
	result["inventory"] = raw_inventory.duplicate(true) if raw_inventory is Array else []
	var raw_team: Variant = raw.get("team", INITIAL_TEAM)
	var team: Array = []
	if raw_team is Array:
		for hero_id in raw_team:
			if owned_ids.has(hero_id) and not team.has(hero_id) and team.size() < 4:
				team.append(hero_id)
	if team.is_empty():
		for hero_id in INITIAL_TEAM:
			if owned_ids.has(hero_id):
				team.append(hero_id)
	while team.size() < 4:
		team.append(null)
	result["team"] = team

	var valid_pets := EterTowerCatalog.pet_ids()
	var raw_pets: Variant = raw.get("pets", INITIAL_PETS)
	var pets: Array = []
	if raw_pets is Array:
		for pet_id in raw_pets:
			if valid_pets.has(pet_id) and not pets.has(pet_id):
				pets.append(pet_id)
	if pets.is_empty():
		pets = INITIAL_PETS.duplicate()
	result["pets"] = pets

	var raw_progress: Variant = raw.get("pet_progress", {})
	var progress: Dictionary = {}
	for pet_id in pets:
		var pet_entry: Variant = raw_progress.get(pet_id, {}) if raw_progress is Dictionary else {}
		if not pet_entry is Dictionary:
			pet_entry = {}
		progress[pet_id] = {
			"level": clampi(int(pet_entry.get("level", 1)), 1, 20),
			"stars": clampi(int(pet_entry.get("stars", 0)), 0, 5)
		}
	result["pet_progress"] = progress

	var active_pet := str(raw.get("active_pet", pets[0]))
	result["active_pet"] = active_pet if pets.has(active_pet) else pets[0]
	return result
