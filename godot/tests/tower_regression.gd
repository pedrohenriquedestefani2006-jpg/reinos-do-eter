extends SceneTree

const GameState = preload("res://scripts/game_state.gd")
const TowerRules = preload("res://scripts/tower_rules.gd")
const GachaRules = preload("res://scripts/gacha_rules.gd")
const WebSaveImporter = preload("res://scripts/web_save_importer.gd")
const EquipmentRules = preload("res://scripts/equipment_rules.gd")
const EquipmentCatalog = preload("res://scripts/equipment_catalog.gd")
const CampaignRules = preload("res://scripts/campaign_rules.gd")
const DungeonRules = preload("res://scripts/dungeon_rules.gd")
const TowerCatalog = preload("res://scripts/tower_catalog.gd")
const CombatAutomation = preload("res://scripts/combat_automation.gd")
const TeamAutomation = preload("res://scripts/team_automation.gd")

var failures := 0
var groups_passed := 0

func _initialize() -> void:
	_test_full_catalog()
	_test_gacha_catalog_integrity()
	_test_hero_level_cap()
	_test_combat_automation_decisions()
	_test_team_and_gear_automation()
	_test_native_summon_parity()
	_test_web_save_import()
	_test_native_equipment_and_forge()
	_test_initial_state_and_web_parity()
	_test_enemy_scaling()
	_test_basic_attack_reward_and_save()
	_test_all_hero_skill_types()
	_test_boss_status_resistance()
	_test_all_pet_skill_types()
	_test_hero_and_team_management()
	_test_pet_unlock_growth_and_evolution()
	_test_retreat_and_defeat()
	_test_legacy_save_migration()
	_test_save_backup_and_corrupt_recovery()
	_test_campaign_progression_rewards_and_save()
	_test_dungeon_daily_entries_rewards_and_persistence()
	if failures > 0:
		push_error("Godot Tower regression failed: %d assertion(s) across %d groups." % [failures, groups_passed])
		quit(1)
		return
	print("Godot Tower regression: %d groups passed, 0 failures." % groups_passed)
	quit(0)

func _check(condition: bool, message: String = "Assertion failed") -> void:
	if not condition:
		failures += 1
		push_error(message)

func _group_done() -> void:
	groups_passed += 1

func _test_combat_automation_decisions() -> void:
	var state: Dictionary = GameState.fresh_state()
	var battle: Dictionary = TowerRules.new_encounter(state)
	var balances := [int(state["gold"]), int(state["gems"]), int(state["tickets"])]
	_check(CombatAutomation.choose_action(state, battle) == "pet_skill", "At full health, automation must skip the starter hero heal and use the available offensive pet skill.")
	battle["pet_skill_cooldown"] = 4
	_check(CombatAutomation.choose_action(state, battle) == "attack", "Automation must fall back to a basic attack when no useful skill is ready.")
	battle["team_hp"] = 60.0
	_check(CombatAutomation.choose_action(state, battle) == "hero_skill", "Automation must prioritize a ready team heal when health is critically low.")
	battle["done"] = true
	_check(CombatAutomation.choose_action(state, battle) == "none", "Automation must never act after an encounter ends.")
	_check(balances == [int(state["gold"]), int(state["gems"]), int(state["tickets"])], "Combat automation must not spend player currencies.")
	_group_done()


func _test_team_and_gear_automation() -> void:
	var state: Dictionary = GameState.fresh_state()
	state["owned"][0]["level"] = 99
	state["owned"][0]["stars"] = 5
	state["owned"][0]["ascension"] = 3
	state["owned"].append({"id":"lion","level":5,"stars":1,"ascension":0})
	var before := state.duplicate(true)
	var recommendation := TeamAutomation.recommend_team(state)
	_check(not recommendation.has("error") and recommendation["team"].size() == 4, "Team assistant must recommend four valid party slots.")
	_check(recommendation.has("recommended_score") and recommendation.has("passives") and recommendation.has("synergy"), "Team preview must expose combat score, passives and role synergy.")
	_check(state == before, "Team recommendation must be preview-only and never mutate the save.")
	var no_owned: Dictionary = GameState.fresh_state()
	no_owned["owned"] = []
	_check(TeamAutomation.recommend_team(no_owned).has("error"), "Team assistant must reject an empty roster.")
	var pet_state: Dictionary = GameState.fresh_state()
	pet_state["pets"] = ["wisp", "fox", "drake", "celestial"]
	pet_state["pet_progress"] = {"wisp":{"level":1,"stars":0},"fox":{"level":1,"stars":0},"drake":{"level":1,"stars":0},"celestial":{"level":1,"stars":0}}
	var pet_before := pet_state.duplicate(true)
	var pet_preview := TeamAutomation.recommend_pet(pet_state)
	_check(not pet_preview.has("error") and str(pet_preview["pet_id"]) == "celestial", "Pet recommendation must value defensive passive and team heal utility.")
	_check(pet_state == pet_before, "Pet recommendation must not mutate player state.")
	pet_state["pets"] = []
	_check(TeamAutomation.recommend_pet(pet_state).has("error"), "Pet recommendation must reject an empty owned pet list.")
	state["equipment"] = [
		{"uid":"sword-weak","itemId":"iron-sword","level":1},
		{"uid":"sword-strong","itemId":"astral-edge","level":4},
		{"uid":"armor-best","itemId":"celestial-aegis","level":2},
		{"uid":"relic-best","itemId":"void-core","level":1}
	]
	var gear_plan := TeamAutomation.recommend_gear(state, "golem")
	_check(not gear_plan.has("error") and gear_plan["slots"].size() == 3, "Gear assistant must recommend the best owned item for each available slot.")
	_check(str(gear_plan["slots"]["weapon"]) == "sword-strong", "Gear assistant must compare item stats and upgrade levels.")
	var balances := [int(state["gold"]), int(state["gems"]), int(state["tickets"])]
	var applied := TeamAutomation.apply_gear_plan(state, gear_plan)
	_check(not applied.has("error") and applied["equipped_slots"] == 3, "Valid gear plan must equip all three slots.")
	_check(state["equipped"]["golem"].size() == 3, "Gear plan must assign weapon, armor and relic.")
	_check(balances == [int(state["gold"]), int(state["gems"]), int(state["tickets"])], "Gear automation must never spend currencies.")
	var invalid_plan := {"hero_id":"not-owned","slots":{"weapon":"sword-strong"}}
	var unchanged := state.duplicate(true)
	_check(TeamAutomation.apply_gear_plan(state, invalid_plan).has("error"), "Gear plan must reject an unowned hero even with an empty plan.")
	_check(state == unchanged, "Rejected gear plans must not mutate the save.")
	var wrong_slot := {"hero_id":"golem","slots":{"weapon":"armor-best"}}
	unchanged = state.duplicate(true)
	_check(TeamAutomation.apply_gear_plan(state, wrong_slot).has("error"), "Gear plan must reject equipment assigned to the wrong slot.")
	_check(state == unchanged, "Invalid gear plans must be atomic.")
	_group_done()

