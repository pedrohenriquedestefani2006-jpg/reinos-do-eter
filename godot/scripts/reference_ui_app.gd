extends "res://scripts/landscape_app.gd"

const HubBackdrop = preload("res://scripts/pixel_hub_backdrop.gd")

# Shared visual shell inspired by the supplied reference screenshots:
# compact landscape navigation, framed purple panels, gold title ribbons,
# blue action tabs and a visible pixel-art sanctuary behind the UI.

func _build_shell() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var backdrop := HubBackdrop.new()
	backdrop.name = "ReferenceBackdrop"
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)

	var shade := ColorRect.new()
	shade.name = "ReferenceShade"
	shade.color = Color(0.035, 0.018, 0.075, 0.52)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	var shell := MarginContainer.new()
	shell.name = "ReferenceShell"
	shell.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shell.add_theme_constant_override("margin_left", 7)
	shell.add_theme_constant_override("margin_right", 7)
	shell.add_theme_constant_override("margin_top", 6)
	shell.add_theme_constant_override("margin_bottom", 6)
	add_child(shell)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 5)
	shell.add_child(layout)

	var header := PanelContainer.new()
	header.name = "ReferenceHeader"
	header.custom_minimum_size = Vector2(0, 34)
	header.add_theme_stylebox_override("panel", _panel_style(Color("#17112b"), Color("#e8c45f")))
	layout.add_child(header)
	var header_row := HBoxContainer.new()
	header_row.add_theme_constant_override("separation", 8)
	header.add_child(header_row)

	var brand := Label.new()
	brand.text = "✦ REINOS DO ÉTER"
	brand.add_theme_font_size_override("font_size", 13)
	brand.add_theme_color_override("font_color", Color("#f2d06d"))
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_child(brand)

	var level := Label.new()
	level.text = "NÍVEL %d  ·  SANTUÁRIO DE WISTERIA" % int(game_state.data.get("level", 1))
	level.add_theme_font_size_override("font_size", 8)
	level.add_theme_color_override("font_color", Color("#cfc2e7"))
	header_row.add_child(level)

	resource_label = Label.new()
	resource_label.add_theme_font_size_override("font_size", 9)
	resource_label.add_theme_color_override("font_color", Color("#fff3c9"))
	header_row.add_child(resource_label)
	_update_resources()

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 5)
	layout.add_child(body)

	var nav_panel := PanelContainer.new()
	nav_panel.name = "ReferenceNavigation"
	nav_panel.custom_minimum_size = Vector2(82, 0)
	nav_panel.add_theme_stylebox_override("panel", _panel_style(Color("#1a1530"), Color("#b28b50")))
	body.add_child(nav_panel)
	var nav := VBoxContainer.new()
	nav.add_theme_constant_override("separation", 3)
	nav_panel.add_child(nav)
	_add_landscape_nav(nav, "⚔ JOGAR", "home")
	_add_landscape_nav(nav, "📜 HISTÓRIA", "campaign")
	_add_landscape_nav(nav, "♜ MASMORRA", "dungeon")
	_add_landscape_nav(nav, "♜ TORRE", "tower")
	_add_landscape_nav(nav, "♙ HERÓIS", "heroes")
	_add_landscape_nav(nav, "✧ INVOCAR", "summon")
	_add_landscape_nav(nav, "✧ MASCOTES", "pets")
	_add_landscape_nav(nav, "◈ BOLSA", "inventory")
	_add_landscape_nav(nav, "⚙ OPÇÕES", "settings")
	var nav_spacer := Control.new()
	nav_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	nav.add_child(nav_spacer)
	var version := Label.new()
	version.text = "NATIVO · 4.7.2"
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	version.add_theme_font_size_override("font_size", 7)
	version.add_theme_color_override("font_color", Color("#b6a9cb"))
	nav.add_child(version)

	var main_panel := PanelContainer.new()
	main_panel.name = "ReferenceMainFrame"
	main_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_panel.add_theme_stylebox_override("panel", _panel_style(Color("#261b4c"), Color("#e4bd62")))
	body.add_child(main_panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 7)
	margin.add_theme_constant_override("margin_right", 7)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_bottom", 6)
	main_panel.add_child(margin)
	content_host = VBoxContainer.new()
	content_host.name = "ReferenceContent"
	content_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_host.add_theme_constant_override("separation", 5)
	margin.add_child(content_host)

func _add_title(title: String, subtitle: String) -> void:
	var ribbon := PanelContainer.new()
	ribbon.name = "ScreenTitleBar"
	ribbon.custom_minimum_size = Vector2(0, 32)
	ribbon.add_theme_stylebox_override("panel", _panel_style(Color("#e4bd45"), Color("#fff0a0")))
	content_host.add_child(ribbon)
	var title_label := Label.new()
	title_label.text = title
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 14)
	title_label.add_theme_color_override("font_color", Color("#251a35"))
	title_label.add_theme_color_override("font_outline_color", Color("#fff1c0"))
	title_label.add_theme_constant_override("outline_size", 1)
	ribbon.add_child(title_label)
	var sub := Label.new()
	sub.text = subtitle
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 8)
	sub.add_theme_color_override("font_color", Color("#e3d5f3"))
	content_host.add_child(sub)

func _make_panel() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel_style(Color("#33245f"), Color("#9473bb")))
	return panel

func _make_button(text: String, primary: bool = false) -> Button:
	var button := Button.new()
	button.text = text
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size = Vector2(0, 28)
	button.focus_mode = Control.FOCUS_NONE
	var fill := Color("#e4bd45") if primary else Color("#315e9a")
	var edge := Color("#fff0a0") if primary else Color("#79a8df")
	button.add_theme_stylebox_override("normal", _panel_style(fill, edge))
	button.add_theme_stylebox_override("hover", _panel_style(Color("#557fc0"), Color("#ffe28a")))
	button.add_theme_stylebox_override("pressed", _panel_style(Color("#49336e"), Color("#fff0a0")))
	button.add_theme_stylebox_override("disabled", _panel_style(Color("#302a43"), Color("#625a75")))
	button.add_theme_color_override("font_color", Color("#fff9e9") if not primary else Color("#251a35"))
	button.add_theme_color_override("font_hover_color", Color("#ffffff"))
	button.add_theme_color_override("font_pressed_color", Color("#fff0c0"))
	button.add_theme_color_override("font_disabled_color", Color("#a79ab9"))
	button.add_theme_font_size_override("font_size", 9)
	return button

func _panel_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(3)
	style.set_corner_radius_all(0)
	style.content_margin_left = 7
	style.content_margin_right = 7
	style.content_margin_top = 5
	style.content_margin_bottom = 5
	style.shadow_color = Color(0.04, 0.02, 0.08, 0.72)
	style.shadow_size = 3
	style.shadow_offset = Vector2(2, 2)
	return style
