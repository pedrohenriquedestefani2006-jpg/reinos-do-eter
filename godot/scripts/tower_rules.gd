extends RefCounted
class_name EterTowerRules

const HEROES := {
	"golem": {"name": "Golem de Pedra", "atk": 45, "hp": 160, "role": "Defesa", "skill": "Punho Sísmico", "skill_type": "heal", "skill_power": 0.55, "passive_type": "fortune", "passive_power": 0.02},
	"crimson": {"name": "Cavaleiro Carmesim", "atk": 105, "hp": 110, "role": "Ataque", "skill": "Corte Incandescente", "skill_type": "bleed", "skill_power": 0.73, "passive_type": "renewal", "passive_power": 0.036},
	"jade": {"name": "Monge de Jade", "atk": 70, "hp": 125, "role": "Defesa", "skill": "Postura do Dragão", "skill_type": "strike", "skill_power": 0.64, "passive_type": "fortune", "passive_power": 0.028}
}
const ENEMIES := [
	{"name": "Lobo do Crepúsculo", "hp": 100, "atk": 9},
	{"name": "Cavaleiro Oco", "hp": 200, "atk": 14},
	{"name": "Bruxa das Cinzas", "hp": 330, "atk": 20},
	{"name": "Dragão de Wisteria", "hp": 500, "atk": 27},
	{"name": "Sentinela das Cinzas", "hp": 700, "atk": 35},
	{"name": "Aracnídea Carmesim", "hp": 930, "atk": 44},
	{"name": "Colosso de Cristal", "hp": 1200, "atk": 54},
	{"name": "Guardião Abissal", "hp": 1500, "atk": 65},
	{"name": "Rainha das Geadas", "hp": 1850, "atk": 77},
	{"name": "Leviatã Sombrio", "hp": 2250, "atk": 90},
	{"name": "Arauto do Vazio", "hp": 2700, "atk": 104},
	{"name": "Orynth, Último dos Deuses", "hp": 3200, "atk": 120}
]
const PETS := {
	"wisp": {"name": "Fagulha Etérea", "damage_bonus": 0.04, "damage_reduction": 0.0, "skill": "Chama Etérea", "skill_type": "blast", "skill_power": 1.1},
	"moss": {"name": "Limo Guardião", "damage_bonus": 0.0, "damage_reduction": 0.05, "skill": "Casulo Protetor", "skill_type": "guard", "skill_power": 0.65},
	"fox": {"name": "Raposa Astral", "damage_bonus": 0.08, "damage_reduction": 0.0, "skill": "Instinto Astral", "skill_type": "focus", "skill_power": 0.6},
	"owl": {"name": "Coruja Oracular", "damage_bonus": 0.03, "damage_reduction": 0.03, "skill": "Presságio", "skill_type": "weaken", "skill_power": 0.4},
	"drake": {"name": "Draco Rubro", "damage_bonus": 0.14, "damage_reduction": 0.0, "skill": "Devorar Essência", "skill_type": "siphon", "skill_power": 1.5},
	"celestial": {"name": "Cervo Celestial", "damage_bonus": 0.0, "damage_reduction": 0.12, "skill": "Bênção Celestial", "skill_type": "heal", "skill_power": 45.0},
	"voidling": {"name": "Filhote do Vazio", "damage_bonus": 0.18, "damage_reduction": 0.05, "skill": "Ruptura do Vazio", "skill_type": "void", "skill_power": 0.85}
}
const CRIT_CHANCE := 0.08
const CRIT_MULTIPLIER := 1.75

static func team_power(state: Dictionary) -> int:
	var total := 0
	for hero_id in state.get("team", []):
		if HEROES.has(hero_id):
			var hero: Dictionary = HEROES[hero_id]
			total += int(hero["atk"]) + int(hero["hp"])
	return total

static func team_passives(state: Dictionary) -> Dictionary:
	var regen := 0.0
	var reward := 0.0
	for hero_id in state.get("team", []):
		if not HEROES.has(hero_id):
			continue
		var hero: Dictionary = HEROES[hero_id]
		if hero["passive_type"] == "renewal":
			regen += maxf(1.0, roundf(float(hero["passive_power"]) * 40.0)) / 100.0
		elif hero["passive_type"] == "fortune":
			reward += float(hero["passive_power"])
	return {"regeneration": minf(0.06, regen), "reward_bonus": minf(0.4, reward)}

