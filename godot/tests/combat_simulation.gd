extends SceneTree

const GameState = preload("res://scripts/game_state.gd")
const TowerRules = preload("res://scripts/tower_rules.gd")
const TeamAutomation = preload("res://scripts/team_automation.gd")
const CombatAutomation = preload("res://scripts/combat_automation.gd")

const WAVES := [0, 5, 11, 12, 23]
const PETS := ["wisp", "fox", "drake", "celestial"]
const MAX_TURNS := 250

var failures := 0
var aggregate: Dictionary = {}

func _initialize() -> void:
	_run_benchmark()
	if failures > 0:
		push_error("Combat simulation: %d failure(s)." % failures)
		quit(1)
		return
	_print_report()
	print("Combat simulation: 60 deterministic encounters, 0 failures.")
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
	var current: Array = state["team"].duplicate()
	variants["starter"] = current
	var ranked: Array = TowerRules.HEROES.keys()
	ranked.sort_custom(func(a, b):
		var pa := TowerRules.hero_power(state, str(a))
		var pb := TowerRules.hero_power(state, str(b))
		return pa > pb if pa != pb else str(a) < str(b)
	)
	var power_team: Array = [ranked[0], ranked[1], ranked[2], ranked[3]]
	variants["raw_power"] = power_team
	var recommendation: Dictionary = TeamAutomation.recommend_team(state)
	_check(not recommendation.has("error"), "Tactical team recommendation must produce a valid team.")
	variants["tactical"] = recommendation.get("team", [null,null,null,null])
	return variants

func _simulate(state: Dictionary, wave: int) -> Dictionary:
	var combat_state: Dictionary = state.duplicate(true)
	combat_state["wave"] = wave
	var battle: Dictionary = TowerRules.new_encounter(combat_state)
	var starting_enemy_hp := int(battle["enemy"]["hp"])
	var turns := 0
	var total_damage := 0
	var total_incoming := 0
	var total_healing := 0.0
	while not bool(battle["done"]) and turns < MAX_TURNS:
		var before_enemy := int(battle["enemy"]["hp"])
		var before_hp := float(battle["team_hp"])
		var action := CombatAutomation.choose_action(combat_state, battle)
		var result: Dictionary = {}
		match action:
			"hero_skill":
				result = TowerRules.hero_skill(combat_state, battle, 0.5)
			"pet_skill":
				result = TowerRules.pet_skill(combat_state, battle, 0.5)
			"attack":
				result = TowerRules.basic_attack(combat_state, battle, 0.5, 0.99, 0.5)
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
		"starting_enemy_hp":starting_enemy_hp
	}

func _run_benchmark() -> void:
	for pet_id in PETS:
		var state := _base_state(pet_id)
		var variants := _team_variants(state)
		for wave in WAVES:
			for variant_name in ["starter", "raw_power", "tactical"]:
				var case_state: Dictionary = state.duplicate(true)
				case_state["team"] = variants[variant_name].duplicate()
				var immutable_before := case_state.duplicate(true)
				var result := _simulate(case_state, wave)
				_check(case_state == immutable_before, "Combat simulation must not mutate save state or currencies.")
				var repeat := _simulate(case_state.duplicate(true), wave)
				_check(result == repeat, "Fixed combat inputs must reproduce identical results.")
				var key := str(variant_name)
				if not aggregate.has(key):
					aggregate[key] = {"runs":0,"wins":0,"turns":0,"hp":0.0,"damage":0,"incoming":0,"healing":0.0}
				aggregate[key]["runs"] += 1
				aggregate[key]["wins"] += 1 if result["won"] else 0
				aggregate[key]["turns"] += int(result["turns"])
				aggregate[key]["hp"] += float(result["remaining_hp"])
				aggregate[key]["damage"] += int(result["damage"])
				aggregate[key]["incoming"] += int(result["incoming"])
				aggregate[key]["healing"] += float(result["healing"])

func _print_report() -> void:
	print("Waves tested: ", WAVES, " | pets: ", PETS)
	for key in ["starter", "raw_power", "tactical"]:
		var row: Dictionary = aggregate[key]
		var runs := float(row["runs"])
		print("%s | wins=%d/%d | avg_turns=%.2f | avg_hp=%.2f | avg_damage=%.2f | avg_incoming=%.2f | avg_healing=%.2f" % [
			key, int(row["wins"]), int(row["runs"]), float(row["turns"])/runs,
			float(row["hp"])/runs, float(row["damage"])/runs,
			float(row["incoming"])/runs, float(row["healing"])/runs
		])
