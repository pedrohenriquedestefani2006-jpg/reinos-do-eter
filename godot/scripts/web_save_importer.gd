extends RefCounted
class_name EterWebSaveImporter

const GameState = preload("res://scripts/game_state.gd")
const HeroCatalog = preload("res://scripts/tower_catalog.gd")
const PetCatalog = preload("res://scripts/tower_catalog.gd")
const EquipmentCatalog = preload("res://scripts/equipment_catalog.gd")

static func _valid_nonnegative_number(value: Variant) -> bool:
	return (typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT) and float(value) >= 0.0 and float(value) <= 2147483647.0 and is_finite(float(value))

static func parse_json(raw_text: String) -> Dictionary:
	var parser := JSON.new()
	if parser.parse(raw_text) != OK:
		return {"error": "O arquivo não contém JSON válido."}
	var source: Variant = parser.data
	if not source is Dictionary:
		return {"error": "O arquivo JSON não contém um save de jogo."}
	var schema := int(source.get("schemaVersion", 0))
	if schema != 9:
		return {"error": "Versão web incompatível. Exporte novamente o save pela versão web atual (schema 9)."}
	for key in ["gems", "gold", "tickets"]:
		if not source.has(key) or not _valid_nonnegative_number(source[key]):
			return {"error": "O save web possui saldo inválido em " + key + "."}

	var owned_source: Variant = source.get("owned", null)
	if not owned_source is Array or owned_source.is_empty():
		return {"error": "O save web não contém uma lista válida de heróis."}
	var owned_ids: Dictionary = {}
	var owned: Array = []
	for entry in owned_source:
		if not entry is Dictionary:
			return {"error": "O catálogo de heróis contém uma entrada inválida."}
		var hero_id := str(entry.get("id", ""))
		if not HeroCatalog.HEROES_BY_ID.has(hero_id) or owned_ids.has(hero_id):
			return {"error": "Herói desconhecido ou duplicado no save: " + hero_id}
		owned_ids[hero_id] = true
		owned.append({
			"id": hero_id,
			"level": int(entry.get("level", 1)),
			"stars": int(entry.get("stars", 0)),
			"ascension": int(entry.get("ascension", 0))
		})

	var team_source: Variant = source.get("team", null)
	if not team_source is Array or team_source.size() > 4:
		return {"error": "A equipe do save web é inválida."}
	var team: Array = []
	var team_ids: Dictionary = {}
	for hero_id_value in team_source:
		if hero_id_value == null:
			team.append(null)
			continue
		var hero_id := str(hero_id_value)
		if not owned_ids.has(hero_id) or team_ids.has(hero_id):
			return {"error": "A equipe contém um herói não desbloqueado ou repetido: " + hero_id}
		team_ids[hero_id] = true
		team.append(hero_id)
	while team.size() < 4:
		team.append(null)

	var pets_source: Variant = source.get("pets", null)
	if not pets_source is Array or pets_source.is_empty():
		return {"error": "O save web não contém uma lista válida de mascotes."}
	var valid_pets := HeroCatalog.PETS_BY_ID
	var pets: Array = []
	for pet_id_value in pets_source:
		var pet_id := str(pet_id_value)
		if not valid_pets.has(pet_id) or pets.has(pet_id):
			return {"error": "Mascote desconhecido ou duplicado no save: " + pet_id}
		pets.append(pet_id)
	var active_pet := str(source.get("activePet", pets[0]))
	if not pets.has(active_pet):
		return {"error": "O mascote ativo não pertence à coleção do save."}

	var stage_value: Variant = source.get("stage", 1)
	if not _valid_nonnegative_number(stage_value) or float(stage_value) != float(int(stage_value)) or int(stage_value) < 1 or int(stage_value) > 13:
		return {"error": "O progresso da campanha no save web está inválido."}
	var dungeon_source: Variant = source.get("dungeon", {})
	if not dungeon_source is Dictionary:
		return {"error": "O progresso da masmorra no save web é inválido."}
	var dungeon_day := str(dungeon_source.get("day", ""))
	var dungeon_entries: Variant = dungeon_source.get("entries", 0)
	var dungeon_floor: Variant = dungeon_source.get("floor", 1)
	var day_pattern := RegEx.new()
	day_pattern.compile("^\\d{4}-\\d{2}-\\d{2}$")
	if (not dungeon_day.is_empty() and day_pattern.search(dungeon_day) == null) or not _valid_nonnegative_number(dungeon_entries) or float(dungeon_entries) != float(int(dungeon_entries)) or int(dungeon_entries) > 3 or not _valid_nonnegative_number(dungeon_floor) or float(dungeon_floor) != float(int(dungeon_floor)) or int(dungeon_floor) < 1 or int(dungeon_floor) > 6:
		return {"error": "As tentativas ou o andar da masmorra no save web estão fora do intervalo permitido."}
	var pity := int(source.get("pity", 0))
	if pity < 0 or pity > 49:
		return {"error": "O contador de garantia do save está fora do intervalo permitido."}
	var pet_progress_source: Variant = source.get("petProgress", {})
	if not pet_progress_source is Dictionary:
		return {"error": "A evolução dos mascotes está inválida."}
	var pet_progress: Dictionary = {}
	for pet_id in pets:
		var progress: Variant = pet_progress_source.get(pet_id, {})
		if not progress is Dictionary:
			progress = {}
		pet_progress[pet_id] = {
			"level": clampi(int(progress.get("level", 1)), 1, 20),
			"stars": clampi(int(progress.get("stars", 0)), 0, 5)
		}

	var equipment_source: Variant = source.get("equipment", [])
	if not equipment_source is Array:
		return {"error":"O inventário de equipamentos do save web é inválido."}
	var equipment: Array = []
	var equipment_by_uid: Dictionary = {}
	var equipment_ids: Dictionary = {}
	for gear in equipment_source:
		if not gear is Dictionary:
			return {"error":"Há um equipamento inválido no save web."}
		var item_id := str(gear.get("itemId", ""))
		var uid := str(gear.get("uid", ""))
		var gear_level := int(gear.get("level", 1))
		if not EquipmentCatalog.ITEMS.has(item_id) or uid.is_empty() or equipment_by_uid.has(uid) or equipment_ids.has(item_id) or gear_level < 1 or gear_level > 20:
			return {"error":"Equipamento desconhecido, duplicado ou com nível inválido: " + item_id}
		var clean_gear := {"uid":uid,"itemId":item_id,"level":gear_level}
		equipment.append(clean_gear)
		equipment_by_uid[uid] = clean_gear
		equipment_ids[item_id] = true
	var equipped_source: Variant = source.get("equipped", {})
	if not equipped_source is Dictionary:
		return {"error":"Os espaços equipados do save web são inválidos."}
	var equipped: Dictionary = {}
	var equipped_uids: Dictionary = {}
	for hero_id_value in equipped_source.keys():
		var hero_id := str(hero_id_value)
		var slots_source: Variant = equipped_source[hero_id_value]
		if not owned_ids.has(hero_id) or not slots_source is Dictionary:
			return {"error":"Equipamento associado a um herói não possuído ou inválido: " + hero_id}
		var slots: Dictionary = {}
		for slot in slots_source.keys():
			var uid := str(slots_source[slot])
			if not EquipmentCatalog.SLOTS.has(str(slot)) or not equipment_by_uid.has(uid) or equipped_uids.has(uid):
				return {"error":"Espaço ou identificador de equipamento inválido."}
			var gear: Dictionary = equipment_by_uid[uid]
			var def: Dictionary = EquipmentCatalog.ITEMS[str(gear["itemId"])]
			if str(def["slot"]) != str(slot):
				return {"error":"O tipo de equipamento não corresponde ao espaço equipado."}
			slots[str(slot)] = uid
			equipped_uids[uid] = true
		if not slots.is_empty():
			equipped[hero_id] = slots
	var inventory_source: Variant = source.get("inventory", [])
	if not inventory_source is Array:
		return {"error":"A lista de itens do inventário é inválida."}

	var mapped := {
		"schema_version": GameState.SAVE_VERSION,
		"gems": int(source["gems"]),
		"gold": int(source["gold"]),
		"tickets": int(source["tickets"]),
		"pity": pity,
		"essence": maxi(0, int(source.get("essence", 0))),
		"pet_essence": maxi(0, int(source.get("petEssence", 0))),
		"level": maxi(1, int(source.get("level", 1))),
		"xp": maxi(0, int(source.get("xp", 0))),
		"wave": maxi(0, int(source.get("wave", 0))),
		"stage": int(stage_value),
		"dungeon": {"day": dungeon_day, "entries": int(dungeon_entries), "floor": int(dungeon_floor)},
		"clears": maxi(0, int(source.get("clears", 0))),
		"boss_wins": maxi(0, int(source.get("bossWins", 0))),
		"boss_clears": source.get("bossClears", []).duplicate(true) if source.get("bossClears", []) is Array else [],
		"team": team,
		"owned": owned,
		"pets": pets,
		"active_pet": active_pet,
		"pet_progress": pet_progress,
		"equipment": equipment,
		"equipped": equipped,
		"inventory": inventory_source.duplicate(true),
		# Preserve the exact web export so not-yet-ported systems are not discarded.
		"web_import_snapshot_json": raw_text,
		"web_import_source_schema": schema
	}
	var store := GameState.new()
	var normalized: Dictionary = store._normalize(mapped)
	return {"data": normalized, "source_schema": schema, "preserved_web_snapshot": true}
