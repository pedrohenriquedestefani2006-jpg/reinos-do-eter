extends SceneTree

const GameState = preload("res://scripts/game_state.gd")
const TowerRules = preload("res://scripts/tower_rules.gd")
const CampaignRules = preload("res://scripts/campaign_rules.gd")
const DungeonRules = preload("res://scripts/dungeon_rules.gd")
const TeamAutomation = preload("res://scripts/team_automation.gd")
const CombatAutomation = preload("res://scripts/combat_automation.gd")
const EquipmentRules = preload("res://scripts/equipment_rules.gd")

const PETS := ["wisp", "fox", "drake", "celestial"]
const FORMATIONS := ["starter", "raw_power", "tactical"]
const RNG_SEEDS := [101, 997, 2027, 4099, 8191, 16381, 32771, 65521, 131071, 262139, 524287, 1048573, 2097143, 4194301, 8388593, 16777213]
const BOSS_ENCOUNTERS := [
	{"mode":"tower","index":11},
	{"mode":"tower","index":23},
	{"mode":"campaign","index":4},
	{"mode":"campaign","index":8},
	{"mode":"campaign","index":12},
	{"mode":"dungeon","index":5}
]
# Hypothetical Tower-only what-if factors. These never alter production rules.
const TOWER_TUNING_VARIANTS := [
	{"id":"baseline","hp":1.0,"atk":1.0},
	{"id":"mild","hp":0.9,"atk":0.9},
	{"id":"moderate","hp":0.8,"atk":0.8},
	{"id":"strong","hp":0.7,"atk":0.7}
]
const PRESETS := [
	{"id":"starter","hero_level":1,"hero_stars":0,"pet_level":1,"pet_stars":0,"gear_level":1},
	{"id":"midgame","hero_level":10,"hero_stars":2,"pet_level":10,"pet_stars":2,"gear_level":10},
	{"id":"endgame","hero_level":25,"hero_stars":4,"pet_level":20,"pet_stars":5,"gear_level":20}
]
const GEAR_TIERS := {
	"common":["iron-sword","traveler-mail","lucky-charm"],
	"rare":["ember-blade","bastion-plate","moon-sigil"],
	"epic":["astral-edge","celestial-aegis","void-core"]
}
const DUNGEON_DAY := "2099-01-01"
const MAX_TURNS := 250
const EXPECTED_SCENARIOS := 20736

var failures := 0
var aggregate: Dictionary = {}

func _initialize() -> void:
	_run_benchmark()
	if failures > 0:
		push_error("Boss progression simulation: %d failure(s)." % failures)
		quit(1)
		return
	_print_report()
	print("Boss tuning simulation: %d deterministic scenarios across progression, real equipment and Tower-only what-if factors (%d repeated combat resolutions), 0 failures." % [EXPECTED_SCENARIOS, EXPECTED_SCENARIOS * 2])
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
		owned.append({"id":str(hero_id),"level":1,"stars":0,"ascension":0})
	state["owned"] = owned
	state["pets"] = PETS.duplicate()
	state["pet_progress"] = {}
	for id in PETS:
		state["pet_progress"][id] = {"level":1,"stars":0}
	state["active_pet"] = pet_id
	return state

func _team_variants(state: Dictionary) -> Dictionary:
	var variants: Dictionary = {"starter":state["team"].duplicate()}
	var ranked: Array = TowerRules.HEROES.keys()
	ranked.sort_custom(func(a, b):
		var pa := TowerRules.hero_power(state, str(a))
		var pb := TowerRules.hero_power(state, str(b))
		return pa > pb if pa != pb else str(a) < str(b)
	)
	variants["raw_power"] = [ranked[0], ranked[1], ranked[2], ranked[3]]
	var recommendation: Dictionary = TeamAutomation.recommend_team(state)
	_check(not recommendation.has("error"), "Tactical recommendation must produce a valid team.")
	variants["tactical"] = recommendation.get("team", [null,null,null,null])
	return variants

