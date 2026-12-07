extends SceneTree

const GameState = preload("res://scripts/game_state.gd")
const BossRules = preload("res://scripts/boss_rules.gd")
const TowerRules = preload("res://scripts/tower_rules.gd")

var failures := 0

func _initialize() -> void:
	_run()
	if failures == 0:
		print("Native boss regression: 3 boss encounters, unlock chain, enrage, signature status, rewards and save migration; 0 failures.")
		quit(0)
	else:
		push_error("Native boss regression: %d failure(s)." % failures)
		quit(1)

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func _run() -> void:
	var state: Dictionary = GameState.fresh_state()
	_check(state.has("boss_wins") and state.has("boss_clears"), "Fresh saves must initialize boss progression.")
	_check(BossRules.new_encounter(state, "unknown").has("error"), "Unknown boss IDs must be rejected.")
	_check(not BossRules.is_unlocked(state, "void-matriarch") and not BossRules.is_unlocked(state, "orynth"), "Later bosses must remain locked until the previous boss is cleared.")
	var empty_state: Dictionary = state.duplicate(true)
	empty_state["team"] = [null,null,null,null]
	_check(BossRules.new_encounter(empty_state, "elder-dragon").has("error"), "Boss battles must reject empty teams.")

	var battle: Dictionary = BossRules.new_encounter(state, "elder-dragon")
	_check(not battle.has("error") and battle["kind"] == "boss" and battle["is_boss"], "The first boss must initialize as a boss encounter.")
	_check(battle["enemy"]["hp"] == 1500 and battle["enemy"]["atk"] == 42, "Boss baseline stats must match the web catalog.")
	var first_turn := TowerRules.basic_attack(state, battle, 0.0, 0.99, 0.5)
	_check(not first_turn.has("error") and not battle["enraged"], "Boss should begin in its normal phase.")
	while int(battle["turn"]) < 3 and not bool(battle["done"]):
		TowerRules.basic_attack(state, battle, 0.0, 0.99, 0.5)
	_check(battle["last_enemy_action"].has("applied_status") and battle["last_enemy_action"]["applied_status"].get("type","") == "burn", "Elder Dragon special attack must apply its burn signature.")
	_check(not battle["team_effects"].is_empty(), "Boss signature effects must persist on the team.")
	battle["enemy"]["hp"] = 700
	battle["enemy"]["atk"] = 1
	battle["team_hp"] = 100.0
	battle["done"] = false
	battle["won"] = false
	TowerRules.basic_attack(state, battle, 0.0, 0.99, 0.5)
	_check(bool(battle["enraged"]) and bool(battle["last_enemy_action"]["enraged"]), "Boss must enter its enrage phase at or below 50% HP.")

	battle["enemy"]["hp"] = 0
	battle["done"] = true
	battle["won"] = true
	var before_gold := int(state["gold"])
	var reward := BossRules.claim_victory(state, battle)
	_check(not reward.has("error") and int(reward["gems"]) == 75 and int(reward["essence"]) == 5, "First boss victory must grant its configured rewards.")
	_check(int(state["boss_wins"]) == 1 and state["boss_clears"].has("elder-dragon") and int(state["gold"]) > before_gold, "Boss clear and gold must persist in progression state.")
	_check(BossRules.claim_victory(state, battle).has("error"), "Boss rewards must be single-claim.")
	_check(BossRules.is_unlocked(state, "void-matriarch"), "Defeating the Elder Dragon must unlock the Matriarch.")

	var second: Dictionary = BossRules.new_encounter(state, "void-matriarch")
	_check(not second.has("error") and int(second["enemy"]["hp"]) == 2600, "Matriarch must use its catalog stats.")
	second["turn"] = 2
	TowerRules.basic_attack(state, second, 0.0, 0.99, 0.5)
	_check(second["last_enemy_action"]["applied_status"].get("type","") == "poison", "Matriarch special attack must apply poison.")
	second["enemy"]["hp"] = 0
	second["done"] = true
	second["won"] = true
	_check(not BossRules.claim_victory(state, second).has("error"), "Matriarch victory must be claimable.")
	_check(BossRules.is_unlocked(state, "orynth"), "Defeating the Matriarch must unlock Orynth.")

	var third: Dictionary = BossRules.new_encounter(state, "orynth")
	_check(not third.has("error") and int(third["enemy"]["hp"]) == 4200, "Orynth must use its catalog stats.")
	third["turn"] = 2
	TowerRules.basic_attack(state, third, 0.0, 0.99, 0.5)
	_check(third["last_enemy_action"]["applied_status"].get("type","") == "curse", "Orynth special attack must apply curse.")
	var normalized: Dictionary = GameState.new()._normalize(state)
	_check(normalized["boss_clears"].size() == 2 and normalized["boss_wins"] == 2, "Boss progression must survive save normalization.")
	var legacy: Dictionary = GameState.new()._normalize({"schema_version":7,"gold":321,"wave":4})
	_check(legacy["schema_version"] == 8 and legacy["gold"] == 321 and legacy["boss_clears"].is_empty(), "Schema v7 saves must migrate without losing progress.")
