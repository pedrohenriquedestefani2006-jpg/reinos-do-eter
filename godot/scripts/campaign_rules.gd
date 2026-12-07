extends RefCounted
class_name EterCampaignRules

const TowerRules = preload("res://scripts/tower_rules.gd")
const CHAPTERS := [
	{"name": "As Brumas de Wisteria", "subtitle": "O santuário esquecido", "description": "Uma névoa antiga cobre as aldeias. Descubra quem despertou os guardiões adormecidos."},
	{"name": "O Reino das Cinzas", "subtitle": "A coroa em chamas", "description": "Atravesse fortalezas destruídas e enfrente os generais que servem à chama eterna."},
	{"name": "O Abismo do Éter", "subtitle": "O último selo", "description": "A realidade se rompe. Reúna sua equipe para enfrentar as entidades além do véu."}
]
const STAGES_PER_CHAPTER := 4
const STAGE_COUNT := 12

static func status(state: Dictionary) -> Dictionary:
	var stage := clampi(int(state.get("stage", 1)), 1, STAGE_COUNT + 1)
	return {
		"stage": stage,
		"completed": stage > STAGE_COUNT,
		"completed_count": mini(STAGE_COUNT, stage - 1),
		"chapter": mini(CHAPTERS.size() - 1, floori(float(stage - 1) / STAGES_PER_CHAPTER)),
		"total": STAGE_COUNT
	}

static func stage_info(stage_number: int) -> Dictionary:
	if stage_number < 1 or stage_number > STAGE_COUNT:
		return {}
	var enemy: Dictionary = TowerRules.ENEMIES[stage_number - 1]
	var chapter_index := floori(float(stage_number - 1) / STAGES_PER_CHAPTER)
	return {
		"number": stage_number,
		"name": str(enemy["name"]),
		"chapter": chapter_index + 1,
		"chapter_name": str(CHAPTERS[chapter_index]["name"]),
		"subtitle": str(CHAPTERS[chapter_index]["subtitle"]),
		"description": str(CHAPTERS[chapter_index]["description"]),
		"boss": stage_number % STAGES_PER_CHAPTER == 0
	}

static func new_encounter(state: Dictionary) -> Dictionary:
	var progress := status(state)
	var stage_number := int(progress["stage"])
	if bool(progress["completed"]):
		return {"error": "A campanha principal já foi concluída."}
	var power := TowerRules.team_power(state)
	if power <= 0:
		return {"error": "Equipe vazia: equipe ao menos um herói."}
	var info := stage_info(stage_number)
	var base: Dictionary = TowerRules.ENEMIES[stage_number - 1]
	var scale := stage_number - 1
	var hp := int(base["hp"]) + scale * 65
	var pet_id := str(state.get("active_pet", "wisp"))
	return {
		"kind": "story",
		"is_boss": bool(info["boss"]),
		"stage": stage_number,
		"wave": stage_number - 1,
		"chapter": int(info["chapter"]),
		"enemy": {
			"name": str(base["name"]),
			"hp": hp,
			"max_hp": hp,
			"atk": int(base["atk"]) + floori(float(scale) / 2.0)
		},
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
		"pet_id": pet_id,
		"reward_claimed": false
	}

static func claim_victory(state: Dictionary, battle: Dictionary) -> Dictionary:
	if str(battle.get("kind", "")) != "story":
		return {"error": "Esta batalha não pertence à campanha."}
	var enemy: Dictionary = battle.get("enemy", {})
	if not bool(battle.get("done", false)) or not bool(battle.get("won", false)) or int(enemy.get("hp", 1)) > 0:
		return {"error": "Vitória da campanha ainda não confirmada."}
	if bool(battle.get("reward_claimed", false)):
		return {"error": "Recompensa desta fase já foi resgatada."}
	var stage_number := int(battle.get("stage", 0))
	if stage_number != int(state.get("stage", 1)) or stage_number < 1 or stage_number > STAGE_COUNT:
		return {"error": "O progresso da campanha mudou. Reabra o mapa antes de resgatar."}
	var reward_bonus := float(TowerRules.team_passives(state)["reward_bonus"])
	var progression_bonus := 1.0 + float(maxi(0, stage_number - 1)) * 0.08
	var multiplier := progression_bonus * (1.0 + reward_bonus)
	var gold := roundi((100.0 + roundi(float(TowerRules.team_power(state)) * 0.1)) * multiplier)
	const GEMS := 30
	const XP := 50
	state["gold"] = int(state.get("gold", 0)) + gold
	state["gems"] = int(state.get("gems", 0)) + GEMS
	state["xp"] = int(state.get("xp", 0)) + XP
	state["clears"] = int(state.get("clears", 0)) + 1
	state["stage"] = mini(STAGE_COUNT + 1, stage_number + 1)
	battle["reward_claimed"] = true
	while int(state["xp"]) >= int(state["level"]) * 100:
		state["xp"] = int(state["xp"]) - int(state["level"]) * 100
		state["level"] = int(state["level"]) + 1
		state["gems"] = int(state["gems"]) + 75
	return {
		"stage_completed": stage_number,
		"next_stage": int(state["stage"]),
		"campaign_completed": int(state["stage"]) > STAGE_COUNT,
		"gold": gold,
		"gems": GEMS,
		"xp": XP
	}
