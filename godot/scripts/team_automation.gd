extends RefCounted
class_name EterTeamAutomation

const TowerRules = preload("res://scripts/tower_rules.gd")
const EquipmentRules = preload("res://scripts/equipment_rules.gd")
const EquipmentCatalog = preload("res://scripts/equipment_catalog.gd")

# Deterministic recommendation only: no state mutation, currency spending or RNG.
static func _team_effective_score(state: Dictionary) -> float:
	var power := float(TowerRules.team_power(state))
	var passive := TowerRules.team_passives(state)
	var synergy := TowerRules.team_synergy(state)
	var pet := TowerRules.pet_bonuses(state)
	var offense := float(passive["damage_bonus"]) + float(synergy["damage_bonus"]) + float(pet["damage_bonus"])
	var defense := float(passive["damage_reduction"]) + float(synergy["damage_reduction"]) + float(pet["damage_reduction"])
	return power * (1.0 + offense + defense * 0.8) + float(passive["regeneration"]) * 35.0 + float(synergy["healing_bonus"]) * 100.0 + float(passive["reward_bonus"]) * 40.0

# Greedy deterministic selection values team power together with the actual
# passive and role bonuses used by combat. It never changes the source save.
static func recommend_team(state: Dictionary, limit: int = 4) -> Dictionary:
	var candidates: Array = []
	var seen: Dictionary = {}
	for entry in state.get("owned", []):
		if not entry is Dictionary:
			continue
		var hero_id := str(entry.get("id", ""))
		if hero_id.is_empty() or seen.has(hero_id) or not TowerRules.HEROES.has(hero_id):
			continue
		seen[hero_id] = true
		candidates.append(hero_id)
	candidates.sort()
	if candidates.is_empty():
		return {"error":"Nenhum guardião válido está disponível."}
	var chosen: Array = []
	var remaining := candidates.duplicate()
	var slot_limit := mini(clampi(limit, 1, 4), candidates.size())
	for _slot in range(slot_limit):
		var best_id := ""
		var best_score := -INF
		for candidate_id in remaining:
			var preview := state.duplicate(true)
			preview["team"] = chosen.duplicate()
			preview["team"].append(candidate_id)
			var score := _team_effective_score(preview)
			if score > best_score or (is_equal_approx(score, best_score) and (best_id.is_empty() or candidate_id < best_id)):
				best_score = score
				best_id = candidate_id
		chosen.append(best_id)
		remaining.erase(best_id)
	while chosen.size() < 4:
		chosen.append(null)
	var preview_state := state.duplicate(true)
	preview_state["team"] = chosen.duplicate()
	var current_score := _team_effective_score(state)
	var recommended_score := _team_effective_score(preview_state)
	return {
		"team": chosen,
		"current_power": TowerRules.team_power(state),
		"recommended_power": TowerRules.team_power(preview_state),
		"power_delta": TowerRules.team_power(preview_state) - TowerRules.team_power(state),
		"current_score": current_score,
		"recommended_score": recommended_score,
		"score_delta": recommended_score - current_score,
		"synergy": TowerRules.team_synergy(preview_state),
		"passives": TowerRules.team_passives(preview_state)
	}

static func _pet_score(state: Dictionary, pet_id: String) -> float:
	var pet: Dictionary = TowerRules.PETS.get(pet_id, {})
	if pet.is_empty():
		return -INF
	var growth := TowerRules.pet_growth_multiplier(state, pet_id)
	var damage := float(pet.get("damageBonus", 0.0)) * growth
	var reduction := float(pet.get("damageReduction", 0.0)) * growth
	var passive_score := damage * 100.0 + reduction * 120.0
	var skill_score := 0.0
	match str(pet.get("skillType", "")):
		"heal": skill_score = 18.0 if float(TowerRules.team_passives(state)["regeneration"]) < 4.0 else 10.0
		"siphon": skill_score = 16.0
		"void": skill_score = 15.0
		"weaken": skill_score = 13.0
		"guard": skill_score = 12.0
		"focus": skill_score = 10.0
		"blast": skill_score = 9.0
	if damage < 0.05 and reduction < 0.05:
		skill_score += 3.0
	return passive_score + skill_score

