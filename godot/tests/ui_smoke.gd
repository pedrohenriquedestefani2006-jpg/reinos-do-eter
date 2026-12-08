extends SceneTree

const EnemyArt = preload("res://scripts/pixel_enemy.gd")
const ArenaArt = preload("res://scripts/pixel_arena.gd")
const WorldArt = preload("res://scripts/pixel_world_art.gd")
const GuardianArt = preload("res://scripts/pixel_guardian.gd")
const TowerRules = preload("res://scripts/tower_rules.gd")
const GachaRules = preload("res://scripts/gacha_rules.gd")
const WebSaveImporter = preload("res://scripts/web_save_importer.gd")
const EquipmentRules = preload("res://scripts/equipment_rules.gd")
const EquipmentCatalog = preload("res://scripts/equipment_catalog.gd")
const CampaignRules = preload("res://scripts/campaign_rules.gd")
const DungeonRules = preload("res://scripts/dungeon_rules.gd")
const BossRules = preload("res://scripts/boss_rules.gd")
const PetArt = preload("res://scripts/pixel_pet.gd")
const GearArt = preload("res://scripts/pixel_gear.gd")
const CharacterSprite = preload("res://scripts/pixel_character_sprite.gd")
const BossArt = preload("res://scripts/pixel_boss.gd")
const DungeonEnemyArt = preload("res://scripts/pixel_dungeon_enemy.gd")

class FailingGameState:
	extends "res://scripts/game_state.gd"

	func save_game(_path: String = "user://reinos_do_eter_save.json", _backup_path: String = "user://reinos_do_eter_save_backup.json") -> bool:
		return false

var failures := 0

func _initialize() -> void:
	call_deferred("_run_ui_smoke")

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func _find_enemy_art(node: Node) -> Node:
	if node.get_script() == EnemyArt:
		return node
	for child in node.get_children():
		var found := _find_enemy_art(child)
		if found != null:
			return found
	return null

func _find_named(node: Node, target_name: String) -> Node:
	if node.name == target_name:
		return node
	for child in node.get_children():
		var found := _find_named(child, target_name)
		if found != null:
			return found
	return null

func _count_named(node: Node, target_name: String) -> int:
	var count := 1 if node.name == target_name else 0
	for child in node.get_children():
		count += _count_named(child, target_name)
	return count

func _panels_have_valid_layout(node: Node) -> bool:
	if node is PanelContainer and node.get_child_count() > 1:
		return false
	for child in node.get_children():
		if not _panels_have_valid_layout(child):
			return false
	return true

