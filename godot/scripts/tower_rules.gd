extends RefCounted
class_name EterTowerRules

const HEROES := EterTowerCatalog.HEROES_BY_ID
const PETS := EterTowerCatalog.PETS_BY_ID
const EquipmentRules = preload("res://scripts/equipment_rules.gd")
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
const CRIT_CHANCE := 0.08
const CRIT_MULTIPLIER := 1.75
const MAX_HERO_LEVEL := 10000
const BOSS_HP_MULTIPLIER := 0.8
const BOSS_ATK_MULTIPLIER := 0.8

static func hero_data(state: Dictionary) -> Dictionary:
	for hero_id in state.get("team", []):
		if HEROES.has(str(hero_id)):
			return HEROES[str(hero_id)]
	return HEROES["golem"]

static func hero_power(state: Dictionary, hero_id: String) -> int:
	var base: Dictionary = HEROES.get(hero_id, {})
	if base.is_empty():
		return 0
	for owned in state.get("owned", []):
		if str(owned.get("id", "")) == hero_id:
			var level := maxi(1, int(owned.get("level", 1)))
			var stars := clampi(int(owned.get("stars", 0)), 0, 5)
			var ascension := clampi(int(owned.get("ascension", 0)), 0, 3)
			var power := float(int(base["atk"]) + int(base["hp"])) + EquipmentRules.hero_gear_bonus(state, hero_id)
			power *= 1.0 + float(level - 1) * 0.12
			power *= 1.0 + float(stars) * 0.18
			power *= 1.0 + float(ascension) * 0.12
			return roundi(power)
	return 0

static func team_power(state: Dictionary) -> int:
	var total := 0
	for hero_id in state.get("team", []):
		total += hero_power(state, str(hero_id))
	return total

static func team_passives(state: Dictionary) -> Dictionary:
	var damage := 0.0
	var reduction := 0.0
	var regeneration := 0.0
	var reward := 0.0
	var active: Array = []
	for hero_id in state.get("team", []):
		var hero: Dictionary = HEROES.get(str(hero_id), {})
		if hero.is_empty():
			continue
		var power := float(hero["passivePower"])
		active.append({"hero": hero["name"], "name": hero["passiveName"], "description": hero["passiveDescription"]})
		match str(hero["passiveType"]):
			"vanguard": damage += power
			"bulwark": reduction += power
			"renewal": regeneration += float(maxi(1, roundi(power * 40.0))) / 100.0
			"fortune": reward += power
	return {
		"damage_bonus": minf(0.24, damage),
		"damage_reduction": minf(0.18, reduction),
		"regeneration": minf(6.0, regeneration),
		"reward_bonus": minf(0.4, reward),
		"active": active
	}

static func team_synergy(state: Dictionary) -> Dictionary:
	var roles := {"Ataque": 0, "Defesa": 0, "Suporte": 0}
	for hero_id in state.get("team", []):
		var hero: Dictionary = HEROES.get(str(hero_id), {})
		if not hero.is_empty() and roles.has(str(hero["role"])):
			roles[str(hero["role"])] += 1
	var damage := 0.08 if roles["Ataque"] >= 2 else 0.0
	var reduction := 0.08 if roles["Defesa"] >= 2 else 0.0
	var healing := 0.15 if roles["Suporte"] >= 2 else 0.0
	var labels: Array = []
	if damage > 0.0: labels.append("Vanguarda (+8% dano)")
	if reduction > 0.0: labels.append("Fortaleza (-8% dano recebido)")
	if healing > 0.0: labels.append("Conclave (+15% cura)")
	return {"roles": roles, "damage_bonus": damage, "damage_reduction": reduction, "healing_bonus": healing, "label": labels}

static func pet_data(state: Dictionary) -> Dictionary:
	return PETS.get(str(state.get("active_pet", "wisp")), PETS["wisp"])

