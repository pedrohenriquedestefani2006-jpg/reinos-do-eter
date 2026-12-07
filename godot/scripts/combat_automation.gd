extends RefCounted
class_name EterCombatAutomation

const TowerRules = preload("res://scripts/tower_rules.gd")

# Returns one safe action for the current turn. It never spends currencies or
# changes progression; it only chooses among the combat actions already available.
static func choose_action(state: Dictionary, battle: Dictionary) -> String:
	if battle.is_empty() or bool(battle.get("done", false)):
		return "none"
	var team_hp := float(battle.get("team_hp", 100.0))
	var enemy: Dictionary = battle.get("enemy", {})
	if enemy.is_empty() or int(enemy.get("hp", 0)) <= 0:
		return "none"

	var hero: Dictionary = TowerRules.hero_data(state)
	var hero_kind := str(hero.get("skillType", "strike"))
	if int(battle.get("skill_cooldown", 0)) <= 0:
		if hero_kind != "heal" or team_hp <= 72.0:
			if hero_kind != "guard" and hero_kind != "weaken" or team_hp <= 88.0:
				return "hero_skill"

	var pet_id := str(state.get("active_pet", ""))
	var pets: Array = state.get("pets", [])
	var pet: Dictionary = TowerRules.pet_data(state)
	var pet_kind := str(pet.get("skillType", ""))
	if pets.has(pet_id) and int(battle.get("pet_skill_cooldown", 0)) <= 0:
		if pet_kind == "heal" and team_hp <= 78.0:
			return "pet_skill"
		if pet_kind in ["guard", "weaken"] and team_hp <= 88.0:
			return "pet_skill"
		if pet_kind == "focus" and float(battle.get("damage_boost", 0.0)) <= 0.0:
			return "pet_skill"
		if pet_kind in ["blast", "siphon", "void"]:
			return "pet_skill"

	return "attack"
