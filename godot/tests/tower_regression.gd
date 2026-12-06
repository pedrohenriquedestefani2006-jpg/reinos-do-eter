extends SceneTree

const GameState = preload("res://scripts/game_state.gd")
const TowerRules = preload("res://scripts/tower_rules.gd")

var failures := 0

func _initialize() -> void:
	_test_initial_team_and_enemy_scaling()
	_test_basic_attack_and_single_reward()
	_test_nonlethal_turn_and_bleed()
	_test_hero_and_pet_skills()
	_test_retreat_is_non_destructive()
	_test_defeat_has_no_reward()
	_test_save_backup_and_corrupt_recovery()
	if failures > 0:
		push_error("Godot Tower regression failed: %d assertion(s)." % failures)
		quit(1)
		return
	print("Godot Tower regression: 7 groups passed, 0 failures.")
	quit(0)

func _check(condition: bool, message: String = "Assertion failed") -> void:
	if not condition:
		failures += 1
		push_error(message)

func _test_initial_team_and_enemy_scaling() -> void:
	var state: Dictionary = GameState.fresh_state()
	_check(TowerRules.team_power(state) == 615, "Starting team power must match web reference (615).")
	var first := TowerRules.new_encounter(state)
	_check(first["enemy"]["name"] == "Lobo do Crepúsculo")
	_check(first["enemy"]["hp"] == 100)
	_check(first["enemy"]["atk"] == 9)
	state["wave"] = 5
	var later := TowerRules.new_encounter(state)
	_check(later["enemy"]["name"] == "Aracnídea Carmesim")
	_check(later["enemy"]["hp"] == 1255)
	_check(later["enemy"]["atk"] == 46)
	state["wave"] = 12
	var endless := TowerRules.new_encounter(state)
	_check(endless["enemy"]["name"] == "Orynth, Último dos Deuses")
	_check(endless["enemy"]["hp"] == 3980)
	_check(endless["enemy"]["atk"] == 126)

func _test_basic_attack_and_single_reward() -> void:
	var state: Dictionary = GameState.fresh_state()
	var battle := TowerRules.new_encounter(state)
	var result := TowerRules.basic_attack(state, battle, 0.0, 0.5, 0.5)
	_check(result["won"] == true, "The starting party's deterministic basic attack should defeat wave one.")
	_check(battle["done"] == true)
	_check(battle["turn"] == 1)
	var reward := TowerRules.claim_victory(state, battle)
	_check(reward["gold"] == 170)
	_check(reward["gems"] == 30)
	_check(state["wave"] == 1)
	_check(state["gold"] == 670)
	_check(state["gems"] == 530)
	var duplicate := TowerRules.claim_victory(state, battle)
	_check(duplicate.has("error"), "A reward must never be claimed twice.")
	_check(state["gold"] == 670 and state["gems"] == 530)
	var path := "user://tower_reward_persistence.json"
	var backup := "user://tower_reward_backup.json"
	var store := GameState.new()
	store.data = state.duplicate(true)
	_check(store.save_game(path, backup))
	var loaded := GameState.new()
	_check(loaded.load_game(path, backup)["wave"] == 1)
	_check(loaded.data["gold"] == 670 and loaded.data["gems"] == 530)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	if FileAccess.file_exists(backup):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(backup))

func _test_nonlethal_turn_and_bleed() -> void:
	var state: Dictionary = GameState.fresh_state()
	state["wave"] = 1
	var battle := TowerRules.new_encounter(state)
	var result := TowerRules.basic_attack(state, battle, 0.0, 0.5, 0.5)
	_check(result["damage"] == 115)
	_check(result["incoming"] == 13)
	_check(battle["enemy"]["hp"] == 150, "Wave two HP must include the +65 progression scaling.")
	_check(is_equal_approx(float(battle["team_hp"]), 87.01))
	_check(battle["turn"] == 1)

	state["team"] = ["crimson", "golem", "jade"]
	var bleed_battle := TowerRules.new_encounter(state)
	bleed_battle["enemy"]["hp"] = 10000
	bleed_battle["enemy"]["max_hp"] = 10000
	var skill := TowerRules.hero_skill(state, bleed_battle, 0.5)
	_check(skill["effect"].contains("sangramento"))
	var before_tick: int = bleed_battle["enemy"]["hp"]
	TowerRules.basic_attack(state, bleed_battle, 0.0, 0.5, 0.5)
	_check(bleed_battle["enemy"]["hp"] <= before_tick - 400)