static func recommend_pet(state: Dictionary) -> Dictionary:
	var owned: Array = []
	var seen: Dictionary = {}
	for raw_id in state.get("pets", []):
		var pet_id := str(raw_id)
		if TowerRules.PETS.has(pet_id) and not seen.has(pet_id):
			seen[pet_id] = true
			owned.append(pet_id)
	owned.sort()
	if owned.is_empty():
		return {"error":"Nenhum mascote desbloqueado está disponível."}
	var best_id := ""
	var best_score := -INF
	for pet_id in owned:
		var score := _pet_score(state, pet_id)
		if score > best_score or (is_equal_approx(score, best_score) and (best_id.is_empty() or pet_id < best_id)):
			best_score = score
			best_id = pet_id
	var current_id := str(state.get("active_pet", ""))
	return {
		"pet_id": best_id,
		"current_pet_id": current_id,
		"current_score": _pet_score(state, current_id),
		"recommended_score": best_score,
		"score_delta": best_score - _pet_score(state, current_id),
		"pet": TowerRules.PETS[best_id]
	}

# Selects the strongest owned piece per slot for one owned hero. The function
# only returns a plan; apply_gear_plan validates and applies it separately.
static func recommend_gear(state: Dictionary, hero_id: String) -> Dictionary:
	var owned_hero := false
	for entry in state.get("owned", []):
		if str(entry.get("id", "")) == hero_id:
			owned_hero = true
			break
	if not owned_hero:
		return {"error":"Herói não desbloqueado."}
	var plan: Dictionary = {}
	for slot in EquipmentCatalog.SLOTS:
		var best_uid := ""
		var best_score := -1.0
		for item in state.get("equipment", []):
			if not item is Dictionary:
				continue
			var uid := str(item.get("uid", ""))
			var definition: Dictionary = EquipmentRules.definition(str(item.get("itemId", "")))
			if uid.is_empty() or definition.is_empty() or str(definition.get("slot", "")) != slot:
				continue
			var level_scale := 1.0 + float(maxi(0, int(item.get("level", 1)) - 1)) * 0.12
			var score := float(int(definition.get("atk", 0)) + int(definition.get("hp", 0))) * level_scale
			if score > best_score or (is_equal_approx(score, best_score) and uid < best_uid):
				best_score = score
				best_uid = uid
		if not best_uid.is_empty():
			plan[slot] = best_uid
	return {"hero_id":hero_id,"slots":plan}

static func apply_gear_plan(state: Dictionary, plan: Dictionary) -> Dictionary:
	var hero_id := str(plan.get("hero_id", ""))
	var slots: Variant = plan.get("slots", {})
	if not slots is Dictionary:
		return {"error":"Plano de equipamento inválido."}
	var before := state.duplicate(true)
	for slot in slots.keys():
		if not EquipmentCatalog.SLOTS.has(str(slot)):
			return {"error":"Plano contém um espaço inválido."}
		var uid := str(slots[slot])
		var item := EquipmentRules.owned_item(state, uid)
		var definition: Dictionary = EquipmentRules.definition(str(item.get("itemId", "")))
		if item.is_empty() or definition.is_empty() or str(definition.get("slot", "")) != str(slot):
			return {"error":"Plano contém um equipamento inválido."}
	# Apply on a copy first so partial failure can never leak into the live save.
	var working := state.duplicate(true)
	for slot in slots.keys():
		var result := EquipmentRules.equip(working, hero_id, str(slots[slot]))
		if result.has("error"):
			return {"error":str(result["error"])}
	state.clear()
	state.merge(working, true)
	return {"hero_id":hero_id,"equipped_slots":slots.size(),"previous_state":before}