static func pet_growth_multiplier(state: Dictionary, pet_id: String = "") -> float:
	var id := pet_id if not pet_id.is_empty() else str(state.get("active_pet", "wisp"))
	var progress: Dictionary = state.get("pet_progress", {}).get(id, {"level": 1, "stars": 0})
	return 1.0 + float(maxi(0, int(progress.get("level", 1)) - 1)) * 0.025 + float(int(progress.get("stars", 0))) * 0.1

static func pet_bonuses(state: Dictionary) -> Dictionary:
	var pet := pet_data(state)
	var scale := pet_growth_multiplier(state)
	return {
		"damage_bonus": float(pet["damageBonus"]) * scale,
		"damage_reduction": float(pet["damageReduction"]) * scale
	}

static func new_encounter(state: Dictionary) -> Dictionary:
	var wave := maxi(0, int(state.get("wave", 0)))
	var index := mini(ENEMIES.size() - 1, wave)
	var base: Dictionary = ENEMIES[index]
	var is_boss := (wave + 1) % ENEMIES.size() == 0
	var hp := int(base["hp"]) + wave * 65
	var atk := int(base["atk"]) + floori(float(wave) / 2.0)
	if is_boss:
		hp = roundi(float(hp) * BOSS_HP_MULTIPLIER)
		atk = roundi(float(atk) * BOSS_ATK_MULTIPLIER)
	return {
		"kind": "tower",
		"is_boss": is_boss,
		"wave": wave,
		"enemy": {"name": base["name"], "hp": hp, "max_hp": hp, "atk": atk},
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

static func _advance_turn(battle: Dictionary) -> void:
	battle["turn"] = int(battle["turn"]) + 1
	battle["skill_cooldown"] = maxi(0, int(battle["skill_cooldown"]) - 1)
	battle["pet_skill_cooldown"] = maxi(0, int(battle["pet_skill_cooldown"]) - 1)

static func _enemy_turn(state: Dictionary, battle: Dictionary, roll: float) -> int:
	var enemy: Dictionary = battle["enemy"]
	if int(enemy["hp"]) <= 0:
		battle["done"] = true
		return 0
	var effects: Array = battle["enemy_effects"]
	var freeze_index := -1
	for index in range(effects.size()):
		if effects[index]["type"] == "freeze" and int(effects[index]["turns"]) > 0:
			freeze_index = index
			break
	if freeze_index >= 0:
		effects.remove_at(freeze_index)
		battle["enemy_effects"] = effects
		battle["guard"] = 0.0
		battle["pet_guard"] = 0.0
		battle["weaken"] = 0.0
		battle["pet_weaken"] = 0.25
		battle["last_enemy_action"] = {"special": false, "enraged": false, "damage": 0, "frozen": true}
		battle["enemy_intent"] = "normal"
		return 0

	var special := int(battle["turn"]) > 0 and int(battle["turn"]) % 3 == 0
	var boss_mode := str(battle.get("kind", "")) == "boss"
	if boss_mode and not bool(battle.get("enraged", false)) and float(enemy["hp"]) <= float(enemy["max_hp"]) * 0.5:
		battle["enraged"] = true
	var enraged := boss_mode and bool(battle.get("enraged", false))
	var synergy := team_synergy(state)
	var passive := team_passives(state)
	var pet := pet_bonuses(state)
	var weakened := 1.0 - float(battle["pet_weaken"]) if float(battle["weaken"]) > 0.0 else 1.0
	var cursed := false
	for team_effect in battle.get("team_effects", []):
		if str(team_effect.get("type", "")) == "curse" and int(team_effect.get("turns", 0)) > 0:
			cursed = true
	var incoming_power := float(enemy["atk"]) * weakened * (1.25 if enraged else 1.0) * (1.6 if special else 1.0) * (1.15 if cursed else 1.0)
	incoming_power *= 0.75 + clampf(roll, 0.0, 1.0) * 0.5
	incoming_power *= 1.0 - float(pet["damage_reduction"])
	incoming_power *= 1.0 - float(synergy["damage_reduction"])
	incoming_power *= 1.0 - float(passive["damage_reduction"])
	incoming_power *= 1.0 - float(battle["guard"])
	incoming_power *= 1.0 - float(battle["pet_guard"])
	var incoming := maxi(1, roundi(incoming_power))
	battle["guard"] = 0.0
	battle["pet_guard"] = 0.0
	battle["weaken"] = 0.0
	battle["pet_weaken"] = 0.25
	battle["team_hp"] = maxf(0.0, float(battle["team_hp"]) - incoming)
	var applied_status: Dictionary = {}
	if boss_mode and special:
		var signatures := {
			"elder-dragon": {"type":"burn","label":"Queimadura","damage":4.0,"turns":2},
			"void-matriarch": {"type":"poison","label":"Veneno","damage":3.0,"turns":3},
			"orynth": {"type":"curse","label":"Maldição","damage":2.0,"turns":2}
		}
		var signature: Dictionary = signatures.get(str(battle.get("boss_id", "")), {})
		if not signature.is_empty():
			var active_effects: Array = battle["team_effects"]
			var merged := false
			for active in active_effects:
				if str(active.get("type", "")) == str(signature["type"]):
					active["turns"] = maxi(int(active["turns"]), int(signature["turns"]))
					active["damage"] = float(signature["damage"])
					merged = true
					break
			if not merged:
				active_effects.append(signature.duplicate(true))
			applied_status = signature.duplicate(true)
	battle["last_enemy_action"] = {"special": special, "enraged": enraged, "damage": incoming, "frozen": false, "applied_status": applied_status}
	battle["enemy_intent"] = "heavy" if (int(battle["turn"]) + 1) % 3 == 0 else "normal"
	return incoming

static func _restore_passive(state: Dictionary, battle: Dictionary) -> float:
	if float(battle["team_hp"]) <= 0.0:
		return 0.0
	var regen := float(team_passives(state)["regeneration"])
	var before := float(battle["team_hp"])
	battle["team_hp"] = minf(100.0, before + regen)
	return float(battle["team_hp"]) - before

static func _tick_team_effects(battle: Dictionary) -> float:
	var total := 0.0
	var active: Array = []
	for effect in battle["team_effects"]:
		var amount := minf(float(battle["team_hp"]), maxf(0.0, float(effect.get("damage", 0.0))))
		battle["team_hp"] = maxf(0.0, float(battle["team_hp"]) - amount)
		total += amount
		effect["turns"] = int(effect["turns"]) - 1
		if int(effect["turns"]) > 0:
			active.append(effect)
	battle["team_effects"] = active
	if total > 0.0 and float(battle["team_hp"]) <= 0.0:
		battle["done"] = true
	return total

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

static func _apply_enemy_effect(battle: Dictionary, effect: Dictionary) -> Dictionary:
	var effects: Array = battle["enemy_effects"]
	for existing in effects:
		if existing["type"] == effect["type"]:
			existing["turns"] = maxi(int(existing["turns"]), int(effect["turns"]))
			existing["damage"] = maxf(float(existing.get("damage", 0.0)), float(effect.get("damage", 0.0)))
			return existing.duplicate(true)
	effects.append(effect.duplicate(true))
	return effect.duplicate(true)

static func basic_attack(state: Dictionary, battle: Dictionary, damage_roll: float = 0.5, critical_roll: float = 0.99, enemy_roll: float = 0.5) -> Dictionary:
	if bool(battle["done"]):
		return {"error": "Batalha encerrada"}
	var power := team_power(state)
	if power <= 0:
		return {"error": "Equipe vazia: equipe ao menos um herói"}
	var status_damage := _tick_team_effects(battle)
	if bool(battle["done"]):
		return {"damage": 0, "incoming": 0, "won": false, "lost": true, "status_damage": status_damage}
	var enemy_status_damage := _tick_enemy_effects(battle)
	if bool(battle["done"]):
		return {"damage": 0, "incoming": 0, "won": true, "lost": false, "status_damage": status_damage, "enemy_status_damage": enemy_status_damage}
	var pet := pet_bonuses(state)
	var synergy := team_synergy(state)
	var passive := team_passives(state)
	var base_damage := (float(power) * 0.18 + clampf(damage_roll, 0.0, 1.0) * float(power) * 0.07)
	base_damage *= 1.0 + float(pet["damage_bonus"]) + float(synergy["damage_bonus"]) + float(passive["damage_bonus"])
	base_damage *= 1.0 + float(battle["damage_boost"])
	var critical := critical_roll > 1.0 - CRIT_CHANCE
	var damage := maxi(1, roundi(base_damage * (CRIT_MULTIPLIER if critical else 1.0)))
	var enemy: Dictionary = battle["enemy"]
	enemy["hp"] = maxi(0, int(enemy["hp"]) - damage)
	battle["damage_boost"] = 0.0
	_advance_turn(battle)
	var incoming := _enemy_turn(state, battle, enemy_roll) if int(enemy["hp"]) > 0 else 0
	var regenerated := _restore_passive(state, battle)
	if int(enemy["hp"]) == 0:
		battle["done"] = true
		battle["won"] = true
	elif float(battle["team_hp"]) <= 0.0:
		battle["done"] = true
	return {"damage": damage, "critical": critical, "incoming": incoming, "regenerated": regenerated, "won": bool(battle["won"]), "lost": bool(battle["done"]) and not bool(battle["won"]), "status_damage": status_damage, "enemy_status_damage": enemy_status_damage}

static func hero_skill(state: Dictionary, battle: Dictionary, enemy_roll: float = 0.5) -> Dictionary:
	if bool(battle["done"]):
		return {"error": "Batalha encerrada"}
	if int(battle["skill_cooldown"]) > 0:
		return {"error": "Habilidade em recarga"}
	var hero_id := ""
	for id in state.get("team", []):
		if id != null and not str(id).is_empty():
			hero_id = str(id)
			break
	var hero: Dictionary = HEROES.get(hero_id, {})
	if hero.is_empty() or hero_power(state, hero_id) <= 0:
		return {"error": "Equipe um herói para usar habilidade"}
	var power := float(hero["skillPower"])
	var kind := str(hero["skillType"])
	var status_damage := _tick_team_effects(battle)
	if bool(battle["done"]):
		return {"effect": "efeitos de status derrotaram a equipe", "damage": 0, "incoming": 0, "won": false, "lost": true, "status_damage": status_damage}
	var enemy_status_damage := _tick_enemy_effects(battle)
	if bool(battle["done"]):
		return {"effect": "sangramento derrotou o inimigo", "damage": 0, "incoming": 0, "won": true, "lost": false, "status_damage": status_damage, "enemy_status_damage": enemy_status_damage}
	var enemy: Dictionary = battle["enemy"]
	var damage := 0
	var effect := ""
	match kind:
		"heal":
			var before := float(battle["team_hp"])
			var amount := roundi(16.0 + power * 18.0)
			var healing := roundi(float(amount) * (1.0 + float(team_synergy(state)["healing_bonus"])))
			battle["team_hp"] = minf(100.0, before + healing)
			effect = "cura de %d%%" % roundi(float(battle["team_hp"]) - before)
		"guard":
			var reduction := minf(0.72, 0.35 + power * 0.3)
			battle["guard"] = reduction
			effect = "barreira reduz o próximo golpe em %d%%" % roundi(reduction * 100.0)
		"weaken":
			var reduction := minf(0.6, 0.2 + power * 0.3)
			battle["weaken"] = 1.0
			battle["pet_weaken"] = reduction
			effect = "enfraquece o próximo ataque inimigo em %d%%" % roundi(reduction * 100.0)
		"drain":
			damage = maxi(1, roundi((float(hero["atk"]) + float(hero_power(state, hero_id)) * 0.25) * (0.35 + power * 0.25)))
			enemy["hp"] = maxi(0, int(enemy["hp"]) - damage)
			var healed := mini(22, ceili(float(damage) * 0.08))
			battle["team_hp"] = minf(100.0, float(battle["team_hp"]) + healed)
			effect = "%d de dano e %d%% de cura" % [damage, healed]
		"focus":
			battle["damage_boost"] = minf(0.85, 0.25 + power * 0.5)
			effect = "próximo ataque recebe +%d%% de dano" % roundi(float(battle["damage_boost"]) * 100.0)
		"execute":
			var base := 0.5 + power * 0.4
			var multiplier := base * (1.5 if float(enemy["hp"]) <= float(enemy["max_hp"]) * 0.3 else 1.0)
			damage = maxi(1, roundi((float(hero["atk"]) + float(hero_power(state, hero_id)) * 0.25) * multiplier))
			enemy["hp"] = maxi(0, int(enemy["hp"]) - damage)
			effect = "%d de dano%s" % [damage, " · execução fortalecida" if multiplier > base else ""]
		"freeze", "bleed":
			damage = maxi(1, roundi((float(hero["atk"]) + float(hero_power(state, hero_id)) * 0.25) * (0.45 + power * 0.35)))
			enemy["hp"] = maxi(0, int(enemy["hp"]) - damage)
			if kind == "freeze":
				if bool(battle.get("is_boss", false)):
					effect = "%d de dano · chefe resistiu ao congelamento" % damage
				else:
					_apply_enemy_effect(battle, {"type": "freeze", "label": "Congelamento", "turns": 1, "damage": 0})
					effect = "%d de dano · congelamento por 1 ação" % damage
			else:
				var bleed_turns := 2 if bool(battle.get("is_boss", false)) else 3
				_apply_enemy_effect(battle, {"type": "bleed", "label": "Sangramento", "damage": 4, "turns": bleed_turns})
				effect = "%d de dano · sangramento (4%% PV/turno por %d turnos)" % [damage, bleed_turns]
		_:
			damage = maxi(1, roundi((float(hero["atk"]) + float(hero_power(state, hero_id)) * 0.25) * (0.45 + power * 0.35)))
			enemy["hp"] = maxi(0, int(enemy["hp"]) - damage)
			effect = "%d de dano" % damage
	_advance_turn(battle)
	battle["skill_cooldown"] = 3
	var incoming := _enemy_turn(state, battle, enemy_roll) if int(enemy["hp"]) > 0 else 0
	var regenerated := _restore_passive(state, battle)
	if int(enemy["hp"]) == 0:
		battle["done"] = true
		battle["won"] = true
	elif float(battle["team_hp"]) <= 0.0:
		battle["done"] = true
	return {"effect": effect, "damage": damage, "incoming": incoming, "regenerated": regenerated, "won": bool(battle["won"]), "lost": bool(battle["done"]) and not bool(battle["won"]), "status_damage": status_damage, "enemy_status_damage": enemy_status_damage}

static func pet_skill(state: Dictionary, battle: Dictionary, enemy_roll: float = 0.5) -> Dictionary:
	if bool(battle["done"]):
		return {"error": "Batalha encerrada"}
	if int(battle["pet_skill_cooldown"]) > 0:
		return {"error": "Habilidade do mascote em recarga"}
	var pet_id := str(state.get("active_pet", "wisp"))
	if not state.get("pets", []).has(pet_id) or not PETS.has(pet_id):
		return {"error": "Equipe um mascote desbloqueado"}
	var pet: Dictionary = PETS[pet_id]
	var growth := pet_growth_multiplier(state, pet_id)
	var skill_power := float(pet["skillPower"]) * growth
	var power := team_power(state)
	if power <= 0:
		return {"error": "Equipe vazia: equipe ao menos um herói"}
	var status_damage := _tick_team_effects(battle)
	if bool(battle["done"]):
		return {"effect": "efeitos de status derrotaram a equipe", "damage": 0, "incoming": 0, "won": false, "lost": true, "status_damage": status_damage}
	var enemy_status_damage := _tick_enemy_effects(battle)
	if bool(battle["done"]):
		return {"effect": "sangramento derrotou o inimigo", "damage": 0, "incoming": 0, "won": true, "lost": false, "status_damage": status_damage, "enemy_status_damage": enemy_status_damage}
	var enemy: Dictionary = battle["enemy"]
	var damage := 0
	var effect := ""
	match str(pet["skillType"]):
		"blast", "void":
			damage = maxi(1, roundi(float(power) * skill_power))
			enemy["hp"] = maxi(0, int(enemy["hp"]) - damage)
			effect = "%d de dano" % damage
			if pet["skillType"] == "void":
				battle["weaken"] = 1.0
				battle["pet_weaken"] = 0.25
				effect += " e próximo ataque inimigo enfraquecido em 25%"
		"siphon":
			damage = maxi(1, roundi(float(power) * skill_power))
			enemy["hp"] = maxi(0, int(enemy["hp"]) - damage)
			var before := float(battle["team_hp"])
			var healing := minf(35.0, 18.0 * growth)
			battle["team_hp"] = minf(100.0, before + healing)
			effect = "%d de dano e recuperou %d%% de integridade" % [damage, roundi(float(battle["team_hp"]) - before)]
		"guard":
			battle["pet_guard"] = minf(0.85, skill_power)
			effect = "próximo ataque reduzido em %d%%" % roundi(float(battle["pet_guard"]) * 100.0)
		"focus":
			battle["damage_boost"] = minf(0.85, skill_power)
			effect = "próximo ataque fortalecido em %d%%" % roundi(float(battle["damage_boost"]) * 100.0)
		"weaken":
			battle["weaken"] = 1.0
			battle["pet_weaken"] = minf(0.65, skill_power)
			effect = "próximo ataque inimigo enfraquecido em %d%%" % roundi(float(battle["pet_weaken"]) * 100.0)
		"heal":
			var before := float(battle["team_hp"])
			battle["team_hp"] = minf(100.0, before + minf(80.0, skill_power))
			effect = "recuperou %d%%" % roundi(float(battle["team_hp"]) - before)
		_:
			return {"error": "Habilidade do mascote inválida"}
	_advance_turn(battle)
	battle["pet_skill_cooldown"] = 4
	var incoming := _enemy_turn(state, battle, enemy_roll) if int(enemy["hp"]) > 0 else 0
	var regenerated := _restore_passive(state, battle)
	if int(enemy["hp"]) == 0:
		battle["done"] = true
		battle["won"] = true
	elif float(battle["team_hp"]) <= 0.0:
		battle["done"] = true
	return {"effect": effect, "damage": damage, "incoming": incoming, "regenerated": regenerated, "won": bool(battle["won"]), "lost": bool(battle["done"]) and not bool(battle["won"]), "status_damage": status_damage, "enemy_status_damage": enemy_status_damage}

static func claim_victory(state: Dictionary, battle: Dictionary) -> Dictionary:
	if str(battle.get("kind", "")) != "tower":
		return {"error": "Esta batalha não pertence à Torre."}
	var enemy: Dictionary = battle.get("enemy", {})
	if not bool(battle.get("done", false)) or not bool(battle.get("won", false)) or bool(battle.get("reward_claimed", false)) or enemy.is_empty() or int(enemy.get("hp", 1)) > 0:
		return {"error": "Vitória inválida ou recompensa já resgatada"}
	var wave := int(state.get("wave", 0))
	if int(battle.get("wave", -1)) != wave:
		return {"error": "O progresso da Torre mudou. Reabra a Torre antes de resgatar."}
	var reward_bonus := float(team_passives(state)["reward_bonus"])
	var multiplier := (1.0 + minf(5.0, float(wave) * 0.05)) * (1.0 + reward_bonus)
	var gold := roundi((100.0 + roundi(float(team_power(state)) * 0.1)) * multiplier)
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

static func upgrade_hero(state: Dictionary, hero_id: String) -> Dictionary:
	for hero in state.get("owned", []):
		if str(hero["id"]) == hero_id:
			if int(hero.get("level", 1)) >= MAX_HERO_LEVEL:
				return {"error": "Herói já está no nível máximo (%d)." % MAX_HERO_LEVEL}
			var cost := int(hero["level"]) * 100
			if int(state["gold"]) < cost:
				return {"error": "Ouro insuficiente"}
			state["gold"] = int(state["gold"]) - cost
			hero["level"] = int(hero["level"]) + 1
			return {"level": hero["level"], "cost": cost}
	return {"error": "Herói não encontrado"}

static func toggle_team_hero(state: Dictionary, hero_id: String) -> Dictionary:
	var owned := false
	for hero in state.get("owned", []):
		if str(hero["id"]) == hero_id:
			owned = true
			break
	if not owned:
		return {"error": "Herói não desbloqueado"}
	var team: Array = state["team"]
	var current_index := team.find(hero_id)
	if current_index >= 0:
		team[current_index] = null
		return {"equipped": false}
	var slot := team.find(null)
	if slot < 0:
		return {"error": "Equipe cheia"}
	team[slot] = hero_id
	return {"equipped": true}

static func unlock_pet(state: Dictionary, pet_id: String) -> Dictionary:
	var pet: Dictionary = PETS.get(pet_id, {})
	if pet.is_empty():
		return {"error": "Mascote não encontrado"}
	if state.get("pets", []).has(pet_id):
		return {"error": "Você já possui este mascote"}
	var costs := {"Comum": 150, "Incomum": 300, "Raro": 600, "Épico": 1200, "Lendário": 2500, "Mítico": 5000, "Secreto": 10000}
	var cost := int(costs.get(str(pet["rarity"]), 10000))
	if int(state["gold"]) < cost:
		return {"error": "Ouro insuficiente: necessário %d" % cost}
	state["gold"] = int(state["gold"]) - cost
	state["pets"].append(pet_id)
	state["pet_progress"][pet_id] = {"level": 1, "stars": 0}
	return {"cost": cost}

static func equip_pet(state: Dictionary, pet_id: String) -> Dictionary:
	if not state.get("pets", []).has(pet_id) or not PETS.has(pet_id):
		return {"error": "Mascote não desbloqueado"}
	state["active_pet"] = pet_id
	return {"equipped": true}

static func upgrade_pet(state: Dictionary, pet_id: String) -> Dictionary:
	if not state.get("pets", []).has(pet_id):
		return {"error": "Mascote não desbloqueado"}
	var progress: Dictionary = state["pet_progress"][pet_id]
	if int(progress["level"]) >= 20:
		return {"error": "Mascote já está no nível máximo"}
	var cost := int(progress["level"]) * 100
	if int(state["gold"]) < cost:
		return {"error": "Ouro insuficiente: necessário %d" % cost}
	state["gold"] = int(state["gold"]) - cost
	progress["level"] = int(progress["level"]) + 1
	return {"level": progress["level"], "cost": cost}

static func evolve_pet(state: Dictionary, pet_id: String) -> Dictionary:
	if not state.get("pets", []).has(pet_id):
		return {"error": "Mascote não desbloqueado"}
	var progress: Dictionary = state["pet_progress"][pet_id]
	if int(progress["level"]) < 20:
		return {"error": "O mascote precisa estar no nível 20 para evoluir"}
	if int(progress["stars"]) >= 5:
		return {"error": "Mascote já está na evolução máxima"}
	var multiplier := int(progress["stars"]) + 1
	var gold_cost := 500 * multiplier
	var essence_cost := 5 * multiplier
	if int(state["gold"]) < gold_cost:
		return {"error": "Ouro insuficiente: necessário %d" % gold_cost}
	if int(state["pet_essence"]) < essence_cost:
		return {"error": "Essência de mascote insuficiente: necessário %d" % essence_cost}
	state["gold"] = int(state["gold"]) - gold_cost
	state["pet_essence"] = int(state["pet_essence"]) - essence_cost
	progress["stars"] = int(progress["stars"]) + 1
	return {"stars": progress["stars"], "gold": gold_cost, "essence": essence_cost}

static func retreat(_battle: Dictionary) -> void:
	return
