extends SceneTree
const App = preload("res://scripts/app.gd")
const LandscapeApp = preload("res://scripts/landscape_app.gd")
var failures := 0
func _initialize() -> void:
	_run()
	if failures == 0:
		print("Android landscape profile: 640x360, integer nearest scaling, landscape orientation, Compatibility renderer, 60 FPS cap and touch target baseline; 0 failures.")
		quit(0)
	else:
		push_error("Android landscape profile: %d failure(s)." % failures)
		quit(1)
func _check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)
func _run() -> void:
	_check(int(ProjectSettings.get_setting("display/window/size/viewport_width", 0)) == 640, "Logical viewport width must remain 640 for the landscape reference composition.")
	_check(int(ProjectSettings.get_setting("display/window/size/viewport_height", 0)) == 360, "Logical viewport height must remain 360 for the landscape reference composition.")
	_check(str(ProjectSettings.get_setting("display/window/stretch/scale_mode", "")) == "integer", "Pixel art must use integer scaling on Android.")
	_check(int(ProjectSettings.get_setting("display/window/handheld/orientation", -1)) == 0, "Android handheld orientation must be landscape.")
	_check(str(ProjectSettings.get_setting("rendering/renderer/rendering_method.mobile", "")) == "gl_compatibility", "Android must use the lightweight Compatibility renderer.")
	_check(int(ProjectSettings.get_setting("rendering/textures/canvas_textures/default_texture_filter", -1)) == 0, "Pixel art default texture filtering must remain nearest-neighbor.")
	_check(bool(ProjectSettings.get_setting("rendering/2d/snap/snap_2d_transforms_to_pixel", false)) and bool(ProjectSettings.get_setting("rendering/2d/snap/snap_2d_vertices_to_pixel", false)), "Pixel art transforms and vertices must snap to the pixel grid.")
	_check(int(ProjectSettings.get_setting("application/run/max_fps", 0)) == 60, "The native profile must retain its 60 FPS frame cap.")
	var app := App.new()
	var button := app.call("_make_button", "TOQUE") as Button
	_check(button != null and button.custom_minimum_size.y >= 28.0, "Primary controls must retain at least 28 logical pixels of touch height.")
	var landscape := LandscapeApp.new()
	var nav := VBoxContainer.new()
	landscape.call("_add_landscape_nav", nav, "TESTE", "home")
	var nav_button := nav.get_child(0) as Button if nav.get_child_count() > 0 else null
	_check(nav_button != null and nav_button.custom_minimum_size.y >= 27.0, "Landscape navigation touch targets must retain at least 27 logical pixels of height.")
	if button != null:
		button.free()
	if nav_button != null:
		nav_button.free()
	nav.free()
	app.free()
	landscape.free()