static func team_synergy(state: Dictionary) -> Dictionary:
	var defense_count := 0
	for hero_id in state.get("team", []):
		if HEROES.has(hero_id) and HEROES[hero_id]["role"] == "Defesa":
			defense_count += 1
	return {"damage_reduction": 0.08 if defense_count >= 2 else 0.0}

static func pet_data(state: Dictionary) -> Dictionary:
	return PETS.get(str(state.get("active_pet", "wisp")), PETS["wisp"])

static func new_encounter(state: Dictionary) -> Dictionary:
	var wave := maxi(0, int(state.get("wave", 0)))
	var index := mini(ENEMIES.size() - 1, wave)
	var base: Dictionary = ENEMIES[index]
	var hp := int(base["hp"]) + wave * 65
	return {
		"kind": "tower",
		"wave": wave,
		"enemy": {"name": base["name"], "hp": hp, "max_hp": hp, "atk": int(base["atk"]) + floori(float(wave) / 2.0)},
		"team_hp": 100.0,
		"turn": 0,
		"done": false,
		"won": false,
		"skill_cooldown": 0,
		"pet_skill_cooldown": 0,
		"guard": 0.0,
		"pet_guard": 0.0,
		"weaken": 0.0,
		"damage_boost": 0.0,
		"enemy_effects": [],
		"team_effects": [],
		"reward_claimed": false
	}

static func _advance_turn(battle: Dictionary) -> void:
	battle["turn"] = int(battle["turn"]) + 1
	battle["skill_cooldown"] = maxi(0, int(battle["skill_cooldown"]) - 1)
	battle["pet_skill_cooldown"] = maxi(0, int(battle["pet_skill_cooldown"]) - 1)

static func _enemy_turn(state: Dictionary, battle: Dictionary, roll: float) -> int:
	var enemy: Dictionary = battle["enemy"]
	if int(enemy["hp"]) <= 0:
		battle["done"] = true
		return 0
	var special := int(battle["turn"]) > 0 and int(battle["turn"]) % 3 == 0
	var synergy := team_synergy(state)
	var pet := pet_data(state)
	var incoming_power := float(enemy["atk"]) * (1.6 if special else 1.0)
	incoming_power *= 0.75 + clampf(roll, 0.0, 1.0) * 0.5
	incoming_power *= 1.0 - float(pet["damage_reduction"])
	incoming_power *= 1.0 - float(synergy["damage_reduction"])
	incoming_power *= 1.0 - float(battle["guard"])
	incoming_power *= 1.0 - float(battle["pet_guard"])
	incoming_power *= 1.0 - clampf(float(battle["weaken"]), 0.0, 0.65)
	var incoming := maxi(1, roundi(incoming_power))
	battle["guard"] = 0.0
	battle["pet_guard"] = 0.0
	battle["weaken"] = 0.0
	battle["team_hp"] = maxf(0.0, float(battle["team_hp"]) - incoming)
	battle["last_incoming"] = incoming
	battle["last_special"] = special
	return incoming

static func _restore_passive(state: Dictionary, battle: Dictionary) -> void:
	if float(battle["team_hp"]) <= 0.0:
		return
	var regen := float(team_passives(state)["regeneration"])
	battle["team_hp"] = minf(100.0, float(battle["team_hp"]) + regen)

static func _tick_enemy_effects(battle: Dictionary) -> int:
	var enemy: Dictionary = battle["enemy"]
	var total := 0
	var active: Array = []
	for effect in battle["enemy_effects"]:
		if effect["type"] == "bleed":
			var amount := mini(int(enemy["hp"]), maxi(0, roundi(float(effect["damage"]) * float(enemy["max_hp"]) / 100.0)))
			enemy["hp"] = maxi(0, int(enemy["hp"]) - amount)
			total += amount
			effect["turns"] = int(effect["turns"]) - 1
		if int(effect["turns"]) > 0:
			active.append(effect)
	battle["enemy_effects"] = active
	if int(enemy["hp"]) <= 0 and total > 0:
		battle["done"] = true
		battle["won"] = true
	return total

