extends SceneTree

const GameState = preload("res://scripts/game_state.gd")
const TowerRules = preload("res://scripts/tower_rules.gd")

func _initialize() -> void:
	_test_initial_team_and_enemy_scaling()
	_test_basic_attack_and_single_reward()
	_test_nonlethal_turn_and_bleed()
	_test_hero_and_pet_skills()
	_test_retreat_is_non_destructive()
	_test_defeat_has_no_reward()
	_test_save_backup_and_corrupt_recovery()
	print("Godot Tower regression: 7 groups passed.")
	quit()

func _test_initial_team_and_enemy_scaling() -> void:
	var state: Dictionary = GameState.fresh_state()
	assert(TowerRules.team_power(state) == 615, "Starting team power must match web reference (615).")
	var first := TowerRules.new_encounter(state)
	assert(first["enemy"]["name"] == "Lobo do Crepúsculo")
	assert(first["enemy"]["hp"] == 100)
	assert(first["enemy"]["atk"] == 9)
	state["wave"] = 5
	var later := TowerRules.new_encounter(state)
	assert(later["enemy"]["name"] == "Aracnídea Carmesim")
	assert(later["enemy"]["hp"] == 1255)
	assert(later["enemy"]["atk"] == 46)
	state["wave"] = 12
	var endless := TowerRules.new_encounter(state)
	assert(endless["enemy"]["name"] == "Orynth, Último dos Deuses")
	assert(endless["enemy"]["hp"] == 3980)
	assert(endless["enemy"]["atk"] == 126)

func _test_basic_attack_and_single_reward() -> void:
	var state: Dictionary = GameState.fresh_state()
	var battle := TowerRules.new_encounter(state)
	var result := TowerRules.basic_attack(state, battle, 0.0, 0.5, 0.5)
	assert(result["won"] == true, "The starting party's deterministic basic attack should defeat wave one.")
	assert(battle["done"] == true)
	assert(battle["turn"] == 1)
	var reward := TowerRules.claim_victory(state, battle)
	assert(reward["gold"] == 170)
	assert(reward["gems"] == 30)
	assert(state["wave"] == 1)
	assert(state["gold"] == 670)
	assert(state["gems"] == 530)
	var duplicate := TowerRules.claim_victory(state, battle)
	assert(duplicate.has("error"), "A reward must never be claimed twice.")
	assert(state["gold"] == 670 and state["gems"] == 530)
	var path := "user://tower_reward_persistence.json"
	var backup := "user://tower_reward_backup.json"
	var store := GameState.new()
	store.data = state.duplicate(true)
	assert(store.save_game(path, backup))
	var loaded := GameState.new()
	assert(loaded.load_game(path, backup)["wave"] == 1)
	assert(loaded.data["gold"] == 670 and loaded.data["gems"] == 530)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	if FileAccess.file_exists(backup):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(backup))

func _test_nonlethal_turn_and_bleed() -> void:
	var state: Dictionary = GameState.fresh_state()
	state["wave"] = 1
	var battle := TowerRules.new_encounter(state)
	var result := TowerRules.basic_attack(state, battle, 0.0, 0.5, 0.5)
	assert(result["damage"] == 115)
	assert(result["incoming"] == 13)
	assert(battle["enemy"]["hp"] == 85)
	assert(battle["team_hp"] == 87.01)
	assert(battle["turn"] == 1)

	state["team"] = ["crimson", "golem", "jade"]
	var bleed_battle := TowerRules.new_encounter(state)
	bleed_battle["enemy"]["hp"] = 10000
	bleed_battle["enemy"]["max_hp"] = 10000
	var skill := TowerRules.hero_skill(state, bleed_battle, 0.5)
	assert(skill["effect"].contains("sangramento"))
	var before_tick: int = bleed_battle["enemy"]["hp"]
	TowerRules.basic_attack(state, bleed_battle, 0.0, 0.5, 0.5)
	assert(bleed_battle["enemy"]["hp"] <= before_tick - 400)

func _test_hero_and_pet_skills() -> void:
	var state: Dictionary = GameState.fresh_state()
	var hero_battle := TowerRules.new_encounter(state)
	hero_battle["enemy"]["hp"] = 100000
	hero_battle["enemy"]["max_hp"] = 100000
	var hero_result := TowerRules.hero_skill(state, hero_battle, 0.5)
	assert(hero_result["effect"] == "cura de 0%")
	assert(hero_battle["turn"] == 1)
	assert(hero_battle["skill_cooldown"] == 3)
	assert(hero_battle["team_hp"] < 100.0)
	var blocked_hero := TowerRules.hero_skill(state, hero_battle, 0.5)
	assert(blocked_hero.has("error"), "Hero skill cooldown must be enforced.")

	var pet_battle := TowerRules.new_encounter(state)
	pet_battle["enemy"]["hp"] = 100000
	pet_battle["enemy"]["max_hp"] = 100000
	var pet_result := TowerRules.pet_skill(state, pet_battle, 0.5)
	assert(pet_result["damage"] == 677)
	assert(pet_battle["turn"] == 1)
	assert(pet_battle["pet_skill_cooldown"] == 4)
	var blocked_pet := TowerRules.pet_skill(state, pet_battle, 0.5)
	assert(blocked_pet.has("error"), "Pet skill cooldown must be enforced.")

func _test_retreat_is_non_destructive() -> void:
	var state: Dictionary = GameState.fresh_state()
	var before: Dictionary = state.duplicate(true)
	var battle := TowerRules.new_encounter(state)
	TowerRules.retreat(battle)
	assert(state == before, "Retreat must not change saved progress or resources.")

func _test_defeat_has_no_reward() -> void:
	var state: Dictionary = GameState.fresh_state()
	var battle := TowerRules.new_encounter(state)
	battle["enemy"]["hp"] = 100000
	battle["enemy"]["max_hp"] = 100000
	battle["enemy"]["atk"] = 10000
	battle["team_hp"] = 1.0
	var result := TowerRules.basic_attack(state, battle, 0.0, 0.5, 0.5)
	assert(result["lost"] == true)
	assert(battle["done"] == true)
	assert(state["wave"] == 0 and state["gold"] == 500 and state["gems"] == 500)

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
	assert(store.save_game(path, backup))
	store.data["wave"] = 6
	store.data["gold"] = 888
	assert(store.save_game(path, backup))
	var file := FileAccess.open(path, FileAccess.WRITE)
	assert(file != null)
	file.store_string("{broken-save")
	file.close()

	var restored := GameState.new()
	var recovered: Dictionary = restored.load_game(path, backup, corrupt)
	assert(recovered["wave"] == 5)
	assert(recovered["gold"] == 777)
	assert(FileAccess.get_file_as_string(corrupt) == "{broken-save")
	assert(JSON.parse_string(FileAccess.get_file_as_string(path))["wave"] == 5)

	for file_path in [path, backup, corrupt]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(file_path))
