extends SceneTree

const OUTPUT_DIR := "/tmp/reinos-eter-reference-shots"
const SCENE_PATH := "res://scenes/main.tscn"

var failures := 0

func _initialize() -> void:
	call_deferred("_capture_all")

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func _settle() -> void:
	await process_frame
	await process_frame
	await create_timer(0.25).timeout

func _capture(app: Control, name: String) -> void:
	await _settle()
	var image := root.get_texture().get_image()
	_check(image != null and not image.is_empty(), "Viewport image must exist for " + name)
	if image == null or image.is_empty():
		return
	var path := OUTPUT_DIR.path_join(name + ".png")
	var error := image.save_png(path)
	_check(error == OK, "Could not save screenshot: " + path)
	print("SCREENSHOT " + path + " " + str(image.get_width()) + "x" + str(image.get_height()))

func _capture_all() -> void:
	var mkdir_error := DirAccess.make_dir_recursive_absolute(OUTPUT_DIR)
	_check(mkdir_error == OK or mkdir_error == ERR_ALREADY_EXISTS, "Could not create screenshot output directory.")
	var packed: PackedScene = load(SCENE_PATH)
	_check(packed != null, "Main scene must load for visual capture.")
	if packed == null:
		quit(1)
		return
	var app := packed.instantiate() as Control
	root.add_child(app)
	await _settle()
	await _capture(app, "01-home")
	app.call("_navigate", "heroes")
	await _capture(app, "02-heroes")
	app.call("_navigate", "pets")
	await _capture(app, "03-pets")
	app.call("_navigate", "inventory")
	await _capture(app, "04-inventory")
	app.call("_navigate", "summon")
	await _capture(app, "05-summon")
	app.call("_navigate", "dungeon")
	await _capture(app, "06-dungeon")
	app.call("_navigate", "campaign")
	await _capture(app, "07-campaign")
	app.call("_navigate", "tower")
	await _capture(app, "08-tower")
	app.call("_begin_tower")
	await _capture(app, "09-combat")
	app.call("_navigate", "bosses")
	await _capture(app, "10-bosses")
	app.call("_begin_boss", "elder-dragon")
	await _capture(app, "11-boss-combat")
	_check(failures == 0, "Reference screenshot capture had failures.")
	if failures == 0:
		print("Godot reference screenshots: 11 screens captured successfully.")
		quit(0)
	else:
		quit(1)
