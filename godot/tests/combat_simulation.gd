extends SceneTree

const GameState = preload("res://scripts/game_state.gd")
const TowerRules = preload("res://scripts/tower_rules.gd")
const CampaignRules = preload("res://scripts/campaign_rules.gd")
const DungeonRules = preload("res://scripts/dungeon_rules.gd")
const TeamAutomation = preload("res://scripts/team_automation.gd")
const CombatAutomation = preload("res://scripts/combat_automation.gd")

const TOWER_WAVES := [0, 5, 11, 12, 23]
const CAMPAIGN_STAGES := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]
const DUNGEON_FLOORS := [1, 2, 3, 4, 5]
const DUNGEON_DAY := "2099-01-01"
const PETS := ["wisp", "fox", "drake", "celestial"]
const FORMATIONS := ["starter", "raw_power", "tactical"]
const RNG_SEEDS := [101, 997, 2027, 4099, 8191, 16381, 32771, 65521]
const MAX_TURNS := 250
const ENCOUNTER_DEFINITIONS := 22
const EXPECTED_SCENARIOS := 2112

var failures := 0
var aggregate: Dictionary = {}

func _initialize() -> void:
	_run_benchmark()
	if failures > 0:
		push_error("Seeded multi-mode combat simulation: %d failure(s)." % failures)
		quit(1)
		return
	_print_report()
	print("Seeded multi-mode combat simulation: %d deterministic scenarios across %d fixed RNG seeds (%d repeated combat resolutions), 0 failures." % [EXPECTED_SCENARIOS, RNG_SEEDS.size(), EXPECTED_SCENARIOS * 2])
	quit(0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func _base_state(pet_id: String) -> Dictionary:
	var state: Dictionary = GameState.fresh_state()
	var ids: Array = TowerRules.HEROES.keys()
	ids.sort()
	var owned: Array = []
	for hero_id in ids:
		owned.append({"id":str(hero_id), "level":1, "stars":0, "ascension":0})
	state["owned"] = owned
	state["pets"] = PETS.duplicate()
	state["pet_progress"] = {}
	for id in PETS:
		state["pet_progress"][id] = {"level":1,"stars":0}
	state["active_pet"] = pet_id
	return state

func _team_variants(state: Dictionary) -> Dictionary:
	var variants: Dictionary = {}
	variants["starter"] = state["team"].duplicate()
	var ranked: Array = TowerRules.HEROES.keys()
	ranked.sort_custom(func(a, b):
		var pa := TowerRules.hero_power(state, str(a))
		var pb := TowerRules.hero_power(state, str(b))
		return pa > pb if pa != pb else str(a) < str(b)
	)
	variants["raw_power"] = [ranked[0], ranked[1], ranked[2], ranked[3]]
	var recommendation: Dictionary = TeamAutomation.recommend_team(state)
	_check(not recommendation.has("error"), "Tactical team recommendation must produce a valid team.")
	variants["tactical"] = recommendation.get("team", [null,null,null,null])
	return variants

func _new_encounter(state: Dictionary, mode: String, index: int) -> Dictionary:
	match mode:
		"tower":
			state["wave"] = index
			return TowerRules.new_encounter(state)
		"campaign":
			state["stage"] = index
			return CampaignRules.new_encounter(state)
		"dungeon":
			state["dungeon"] = {"day": DUNGEON_DAY, "entries": 0, "floor": index}
			return DungeonRules.new_encounter(state, DUNGEON_DAY)
	return {"error":"Unknown encounter mode: " + mode}

func _simulate(combat_state: Dictionary, battle: Dictionary, seed_value: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var turns := 0
	var total_damage := 0
	var total_incoming := 0
	var total_healing := 0.0
	var hero_actions := 0
	var pet_actions := 0
	var basic_attacks := 0
	var starting_enemy_hp := int(battle["enemy"]["hp"])
	while not bool(battle["done"]) and turns < MAX_TURNS:
		var before_enemy := int(battle["enemy"]["hp"])
		var before_hp := float(battle["team_hp"])
		var action := CombatAutomation.choose_action(combat_state, battle)
		# All three rolls are generated from the scenario seed. Passing them into
		# the production combat rules keeps the simulation reproducible without
		# replacing the game's real damage, critical, status or retaliation logic.
		var damage_roll := rng.randf()
		var critical_roll := rng.randf()
		var enemy_roll := rng.randf()
		var result: Dictionary = {}
		match action:
			"hero_skill":
				hero_actions += 1
				result = TowerRules.hero_skill(combat_state, battle, enemy_roll)
			"pet_skill":
				pet_actions += 1
				result = TowerRules.pet_skill(combat_state, battle, enemy_roll)
			"attack":
				basic_attacks += 1
				result = TowerRules.basic_attack(combat_state, battle, damage_roll, critical_roll, enemy_roll)
			_:
				_check(false, "Automation returned an invalid action during a live encounter.")
				break
		if result.has("error"):
			_check(false, "Combat action failed: " + str(result["error"]))
			break
		total_damage += maxi(0, before_enemy - int(battle["enemy"]["hp"]))
		total_incoming += int(result.get("incoming", 0))
		total_healing += maxf(0.0, float(battle["team_hp"]) - before_hp)
		turns += 1
	_check(turns < MAX_TURNS, "Encounter exceeded the safety turn cap.")
	return {
		"won":bool(battle.get("won", false)),
		"turns":turns,
		"remaining_hp":snappedf(float(battle.get("team_hp", 0.0)), 0.01),
		"damage":total_damage,
		"incoming":total_incoming,
		"healing":snappedf(total_healing, 0.01),
		"enemy_hp":int(battle["enemy"]["hp"]),
		"starting_enemy_hp":starting_enemy_hp,
		"hero_actions":hero_actions,
		"pet_actions":pet_actions,
		"basic_attacks":basic_attacks,
		"is_boss":bool(battle.get("is_boss", false))
	}

func _record(mode: String, formation: String, result: Dictionary) -> void:
	var key := mode + "|" + formation
	if not aggregate.has(key):
		aggregate[key] = {"runs":0,"wins":0,"boss_runs":0,"boss_wins":0,"turns":0,"hp":0.0,"damage":0,"incoming":0,"healing":0.0,"hero_actions":0,"pet_actions":0,"basic_attacks":0}
	var row: Dictionary = aggregate[key]
	row["runs"] += 1
	row["wins"] += 1 if result["won"] else 0
	row["turns"] += int(result["turns"])
	row["hp"] += float(result["remaining_hp"])
	row["damage"] += int(result["damage"])
	row["incoming"] += int(result["incoming"])
	row["healing"] += float(result["healing"])
	row["hero_actions"] += int(result["hero_actions"])
	row["pet_actions"] += int(result["pet_actions"])
	row["basic_attacks"] += int(result["basic_attacks"])
	if bool(result["is_boss"]):
		row["boss_runs"] += 1
		row["boss_wins"] += 1 if result["won"] else 0

func _run_case(mode: String, index: int, pet_id: String, formation: String, variants: Dictionary, base_state: Dictionary, seed_value: int) -> void:
	var case_state: Dictionary = base_state.duplicate(true)
	case_state["team"] = variants[formation].duplicate()
	var battle: Dictionary = _new_encounter(case_state, mode, index)
	_check(not battle.has("error"), "%s encounter %d must initialize." % [mode, index])
	if battle.has("error"):
		return
	if mode == "dungeon":
		_check(int(case_state["dungeon"]["entries"]) == 1, "Dungeon benchmark must reserve exactly one normal entry.")
	var immutable_before := case_state.duplicate(true)
	var result := _simulate(case_state, battle, seed_value)
	_check(case_state == immutable_before, "Combat resolution must not mutate the save state, progression or balances.")
	var repeat_state: Dictionary = immutable_before.duplicate(true)
	var repeat_battle: Dictionary = _new_encounter(repeat_state, mode, index)
	var repeat := _simulate(repeat_state, repeat_battle, seed_value)
	_check(result == repeat, "Fixed %s inputs and RNG seed %d must reproduce identical results." % [mode, seed_value])
	_record(mode, formation, result)

func _run_benchmark() -> void:
	var scenarios: Array = []
	for wave in TOWER_WAVES:
		scenarios.append({"mode":"tower","index":wave})
	for stage in CAMPAIGN_STAGES:
		scenarios.append({"mode":"campaign","index":stage})
	for floor_number in DUNGEON_FLOORS:
		scenarios.append({"mode":"dungeon","index":floor_number})
	_check(scenarios.size() == ENCOUNTER_DEFINITIONS, "Expected %d mode/encounter definitions." % ENCOUNTER_DEFINITIONS)
	var total := 0
	for pet_id in PETS:
		var state := _base_state(pet_id)
		var variants := _team_variants(state)
		for scenario in scenarios:
			for formation_index in range(FORMATIONS.size()):
				var formation: String = FORMATIONS[formation_index]
				for seed_index in range(RNG_SEEDS.size()):
					var seed_value := int(RNG_SEEDS[seed_index]) + (total * 31) + (formation_index * 7) + seed_index
					_run_case(str(scenario["mode"]), int(scenario["index"]), pet_id, formation, variants, state, seed_value)
					total += 1
	_check(total == EXPECTED_SCENARIOS, "Expected exactly %d seeded scenarios, got %d." % [EXPECTED_SCENARIOS, total])

func _print_report() -> void:
	for mode in ["tower", "campaign", "dungeon"]:
		print("MODE: ", mode)
		for formation in FORMATIONS:
			var row: Dictionary = aggregate[mode + "|" + formation]
			var runs := float(row["runs"])
			var boss_text := "boss=%d/%d" % [int(row["boss_wins"]), int(row["boss_runs"])]
			print("%s | wins=%d/%d (%.1f%%) | %s | avg_turns=%.2f | avg_hp=%.2f | avg_damage=%.2f | avg_incoming=%.2f | avg_healing=%.2f | actions(hero/pet/basic)=%d/%d/%d" % [
				formation, int(row["wins"]), int(row["runs"]), 100.0 * float(row["wins"])/runs, boss_text,
				float(row["turns"])/runs, float(row["hp"])/runs,
				float(row["damage"])/runs, float(row["incoming"])/runs,
				float(row["healing"])/runs, int(row["hero_actions"]),
				int(row["pet_actions"]), int(row["basic_attacks"])
			])
