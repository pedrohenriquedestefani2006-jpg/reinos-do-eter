extends SceneTree
const GameState = preload("res://scripts/game_state.gd")
const TowerRules = preload("res://scripts/tower_rules.gd")
const EquipmentRules = preload("res://scripts/equipment_rules.gd")
var failures := 0
func _initialize() -> void:
	_run()
	if failures == 0:
		print("Native inventory progression: forge, equipment slots, gear power, pet unlock, equip, level 20 and five evolutions; 0 failures.")
		quit(0)
	else:
		push_error("Native inventory progression: %d failure(s)." % failures)
		quit(1)
func _check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)
func _run() -> void:
	var state: Dictionary = GameState.fresh_state()
	state["gold"] = 100000
	state["pet_essence"] = 100
	var base_power := TowerRules.hero_power(state, "golem")
	var forged := EquipmentRules.forge(state, "iron-sword", "gear-iron-1")
	_check(not forged.has("error") and int(state["gold"]) == 99820, "Forge must spend the catalog cost and add one owned item.")
	_check(EquipmentRules.forge(state, "iron-sword", "gear-duplicate").has("error"), "Duplicate gear forge must be rejected.")
	var equipped := EquipmentRules.equip(state, "golem", "gear-iron-1")
	_check(not equipped.has("error") and EquipmentRules.hero_gear_bonus(state, "golem") > 0.0, "Equipped weapon must contribute to hero power.")
	_check(TowerRules.hero_power(state, "golem") > base_power, "Hero power must include equipped gear bonuses.")
	var moved := EquipmentRules.equip(state, "crimson", "gear-iron-1")
	_check(not moved.has("error") and EquipmentRules.hero_gear_bonus(state, "golem") == 0.0 and EquipmentRules.hero_gear_bonus(state, "crimson") > 0.0, "One gear item must not occupy the same slot on two heroes.")
	var upgraded := EquipmentRules.upgrade(state, "gear-iron-1")
	_check(not upgraded.has("error") and int(EquipmentRules.owned_item(state, "gear-iron-1")["level"]) == 2, "Gear upgrade must raise item level.")
	_check(EquipmentRules.hero_gear_bonus(state, "crimson") > 12.0, "Gear upgrade must scale its stat bonus.")
	var locked_equip := EquipmentRules.equip(state, "unknown-hero", "gear-iron-1")
	_check(locked_equip.has("error"), "Gear must not be assigned to an unowned hero.")
	var fox := TowerRules.unlock_pet(state, "fox")
	_check(not fox.has("error") and state["pets"].has("fox"), "Pet unlock must add the catalog pet to the collection.")
	var fox_cost := int(fox.get("cost", -1))
	_check(fox_cost == 600, "Rare pet unlock must use the configured 600-gold cost.")
	_check(not TowerRules.equip_pet(state, "fox").has("error") and str(state["active_pet"]) == "fox", "Owned pet must become the active companion.")
	var pet_power_before := float(TowerRules.pet_growth_multiplier(state, "fox"))
	for i in range(19):
		var result := TowerRules.upgrade_pet(state, "fox")
		_check(not result.has("error"), "Pet level-up %d must succeed with sufficient gold." % (i + 2))
	_check(int(state["pet_progress"]["fox"]["level"]) == 20, "Pet progression must reach level 20.")
	var max_level_gold := int(state["gold"])
	_check(TowerRules.upgrade_pet(state, "fox").has("error") and int(state["gold"]) == max_level_gold, "Level 20 pet must reject further upgrades without spending gold.")
	for star in range(5):
		var evolution := TowerRules.evolve_pet(state, "fox")
		_check(not evolution.has("error") and int(state["pet_progress"]["fox"]["stars"]) == star + 1, "Pet evolution %d must consume resources and add one star." % (star + 1))
	_check(TowerRules.evolve_pet(state, "fox").has("error"), "Five-star pet must reject another evolution.")
	_check(float(TowerRules.pet_growth_multiplier(state, "fox")) > pet_power_before, "Pet levels and evolution must improve its growth multiplier.")
	var no_essence: Dictionary = GameState.fresh_state()
	no_essence["pets"] = ["fox"]
	no_essence["pet_progress"] = {"fox":{"level":20,"stars":0}}
	no_essence["gold"] = 5000
	var gold_before := int(no_essence["gold"])
	_check(TowerRules.evolve_pet(no_essence, "fox").has("error") and int(no_essence["gold"]) == gold_before, "Failed evolution must not partially consume gold when essence is missing.")