func _test_campaign_progression_rewards_and_save() -> void:
	var state: Dictionary = GameState.fresh_state()
	_check(state["stage"] == 1, "A fresh campaign must start at stage one.")
	_check(CampaignRules.status(state)["completed_count"] == 0)
	_check(CampaignRules.stage_info(1)["name"] == "Lobo do Crepúsculo")
	_check(CampaignRules.stage_info(12)["chapter_name"] == "O Abismo do Éter")
	_check(CampaignRules.stage_info(0).is_empty() and CampaignRules.stage_info(13).is_empty())
	var first := CampaignRules.new_encounter(state)
	_check(not first.has("error") and first["kind"] == "story")
	_check(first["stage"] == 1 and first["enemy"]["hp"] == 100 and first["enemy"]["atk"] == 9)
	var no_team: Dictionary = GameState.fresh_state()
	no_team["team"] = [null, null, null, null]
	_check(CampaignRules.new_encounter(no_team).has("error"), "Campaign must reject an empty team.")
	var stale := first.duplicate(true)
	stale["done"] = true
	stale["won"] = true
	stale["enemy"]["hp"] = 0
	state["stage"] = 2
	_check(CampaignRules.claim_victory(state, stale).has("error"), "A stale encounter must not claim the next stage's reward.")
	state["stage"] = 1
	var action := TowerRules.basic_attack(state, first, 0.0, 0.5, 0.5)
	_check(bool(action.get("won", false)) and bool(first["done"]), "Campaign stage must resolve through the shared native combat engine.")
	var reward := CampaignRules.claim_victory(state, first)
	_check(not reward.has("error"))
	_check(reward["stage_completed"] == 1 and reward["next_stage"] == 2)
	_check(reward["gold"] == 170 and reward["gems"] == 30 and reward["xp"] == 50)
	_check(state["stage"] == 2 and state["gold"] == 670 and state["gems"] == 530 and state["clears"] == 1)
	_check(CampaignRules.claim_victory(state, first).has("error"), "Campaign rewards must be one-time only.")
	var path := "user://campaign_progress_save.json"
	var backup := "user://campaign_progress_backup.json"
	for file_path in [path, backup]:
		if FileAccess.file_exists(file_path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(file_path))
	var store := GameState.new()
	store.data = state.duplicate(true)
	_check(store.save_game(path, backup))
	var loaded := GameState.new()
	_check(loaded.load_game(path, backup)["stage"] == 2, "Campaign progress must survive save/reload.")
	var legacy_stage: Dictionary = GameState.new()._normalize({"schema_version": 5, "wave": 4})
	_check(legacy_stage["stage"] == 1 and legacy_stage["schema_version"] == 7, "Legacy saves must default to the first campaign stage without losing schema migration.")
	var bounded_stage: Dictionary = GameState.new()._normalize({"stage": 99})
	_check(bounded_stage["stage"] == 13, "Campaign progress must be clamped to the completed marker.")
	for file_path in [path, backup]:
		if FileAccess.file_exists(file_path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(file_path))
	var final_state: Dictionary = GameState.fresh_state()
	final_state["stage"] = 12
	var final_battle := CampaignRules.new_encounter(final_state)
	_check(final_battle["enemy"]["name"] == "Orynth, Último dos Deuses")
	_check(final_battle["enemy"]["hp"] == 3915 and final_battle["enemy"]["atk"] == 125)
	final_battle["done"] = true
	final_battle["won"] = true
	final_battle["enemy"]["hp"] = 0
	var final_reward := CampaignRules.claim_victory(final_state, final_battle)
	_check(not final_reward.has("error") and final_reward["campaign_completed"])
	_check(final_state["stage"] == 13 and CampaignRules.status(final_state)["completed"])
	_check(CampaignRules.new_encounter(final_state).has("error"), "Completed campaign must not create a thirteenth stage.")
	_group_done()