func _prepare_state(base: Dictionary, team: Array, preset: Dictionary, tier: String) -> Dictionary:
	var state: Dictionary = base.duplicate(true)
	state["team"] = team.duplicate()
	for hero in state["owned"]:
		hero["level"] = int(preset["hero_level"])
		hero["stars"] = int(preset["hero_stars"])
	var pet_id := str(state["active_pet"])
	state["pet_progress"][pet_id] = {"level":int(preset["pet_level"]),"stars":int(preset["pet_stars"])}
	state["gold"] = 1000000
	var items: Array = GEAR_TIERS[tier]
	for slot_index in range(items.size()):
		var hero_id := str(team[slot_index])
		var item_id := str(items[slot_index])
		var uid := "sim-%s-%s-%s" % [tier, hero_id, item_id]
		var forged: Dictionary = EquipmentRules.forge(state, item_id, uid)
		_check(not forged.has("error"), "Real forge rules must create %s: %s" % [item_id, str(forged.get("error",""))])
		if forged.has("error"):
			continue
		var equipped: Dictionary = EquipmentRules.equip(state, hero_id, uid)
		_check(not equipped.has("error"), "Real equip rules must equip %s to %s." % [item_id, hero_id])
		for _level in range(1, int(preset["gear_level"])):
			var upgraded: Dictionary = EquipmentRules.upgrade(state, uid)
			_check(not upgraded.has("error"), "Real upgrade rules must advance %s to level %d." % [item_id, int(preset["gear_level"])])
			if upgraded.has("error"):
				break
	var gear_total := 0.0
	for hero_id in team:
		if hero_id != null:
			gear_total += EquipmentRules.hero_gear_bonus(state, str(hero_id))
	_check(gear_total > 0.0, "Progression scenario must have real equipped gear contributing power.")
	return state

func _new_encounter(state: Dictionary, mode: String, index: int) -> Dictionary:
	match mode:
		"tower":
			state["wave"] = index
			return TowerRules.new_encounter(state)
		"campaign":
			state["stage"] = index
			return CampaignRules.new_encounter(state)
		"dungeon":
			state["dungeon"] = {"day":DUNGEON_DAY,"entries":0,"floor":index}
			return DungeonRules.new_encounter(state, DUNGEON_DAY)
	return {"error":"Unknown encounter mode: " + mode}

