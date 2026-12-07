extends RefCounted
class_name EterTeamAutomation

const TowerRules = preload("res://scripts/tower_rules.gd")
const EquipmentRules = preload("res://scripts/equipment_rules.gd")
const EquipmentCatalog = preload("res://scripts/equipment_catalog.gd")

# Deterministic recommendation only: no state mutation, currency spending or RNG.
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
		candidates.append({"id": hero_id, "power": TowerRules.hero_power(state, hero_id)})
	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a["power"]) == int(b["power"]):
			return str(a["id"]) < str(b["id"])
		return int(a["power"]) > int(b["power"])
	)
	var chosen: Array = []
	for candidate in candidates:
		if chosen.size() >= clampi(limit, 1, 4):
			break
		chosen.append(str(candidate["id"]))
	if chosen.is_empty():
		return {"error":"Nenhum guardião válido está disponível."}
	while chosen.size() < 4:
		chosen.append(null)
	var preview_state := state.duplicate(true)
	preview_state["team"] = chosen.duplicate()
	var current_power := TowerRules.team_power(state)
	var recommended_power := TowerRules.team_power(preview_state)
	return {
		"team": chosen,
		"current_power": current_power,
		"recommended_power": recommended_power,
		"power_delta": recommended_power - current_power,
		"synergy": TowerRules.team_synergy(preview_state)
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