static func basic_attack(state: Dictionary, battle: Dictionary, damage_roll: float = 0.5, critical_roll: float = 0.99, enemy_roll: float = 0.5) -> Dictionary:
	if bool(battle["done"]):
		return {"error": "Batalha encerrada"}
	var status_damage := _tick_enemy_effects(battle)
	if bool(battle["done"]):
		return {"damage": 0, "incoming": 0, "won": true, "lost": false, "status_damage": status_damage}
	var power := team_power(state)
	var pet := pet_data(state)
	var base_damage := (power * 0.18 + clampf(damage_roll, 0.0, 1.0) * power * 0.07) * (1.0 + float(pet["damage_bonus"])) * (1.0 + float(battle["damage_boost"]))
	var critical := critical_roll > 1.0 - CRIT_CHANCE
	var damage := maxi(1, roundi(base_damage * (CRIT_MULTIPLIER if critical else 1.0)))
	var enemy: Dictionary = battle["enemy"]
	enemy["hp"] = maxi(0, int(enemy["hp"]) - damage)
	battle["damage_boost"] = 0.0
	_advance_turn(battle)
	var incoming := _enemy_turn(state, battle, enemy_roll) if int(enemy["hp"]) > 0 else 0
	_restore_passive(state, battle)
	if int(enemy["hp"]) == 0:
		battle["done"] = true
		battle["won"] = true
	elif float(battle["team_hp"]) <= 0.0:
		battle["done"] = true
	return {"damage": damage, "critical": critical, "incoming": incoming, "won": bool(battle["won"]), "lost": bool(battle["done"]) and not bool(battle["won"])}

static func hero_skill(state: Dictionary, battle: Dictionary, enemy_roll: float = 0.5) -> Dictionary:
	if bool(battle["done"]):
		return {"error": "Batalha encerrada"}
	if int(battle["skill_cooldown"]) > 0:
		return {"error": "Habilidade em recarga"}
	var status_damage := _tick_enemy_effects(battle)
	if bool(battle["done"]):
		return {"effect": "sangramento derrotou o inimigo", "damage": 0, "incoming": 0, "won": true, "lost": false, "status_damage": status_damage}
	var hero_id: String = str(state.get("team", ["golem"])[0])
	var hero: Dictionary = HEROES.get(hero_id, HEROES["golem"])
	var skill_type: String = str(hero["skill_type"])
	var effect := ""
	var damage := 0
	var enemy: Dictionary = battle["enemy"]
	if skill_type == "heal":
		var before := float(battle["team_hp"])
		var amount := roundi(16.0 + float(hero["skill_power"]) * 18.0)
		battle["team_hp"] = minf(100.0, before + amount)
		effect = "cura de %d%%" % roundi(float(battle["team_hp"]) - before)
	elif skill_type == "bleed":
		damage = maxi(1, roundi((float(hero["atk"]) + team_power(state) * 0.25) * (0.45 + float(hero["skill_power"]) * 0.35)))
		enemy["hp"] = maxi(0, int(enemy["hp"]) - damage)
		battle["enemy_effects"].append({"type": "bleed", "damage": 4, "turns": 3})
		effect = "%d de dano e sangramento" % damage
	else:
		damage = maxi(1, roundi((float(hero["atk"]) + team_power(state) * 0.25) * (0.45 + float(hero["skill_power"]) * 0.35)))
		enemy["hp"] = maxi(0, int(enemy["hp"]) - damage)
		effect = "%d de dano" % damage
	_advance_turn(battle)
	battle["skill_cooldown"] = 3
	var incoming := _enemy_turn(state, battle, enemy_roll) if int(enemy["hp"]) > 0 else 0
	_restore_passive(state, battle)
	if int(enemy["hp"]) == 0:
		battle["done"] = true
		battle["won"] = true
	elif float(battle["team_hp"]) <= 0.0:
		battle["done"] = true
	return {"effect": effect, "damage": damage, "incoming": incoming, "won": bool(battle["won"]), "lost": bool(battle["done"]) and not bool(battle["won"])}

