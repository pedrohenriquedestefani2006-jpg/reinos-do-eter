extends RefCounted
class_name EterWebSaveImporter

const GameState = preload("res://scripts/game_state.gd")
const HeroCatalog = preload("res://scripts/tower_catalog.gd")
const PetCatalog = preload("res://scripts/tower_catalog.gd")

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
		"clears": maxi(0, int(source.get("clears", 0))),
		"team": team,
		"owned": owned,
		"pets": pets,
		"active_pet": active_pet,
		"pet_progress": pet_progress,
		"equipment": source.get("equipment", []).duplicate(true),
		"equipped": source.get("equipped", {}).duplicate(true),
		"inventory": source.get("inventory", []).duplicate(true),
		# Preserve the exact web export so not-yet-ported systems are not discarded.
		"web_import_snapshot_json": raw_text,
		"web_import_source_schema": schema
	}
	var store := GameState.new()
	var normalized: Dictionary = store._normalize(mapped)
	return {"data": normalized, "source_schema": schema, "preserved_web_snapshot": true}