func _run_ui_smoke() -> void:
	_check(CharacterSprite.has_character("golem") and CharacterSprite.has_character("crimson") and CharacterSprite.has_character("jade"), "Original hero atlas must map the starting team to unique character sprites.")
	_check(ResourceLoader.exists("res://assets/sprites/hero_atlas_combat_animations.svg"), "Six-frame hero combat animation atlas must be included in the project.")
	_check(CharacterSprite.ATLAS.get_width() == 640 and CharacterSprite.ATLAS.get_height() == 3840, "Combat atlas must contain six 64x64 frames for each of 100 heroes.")
	var unique_hero_frames: Dictionary = {}
	for hero_index in range(100):
		for frame_index in range(6):
			var hero_region := CharacterSprite.frame_region_for_index(hero_index, frame_index)
			_check(hero_region.size == Vector2(64, 64) and hero_region.position.y + 64 <= 3840, "Hero %d frame %d must be inside the combat atlas." % [hero_index, frame_index])
			unique_hero_frames[str(hero_region.position)] = true
	_check(unique_hero_frames.size() == 600, "All 600 hero idle/attack/skill frames must occupy unique atlas cells.")
	var animated_hero := CharacterSprite.new()
	animated_hero.set_character("golem")
	animated_hero.play_action("attack")
	_check(animated_hero.atlas_texture.region == CharacterSprite.frame_region("golem", 2), "Attack action must start on the hero's attack pose.")
	animated_hero._process(0.13)
	_check(animated_hero.atlas_texture.region == CharacterSprite.frame_region("golem", 3), "Attack action must advance to its second animation frame.")
	animated_hero._process(0.22)
	_check(animated_hero.atlas_texture.region == CharacterSprite.frame_region("golem", 0), "Attack animation must return to idle without affecting combat state.")
	animated_hero.play_action("skill")
	_check(animated_hero.atlas_texture.region == CharacterSprite.frame_region("golem", 4), "Skill action must use the hero's unique skill frame.")
	animated_hero._process(0.35)
	_check(animated_hero.atlas_texture.region == CharacterSprite.frame_region("golem", 0), "Skill animation must return to idle after playback.")
	animated_hero.free()

	_check(ResourceLoader.exists("res://assets/sprites/enemy_atlas.svg"), "Animated enemy sprite atlas must be included in the Godot project.")
	var enemy_names := ["Lobo do Crepúsculo", "Cavaleiro Oco", "Bruxa das Cinzas", "Dragão de Wisteria", "Sentinela das Cinzas", "Aracnídea Carmesim", "Colosso de Cristal", "Guardião Abissal"]
	for enemy_name in enemy_names:
		_check(EnemyArt.has_atlas_enemy(enemy_name), "Enemy atlas must map the unique pixel sprite for %s." % enemy_name)
		var idle_a := EnemyArt.atlas_frame_region(enemy_name, 0)
		var idle_b := EnemyArt.atlas_frame_region(enemy_name, 1)
		_check(idle_a.size == Vector2(32, 32) and idle_b.size == Vector2(32, 32) and idle_a.position != idle_b.position, "Enemy %s must expose two valid idle frames." % enemy_name)
	var enemy_preview := EnemyArt.new()
	enemy_preview.set_enemy("Dragão de Wisteria")
	_check(enemy_preview is Control, "Enemy pixel-art component must instantiate with an atlas-backed monster.")
	enemy_preview.play_action("attack")
	_check(enemy_preview.is_action_active(), "Enemy counterattack must enter its visible action state.")
	enemy_preview._process(0.2)
	_check(enemy_preview.is_action_active(), "Enemy action effect must remain visible during its playback window.")
	enemy_preview._process(0.3)
	_check(not enemy_preview.is_action_active(), "Enemy action effect must return to idle after playback.")
	enemy_preview.free()
	var boss_preview := BossArt.new()
	boss_preview.set_boss("orynth")
	boss_preview.play_action("skill")
	_check(boss_preview.is_action_active(), "Boss signature skill must trigger its distinct combat effect.")
	boss_preview._process(0.6)
	_check(not boss_preview.is_action_active(), "Boss action effect must finish and return to idle.")
	boss_preview.free()
	var dungeon_preview := DungeonEnemyArt.new()
	dungeon_preview.set_floor(5)
	dungeon_preview.play_action("attack")
	_check(dungeon_preview.is_action_active(), "Dungeon guardian must expose its counterattack animation state.")
	dungeon_preview._process(0.5)
	_check(not dungeon_preview.is_action_active(), "Dungeon guardian action must return to idle after playback.")
	dungeon_preview.free()
	_check(ResourceLoader.exists("res://assets/sprites/character_atlas.svg"), "Original character sprite atlas must be included in the Godot project.")
	var atlas_preview := CharacterSprite.new()
	atlas_preview.set_character("golem")
	_check(atlas_preview.texture != null, "Hero sprite atlas must provide a loadable portrait texture.")
	atlas_preview.free()
	var packed: PackedScene = load("res://scenes/main.tscn")
	_check(packed != null, "Native main scene must load.")
	if packed == null:
		quit(1)
		return
	var app: Control = packed.instantiate()
	root.add_child(app)
	await process_frame
	_check(app.get("content_host") != null, "Main UI shell must initialize its content host.")
	var reference_backdrop := _find_named(app, "ReferenceBackdrop")
	_check(reference_backdrop is TextureRect and (reference_backdrop as TextureRect).texture != null, "Reference UI must load the original illustrated Wisteria Sanctuary pixel-art background.")
	_check(_find_named(app, "ReferenceHeader") != null and _find_named(app, "ReferenceNavigation") != null and _find_named(app, "ReferenceMainFrame") != null, "Reference UI must render the framed header, side navigation and gold-edged main panel.")
	_check(_find_named(app, "ReferenceBottomDock") != null, "The selected home hub must keep the system dock visible.")
	_check(app.get_script().resource_path.ends_with("reference_ui_polish.gd"), "Native entry scene must use the reference-inspired landscape presentation.")
	var game_state: Object = app.get("game_state")
	var state: Dictionary = game_state.get("data")
	_check(_find_named(app, "HomeCampaign") != null and _find_named(app, "HomeTower") != null and _find_named(app, "HomeDungeon") != null, "Reference hub must expose separate campaign, Tower and dungeon destinations.")
	_check(_find_named(app, "HomeTeamStrip") != null and _find_named(app, "HomeActivePet") != null, "Reference hub must place the equipped team and active pet over the sanctuary background.")
	_check(_find_named(app, "DockAuto") is Button and _find_named(app, "ReferenceBottomDock") != null, "Reference hub must expose the existing automatic battle shortcut in the bottom system dock.")
	_check(_find_named(app, "DockLoja") is Button, "Bottom dock must expose the existing summon shop as a shortcut.")
	var dock_auto := _find_named(app, "DockAuto") as Button
	if dock_auto != null:
		dock_auto.emit_signal("pressed")
		await process_frame
		_check(bool(app.get("auto_battle_enabled")) and str(app.get("battle").get("kind", "")) == "tower", "Bottom dock AUTO must start the existing Tower battle automation.")
		app.call("_toggle_auto_battle")
		app.call("_on_retreat")
		await process_frame
		app.call("_navigate", "home")
		await process_frame
	# The home hub uses fixed reference anchors; guard against overlap or clipped
	# system destinations in the native 16:9 landscape viewport.
	var home_canvas := _find_named(app, "HomeReferenceLayout") as Control
	var home_canvas_rect := home_canvas.get_global_rect() if home_canvas != null else Rect2()
	var home_layout_names := ["HomeCampaign", "HomeTowerCard", "HomeDungeonCard", "HomeTeamStrip", "HomeActivePet", "HomePowerSummary"]
	if _find_named(app, "HomeStatus") is Control:
		home_layout_names.append("HomeStatus")
	var home_layout_controls: Array[Control] = []
	for control_name in home_layout_names:
		var home_control := _find_named(app, control_name) as Control
		_check(home_control != null, "Reference home layout must include %s." % control_name)
		if home_control == null:
			continue
		var home_rect := home_control.get_global_rect()
		_check(home_rect.size.x > 0.0 and home_rect.size.y > 0.0, "%s must have a visible layout rectangle." % control_name)
		_check(home_rect.position.x >= home_canvas_rect.position.x - 1.0 and home_rect.position.y >= home_canvas_rect.position.y - 1.0 and home_rect.end.x <= home_canvas_rect.end.x + 1.0 and home_rect.end.y <= home_canvas_rect.end.y + 1.0, "%s must remain inside the home reference canvas." % control_name)
		home_layout_controls.append(home_control)
	for first_index in range(home_layout_controls.size()):
		for second_index in range(first_index + 1, home_layout_controls.size()):
			var first_rect := home_layout_controls[first_index].get_global_rect()
			var second_rect := home_layout_controls[second_index].get_global_rect()
			_check(not first_rect.intersects(second_rect), "%s and %s must not overlap in the reference home layout." % [home_layout_controls[first_index].name, home_layout_controls[second_index].name])
	_check(_find_named(app, "LandscapeNavInventory") is Button and _find_named(app, "LandscapeNavForge") is Button, "Left navigation must expose separate inventory and forge shortcuts.")
	var forge_shortcut := _find_named(app, "LandscapeNavForge") as Button
	if forge_shortcut != null:
		forge_shortcut.emit_signal("pressed")
		await process_frame
		await process_frame
		var inventory_scroll := _find_named(app, "InventoryScroll") as ScrollContainer
		var forge_projects := _find_named(app, "ForgeProjectsPanel") as Control
		_check(str(app.get("page")) == "inventory" and inventory_scroll != null and forge_projects != null and inventory_scroll.scroll_vertical + inventory_scroll.size.y >= forge_projects.position.y + forge_projects.size.y - 2, "Forge shortcut must open inventory directly at the existing forge projects section.")
		var inventory_shortcut := _find_named(app, "LandscapeNavInventory") as Button
		_check(inventory_shortcut != null and bool(forge_shortcut.get_meta("is_active_navigation", false)) and not bool(inventory_shortcut.get_meta("is_active_navigation", false)), "Forge shortcut must be visibly selected without marking Inventory as the active destination.")
		app.call("_navigate", "home")
		await process_frame
		_check(inventory_shortcut != null and not bool(forge_shortcut.get_meta("is_active_navigation", false)) and not bool(inventory_shortcut.get_meta("is_active_navigation", false)), "Returning home must clear the selected side-navigation destination.")
		if inventory_shortcut != null:
			inventory_shortcut.emit_signal("pressed")
			await process_frame
			_check(bool(inventory_shortcut.get_meta("is_active_navigation", false)) and not bool(forge_shortcut.get_meta("is_active_navigation", false)), "Inventory shortcut must select Inventory independently from Forge.")
		app.call("_navigate", "home")
		await process_frame
	var shop_shortcut := _find_named(app, "DockLoja") as Button
	if shop_shortcut != null:
		shop_shortcut.emit_signal("pressed")
		await process_frame
		_check(str(app.get("page")) == "summon", "Shop shortcut must open the existing summon screen without creating a new shop system.")
		app.call("_navigate", "home")
		await process_frame
	var world_preview := WorldArt.new()
	for biome in ["wisteria", "ashes", "ice", "rift"]:
		world_preview.set_region(biome)
		_check(str(world_preview.get("region")) == biome, "World art must support the %s biome." % biome)
	world_preview.free()
	app.call("_navigate", "dungeon")
	await process_frame
	_check(_find_named(app, "ScreenTitleBar") != null, "Non-home native screens must retain the gold title ribbon.")
	app.call("_normalize_panels")
	_check(_panels_have_valid_layout(app), "Dungeon panels must stack their summary text vertically.")
	_check(_find_named(app, "DungeonFloor_01") != null, "Dungeon map must expose the current first floor.")
	_check(_find_named(app, "DungeonFloor_02") != null and (_find_named(app, "DungeonFloor_02") as Button).disabled, "Future dungeon floors must remain locked.")
	for floor_id in range(1, 6):
		_check(_find_named(app, "DungeonFloor_%02d" % floor_id) != null, "Dungeon map must render floor %d." % floor_id)
	_check(DungeonRules.FLOOR_COUNT == 5 and DungeonRules.DAILY_ENTRIES == 3, "Dungeon must expose five floors and three daily entries.")
	var dungeon_button := _find_named(app, "DungeonFloor_01") as Button
	if dungeon_button != null:
		dungeon_button.emit_signal("pressed")
		await process_frame
	_check(str(app.get("battle").get("kind", "")) == "dungeon", "Starting the current dungeon floor must enter a dungeon battle.")
	_check(_find_named(app, "DungeonEnemyArt") != null, "Dungeon battle must render its unique floor pixel art.")
	state = game_state.get("data")
	_check(state["dungeon"]["entries"] == 1, "Dungeon entry must be saved as soon as the battle starts.")
	app.call("_on_retreat")
	await process_frame
	state = game_state.get("data")
	_check(int(state["dungeon"]["entries"]) == 1 and str(app.get("page")) == "dungeon", "Retreat must not refund the consumed dungeon entry.")
	app.call("_navigate", "campaign")
	await process_frame
	app.call("_normalize_panels")
	_check(_panels_have_valid_layout(app), "Campaign panels must stack their summary text vertically.")
	_check(_find_named(app, "CampaignStage_01") != null, "Campaign map must expose the current first stage.")
	_check(_find_named(app, "CampaignStage_02") != null and (_find_named(app, "CampaignStage_02") as Button).disabled, "Future campaign stages must remain locked.")
	for stage_id in range(1, 13):
		_check(_find_named(app, "CampaignStage_%02d" % stage_id) != null, "Campaign map must render stage %d." % stage_id)
	_check(CampaignRules.STAGE_COUNT == 12, "Native campaign must contain all twelve stages.")
	var stage_button := _find_named(app, "CampaignStage_01") as Button
	if stage_button != null:
		stage_button.emit_signal("pressed")
		await process_frame
	_check(str(app.get("battle").get("kind", "")) == "story", "Starting the current stage must enter a campaign battle.")
	_check(_find_named(app, "Battlefield") != null, "Campaign battle must reuse the native battlefield UI.")
	app.call("_on_retreat")
	await process_frame
	_check(int(state["stage"]) == 1 and str(app.get("page")) == "campaign", "Retreat must preserve campaign progress and return to the map.")
	app.call("_navigate", "bosses")
	await process_frame
	app.call("_normalize_panels")
	_check(_panels_have_valid_layout(app), "Boss challenge cards must use the normalized reference panel layout.")
	_check(_find_named(app, "BossCard_elder-dragon") != null and _find_named(app, "ChallengeBoss_elder-dragon") != null, "Boss screen must expose the first native boss challenge.")
	_check((_find_named(app, "ChallengeBoss_void-matriarch") as Button).disabled and (_find_named(app, "ChallengeBoss_orynth") as Button).disabled, "Later boss challenges must remain locked until the prior boss is defeated.")
	var first_boss_button := _find_named(app, "ChallengeBoss_elder-dragon") as Button
	if first_boss_button != null:
		first_boss_button.emit_signal("pressed")
		await process_frame
	_check(str(app.get("battle").get("kind", "")) == "boss" and str(app.get("battle").get("boss_id", "")) == "elder-dragon", "Starting the first challenge must enter the native boss battle.")
	_check(_find_named(app, "BossPixelArt") != null, "Boss battle must render its original boss-specific pixel sprite.")
	var animated_boss := _find_named(app, "BossPixelArt")
	_check(animated_boss != null and animated_boss.is_processing(), "Boss pixel art must run its lightweight idle animation.")
	await create_timer(0.18).timeout
	_check(animated_boss != null and float(animated_boss.get("animation_clock")) > 0.0, "Boss idle animation clock must advance during the encounter.")
	var boss_party := _find_named(app, "PartyRoster") as Control
	var boss_party_rect := boss_party.get_global_rect() if boss_party != null else Rect2()
	var boss_host := app.get("content_host") as Control
	var boss_host_rect := boss_host.get_global_rect() if boss_host != null else Rect2()
	var boss_viewport := app.get_viewport_rect()
	_check(boss_party != null and boss_party.get_child_count() == 1 and boss_party.get_child(0).get_child_count() == 4, "Boss combat must preserve all four party slots.")
	_check(boss_party != null and boss_party_rect.end.y <= minf(boss_host_rect.end.y, boss_viewport.end.y - 16.0), "Boss combat roster must remain fully visible with 16px lower viewport clearance at 640x360.")
	app.call("_on_retreat")
	await process_frame
	_check(str(app.get("page")) == "bosses" and app.get("battle").is_empty(), "Retreating from a boss must return to the boss challenge list without claiming rewards.")
	_check(BossRules.BOSSES.size() == 3, "Native boss mode must expose all three original boss encounters.")
	for wave in range(TowerRules.ENEMIES.size()):
		state["wave"] = wave
		app.call("_show_tower")
		await process_frame
		var enemy_art := _find_enemy_art(app)
		_check(enemy_art != null, "Tower screen must create enemy pixel art for wave %d." % wave)
		if enemy_art != null:
			_check(str(enemy_art.get("enemy_name")) == str(TowerRules.ENEMIES[wave]["name"]), "Tower monster art must match its floor enemy.")
	state["wave"] = 0
	app.call("_begin_tower")
	await process_frame
	_check(_find_enemy_art(app) != null, "Combat screen must render its matching monster.")
	_check(_find_named(app, "CombatHud") != null, "Landscape combat HUD must be present.")
	app.call("_navigate", "summon")
	await process_frame
	var summon_banner := _find_named(app, "SummonPortalArt") as TextureRect
	_check(summon_banner != null, "Summon screen must render its illustrated feature banner.")
	_check(summon_banner != null and summon_banner.texture != null and summon_banner.texture.resource_path.ends_with("summon_wisteria_banner.png"), "Summon banner must load the integrated Wisteria pixel-art asset.")
	_check(_find_named(app, "FeaturedSummonGuardian") != null, "Summon feature panel must show its featured pixel guardian portrait.")
	_check(_find_named(app, "SummonGem1") != null and _find_named(app, "SummonGem10") != null, "Summon panel must preserve one-pull and ten-pull actions.")
	app.call("_begin_tower")
	await process_frame
	_check(_find_named(app, "Battlefield") != null, "Landscape battlefield panel must be present.")
	var battlefield_node := _find_named(app, "Battlefield") as Control
	_check(battlefield_node != null and battlefield_node.custom_minimum_size.y <= 100, "Landscape battlefield must stay compact enough for the 640x360 viewport.")
	var arena_art := _find_named(app, "ArenaArt")
	_check(arena_art != null and arena_art.get_script() == ArenaArt, "Combat battlefield must include the original pixel-art arena backdrop.")
	var actions := _find_named(app, "CombatActions")
	_check(actions != null and actions.get_child_count() == 5, "Combat must expose attack, hero skill, pet skill, auto toggle and retreat actions.")
	_check(_find_named(app, "AutoBattleToggle") != null, "Combat must expose the opt-in auto battle toggle.")
	var auto_state: Dictionary = app.get("game_state").data
	var auto_balances := [int(auto_state["gold"]), int(auto_state["gems"]), int(auto_state["tickets"])]
	app.call("_toggle_auto_battle")
	_check(bool(app.get("auto_battle_enabled")), "Auto battle toggle must enable the automation loop.")
	_check(auto_balances == [int(auto_state["gold"]), int(auto_state["gems"]), int(auto_state["tickets"])], "Enabling automation must not spend currencies.")
	app.call("_on_auto_battle_tick")
	_check(int(auto_state["wave"]) == 1 and app.get("battle").is_empty(), "An automated Tower victory must claim its normal reward and advance exactly one wave.")
	var earned_gold := int(auto_state["gold"])
	app.call("_on_auto_battle_tick")
	_check(not app.get("battle").is_empty() and int(app.get("battle")["wave"]) == 1, "Auto progression must start the next Tower encounter after a saved victory.")
	_check(bool(app.get("auto_battle_enabled")) and int(auto_state["gold"]) >= earned_gold, "Auto progression must remain active without reducing earned gold.")
	app.call("_toggle_auto_battle")
	_check(not bool(app.get("auto_battle_enabled")), "Auto battle toggle must stop the automation loop immediately.")
	# Defeat must stop the real AUTO loop and refresh its visible state.
	state = game_state.get("data")
	state["wave"] = 0
	app.call("_begin_tower")
	await process_frame
	var defeat_battle: Dictionary = app.get("battle")
	defeat_battle["enemy"]["hp"] = 999999999
	defeat_battle["enemy"]["atk"] = 999999999
	defeat_battle["team_hp"] = 1.0
	app.call("_toggle_auto_battle")
	app.call("_on_auto_battle_tick")
	_check(bool(app.get("battle").get("done", false)) and not bool(app.get("battle").get("won", false)), "AUTO test encounter must reach a real defeat without killing the enemy.")
	app.call("_on_auto_battle_tick")
	_check(not bool(app.get("auto_battle_enabled")) and app.get("auto_battle_timer").is_stopped(), "Defeat handling must disable AUTO and leave its timer stopped.")
	_check(_find_named(app, "AutoBattleToggle") != null and str((_find_named(app, "AutoBattleToggle") as Button).text).contains("OFF"), "Defeat must refresh the visible AUTO control to OFF.")
	# Navigating away is an explicit interruption and must stop the timer.
	state = game_state.get("data")
	state["wave"] = 0
	app.call("_begin_tower")
	await process_frame
	app.call("_toggle_auto_battle")
	_check(bool(app.get("auto_battle_enabled")), "AUTO must be active before navigation interruption.")
	app.call("_navigate", "heroes")
	_check(not bool(app.get("auto_battle_enabled")) and app.get("auto_battle_timer").is_stopped(), "Manual navigation must stop AUTO and its timer immediately.")
	# Retreat while AUTO is active must not leave an orphaned timer or battle.
	state = game_state.get("data")
	state["wave"] = 0
	app.call("_begin_tower")
	await process_frame
	app.call("_toggle_auto_battle")
	app.call("_on_retreat")
	_check(not bool(app.get("auto_battle_enabled")) and app.get("auto_battle_timer").is_stopped() and app.get("battle").is_empty(), "Retreat must stop AUTO, clear the battle and stop the timer.")
	# An exhausted dungeon must stop automatic continuation without consuming another entry.
	state = game_state.get("data")
	state["dungeon"] = {"day":DungeonRules.current_day_key(),"entries":DungeonRules.DAILY_ENTRIES,"floor":1}
	app.call("_navigate", "dungeon")
	app.set("auto_battle_enabled", true)
	app.set("auto_battle_mode", "dungeon")
	app.call("_on_auto_battle_tick")
	state = game_state.get("data")
	_check(not bool(app.get("auto_battle_enabled")) and app.get("auto_battle_timer").is_stopped(), "AUTO must stop when the daily dungeon entry limit is exhausted.")
	_check(int(state["dungeon"]["entries"]) == DungeonRules.DAILY_ENTRIES and app.get("battle").is_empty(), "Exhausted AUTO continuation must not consume an extra dungeon entry or start a battle.")
	var party := _find_named(app, "PartyRoster")
	var combat_host := app.get("content_host") as Control
	var party_rect := (party as Control).get_global_rect() if party is Control else Rect2()
	var combat_host_rect := combat_host.get_global_rect() if combat_host != null else Rect2()
	var viewport_rect := app.get_viewport_rect()
	_check(party is Control and party_rect.size.y > 0.0 and party_rect.position.y >= combat_host_rect.position.y - 1.0 and party_rect.end.y <= minf(combat_host_rect.end.y, viewport_rect.end.y - 16.0), "Combat party roster must remain fully visible with 16px of lower viewport clearance in the 640x360 landscape viewport.")
	_check(party != null and party.get_child_count() == 1 and party.get_child(0).get_child_count() == 4, "Landscape combat must show four party slots.")
	for slot in range(3):
		var guardian_node := _find_named(app, "GuardianArt_%d" % slot)
		_check(guardian_node != null and guardian_node.get_script() == CharacterSprite, "Equipped hero slot %d must render its unique animated 100-hero atlas sprite." % slot)
	app.call("_on_retreat")
	await process_frame
	# Real combat actions must play the active hero's matching visual animation.
	app.call("_begin_tower")
	await process_frame
	var animation_battle: Dictionary = app.get("battle")
	animation_battle["enemy"]["hp"] = 999999999
	animation_battle["enemy"]["max_hp"] = 999999999
	app.set("pending_enemy_action", "attack")
	app.call("_show_battle")
	var counterattack_art := _find_named(app, "CombatEnemyArt")
	_check(counterattack_art != null and counterattack_art.has_method("is_action_active") and bool(counterattack_art.call("is_action_active")), "Landscape battle must play the enemy counterattack effect when an incoming hit is resolved.")
	var active_combat_hero := str(game_state.get("data")["team"][0])
	app.call("_on_attack")
	await process_frame
	var combat_hero_sprite := _find_named(app, "CombatHeroSprite") as TextureRect
	_check(combat_hero_sprite != null and combat_hero_sprite.get_script() == CharacterSprite, "Battlefield must display the active team's animated hero.")
	if combat_hero_sprite != null:
		_check(combat_hero_sprite.atlas_texture.region == CharacterSprite.frame_region(active_combat_hero, 2), "Basic attack must trigger the active hero's attack animation in the battlefield.")
	app.call("_on_hero_skill")
	await process_frame
	combat_hero_sprite = _find_named(app, "CombatHeroSprite") as TextureRect
	_check(combat_hero_sprite != null and combat_hero_sprite.atlas_texture.region == CharacterSprite.frame_region(active_combat_hero, 4), "Hero skill must trigger the active hero's unique skill animation in the battlefield.")
	app.call("_on_retreat")
	await process_frame
	app.call("_show_heroes")
	await process_frame
	var host: VBoxContainer = app.get("content_host")
	_check(host.get_child_count() >= 4, "Heroes screen must render title, summary, index and collection footer.")
	var hero_scroll := _find_named(app, "HeroIndexScroll") as ScrollContainer
	var hero_grid := _find_named(app, "HeroIndexGrid") as GridContainer
	_check(hero_scroll != null and hero_scroll.get_child_count() == 1, "Hero index must be scrollable.")
	_check(hero_grid != null and hero_grid.get_child_count() == 100, "Hero index must render all 100 compact catalog cards.")
	_check(hero_grid != null and hero_grid.columns == 4, "Hero cards must use the wider four-column layout for readable names on landscape screens.")
	if hero_grid != null:
		var illustrated_cards := 0
		var unique_hero_regions: Dictionary = {}
		var unique_idle_frames: Dictionary = {}
		for hero_card in hero_grid.get_children():
			if hero_card.get_script() != null and hero_card.get_script().resource_path.ends_with("hero_collection_card.gd") and _count_named(hero_card, "HeroPixelPortrait") == 1:
				illustrated_cards += 1
				var portrait := _find_named(hero_card, "HeroPixelPortrait") as TextureRect
				if portrait != null and portrait.get_script() == CharacterSprite:
					var hero_id := str(hero_card.name).trim_prefix("HeroCard_").replace("_", "-")
					unique_hero_regions[CharacterSprite.sprite_index(hero_id)] = true
					_check(CharacterSprite.has_character(hero_id), "Every catalog hero must resolve to a dedicated atlas sprite: %s." % hero_id)
		_check(illustrated_cards == 100, "All 100 unique hero portraits must contain their own pixel-art portrait.")
		_check(unique_hero_regions.size() == 100, "The 100 catalog portraits must map to 100 distinct atlas cells.")
		_check(CharacterSprite.ATLAS.get_width() == 640 and CharacterSprite.ATLAS.get_height() == 3840, "The 100-hero atlas must contain six 64x64 frames per hero.")
		for hero_id in CharacterSprite.hero_ids():
			var idle_a := CharacterSprite.frame_region(str(hero_id), 0)
			var idle_b := CharacterSprite.frame_region(str(hero_id), 1)
			_check(idle_a.size == Vector2(64, 64) and idle_b.size == Vector2(64, 64) and idle_a.position != idle_b.position, "Hero %s must expose two separate idle frames." % str(hero_id))
			unique_idle_frames[str(idle_a.position)] = true
			unique_idle_frames[str(idle_b.position)] = true
			_check(idle_a.position.x >= 0 and idle_a.position.x < 640 and idle_b.position.y < 3840, "Hero %s idle frames must stay inside the atlas." % str(hero_id))
		_check(unique_idle_frames.size() == 200, "Every hero idle frame must occupy its own non-overlapping atlas cell.")
	_check(_find_named(app, "SelectedHeroDetails") != null and _find_named(app, "SelectedHeroPortrait") != null, "Hero index must show the selected hero portrait and detail panel.")
	var selected_portrait := _find_named(app, "SelectedHeroPortrait") as TextureRect
	_check(selected_portrait != null and selected_portrait.get_script() == CharacterSprite, "Selected hero detail must use the same unique animated atlas sprite as its collection card.")
	_check(_find_named(app, "SelectedHeroDetailsScroll") is ScrollContainer, "Selected hero details must remain scrollable on short landscape screens.")
	var selected_card := _find_named(app, "HeroCard_golem") as Button
	_check(selected_card != null and bool(selected_card.get_meta("is_selected_hero", false)), "The currently selected hero card must have a persistent selected state.")
	app.call("_select_hero", "golem")
	await process_frame
	_check(_find_named(app, "SelectedHeroToggle") != null, "Owned hero detail must expose the team equip/remove action.")
	state = game_state.get("data")
	state["pets"] = ["wisp", "fox", "drake", "celestial"]
	state["pet_progress"] = {"wisp":{"level":1,"stars":0},"fox":{"level":1,"stars":0},"drake":{"level":1,"stars":0},"celestial":{"level":1,"stars":0}}
	var pet_currency_before := [int(state["gold"]), int(state["gems"]), int(state["tickets"]), int(state["pet_essence"])]
	app.call("_show_pets")
	await process_frame
	host = app.get("content_host")
	_check(host.get_child_count() >= 4, "Pets screen must render active companion and catalog.")
	var pet_scroll: ScrollContainer = null
	for child in host.get_children():
		if child is ScrollContainer:
			pet_scroll = child
			break
	_check(pet_scroll != null and pet_scroll.get_child_count() == 1, "Pet catalog must be scrollable.")
	for pet_id in EterTowerRules.PETS.keys():
		var pet_sprite := _find_named(app, "PetPixelArt_" + str(pet_id))
		_check(pet_sprite != null and pet_sprite.get_script() == PetArt, "Pet %s must have its own original pixel-art sprite." % str(pet_id))
	_check(EterTowerRules.PETS.size() == 7, "The native companion collection must show all seven original pet designs.")
	_check(_find_named(app, "RecommendBestPet") != null, "Pet screen must expose preview-first best-pet recommendation.")
	var pet_currency_before_copy := pet_currency_before.duplicate()
	var recommend_pet_button := _find_named(app, "RecommendBestPet") as Button
	if recommend_pet_button != null:
		recommend_pet_button.emit_signal("pressed")
		await process_frame
	var pet_dialog := _find_named(app, "ConfirmRecommendedPet") as ConfirmationDialog
	_check(pet_dialog != null and pet_dialog.visible, "Pet recommendation must require explicit confirmation.")
	if pet_dialog != null:
		pet_dialog.confirmed.emit()
		await process_frame
	state = game_state.get("data")
	_check(str(state["active_pet"]) == "celestial", "Confirming the recommendation must equip the best owned pet.")
	_check(pet_currency_before_copy == [int(state["gold"]), int(state["gems"]), int(state["tickets"]), int(state["pet_essence"])], "Pet recommendation must not spend currencies.")
	app.call("_navigate", "summon")
	await process_frame
	app.call("_normalize_panels")
	_check(_panels_have_valid_layout(app), "Summon panels must stack their rates and guarantee text vertically.")
	_check(_find_named(app, "SummonGem1") != null, "Summon portal must expose single gem summon.")
	_check(_find_named(app, "SummonGem10") != null, "Summon portal must expose ten gem summon.")
	_check(_find_named(app, "SummonTicket1") != null, "Summon portal must expose ticket summon.")
	_check(_find_named(app, "SummonTicket10") != null, "Summon portal must expose ten-ticket summon.")
	_check(GachaRules.RARITY_TABLE.size() == 7, "Summon portal must expose all seven rarity tiers.")
	_check(WebSaveImporter != null, "Web save importer must be loadable.")
	state = game_state.get("data")
	state["gold"] = 5000
	state["equipment"] = []
	app.call("_navigate", "inventory")
	await process_frame
	app.call("_normalize_panels")
	_check(_panels_have_valid_layout(app), "Inventory panels must stack labels, selectors and controls vertically.")
	_check(_find_named(app, "EquipmentHeroSelect") != null, "Inventory must expose the owned hero selector.")
	_check(_find_named(app, "RecommendBestTeam") != null, "Inventory must expose preview-first best-team automation.")
	_check(_find_named(app, "AutoEquipBest") != null, "Inventory must expose preview-first best-gear automation.")
	_check(_find_named(app, "Forge_iron-sword") != null, "Forge must expose the native equipment catalog.")
	_check(EquipmentCatalog.ITEMS.size() == 9 and EquipmentRules != null, "Inventory must load all nine native gear definitions.")
	for gear_id in EquipmentCatalog.ITEMS.keys():
		var gear_sprite := _find_named(app, "ForgeArt_" + str(gear_id))
		_check(gear_sprite != null and gear_sprite.get_script() == GearArt, "Equipment %s must render its dedicated pixel-art icon." % str(gear_id))
	var forge_button := _find_named(app, "Forge_iron-sword") as Button
	_check(forge_button != null and not forge_button.disabled, "Forge action must be available when the player has enough gold.")
	if forge_button != null:
		forge_button.emit_signal("pressed")
		await process_frame
	var live_state: Dictionary = game_state.get("data")
	_check(live_state["equipment"].size() == 1 and live_state["gold"] == 4820, "Forge button must spend gold and add the equipment.")
	var equip_button := _find_named(app, "EquipGear_iron-sword") as Button
	_check(equip_button != null, "Owned gear must expose an equip action.")
	if equip_button != null:
		equip_button.emit_signal("pressed")
		await process_frame
	live_state = game_state.get("data")
	var equipped_uid := str(live_state["equipped"]["golem"]["weapon"])
	_check(not equipped_uid.is_empty(), "Equip button must assign the item to the selected hero.")
	var upgrade_button := _find_named(app, "UpgradeGear_iron-sword") as Button
	if upgrade_button != null:
		upgrade_button.emit_signal("pressed")
		await process_frame
	live_state = game_state.get("data")
	_check(int(live_state["equipment"][0]["level"]) == 2, "Upgrade button must increase gear level.")
	var remove_button := _find_named(app, "Unequip_weapon") as Button
	if remove_button != null:
		remove_button.emit_signal("pressed")
		await process_frame
	live_state = game_state.get("data")
	_check(not live_state["equipped"].has("golem") or not live_state["equipped"]["golem"].has("weapon"), "Unequip button must remove the gear slot.")
	# Inject a deterministic save failure without touching the real user:// save files.
	var original_game_state: Object = game_state
	var failing_state = FailingGameState.new()
	failing_state.data = game_state.get("data").duplicate(true)
	var before_dungeon_failure: Dictionary = failing_state.data.duplicate(true)
	app.set("game_state", failing_state)
	app.call("_begin_dungeon_floor")
	_check(failing_state.data == before_dungeon_failure, "Dungeon entry save failure must roll back the consumed entry and preserve the full state.")
	_check(app.get("battle").is_empty(), "Dungeon entry save failure must not leave a live battle behind.")
	# A claimed campaign reward must also roll back and stop AUTO if persistence fails.
	var failed_claim_battle: Dictionary = CampaignRules.new_encounter(failing_state.data)
	failed_claim_battle["enemy"]["hp"] = 0
	failed_claim_battle["done"] = true
	failed_claim_battle["won"] = true
	app.set("battle", failed_claim_battle)
	var before_reward_failure: Dictionary = failing_state.data.duplicate(true)
	app.set("auto_battle_enabled", true)
	app.set("auto_battle_mode", "story")
	app.get("auto_battle_timer").start()
	app.call("_claim_encounter_reward")
	_check(failing_state.data == before_reward_failure, "Reward save failure must restore the exact previous progression and balances.")
	_check(not bool(app.get("battle").get("reward_claimed", false)), "Reward save failure must leave the reward claim retryable.")
	_check(not bool(app.get("auto_battle_enabled")) and app.get("auto_battle_timer").is_stopped(), "Reward save failure must stop AUTO and its timer.")
	app.set("game_state", original_game_state)
	state = game_state.get("data")
	app.call("_navigate", "settings")
	await process_frame
	_check(_find_named(app, "ImportWebSave") != null, "Settings must expose web save import.")
	app.call("_normalize_panels")
	await process_frame
	_check(_panels_have_valid_layout(app), "Every multi-control PanelContainer must stack its children instead of overlapping them.")
	if failures > 0:
		push_error("Godot UI smoke failed: %d assertion(s)." % failures)
		quit(1)
		return
	print("Godot UI smoke: landscape shell, native boss challenge menu and battle, 12 Tower monsters, 12-stage campaign, five-floor dungeon map, daily entry persistence, unique dungeon pixel art, campaign battle, battlefield HUD, four party slots, combat actions and enemy/boss/dungeon counterattack effects, 100 unique animated hero portraits, pets, summon portal, equipment inventory, forge and web save import loaded; 0 failures.")
	quit(0)
