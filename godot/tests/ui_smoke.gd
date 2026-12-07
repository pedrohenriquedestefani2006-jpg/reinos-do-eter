extends SceneTree

const EnemyArt = preload("res://scripts/pixel_enemy.gd")
const ArenaArt = preload("res://scripts/pixel_arena.gd")
const GuardianArt = preload("res://scripts/pixel_guardian.gd")
const TowerRules = preload("res://scripts/tower_rules.gd")
const GachaRules = preload("res://scripts/gacha_rules.gd")
const WebSaveImporter = preload("res://scripts/web_save_importer.gd")
const EquipmentRules = preload("res://scripts/equipment_rules.gd")
const EquipmentCatalog = preload("res://scripts/equipment_catalog.gd")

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

func _run_ui_smoke() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	_check(packed != null, "Native main scene must load.")
	if packed == null:
		quit(1)
		return
	var app: Control = packed.instantiate()
	root.add_child(app)
	await process_frame
	_check(app.get("content_host") != null, "Main UI shell must initialize its content host.")
	_check(app.get_script().resource_path.ends_with("landscape_app.gd"), "Native entry scene must use the landscape presentation.")
	var game_state: Object = app.get("game_state")
	var state: Dictionary = game_state.get("data")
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
	_check(_find_named(app, "Battlefield") != null, "Landscape battlefield panel must be present.")
	var arena_art := _find_named(app, "ArenaArt")
	_check(arena_art != null and arena_art.get_script() == ArenaArt, "Combat battlefield must include the original pixel-art arena backdrop.")
	var actions := _find_named(app, "CombatActions")
	_check(actions != null and actions.get_child_count() == 4, "Combat must expose attack, hero skill, pet skill and retreat actions.")
	var party := _find_named(app, "PartyRoster")
	_check(party != null and party.get_child_count() == 1 and party.get_child(0).get_child_count() == 4, "Landscape combat must show four party slots.")
	for slot in range(3):
		var guardian_node := _find_named(app, "GuardianArt_%d" % slot)
		_check(guardian_node != null and guardian_node.get_script().resource_path.ends_with("pixel_guardian.gd"), "Equipped hero slot %d must render its original pixel-art guardian sprite." % slot)
	app.call("_on_retreat")
	await process_frame
	app.call("_show_heroes")
	await process_frame
	var host: VBoxContainer = app.get("content_host")
	_check(host.get_child_count() >= 5, "Heroes screen must render summary, roster and scroll container.")
	var hero_scroll: ScrollContainer = null
	for child in host.get_children():
		if child is ScrollContainer:
			hero_scroll = child
			break
	_check(hero_scroll != null and hero_scroll.get_child_count() == 1, "Heroes roster must be scrollable.")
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
	app.call("_navigate", "summon")
	await process_frame
	_check(_find_named(app, "SummonGem1") != null, "Summon portal must expose single gem summon.")
	_check(_find_named(app, "SummonGem10") != null, "Summon portal must expose ten gem summon.")
	_check(_find_named(app, "SummonTicket1") != null, "Summon portal must expose ticket summon.")
	_check(_find_named(app, "SummonTicket10") != null, "Summon portal must expose ten-ticket summon.")
	_check(GachaRules.RARITY_TABLE.size() == 7, "Summon portal must expose all seven rarity tiers.")
	_check(WebSaveImporter != null, "Web save importer must be loadable.")
	state["gold"] = 5000
	state["equipment"] = [{"uid":"smoke-iron-sword","itemId":"iron-sword","level":1}]
	app.call("_navigate", "inventory")
	await process_frame
	_check(_find_named(app, "EquipmentHeroSelect") != null, "Inventory must expose the owned hero selector.")
	_check(_find_named(app, "Forge_iron-sword") != null, "Forge must expose the native equipment catalog.")
	_check(_find_named(app, "EquipGear_iron-sword") != null, "Owned gear must expose an equip action.")
	_check(EquipmentCatalog.ITEMS.size() == 9 and EquipmentRules != null, "Inventory must load all nine native gear definitions.")
	app.call("_navigate", "settings")
	await process_frame
	_check(_find_named(app, "ImportWebSave") != null, "Settings must expose web save import.")
	if failures > 0:
		push_error("Godot UI smoke failed: %d assertion(s)." % failures)
		quit(1)
		return
	print("Godot UI smoke: landscape shell, 12 Tower monsters, battlefield HUD, four party slots, combat actions, heroes, pets, summon portal, equipment inventory, forge and web save import loaded; 0 failures.")
	quit(0)
