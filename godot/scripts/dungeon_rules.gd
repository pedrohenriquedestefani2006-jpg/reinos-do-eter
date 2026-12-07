extends RefCounted
class_name EterDungeonRules

const DAILY_ENTRIES := 3
const FLOOR_COUNT := 5
const FLOORS := [
	{"name": "Cripta dos Ecos", "hp": 650, "atk": 22, "gold": 180, "gems": 15},
	{"name": "Galeria das Lâminas", "hp": 950, "atk": 30, "gold": 240, "gems": 20},
	{"name": "Santuário Partido", "hp": 1350, "atk": 40, "gold": 320, "gems": 25},
	{"name": "Ninho do Devorador", "hp": 1850, "atk": 52, "gold": 430, "gems": 35},
	{"name": "Coração do Abismo", "hp": 2500, "atk": 66, "gold": 600, "gems": 50}
]
const TowerRules = preload("res://scripts/tower_rules.gd")

static func current_day_key() -> String:
	var date := Time.get_datetime_dict_from_system(false)
	return "%04d-%02d-%02d" % [int(date["year"]), int(date["month"]), int(date["day"])]

static func status(state: Dictionary, day_key: String = "") -> Dictionary:
	var today := day_key if not day_key.is_empty() else current_day_key()
	var saved: Variant = state.get("dungeon", {})
	if not saved is Dictionary:
		saved = {}
	var floor_number := clampi(int(saved.get("floor", 1)), 1, FLOOR_COUNT + 1)
	var entries := clampi(int(saved.get("entries", 0)), 0, DAILY_ENTRIES) if str(saved.get("day", "")) == today else 0
	return {
		"day": today,
		"entries": entries,
		"floor": floor_number,
		"remaining": maxi(0, DAILY_ENTRIES - entries),
		"completed": floor_number > FLOOR_COUNT,
		"max_floors": FLOOR_COUNT
	}

static func new_encounter(state: Dictionary, day_key: String = "") -> Dictionary:
	var progress := status(state, day_key)
	if int(progress["remaining"]) <= 0:
		return {"error": "Entradas diárias esgotadas. Volte amanhã."}
	if bool(progress["completed"]):
		return {"error": "Masmorra concluída. Os cinco andares já foram vencidos."}
	var power := TowerRules.team_power(state)
	if power <= 0:
		return {"error": "Equipe vazia: equipe ao menos um herói."}
	var floor_number := int(progress["floor"])
	var floor_data: Dictionary = FLOORS[floor_number - 1]
	state["dungeon"] = {
		"day": str(progress["day"]),
		"entries": int(progress["entries"]) + 1,
		"floor": floor_number
	}
	var hp := int(floor_data["hp"])
	return {
		"kind": "dungeon",
		"is_boss": floor_number == FLOOR_COUNT,
		"floor": floor_number,
		"wave": floor_number - 1,
		"dungeon_day": str(progress["day"]),
		"enemy": {"name": str(floor_data["name"]), "hp": hp, "max_hp": hp, "atk": int(floor_data["atk"])},
		"team_hp": 100.0,
		"turn": 0,
		"done": false,
		"won": false,
		"skill_cooldown": 0,
		"pet_skill_cooldown": 0,
		"guard": 0.0,
		"pet_guard": 0.0,
		"weaken": 0.0,
		"pet_weaken": 0.25,
		"damage_boost": 0.0,
		"enemy_effects": [],
		"team_effects": [],
		"last_enemy_action": null,
		"enemy_intent": "normal",
		"pet_id": str(state.get("active_pet", "wisp")),
		"reward_claimed": false
	}

static func claim_victory(state: Dictionary, battle: Dictionary) -> Dictionary:
	if str(battle.get("kind", "")) != "dungeon":
		return {"error": "Esta batalha não pertence à masmorra."}
	var enemy: Dictionary = battle.get("enemy", {})
	if not bool(battle.get("done", false)) or not bool(battle.get("won", false)) or int(enemy.get("hp", 1)) > 0:
		return {"error": "Vitória da masmorra ainda não confirmada."}
	if bool(battle.get("reward_claimed", false)):
		return {"error": "Recompensa deste andar já foi resgatada."}
	var floor_number := int(battle.get("floor", 0))
	var dungeon: Dictionary = state.get("dungeon", {})
	if floor_number < 1 or floor_number > FLOOR_COUNT or int(dungeon.get("floor", 1)) != floor_number or str(dungeon.get("day", "")) != str(battle.get("dungeon_day", "")):
		return {"error": "O progresso diário da masmorra mudou. Reabra a masmorra antes de resgatar."}
	var floor_data: Dictionary = FLOORS[floor_number - 1]
	var progression_bonus := 1.0 + float(floor_number) * 0.12
	var reward_bonus := float(TowerRules.team_passives(state)["reward_bonus"])
	var multiplier := progression_bonus * (1.0 + reward_bonus)
	var gold := roundi(float(floor_data["gold"]) * multiplier)
	var gems := int(floor_data["gems"])
	var xp := 35 + floor_number * 10
	var pet_essence := 1 + floor_number
	state["gold"] = int(state.get("gold", 0)) + gold
	state["gems"] = int(state.get("gems", 0)) + gems
	state["xp"] = int(state.get("xp", 0)) + xp
	state["pet_essence"] = int(state.get("pet_essence", 0)) + pet_essence
	state["clears"] = int(state.get("clears", 0)) + 1
	state["dungeon"]["floor"] = mini(FLOOR_COUNT + 1, floor_number + 1)
	battle["reward_claimed"] = true
	while int(state["xp"]) >= int(state["level"]) * 100:
		state["xp"] = int(state["xp"]) - int(state["level"]) * 100
		state["level"] = int(state["level"]) + 1
		state["gems"] = int(state["gems"]) + 75
	return {
		"floor_completed": floor_number,
		"next_floor": int(state["dungeon"]["floor"]),
		"dungeon_completed": int(state["dungeon"]["floor"]) > FLOOR_COUNT,
		"gold": gold,
		"gems": gems,
		"xp": xp,
		"pet_essence": pet_essence
	}