func _simulate(state: Dictionary, battle: Dictionary, seed_value: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var turns := 0
	var total_incoming := 0
	var starting_enemy_hp := int(battle["enemy"]["hp"])
	while not bool(battle["done"]) and turns < MAX_TURNS:
		var action := CombatAutomation.choose_action(state, battle)
		var damage_roll := rng.randf()
		var critical_roll := rng.randf()
		var enemy_roll := rng.randf()
		var result: Dictionary = {}
		match action:
			"hero_skill":
				result = TowerRules.hero_skill(state, battle, enemy_roll)
			"pet_skill":
				result = TowerRules.pet_skill(state, battle, enemy_roll)
			"attack":
				result = TowerRules.basic_attack(state, battle, damage_roll, critical_roll, enemy_roll)
			_:
				_check(false, "Automation returned an invalid action in a boss scenario.")
				break
		if result.has("error"):
			_check(false, "Boss combat action failed: " + str(result["error"]))
			break
		total_incoming += int(result.get("incoming", 0))
		turns += 1
	_check(turns < MAX_TURNS, "Boss encounter exceeded the safety turn cap.")
	return {
		"won":bool(battle.get("won",false)),
		"turns":turns,
		"remaining_hp":snappedf(float(battle.get("team_hp",0.0)),0.01),
		"incoming":total_incoming,
		"enemy_hp":int(battle["enemy"]["hp"]),
		"starting_enemy_hp":starting_enemy_hp,
		"is_boss":bool(battle.get("is_boss",false))
	}

func _record(key: String, result: Dictionary) -> void:
	if not aggregate.has(key):
		aggregate[key] = {"runs":0,"wins":0,"turns":0,"hp":0.0,"incoming":0}
	var row: Dictionary = aggregate[key]
	row["runs"] += 1
	row["wins"] += 1 if result["won"] else 0
	row["turns"] += int(result["turns"])
	row["hp"] += float(result["remaining_hp"])
	row["incoming"] += int(result["incoming"])

func _run_case(state: Dictionary, scenario: Dictionary, preset: Dictionary, tier: String, formation: String, tuning: Dictionary, seed_value: int) -> void:
	var case_state: Dictionary = state.duplicate(true)
	var battle: Dictionary = _new_encounter(case_state, str(scenario["mode"]), int(scenario["index"]))
	if str(scenario["mode"]) == "tower":
		var adjusted_hp := maxi(1, roundi(float(battle["enemy"]["hp"]) * float(tuning["hp"])))
		battle["enemy"]["hp"] = adjusted_hp
		battle["enemy"]["max_hp"] = adjusted_hp
		battle["enemy"]["atk"] = maxi(1, roundi(float(battle["enemy"]["atk"]) * float(tuning["atk"])))
	_check(bool(battle.get("is_boss",false)), "Progression matrix must only contain confirmed boss encounters.")
	if battle.has("error"):
		_check(false, "Boss encounter must initialize: " + str(battle["error"]))
		return
	if str(scenario["mode"]) == "dungeon":
		_check(int(case_state["dungeon"]["entries"]) == 1, "Dungeon boss simulation must reserve one daily entry.")
	var immutable_before := case_state.duplicate(true)
	var result := _simulate(case_state, battle, seed_value)
	_check(case_state == immutable_before, "Boss combat must not mutate progression state or currencies.")
	var repeat_state: Dictionary = immutable_before.duplicate(true)
	var repeat_battle: Dictionary = _new_encounter(repeat_state, str(scenario["mode"]), int(scenario["index"]))
	if str(scenario["mode"]) == "tower":
		var repeat_hp := maxi(1, roundi(float(repeat_battle["enemy"]["hp"]) * float(tuning["hp"])))
		repeat_battle["enemy"]["hp"] = repeat_hp
		repeat_battle["enemy"]["max_hp"] = repeat_hp
		repeat_battle["enemy"]["atk"] = maxi(1, roundi(float(repeat_battle["enemy"]["atk"]) * float(tuning["atk"])))
	var repeat_result := _simulate(repeat_state, repeat_battle, seed_value)
	_check(result == repeat_result, "Same boss/preset/gear/seed must reproduce identical combat results.")
	var key := "%s|%s|%s|%s|%s" % [str(scenario["mode"]),formation,str(preset["id"]),tier,str(tuning["id"])]
	_record(key,result)

func _run_benchmark() -> void:
	var total := 0
	for pet_index in range(PETS.size()):
		var pet_id: String = PETS[pet_index]
		var base := _base_state(pet_id)
		var variants := _team_variants(base)
		for formation_index in range(FORMATIONS.size()):
			var formation: String = FORMATIONS[formation_index]
			for preset_index in range(PRESETS.size()):
				var preset: Dictionary = PRESETS[preset_index]
				for tier_index in range(GEAR_TIERS.size()):
					var tier: String = ["common","rare","epic"][tier_index]
					var state := _prepare_state(base, variants[formation], preset, tier)
					var power := TowerRules.team_power(state)
					_check(power > 0, "Progressed and equipped team must have positive power.")
					for scenario_index in range(BOSS_ENCOUNTERS.size()):
						var scenario: Dictionary = BOSS_ENCOUNTERS[scenario_index]
						var tunings: Array = TOWER_TUNING_VARIANTS if str(scenario["mode"]) == "tower" else [TOWER_TUNING_VARIANTS[0]]
						for tuning_index in range(tunings.size()):
							var tuning: Dictionary = tunings[tuning_index]
							for seed_index in range(RNG_SEEDS.size()):
								var seed_value := int(RNG_SEEDS[seed_index]) + scenario_index * 100003 + pet_index * 1009 + formation_index * 101 + preset_index * 11 + tier_index * 3
								_run_case(state, scenario, preset, tier, formation, tuning, seed_value)
								total += 1
	_check(total == EXPECTED_SCENARIOS, "Expected %d progression scenarios, got %d." % [EXPECTED_SCENARIOS,total])

func _print_report() -> void:
	for mode in ["tower","campaign","dungeon"]:
		print("BOSS MODE: ",mode)
		for formation in FORMATIONS:
			for preset in PRESETS:
				for tier in ["common","rare","epic"]:
					var key := "%s|%s|%s|%s|baseline" % [mode,formation,str(preset["id"]),tier]
					var row: Dictionary = aggregate[key]
					var runs := float(row["runs"])
					print("%s | %s | %s | wins=%d/%d (%.1f%%) | avg_turns=%.2f | avg_hp=%.2f | avg_incoming=%.2f" % [
						formation,str(preset["id"]),tier,int(row["wins"]),int(row["runs"]),
						100.0*float(row["wins"])/runs,float(row["turns"])/runs,
						float(row["hp"])/runs,float(row["incoming"])/runs
					])
	print("TOWER WHAT-IF FACTORS (hypothetical only; production stats unchanged)")
	for tuning_index in range(1, TOWER_TUNING_VARIANTS.size()):
		var tuning: Dictionary = TOWER_TUNING_VARIANTS[tuning_index]
		print("TOWER FACTOR: ",str(tuning["id"])," hp=",str(tuning["hp"])," atk=",str(tuning["atk"]))
		for formation in FORMATIONS:
			for preset in PRESETS:
				for tier in ["common","rare","epic"]:
					var key := "tower|%s|%s|%s|%s" % [formation,str(preset["id"]),tier,str(tuning["id"])]
					var row: Dictionary = aggregate[key]
					var runs := float(row["runs"])
					print("%s | %s | %s | wins=%d/%d (%.1f%%) | avg_turns=%.2f | avg_hp=%.2f | avg_incoming=%.2f" % [
						formation,str(preset["id"]),tier,int(row["wins"]),int(row["runs"]),
						100.0*float(row["wins"])/runs,float(row["turns"])/runs,
						float(row["hp"])/runs,float(row["incoming"])/runs
					])
