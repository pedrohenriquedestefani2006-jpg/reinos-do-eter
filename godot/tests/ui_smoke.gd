extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("_run_ui_smoke")

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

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
	print("Godot UI smoke: home, heroes and pets screens loaded; 0 failures.")
	quit(0)
