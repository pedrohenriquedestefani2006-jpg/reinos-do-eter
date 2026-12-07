extends RefCounted
class_name EterGachaRules

const Catalog = preload("res://scripts/tower_catalog.gd")

const RARITY_TABLE := [
	{"name": "Comum", "weight": 48.0},
	{"name": "Incomum", "weight": 25.0},
	{"name": "Raro", "weight": 15.0},
	{"name": "Épico", "weight": 8.0},
	{"name": "Lendário", "weight": 3.0},
	{"name": "Mítico", "weight": 0.9},
	{"name": "Secreto", "weight": 0.1}
]
const SINGLE_GEM_COST := 100
const TEN_GEM_COST := 900
const PITY_LIMIT := 49
const PITY_MYTHIC_CHANCE := 0.90

static func _roll(rolls: Array, index: int) -> float:
	if index < rolls.size():
		return clampf(float(rolls[index]), 0.0, 0.999999)
	return randf()

static func _rarity(state: Dictionary, roll: float) -> String:
	if int(state.get("pity", 0)) >= PITY_LIMIT:
		return "Mítico" if roll < PITY_MYTHIC_CHANCE else "Secreto"
	var cursor := roll * 100.0
	for entry in RARITY_TABLE:
		cursor -= float(entry["weight"])
		if cursor < 0.0:
			return str(entry["name"])
	return "Comum"

static func _candidates(rarity: String) -> Array:
	var result: Array = []
	for hero_id in Catalog.HEROES_BY_ID:
		var hero: Dictionary = Catalog.HEROES_BY_ID[hero_id]
		if str(hero.get("rarity", "")) == rarity:
			result.append(str(hero_id))
	return result

static func catalog_error() -> String:
	var total_weight := 0.0
	for entry in RARITY_TABLE:
		var rarity := str(entry.get("name", ""))
		var weight := float(entry.get("weight", 0.0))
		if rarity.is_empty() or weight < 0.0:
			return "Tabela de raridades contém entrada inválida."
		if _candidates(rarity).is_empty():
			return "Não há heróis cadastrados para a raridade " + rarity
		total_weight += weight
	if not is_equal_approx(total_weight, 100.0):
		return "Os pesos de raridade devem totalizar 100%%."
	return ""

static func _draw(state: Dictionary, rarity_roll: float, hero_roll: float) -> Dictionary:
	var rarity := _rarity(state, rarity_roll)
	var candidates := _candidates(rarity)
	if candidates.is_empty():
		return {"error": "Não há heróis cadastrados para a raridade " + rarity}
	var selected_index := mini(candidates.size() - 1, floori(hero_roll * float(candidates.size())))
	var hero_id := str(candidates[selected_index])
	var hero: Dictionary = EterTowerCatalog.HEROES_BY_ID[hero_id]
	if rarity == "Mítico" or rarity == "Secreto":
		state["pity"] = 0
	else:
		state["pity"] = int(state.get("pity", 0)) + 1

	var owned: Array = state.get("owned", [])
	for entry in owned:
		if str(entry.get("id", "")) != hero_id:
			continue
		var stars := clampi(int(entry.get("stars", 0)), 0, 5)
		if stars < 5:
			entry["stars"] = stars + 1
			return {"hero_id": hero_id, "hero": hero, "rarity": rarity, "duplicate": true, "stars_gained": 1, "compensation_gems": 0, "essence_gained": 0}
		state["gems"] = int(state.get("gems", 0)) + 50
		state["essence"] = int(state.get("essence", 0)) + 1
		return {"hero_id": hero_id, "hero": hero, "rarity": rarity, "duplicate": true, "stars_gained": 0, "compensation_gems": 50, "essence_gained": 1}

	owned.append({"id": hero_id, "level": 1, "stars": 0, "ascension": 0})
	state["owned"] = owned
	return {"hero_id": hero_id, "hero": hero, "rarity": rarity, "duplicate": false, "stars_gained": 0, "compensation_gems": 0, "essence_gained": 0}

static func summon(state: Dictionary, count: int = 1, use_tickets: bool = false, rolls: Array = []) -> Dictionary:
	if count != 1 and count != 10:
		return {"error": "Quantidade de invocações inválida"}
	var validation_error := catalog_error()
	if not validation_error.is_empty():
		return {"error": validation_error}
	var cost := count if use_tickets else (SINGLE_GEM_COST if count == 1 else TEN_GEM_COST)
	var currency_key := "tickets" if use_tickets else "gems"
	if int(state.get(currency_key, 0)) < cost:
		return {"error": "Tickets insuficientes" if use_tickets else "Cristais insuficientes"}
	# Validate all deterministic test inputs before spending currency.
	if not rolls.is_empty() and rolls.size() < count * 2:
		return {"error": "Sequência de sorteios incompleta"}
	state[currency_key] = int(state.get(currency_key, 0)) - cost
	var results: Array = []
	for index in range(count):
		var result := _draw(state, _roll(rolls, index * 2), _roll(rolls, index * 2 + 1))
		if result.has("error"):
			return result
		results.append(result)
	return {"results": results, "count": count, "currency": currency_key, "spent": cost, "pity": int(state.get("pity", 0))}