static func pet_skill(state: Dictionary, battle: Dictionary, enemy_roll: float = 0.5) -> Dictionary:
	if bool(battle["done"]):
		return {"error": "Batalha encerrada"}
	if int(battle["pet_skill_cooldown"]) > 0:
		return {"error": "Habilidade do mascote em recarga"}
	var status_damage := _tick_enemy_effects(battle)
	if bool(battle["done"]):
		return {"effect": "sangramento derrotou o inimigo", "damage": 0, "incoming": 0, "won": true, "lost": false, "status_damage": status_damage}
	var pet := pet_data(state)
	var power := team_power(state)
	var effect := ""
	var damage := 0
	var enemy: Dictionary = battle["enemy"]
	match str(pet["skill_type"]):
		"blast", "void":
			damage = maxi(1, roundi(power * float(pet["skill_power"])))
			enemy["hp"] = maxi(0, int(enemy["hp"]) - damage)
			effect = "%d de dano" % damage
			if pet["skill_type"] == "void":
				battle["weaken"] = 0.25
		"guard":
			battle["pet_guard"] = minf(0.85, float(pet["skill_power"]))
			effect = "próximo ataque reduzido"
		"focus":
			battle["damage_boost"] = minf(0.85, float(pet["skill_power"]))
			effect = "próximo ataque fortalecido"
		"weaken":
			battle["weaken"] = minf(0.65, float(pet["skill_power"]))
			effect = "próximo ataque inimigo enfraquecido"
		"heal":
			var before := float(battle["team_hp"])
			battle["team_hp"] = minf(100.0, before + minf(80.0, float(pet["skill_power"])))
			effect = "recuperou %d%%" % roundi(float(battle["team_hp"]) - before)
		"siphon":
			damage = maxi(1, roundi(power * float(pet["skill_power"])))
			enemy["hp"] = maxi(0, int(enemy["hp"]) - damage)
			battle["team_hp"] = minf(100.0, float(battle["team_hp"]) + 18.0)
			effect = "%d de dano e cura" % damage
	_advance_turn(battle)
	battle["pet_skill_cooldown"] = 4
	var incoming := _enemy_turn(state, battle, enemy_roll) if int(enemy["hp"]) > 0 else 0
	_restore_passive(state, battle)
	if int(enemy["hp"]) == 0:
		battle["done"] = true
		battle["won"] = true
	elif float(battle["team_hp"]) <= 0.0:
		battle["done"] = true
	return {"effect": effect, "damage": damage, "incoming": incoming, "won": bool(battle["won"]), "lost": bool(battle["done"]) and not bool(battle["won"])}

static func claim_victory(state: Dictionary, battle: Dictionary) -> Dictionary:
	if not bool(battle["done"]) or not bool(battle["won"]) or bool(battle["reward_claimed"]):
		return {"error": "Vitória inválida ou recompensa já resgatada"}
	var wave := int(state.get("wave", 0))
	var reward_bonus := float(team_passives(state)["reward_bonus"])
	var multiplier := (1.0 + minf(5.0, wave * 0.05)) * (1.0 + reward_bonus)
	var gold := roundi((100.0 + roundi(team_power(state) * 0.1)) * multiplier)
	state["gold"] = int(state["gold"]) + gold
	state["gems"] = int(state["gems"]) + 30
	state["xp"] = int(state["xp"]) + 50
	state["clears"] = int(state["clears"]) + 1
	state["wave"] = wave + 1
	battle["reward_claimed"] = true
	while int(state["xp"]) >= int(state["level"]) * 100:
		state["xp"] = int(state["xp"]) - int(state["level"]) * 100
		state["level"] = int(state["level"]) + 1
		state["gems"] = int(state["gems"]) + 75
	return {"gold": gold, "gems": 30, "xp": 50, "wave": int(state["wave"])}

static func retreat(_battle: Dictionary) -> void:
	# Retirar-se descarta apenas o encontro em memória; não altera o save.
	return
