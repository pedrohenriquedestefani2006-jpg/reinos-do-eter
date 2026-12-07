extends SceneTree

const EnemyArt = preload("res://scripts/pixel_enemy.gd")
const TowerRules = preload("res://scripts/tower_rules.gd")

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
	if failures > 0:
		push_error("Godot UI smoke failed: %d assertion(s)." % failures)
		quit(1)
		return
	print("Godot UI smoke: home, 12 Tower monsters, combat, heroes and pets loaded; 0 failures.")
	quit(0)