func _test_dungeon_daily_entries_rewards_and_persistence() -> void:
	const DAY := "2026-12-07"
	var state: Dictionary = GameState.fresh_state()
	var initial := DungeonRules.status(state, DAY)
	_check(initial["remaining"] == 3 and initial["floor"] == 1 and not initial["completed"])
	var first := DungeonRules.new_encounter(state, DAY)
	_check(not first.has("error") and first["kind"] == "dungeon")
	_check(first["floor"] == 1 and first["enemy"]["hp"] == 650 and first["enemy"]["atk"] == 22)
	_check(state["dungeon"]["entries"] == 1 and DungeonRules.status(state, DAY)["remaining"] == 2)
	var no_team: Dictionary = GameState.fresh_state()
	no_team["team"] = [null, null, null, null]
	_check(DungeonRules.new_encounter(no_team, DAY).has("error"), "Dungeon must reject an empty team.")
	var defeat_state: Dictionary = GameState.fresh_state()
	var defeat := DungeonRules.new_encounter(defeat_state, DAY)
	defeat["enemy"]["hp"] = 100000
	defeat["enemy"]["max_hp"] = 100000
	defeat["enemy"]["atk"] = 10000
	defeat["team_hp"] = 1.0
	var defeat_result := TowerRules.basic_attack(defeat_state, defeat, 0.0, 0.5, 0.5)
	_check(bool(defeat_result.get("lost", false)) and int(defeat_state["dungeon"]["entries"]) == 1)
	_check(int(defeat_state["gold"]) == 500 and int(defeat_state["dungeon"]["floor"]) == 1, "Dungeon defeat consumes the entry but grants no reward or floor progress.")
	var reward_state: Dictionary = GameState.fresh_state()
	var reward_battle := DungeonRules.new_encounter(reward_state, DAY)
	reward_battle["done"] = true
	reward_battle["won"] = true
	reward_battle["enemy"]["hp"] = 0
	var reward := DungeonRules.claim_victory(reward_state, reward_battle)
	_check(not reward.has("error"))
	_check(reward["floor_completed"] == 1 and reward["next_floor"] == 2)
	_check(reward["gold"] == 211 and reward["gems"] == 15 and reward["xp"] == 45 and reward["pet_essence"] == 2)
	_check(reward_state["gold"] == 711 and reward_state["gems"] == 515 and reward_state["pet_essence"] == 2)
	_check(reward_state["dungeon"]["floor"] == 2 and reward_state["dungeon"]["entries"] == 1)
	_check(DungeonRules.claim_victory(reward_state, reward_battle).has("error"), "Dungeon reward must only be claimed once.")
	var save_path := "user://dungeon_progress_save.json"
	var backup_path := "user://dungeon_progress_backup.json"
	for path in [save_path, backup_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var store := GameState.new()
	store.data = reward_state.duplicate(true)
	_check(store.save_game(save_path, backup_path))
	var loaded := GameState.new()
	var restored: Dictionary = loaded.load_game(save_path, backup_path)
	_check(restored["dungeon"]["floor"] == 2 and restored["dungeon"]["entries"] == 1 and restored["dungeon"]["day"] == DAY)
	for path in [save_path, backup_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var attempts: Dictionary = GameState.fresh_state()
	for attempt in range(DungeonRules.DAILY_ENTRIES):
		var encounter := DungeonRules.new_encounter(attempts, DAY)
		_check(not encounter.has("error"), "Each of the three daily entries should be usable.")
		TowerRules.retreat(encounter)
	_check(DungeonRules.status(attempts, DAY)["remaining"] == 0)
	_check(DungeonRules.new_encounter(attempts, DAY).has("error"), "The fourth daily entry must be rejected.")
	var tomorrow := DungeonRules.status(reward_state, "2026-12-08")
	_check(tomorrow["remaining"] == 3 and tomorrow["floor"] == 2, "Daily entries reset on the next local day while floor progress remains.")
	var final_state: Dictionary = GameState.fresh_state()
	final_state["dungeon"] = {"day": DAY, "entries": 1, "floor": 5}
	var final_battle := DungeonRules.new_encounter(final_state, DAY)
	_check(final_battle["floor"] == 5 and final_battle["enemy"]["name"] == "Coração do Abismo")
	final_battle["done"] = true
	final_battle["won"] = true
	final_battle["enemy"]["hp"] = 0
	var final_reward := DungeonRules.claim_victory(final_state, final_battle)
	_check(not final_reward.has("error") and final_reward["dungeon_completed"])
	_check(final_state["dungeon"]["floor"] == 6 and DungeonRules.status(final_state, DAY)["completed"])
	_check(DungeonRules.new_encounter(final_state, "2026-12-08").has("error"), "Completed five-floor dungeon must not create a sixth combat floor.")
	var stale_state: Dictionary = GameState.fresh_state()
	var stale_battle := DungeonRules.new_encounter(stale_state, DAY)
	stale_state["dungeon"]["day"] = "2026-12-08"
	stale_battle["done"] = true
	stale_battle["won"] = true
	stale_battle["enemy"]["hp"] = 0
	_check(DungeonRules.claim_victory(stale_state, stale_battle).has("error"), "A stale daily encounter must not claim a reward.")
	_group_done()

func _test_full_catalog() -> void:
	_check(TowerRules.HEROES.size() == 100, "Native hero catalog must match the 100 web heroes.")
	_check(TowerRules.PETS.size() == 7, "Native pet catalog must match all 7 web pets.")
	var hero_ids := TowerRules.HEROES.keys()
	var unique_ids: Dictionary = {}
	for hero_id in hero_ids:
		unique_ids[hero_id] = true
		var hero: Dictionary = TowerRules.HEROES[hero_id]
		_check(float(hero["skillPower"]) > 0.0)
		_check(float(hero["passivePower"]) > 0.0)
		_check(["vanguard", "bulwark", "renewal", "fortune"].has(str(hero["passiveType"])))
	_check(unique_ids.size() == 100)
	var pet_skill_types: Dictionary = {}
	for pet_id in TowerRules.PETS:
		pet_skill_types[TowerRules.PETS[pet_id]["skillType"]] = true
	_check(pet_skill_types.size() == 7, "Each pet must retain its unique active skill type.")
	_group_done()

func _test_initial_state_and_web_parity() -> void:
	var state: Dictionary = GameState.fresh_state()
	_check(TowerRules.team_power(state) == 615, "Starting team power must match web reference (615).")
	_check(state["owned"].size() == 3)
	_check(state["pets"] == ["wisp"])
	var passive := TowerRules.team_passives(state)
	var synergy := TowerRules.team_synergy(state)
	_check(is_equal_approx(float(passive["regeneration"]), 0.01))
	_check(is_equal_approx(float(passive["reward_bonus"]), 0.048))
	_check(is_equal_approx(float(synergy["damage_reduction"]), 0.08))
	var bonuses := TowerRules.pet_bonuses(state)
	_check(is_equal_approx(float(bonuses["damage_bonus"]), 0.04))
	_group_done()

func _test_enemy_scaling() -> void:
	var state: Dictionary = GameState.fresh_state()
	var first := TowerRules.new_encounter(state)
	_check(first["enemy"]["name"] == "Lobo do Crepúsculo")
	_check(first["enemy"]["hp"] == 100)
	_check(first["enemy"]["atk"] == 9)
	_check(not bool(first["is_boss"]), "The opening encounter must remain a normal enemy.")
	state["wave"] = 5
	var later := TowerRules.new_encounter(state)
	_check(later["enemy"]["name"] == "Aracnídea Carmesim")
	_check(later["enemy"]["hp"] == 1255)
	_check(later["enemy"]["atk"] == 46)
	_check(not bool(later["is_boss"]), "Intermediate non-boss scaling must remain unchanged.")
	state["wave"] = 10
	var pre_boss := TowerRules.new_encounter(state)
	_check(pre_boss["enemy"]["hp"] == 3350 and pre_boss["enemy"]["atk"] == 109)
	_check(not bool(pre_boss["is_boss"]), "The encounter before Orynth must retain its original stats.")
	state["wave"] = 11
	var first_boss := TowerRules.new_encounter(state)
	_check(bool(first_boss["is_boss"]) and first_boss["enemy"]["name"] == "Orynth, Último dos Deuses")
	_check(first_boss["enemy"]["hp"] == 3132 and first_boss["enemy"]["max_hp"] == 3132)
	_check(first_boss["enemy"]["atk"] == 100, "First Tower boss must apply the tested 20% HP/ATK reduction.")
	state["wave"] = 12
	var endless := TowerRules.new_encounter(state)
	_check(not bool(endless["is_boss"]), "Wave 13 must not receive boss tuning.")
	_check(endless["enemy"]["hp"] == 3980 and endless["enemy"]["atk"] == 126, "Non-boss wave scaling must remain unchanged.")
	state["wave"] = 23
	var final_boss := TowerRules.new_encounter(state)
	_check(bool(final_boss["is_boss"]) and final_boss["enemy"]["name"] == "Orynth, Último dos Deuses")
	_check(final_boss["enemy"]["hp"] == 3756 and final_boss["enemy"]["max_hp"] == 3756)
	_check(final_boss["enemy"]["atk"] == 105, "The later Tower boss must use the same 20% reduction.")
	_group_done()

func _test_basic_attack_reward_and_save() -> void:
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
	var stale_battle: Dictionary = battle.duplicate(true)
	var stale_state_before: Dictionary = state.duplicate(true)
	var stale_claim := TowerRules.claim_victory(state, stale_battle)
	_check(stale_claim.has("error"), "A stale copied Tower encounter must not claim another wave's reward.")
	_check(state["wave"] == stale_state_before["wave"] and state["gold"] == stale_state_before["gold"] and state["gems"] == stale_state_before["gems"], "Rejected stale Tower claims must not mutate progression or currencies.")
	var wrong_mode: Dictionary = battle.duplicate(true)
	wrong_mode["kind"] = "campaign"
	_check(TowerRules.claim_victory(state, wrong_mode).has("error"), "Tower rewards must reject encounters from another mode.")
	var forged_victory := {"kind":"tower","wave":int(state["wave"]),"done":true,"won":true,"reward_claimed":false,"enemy":{"hp":1}}
	_check(TowerRules.claim_victory(state, forged_victory).has("error"), "An encounter with a living enemy must never grant a Tower reward.")
	var path := "user://tower_reward_persistence.json"
	var backup := "user://tower_reward_backup.json"
	var store := GameState.new()
	store.data = state.duplicate(true)
	_check(store.save_game(path, backup))
	var loaded := GameState.new()
	_check(loaded.load_game(path, backup)["wave"] == 1)
	_check(loaded.data["gold"] == 670 and loaded.data["gems"] == 530)
	_check(loaded.data["owned"].size() == 3 and loaded.data["pets"] == ["wisp"])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	if FileAccess.file_exists(backup):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(backup))
	_group_done()

func _test_all_hero_skill_types() -> void:
	var checked_types: Dictionary = {}
	for hero_id in TowerRules.HEROES:
		var hero: Dictionary = TowerRules.HEROES[hero_id]
		var kind := str(hero["skillType"])
		if checked_types.has(kind):
			continue
		checked_types[kind] = true
		var state: Dictionary = GameState.fresh_state()
		state["owned"] = [{"id": hero_id, "level": 1, "stars": 0, "ascension": 0}]
		state["team"] = [hero_id, null, null, null]
		var battle := TowerRules.new_encounter(state)
		battle["enemy"]["hp"] = 100000
		battle["enemy"]["max_hp"] = 100000
		var result := TowerRules.hero_skill(state, battle, 0.0)
		_check(not result.has("error"), "Hero skill failed for type " + kind)
		_check(battle["turn"] == 1)
		_check(battle["skill_cooldown"] == 3)
		_check(not str(result.get("effect", "")).is_empty())
	_check(checked_types.size() == 9, "Expected strike, weaken, drain, focus, heal, guard, execute, freeze and bleed.")
	# A frozen ordinary enemy must lose its immediate retaliation.
	var freeze_state: Dictionary = GameState.fresh_state()
	freeze_state["owned"] = [{"id": "storm", "level": 1, "stars": 0, "ascension": 0}]
	freeze_state["team"] = ["storm", null, null, null]
	var freeze_battle := TowerRules.new_encounter(freeze_state)
	freeze_battle["enemy"]["hp"] = 100000
	freeze_battle["enemy"]["max_hp"] = 100000
	var frozen := TowerRules.hero_skill(freeze_state, freeze_battle, 0.0)
	_check(frozen["incoming"] == 0 and freeze_battle["last_enemy_action"]["frozen"])
	# Bleed ticks for 4% of maximum enemy HP on the next player action.
	var bleed_state: Dictionary = GameState.fresh_state()
	bleed_state["team"] = ["crimson", "golem", "jade", null]
	var bleed_battle := TowerRules.new_encounter(bleed_state)
	bleed_battle["enemy"]["hp"] = 10000
	bleed_battle["enemy"]["max_hp"] = 10000
	TowerRules.hero_skill(bleed_state, bleed_battle, 0.0)
	var before := int(bleed_battle["enemy"]["hp"])
	TowerRules.basic_attack(bleed_state, bleed_battle, 0.0, 0.5, 0.0)
	_check(int(bleed_battle["enemy"]["hp"]) <= before - 400)
	_group_done()

func _test_all_pet_skill_types() -> void:
	for pet_id in TowerRules.PETS:
		var state: Dictionary = GameState.fresh_state()
		state["pets"] = [pet_id]
		state["active_pet"] = pet_id
		state["pet_progress"] = {pet_id: {"level": 1, "stars": 0}}
		var battle := TowerRules.new_encounter(state)
		battle["enemy"]["hp"] = 100000
		battle["enemy"]["max_hp"] = 100000
		battle["team_hp"] = 50.0
		var result := TowerRules.pet_skill(state, battle, 0.0)
		_check(not result.has("error"), "Pet skill failed for " + pet_id)
		_check(battle["turn"] == 1)
		_check(battle["pet_skill_cooldown"] == 4)
		_check(not str(result.get("effect", "")).is_empty())
	_group_done()

func _test_hero_and_team_management() -> void:
	var state: Dictionary = GameState.fresh_state()
	var before := TowerRules.hero_power(state, "golem")
	var upgrade := TowerRules.upgrade_hero(state, "golem")
	_check(upgrade["cost"] == 100)
	_check(upgrade["level"] == 2)
	_check(TowerRules.hero_power(state, "golem") > before)
	var remove := TowerRules.toggle_team_hero(state, "golem")
	_check(remove["equipped"] == false)
	var add := TowerRules.toggle_team_hero(state, "golem")
	_check(add["equipped"] == true)
	state["gold"] = 0
	var blocked := TowerRules.upgrade_hero(state, "crimson")
	_check(blocked.has("error") and state["gold"] == 0)
	_group_done()

func _test_pet_unlock_growth_and_evolution() -> void:
	var state: Dictionary = GameState.fresh_state()
	state["gold"] = 10000
	var unlocked := TowerRules.unlock_pet(state, "fox")
	_check(unlocked["cost"] == 600)
	_check(state["pets"].has("fox"))
	_check(TowerRules.equip_pet(state, "fox")["equipped"])
	var upgraded := TowerRules.upgrade_pet(state, "fox")
	_check(upgraded["level"] == 2)
	_check(is_equal_approx(TowerRules.pet_growth_multiplier(state, "fox"), 1.025))
	var before_bonus := float(TowerRules.pet_bonuses(state)["damage_bonus"])
	_check(is_equal_approx(before_bonus, 0.08 * 1.025))
	state["pet_progress"]["fox"]["level"] = 20
	state["gold"] = 5000
	state["pet_essence"] = 5
	var evolved := TowerRules.evolve_pet(state, "fox")
	_check(evolved["stars"] == 1)
	_check(state["gold"] == 4500 and state["pet_essence"] == 0)
	var blocked := TowerRules.evolve_pet(state, "fox")
	_check(blocked.has("error"))
	_group_done()

func _test_retreat_and_defeat() -> void:
	var state: Dictionary = GameState.fresh_state()
	var before: Dictionary = state.duplicate(true)
	var battle := TowerRules.new_encounter(state)
	TowerRules.retreat(battle)
	_check(state == before, "Retreat must not change saved progress or resources.")
	var defeat_state: Dictionary = GameState.fresh_state()
	var defeat := TowerRules.new_encounter(defeat_state)
	defeat["enemy"]["hp"] = 100000
	defeat["enemy"]["max_hp"] = 100000
	defeat["enemy"]["atk"] = 10000
	defeat["team_hp"] = 1.0
	var result := TowerRules.basic_attack(defeat_state, defeat, 0.0, 0.5, 0.5)
	_check(result["lost"] == true)
	_check(defeat["done"] == true)
	_check(defeat_state["wave"] == 0 and defeat_state["gold"] == 500 and defeat_state["gems"] == 500)
	_group_done()

func _test_legacy_save_migration() -> void:
	var path := "user://tower_legacy_save.json"
	var backup := "user://tower_legacy_backup.json"
	var file := FileAccess.open(path, FileAccess.WRITE)
	_check(file != null)
	file.store_string(JSON.stringify({"schema_version": 1, "wave": 7, "gold": 1234, "gems": 777, "team": ["golem", "crimson", "jade"]}))
	file.close()
	var loaded := GameState.new()
	var migrated: Dictionary = loaded.load_game(path, backup, "user://tower_legacy_corrupt.json")
	_check(migrated["schema_version"] == 7)
	_check(migrated["wave"] == 7 and migrated["gold"] == 1234 and migrated["gems"] == 777)
	_check(migrated["owned"].size() == 3)
	_check(migrated["pets"] == ["wisp"] and migrated["active_pet"] == "wisp")
	for target in [path, backup, "user://tower_legacy_corrupt.json"]:
		if FileAccess.file_exists(target):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(target))
	_group_done()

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
	_group_done()

