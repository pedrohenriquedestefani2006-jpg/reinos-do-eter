extends RefCounted
class_name EterBossRules

const TowerRules = preload("res://scripts/tower_rules.gd")
const BOSSES := [
	{"id":"elder-dragon","name":"Dragão Ancião","hp":1500,"atk":42,"gold_multiplier":2.2,"gems":75,"essence":5,"signature":{"type":"burn","label":"Queimadura","damage":4,"turns":2}},
	{"id":"void-matriarch","name":"Matriarca do Vazio","hp":2600,"atk":62,"gold_multiplier":2.8,"gems":110,"essence":8,"signature":{"type":"poison","label":"Veneno","damage":3,"turns":3}},
	{"id":"orynth","name":"Orynth, Último dos Deuses","hp":4200,"atk":88,"gold_multiplier":3.5,"gems":160,"essence":12,"signature":{"type":"curse","label":"Maldição","damage":2,"turns":2}}
]

static func boss_index(boss_id: String) -> int:
	for index in range(BOSSES.size()):
		if str(BOSSES[index]["id"]) == boss_id:
			return index
	return -1

static func is_unlocked(state: Dictionary, boss_id: String) -> bool:
	var index := boss_index(boss_id)
	if index < 0:
		return false
	if index == 0:
		return true
	var clears: Array = state.get("boss_clears", [])
	return clears.has(str(BOSSES[index - 1]["id"]))

static func new_encounter(state: Dictionary, boss_id: String) -> Dictionary:
	var index := boss_index(boss_id)
	if index < 0:
		return {"error":"Chefe desconhecido."}
	if not is_unlocked(state, boss_id):
		return {"error":"Derrote o chefe anterior para desbloquear este desafio."}
	if TowerRules.team_power(state) <= 0:
		return {"error":"Equipe ao menos um herói antes de enfrentar um chefe."}
	var boss: Dictionary = BOSSES[index]
	var hp := int(boss["hp"])
	return {
		"kind":"boss",
		"boss_id":boss_id,
		"boss_index":index,
		"is_boss":true,
		"wave":int(state.get("wave",0)),
		"enemy":{"name":boss["name"],"hp":hp,"max_hp":hp,"atk":int(boss["atk"])},
		"team_hp":100.0,
		"turn":0,
		"done":false,
		"won":false,
		"enraged":false,
		"skill_cooldown":0,
		"pet_skill_cooldown":0,
		"guard":0.0,
		"pet_guard":0.0,
		"weaken":0.0,
		"pet_weaken":0.25,
		"damage_boost":0.0,
		"enemy_effects":[],
		"team_effects":[],
		"last_enemy_action":null,
		"enemy_intent":"normal",
		"pet_id":str(state.get("active_pet","wisp")),
		"reward_claimed":false
	}

static func claim_victory(state: Dictionary, battle: Dictionary) -> Dictionary:
	if str(battle.get("kind","")) != "boss":
		return {"error":"Esta batalha não pertence ao modo Chefes."}
	var boss_id := str(battle.get("boss_id",""))
	var index := boss_index(boss_id)
	var enemy: Dictionary = battle.get("enemy",{})
	if index < 0 or enemy.is_empty() or not bool(battle.get("done",false)) or not bool(battle.get("won",false)) or int(enemy.get("hp",1)) > 0 or bool(battle.get("reward_claimed",false)):
		return {"error":"Vitória inválida ou recompensa já resgatada."}
	if not is_unlocked(state,boss_id):
		return {"error":"A progressão dos chefes mudou. Reabra o desafio."}
	var boss: Dictionary = BOSSES[index]
	var reward_bonus := float(TowerRules.team_passives(state)["reward_bonus"])
	var gold := roundi((100.0 + roundi(float(TowerRules.team_power(state))*0.1))*float(boss["gold_multiplier"])*(1.0+reward_bonus))
	state["gold"] = int(state.get("gold",0))+gold
	state["gems"] = int(state.get("gems",0))+int(boss["gems"])
	state["xp"] = int(state.get("xp",0))+100
	state["essence"] = int(state.get("essence",0))+int(boss["essence"])
	state["clears"] = int(state.get("clears",0))+1
	state["boss_wins"] = int(state.get("boss_wins",0))+1
	var clears: Array = state.get("boss_clears",[])
	if not clears.has(boss_id):
		clears.append(boss_id)
	state["boss_clears"] = clears
	battle["reward_claimed"] = true
	while int(state["xp"]) >= int(state["level"])*100:
		state["xp"] = int(state["xp"])-int(state["level"])*100
		state["level"] = int(state["level"])+1
		state["gems"] = int(state["gems"])+75
	return {"boss_id":boss_id,"gold":gold,"gems":int(boss["gems"]),"xp":100,"essence":int(boss["essence"]),"boss_wins":int(state["boss_wins"])}