func _test_hero_and_pet_skills() -> void:
	var state: Dictionary = GameState.fresh_state()
	var hero_battle := TowerRules.new_encounter(state)
	hero_battle["enemy"]["hp"] = 100000
	hero_battle["enemy"]["max_hp"] = 100000
	var hero_result := TowerRules.hero_skill(state, hero_battle, 0.5)
	_check(hero_result["effect"] == "cura de 0%")
	_check(hero_battle["turn"] == 1)
	_check(hero_battle["skill_cooldown"] == 3)
	_check(hero_battle["team_hp"] < 100.0)
	var blocked_hero := TowerRules.hero_skill(state, hero_battle, 0.5)
	_check(blocked_hero.has("error"), "Hero skill cooldown must be enforced.")

	var pet_battle := TowerRules.new_encounter(state)
	pet_battle["enemy"]["hp"] = 100000
	pet_battle["enemy"]["max_hp"] = 100000
	var pet_result := TowerRules.pet_skill(state, pet_battle, 0.5)
	_check(pet_result["damage"] == 677)
	_check(pet_battle["turn"] == 1)
	_check(pet_battle["pet_skill_cooldown"] == 4)
	var blocked_pet := TowerRules.pet_skill(state, pet_battle, 0.5)
	_check(blocked_pet.has("error"), "Pet skill cooldown must be enforced.")

func _test_retreat_is_non_destructive() -> void:
	var state: Dictionary = GameState.fresh_state()
	var before: Dictionary = state.duplicate(true)
	var battle := TowerRules.new_encounter(state)
	TowerRules.retreat(battle)
	_check(state == before, "Retreat must not change saved progress or resources.")

func _test_defeat_has_no_reward() -> void:
	var state: Dictionary = GameState.fresh_state()
	var battle := TowerRules.new_encounter(state)
	battle["enemy"]["hp"] = 100000
	battle["enemy"]["max_hp"] = 100000
	battle["enemy"]["atk"] = 10000
	battle["team_hp"] = 1.0
	var result := TowerRules.basic_attack(state, battle, 0.0, 0.5, 0.5)
	_check(result["lost"] == true)
	_check(battle["done"] == true)
	_check(state["wave"] == 0 and state["gold"] == 500 and state["gems"] == 500)

func _test_save_backup_and_corrupt_recovery() -> void:
	var path := "user://tower_regression_save.json"
	var backup := "user://tower_regression_backup.json"
	var corrupt := "user://tower_regression_corrupt.json"
	for file_path in [path, backup, corrupt]:
		if FileAccess.file_exists(file_path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(file_path))

	var store := GameState.new()
	store.data["wave"] = 5
	store.data["gold"] = 777
	_check(store.save_game(path, backup))
	store.data["wave"] = 6
	store.data["gold"] = 888
	_check(store.save_game(path, backup))
	var file := FileAccess.open(path, FileAccess.WRITE)
	_check(file != null)
	file.store_string("{broken-save")
	file.close()

	var restored := GameState.new()
	var recovered: Dictionary = restored.load_game(path, backup, corrupt)
	_check(recovered["wave"] == 5)
	_check(recovered["gold"] == 777)
	_check(FileAccess.get_file_as_string(corrupt) == "{broken-save")
	_check(JSON.parse_string(FileAccess.get_file_as_string(path))["wave"] == 5)

	for file_path in [path, backup, corrupt]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(file_path))