func _test_native_summon_parity() -> void:
	var state: Dictionary = GameState.fresh_state()
	var single := GachaRules.summon(state, 1, false, [0.0, 0.999])
	_check(not single.has("error"), "Single gem summon should succeed.")
	_check(single["spent"] == 100 and state["gems"] == 400)
	_check(single["results"].size() == 1)
	_check(single["results"][0]["rarity"] == "Comum")
	_check(state["pity"] == 1)
	_check(state["owned"].size() == 4)

	var ticket_state: Dictionary = GameState.fresh_state()
	ticket_state["tickets"] = 10
	var ticket_rolls: Array = []
	for index in range(20):
		ticket_rolls.append(0.0)
	var ten := GachaRules.summon(ticket_state, 10, true, ticket_rolls)
	_check(not ten.has("error"), "Ten-ticket summon should succeed.")
	_check(ten["spent"] == 10 and ticket_state["tickets"] == 0)
	_check(ten["results"].size() == 10)
	_check(ticket_state["pity"] == 10)

	var pity_state: Dictionary = GameState.fresh_state()
	pity_state["pity"] = 49
	var pity_result := GachaRules.summon(pity_state, 1, false, [0.899, 0.0])
	_check(not pity_result.has("error"))
	_check(pity_result["results"][0]["rarity"] == "Mítico")
	_check(pity_state["pity"] == 0, "Mythic pity must reset the counter.")
	pity_state["pity"] = 49
	var secret_result := GachaRules.summon(pity_state, 1, false, [0.95, 0.0])
	_check(not secret_result.has("error"))
	_check(secret_result["results"][0]["rarity"] == "Secreto")
	_check(pity_state["pity"] == 0)

	var duplicate_state: Dictionary = GameState.fresh_state()
	duplicate_state["owned"] = [{"id": "golem", "level": 1, "stars": 0, "ascension": 0}]
	var duplicate := GachaRules.summon(duplicate_state, 1, false, [0.0, 0.0])
	_check(duplicate["results"][0]["duplicate"] == true)
	_check(duplicate_state["owned"][0]["stars"] == 1)
	duplicate_state["owned"][0]["stars"] = 5
	var max_duplicate := GachaRules.summon(duplicate_state, 1, false, [0.0, 0.0])
	_check(max_duplicate["results"][0]["compensation_gems"] == 50)
	_check(max_duplicate["results"][0]["essence_gained"] == 1)
	_check(duplicate_state["gems"] == 350 and duplicate_state["essence"] == 1)

	var insufficient := GameState.fresh_state()
	insufficient["gems"] = 99
	var denied := GachaRules.summon(insufficient, 1, false, [0.0, 0.0])
	_check(denied.has("error") and insufficient["gems"] == 99)
	var invalid_count := GachaRules.summon(insufficient, 5, false)
	_check(invalid_count.has("error") and insufficient["gems"] == 99)
	var incomplete_state: Dictionary = GameState.fresh_state()
	incomplete_state["tickets"] = 10
	var incomplete := GachaRules.summon(incomplete_state, 10, true, [0.0, 0.0])
	_check(incomplete_state["tickets"] == 10, "Incomplete rolls must not consume tickets.")
	_check(incomplete.has("error"), "Incomplete deterministic rolls must not charge tickets.")
	_group_done()

	var persisted_state: Dictionary = GameState.fresh_state()
	persisted_state["pity"] = 37
	var save_path := "user://gacha_pity_save.json"
	var backup_path := "user://gacha_pity_backup.json"
	for path in [save_path, backup_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var save_store := GameState.new()
	save_store.data = persisted_state
	_check(save_store.save_game(save_path, backup_path))
	var reloaded := GameState.new()
	_check(reloaded.load_game(save_path, backup_path)["pity"] == 37, "Pity progress must persist across reload.")
	for path in [save_path, backup_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _test_web_save_import() -> void:
	var source := {
		"schemaVersion": 9,
		"gems": 1234,
		"gold": 5678,
		"tickets": 4,
		"essence": 9,
		"petEssence": 6,
		"level": 12,
		"xp": 55,
		"wave": 17,
		"clears": 10,
		"pity": 37,
		"owned": [
			{"id": "golem", "level": 7, "stars": 2, "ascension": 1},
			{"id": "crimson", "level": 5, "stars": 1, "ascension": 0}
		],
		"team": ["golem", "crimson", null, null],
		"pets": ["wisp", "moss"],
		"activePet": "moss",
		"petProgress": {"wisp": {"level": 2, "stars": 1}, "moss": {"level": 3, "stars": 2}},
		"stage": 8,
		"bossWins": 3,
		"equipment": [{"uid": "web-gear-1", "itemId": "iron-sword", "level": 3}],
		"equipped": {"golem": {"weapon": "web-gear-1"}},
		"inventory": [{"id": "legacy-material", "amount": 12}],
		"dungeon": {"day": "2026-12-07", "entries": 2, "floor": 4},
		"worldBoss": {"day": "2026-12-07", "attempts": 1, "bestDamage": 900, "totalDamage": 900, "defeats": 0}
	}
	var raw_text := JSON.stringify(source)
	var result := WebSaveImporter.parse_json(raw_text)
	_check(not result.has("error"), "Current web save schema must import.")
	if result.has("error"):
		_group_done()
		return
	var imported: Dictionary = result["data"]
	_check(imported["schema_version"] == 7)
	_check(imported["stage"] == 8, "Web campaign progress must import into the native stage field.")
	_check(imported["dungeon"]["day"] == "2026-12-07" and imported["dungeon"]["entries"] == 2 and imported["dungeon"]["floor"] == 4, "Web dungeon daily state must import into the native save.")
	_check(imported["gems"] == 1234 and imported["gold"] == 5678 and imported["tickets"] == 4)
	_check(imported["essence"] == 9 and imported["pet_essence"] == 6)
	_check(imported["level"] == 12 and imported["xp"] == 55 and imported["wave"] == 17 and imported["clears"] == 10)
	_check(imported["pity"] == 37)
	_check(imported["equipment"].size() == 1 and imported["equipment"][0]["level"] == 3)
	_check(imported["equipped"]["golem"]["weapon"] == "web-gear-1")
	_check(imported["inventory"].size() == 1)
	_check(imported["owned"].size() == 2 and imported["owned"][0]["stars"] == 2 and imported["owned"][0]["ascension"] == 1)
	_check(imported["team"] == ["golem", "crimson", null, null])
	_check(imported["pets"] == ["wisp", "moss"] and imported["active_pet"] == "moss")
	_check(imported["pet_progress"]["moss"]["level"] == 3 and imported["pet_progress"]["moss"]["stars"] == 2)
	_check(imported["web_import_source_schema"] == 9)
	_check(imported["web_import_snapshot_json"] == raw_text, "Original web JSON must be preserved exactly.")
	var preserved: Dictionary = JSON.parse_string(imported["web_import_snapshot_json"])
	_check(preserved["equipment"].size() == 1 and preserved["inventory"][0]["amount"] == 12)
	_check(preserved["stage"] == 8 and preserved["dungeon"]["floor"] == 4 and preserved["worldBoss"]["bestDamage"] == 900)

	var save_path := "user://web_import_roundtrip.json"
	var backup_path := "user://web_import_roundtrip_backup.json"
	for path in [save_path, backup_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var store := GameState.new()
	store.data = imported
	_check(store.save_game(save_path, backup_path))
	var reloaded := GameState.new()
	var loaded: Dictionary = reloaded.load_game(save_path, backup_path)
	_check(loaded["web_import_snapshot_json"] == raw_text, "Imported web snapshot must survive native save/reload.")
	_check(loaded["pity"] == 37 and loaded["wave"] == 17 and loaded["gems"] == 1234)
	_check(loaded["equipment"].size() == 1 and loaded["equipped"]["golem"]["weapon"] == "web-gear-1")
	for path in [save_path, backup_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

	var malformed := WebSaveImporter.parse_json("{broken")
	_check(malformed.has("error"), "Malformed JSON must be rejected.")
	var unknown_hero: Dictionary = source.duplicate(true)
	unknown_hero["owned"][0]["id"] = "unknown-hero"
	_check(WebSaveImporter.parse_json(JSON.stringify(unknown_hero)).has("error"), "Unknown hero IDs must not be silently discarded.")
	var invalid_team: Dictionary = source.duplicate(true)
	invalid_team["team"] = ["golem", "golem", null, null]
	_check(WebSaveImporter.parse_json(JSON.stringify(invalid_team)).has("error"), "Duplicate team slots must be rejected.")
	var bad_gear: Dictionary = source.duplicate(true)
	bad_gear["equipment"][0]["itemId"] = "unknown-equipment"
	_check(WebSaveImporter.parse_json(JSON.stringify(bad_gear)).has("error"), "Unknown equipment IDs must be rejected.")
	var old_schema: Dictionary = source.duplicate(true)
	old_schema["schemaVersion"] = 8
	_check(WebSaveImporter.parse_json(JSON.stringify(old_schema)).has("error"), "Unsupported web schemas must be rejected explicitly.")
	var invalid_stage: Dictionary = source.duplicate(true)
	invalid_stage["stage"] = 14
	_check(WebSaveImporter.parse_json(JSON.stringify(invalid_stage)).has("error"), "Out-of-range campaign progress must be rejected during import.")
	var invalid_dungeon: Dictionary = source.duplicate(true)
	invalid_dungeon["dungeon"]["entries"] = 4
	_check(WebSaveImporter.parse_json(JSON.stringify(invalid_dungeon)).has("error"), "More than three daily dungeon entries must be rejected during import.")
	_group_done()


func _test_native_equipment_and_forge() -> void:
	var state: Dictionary = GameState.fresh_state()
	state["gold"] = 5000
	_check(EquipmentCatalog.ITEMS.size() == 9, "Native equipment catalog must contain all nine web equipment definitions.")
	var original_power := TowerRules.hero_power(state, "golem")
	var forged := EquipmentRules.forge(state, "iron-sword", "test-iron-sword")
	_check(not forged.has("error") and state["gold"] == 4820 and state["equipment"].size() == 1)
	_check(EquipmentRules.forge(state, "iron-sword", "duplicate").has("error"), "Forge must prevent duplicate equipment IDs.")
	_check(EquipmentRules.forge(state, "missing-gear", "missing").has("error"), "Forge must reject unknown equipment.")
	var cost := EquipmentRules.upgrade_cost(state, "test-iron-sword")
	_check(cost == 117, "Level-one upgrade cost must match web formula.")
	var upgraded := EquipmentRules.upgrade(state, "test-iron-sword")
	_check(not upgraded.has("error") and upgraded["level"] == 2 and state["gold"] == 4703)
	var equipped := EquipmentRules.equip(state, "golem", "test-iron-sword")
	_check(not equipped.has("error") and state["equipped"]["golem"]["weapon"] == "test-iron-sword")
	_check(TowerRules.hero_power(state, "golem") == roundi(205.0 + 13.44), "Gear stats and level scaling must contribute to hero power.")
	_check(not EquipmentRules.equip(state, "crimson", "test-iron-sword").has("error"))
	var equipped_save: Dictionary = GameState.new()._normalize(state)
	_check(equipped_save["equipped"]["crimson"]["weapon"] == "test-iron-sword", "Equipped gear must survive native save normalization.")
	_check(not state["equipped"]["golem"].has("weapon") and state["equipped"]["crimson"]["weapon"] == "test-iron-sword", "A gear item must never be equipped by two heroes.")
	_check(EquipmentRules.unequip(state, "crimson", "weapon")["uid"] == "test-iron-sword")
	_check(TowerRules.hero_power(state, "golem") == original_power)
	_check(EquipmentRules.upgrade_cost(state, "unknown-uid") == -1)
	var broke: Dictionary = GameState.fresh_state()
	broke["gold"] = 10
	_check(EquipmentRules.forge(broke, "iron-sword", "poor").has("error"), "Insufficient gold must not forge an item.")
	var maxed: Dictionary = GameState.fresh_state()
	maxed["equipment"] = [{"uid":"max-gear","itemId":"iron-sword","level":20}]
	_check(EquipmentRules.upgrade_cost(maxed, "max-gear") == -1, "Equipment level must cap at 20.")
	var persisted: Dictionary = GameState.new()._normalize(state)
	_check(persisted["equipment"].size() == 1 and persisted["equipped"].is_empty())
	var save_path := "user://equipment_roundtrip.json"
	var backup_path := "user://equipment_roundtrip_backup.json"
	for path in [save_path, backup_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var store := GameState.new()
	store.data = equipped_save
	_check(store.save_game(save_path, backup_path), "Equipped gear save must succeed.")
	var loaded_store := GameState.new()
	var loaded := loaded_store.load_game(save_path, backup_path)
	_check(loaded["equipment"].size() == 1 and loaded["equipped"]["crimson"]["weapon"] == "test-iron-sword", "Gear and its owner must survive save/reload.")
	for path in [save_path, backup_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	_group_done()

func _test_boss_status_resistance() -> void:
	var tower_state: Dictionary = GameState.fresh_state()
	tower_state["wave"] = 11
	_check(bool(TowerRules.new_encounter(tower_state)["is_boss"]), "Every twelfth Tower encounter must be marked as a boss.")
	tower_state["wave"] = 10
	_check(not bool(TowerRules.new_encounter(tower_state)["is_boss"]), "The encounter before a Tower boss must remain a normal enemy.")

	var campaign_state: Dictionary = GameState.fresh_state()
	campaign_state["stage"] = 4
	_check(bool(CampaignRules.new_encounter(campaign_state)["is_boss"]), "Campaign chapter finales must be marked as bosses.")
	var dungeon_state: Dictionary = GameState.fresh_state()
	dungeon_state["dungeon"] = {"day": "2026-12-07", "entries": 0, "floor": 5}
	_check(bool(DungeonRules.new_encounter(dungeon_state, "2026-12-07")["is_boss"]), "The fifth dungeon floor must be marked as a boss.")

	var storm_state: Dictionary = GameState.fresh_state()
	storm_state["owned"] = [{"id": "storm", "level": 1, "stars": 0, "ascension": 0}]
	storm_state["team"] = ["storm", null, null, null]
	var boss_freeze_battle := TowerRules.new_encounter(storm_state)
	boss_freeze_battle["is_boss"] = true
	boss_freeze_battle["enemy"]["hp"] = 100000
	boss_freeze_battle["enemy"]["max_hp"] = 100000
	var resisted := TowerRules.hero_skill(storm_state, boss_freeze_battle, 0.0)
	_check(not resisted.has("error") and int(resisted["incoming"]) > 0, "Bosses must retaliate instead of being frozen.")
	_check(boss_freeze_battle["enemy_effects"].is_empty(), "Freeze must not be applied to bosses.")

	var normal_freeze_battle := TowerRules.new_encounter(storm_state)
	normal_freeze_battle["enemy"]["hp"] = 100000
	normal_freeze_battle["enemy"]["max_hp"] = 100000
	var frozen := TowerRules.hero_skill(storm_state, normal_freeze_battle, 0.0)
	_check(int(frozen["incoming"]) == 0 and bool(normal_freeze_battle["last_enemy_action"]["frozen"]), "Normal enemies must still be frozen for their next action.")

	var bleed_state: Dictionary = GameState.fresh_state()
	bleed_state["team"] = ["crimson", "golem", "jade", null]
	var boss_bleed_battle := TowerRules.new_encounter(bleed_state)
	boss_bleed_battle["is_boss"] = true
	boss_bleed_battle["enemy"]["hp"] = 100000
	boss_bleed_battle["enemy"]["max_hp"] = 100000
	TowerRules.hero_skill(bleed_state, boss_bleed_battle, 0.0)
	_check(int(boss_bleed_battle["enemy_effects"][0]["turns"]) == 2, "Boss bleed must be limited to two turns.")
	TowerRules.basic_attack(bleed_state, boss_bleed_battle, 0.0, 0.5, 0.0)
	_check(int(boss_bleed_battle["enemy_effects"][0]["turns"]) == 1, "Boss bleed must tick once and retain one turn.")
	TowerRules.basic_attack(bleed_state, boss_bleed_battle, 0.0, 0.5, 0.0)
	_check(boss_bleed_battle["enemy_effects"].is_empty(), "Boss bleed must expire after its second tick.")
	_group_done()

func _test_gacha_catalog_integrity() -> void:
	_check(GachaRules.catalog_error().is_empty(), "Every summon rarity must have at least one hero and rarity weights must total 100%.")
	_check(TowerCatalog.HEROES_BY_ID.size() == 100, "Hero catalog must retain all 100 entries.")
	var seen: Dictionary = {}
	for entry in GachaRules.RARITY_TABLE:
		var rarity := str(entry["name"])
		var candidates := GachaRules._candidates(rarity)
		_check(not candidates.is_empty(), "Missing summon candidates for rarity: " + rarity)
		for hero_id in candidates:
			_check(not seen.has(hero_id), "A hero must belong to exactly one summon rarity.")
			seen[hero_id] = true
	_check(seen.size() == TowerCatalog.HEROES_BY_ID.size(), "Every hero must be reachable from exactly one summon rarity.")
	_group_done()

func _test_hero_level_cap() -> void:
	var state: Dictionary = GameState.fresh_state()
	state["owned"] = [{"id":"golem","level":9999,"stars":0,"ascension":0}]
	state["team"] = ["golem", null, null, null]
	state["gold"] = 999900
	var final_upgrade := TowerRules.upgrade_hero(state, "golem")
	_check(not final_upgrade.has("error") and int(final_upgrade["level"]) == 10000, "A hero may reach the persisted level cap.")
	_check(int(state["gold"]) == 0, "The final valid hero upgrade must charge its exact cost.")
	var capped_save: Dictionary = GameState.new()._normalize(state)
	_check(int(capped_save["owned"][0]["level"]) == 10000, "The maximum hero level must survive save normalization.")
	state["gold"] = 1000000
	var rejected := TowerRules.upgrade_hero(state, "golem")
	_check(rejected.has("error"), "A hero at the maximum level must not be upgraded again.")
	_check(int(state["gold"]) == 1000000 and int(state["owned"][0]["level"]) == 10000, "Rejected maximum-level upgrades must not consume gold or mutate the hero.")
	var normalized: Dictionary = GameState.new()._normalize({"owned":[{"id":"golem","level":999999,"stars":0,"ascension":0}]})
	_check(int(normalized["owned"][0]["level"]) == 10000, "Imported saves must clamp excessive hero levels to the same cap.")
	_group_done()
