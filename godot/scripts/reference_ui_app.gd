extends "res://scripts/landscape_app.gd"



# Shared visual shell inspired by the supplied reference screenshots:
# compact landscape navigation, framed purple panels, gold title ribbons,
# blue action tabs and a visible pixel-art sanctuary behind the UI.

func _build_shell() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var backdrop := TextureRect.new()
	backdrop.name = "ReferenceBackdrop"
	backdrop.texture = load("res://assets/backgrounds/wisteria_sanctuary.png")
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_SCALE
	backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	backdrop.modulate = Color(1.0, 0.96, 1.0, 0.96)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)

	var shade := ColorRect.new()
	shade.name = "ReferenceShade"
	shade.color = Color(0.035, 0.018, 0.075, 0.12)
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
	header.custom_minimum_size = Vector2(0, 38)
	header.add_theme_stylebox_override("panel", _panel_style(Color("#17112b"), Color("#e8c45f")))
	layout.add_child(header)
	var header_row := HBoxContainer.new()
	header_row.add_theme_constant_override("separation", 8)
	header.add_child(header_row)

	var brand := Label.new()
	brand.text = "✦ REINOS DO ÉTER"
	brand.add_theme_font_size_override("font_size", 14)
	brand.add_theme_color_override("font_color", Color("#f2d06d"))
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_child(brand)

	var level := Label.new()
	level.name = "PlayerLevelPower"
	level.text = "NÍVEL %d  ·  PODER %d" % [int(game_state.data.get("level", 1)), EterTowerRules.team_power(game_state.data)]
	level.add_theme_font_size_override("font_size", 9)
	level.add_theme_color_override("font_color", Color("#fff0c0"))
	header_row.add_child(level)

	resource_label = Label.new()
	resource_label.add_theme_font_size_override("font_size", 9)
	resource_label.add_theme_color_override("font_color", Color("#fff3c9"))
	header_row.add_child(resource_label)
	_update_resources()

	var settings := _make_button("⚙")
	settings.name = "HeaderSettings"
	settings.custom_minimum_size = Vector2(34, 28)
	settings.size_flags_horizontal = Control.SIZE_SHRINK_END
	settings.pressed.connect(func() -> void: _navigate("settings"))
	header_row.add_child(settings)

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 5)
	layout.add_child(body)

	var nav_panel := PanelContainer.new()
	nav_panel.name = "ReferenceNavigation"
	nav_panel.custom_minimum_size = Vector2(88, 0)
	nav_panel.add_theme_stylebox_override("panel", _panel_style(Color("#1a1530"), Color("#b28b50")))
	body.add_child(nav_panel)
	var nav := VBoxContainer.new()
	nav.add_theme_constant_override("separation", 4)
	nav_panel.add_child(nav)
	_add_landscape_nav(nav, "♙ HERÓIS", "heroes")
	_add_landscape_nav(nav, "✧ MASCOTES", "pets")
	_add_landscape_nav(nav, "◈ INVENTÁRIO", "inventory")
	_add_landscape_nav(nav, "⚒ FORJA", "forge")
	_add_landscape_nav(nav, "✧ INVOCAR", "summon")
	var nav_spacer := Control.new()
	nav_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	nav.add_child(nav_spacer)
	var version := Label.new()
	version.text = "4.7.2"
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	version.add_theme_font_size_override("font_size", 7)
	version.add_theme_color_override("font_color", Color("#b6a9cb"))
	nav.add_child(version)

	var main_panel := PanelContainer.new()
	main_panel.name = "ReferenceMainFrame"
	main_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var main_fill := Color("#261b4c")
	main_fill.a = 0.0
	main_panel.add_theme_stylebox_override("panel", _panel_style(main_fill, Color("#e4bd62")))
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

	var dock := HBoxContainer.new()
	dock.name = "ReferenceBottomDock"
	dock.custom_minimum_size = Vector2(0, 38)
	dock.add_theme_constant_override("separation", 5)
	layout.add_child(dock)
	_add_dock_button(dock, "EQUIPE", "heroes")
	_add_dock_button(dock, "APRIMORAR", "inventory")
	_add_dock_button(dock, "DESAFIOS", "bosses")
	_add_dock_button(dock, "LOJA", "summon")
	_add_dock_button(dock, "AUTO", "auto")
	_refresh_navigation_state()

func _add_landscape_nav(parent: VBoxContainer, caption: String, destination: String) -> void:
	var button := _make_button(caption)
	button.name = "LandscapeNavForge" if caption.contains("FORJA") else "LandscapeNavInventory" if caption.contains("INVENTÁRIO") else "LandscapeNav" + destination.capitalize()
	button.set_meta("nav_destination", destination)
	button.custom_minimum_size = Vector2(0, 27)
	button.add_theme_font_size_override("font_size", 8)
	button.pressed.connect(func() -> void: _navigate(destination))
	parent.add_child(button)

func _add_dock_button(parent: HBoxContainer, caption: String, destination: String) -> void:
	var button := _make_button(caption, destination == "heroes")
	button.name = "Dock" + caption.to_lower().capitalize().replace(" ", "")
	button.set_meta("nav_destination", destination)
	button.custom_minimum_size = Vector2(0, 34)
	button.add_theme_font_size_override("font_size", 8)
	if destination == "auto":
		button.pressed.connect(_start_home_auto_tower)
	else:
		button.pressed.connect(func() -> void: _navigate(destination))
	parent.add_child(button)

func _place_home_control(control: Control, left: float, top: float, right: float, bottom: float) -> void:
	control.anchor_left = left
	control.anchor_top = top
	control.anchor_right = right
	control.anchor_bottom = bottom
	control.offset_left = 0
	control.offset_top = 0
	control.offset_right = 0
	control.offset_bottom = 0

func _home_action(parent: Control, caption: String, destination: String, primary: bool = false) -> Button:
	var button := _make_button(caption, primary)
	button.add_theme_font_size_override("font_size", 11)
	button.pressed.connect(func() -> void: _navigate(destination))
	parent.add_child(button)
	return button

func _show_home() -> void:
	_clear_content()
	var canvas := Control.new()
	canvas.name = "HomeReferenceLayout"
	canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_host.add_child(canvas)

	# The reference's center campaign plaque is the main entry point.
	var campaign := CampaignRules.status(game_state.data)
	var campaign_info := CampaignRules.stage_info(int(campaign.get("stage", 1)))
	var campaign_button := _home_action(canvas, "⚔  CAMPANHA\nFASE %02d · %s" % [int(campaign.get("stage", 1)), str(campaign_info.get("name", "JORNADA"))], "campaign", true)
	campaign_button.name = "HomeCampaign"
	campaign_button.custom_minimum_size = Vector2(220, 62)
	_place_home_control(campaign_button, 0.25, 0.31, 0.69, 0.48)

	# Tower and dungeon stay as separate destination cards on the right.
	var tower_panel := PanelContainer.new()
	tower_panel.name = "HomeTowerCard"
	tower_panel.add_theme_stylebox_override("panel", _panel_style(Color("#24113f"), Color("#e7bd55")))
	canvas.add_child(tower_panel)
	_place_home_control(tower_panel, 0.76, 0.20, 0.99, 0.40)
	var tower_stack := VBoxContainer.new()
	tower_stack.add_theme_constant_override("separation", 2)
	tower_panel.add_child(tower_stack)
	var tower_title := Label.new()
	tower_title.text = "TORRE DO INFINITO"
	tower_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tower_title.add_theme_font_size_override("font_size", 10)
	tower_title.add_theme_color_override("font_color", Color("#f4d27c"))
	tower_stack.add_child(tower_title)
	var tower_floor := Label.new()
	tower_floor.text = "Andar %d" % (int(game_state.data.get("wave", 0)) + 1)
	tower_floor.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tower_floor.add_theme_font_size_override("font_size", 13)
	tower_floor.add_theme_color_override("font_color", Color("#ffffff"))
	tower_stack.add_child(tower_floor)
	var tower_enter := _make_button("ENTRAR NA TORRE", true)
	tower_enter.name = "HomeTower"
	tower_enter.pressed.connect(func() -> void: _navigate("tower"))
	tower_stack.add_child(tower_enter)

	var dungeon_panel := PanelContainer.new()
	dungeon_panel.name = "HomeDungeonCard"
	dungeon_panel.add_theme_stylebox_override("panel", _panel_style(Color("#25132e"), Color("#c98b58")))
	canvas.add_child(dungeon_panel)
	_place_home_control(dungeon_panel, 0.76, 0.47, 0.99, 0.67)
	var dungeon_stack := VBoxContainer.new()
	dungeon_stack.add_theme_constant_override("separation", 2)
	dungeon_panel.add_child(dungeon_stack)
	var dungeon_title := Label.new()
	dungeon_title.text = "MASMORRA"
	dungeon_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dungeon_title.add_theme_font_size_override("font_size", 10)
	dungeon_title.add_theme_color_override("font_color", Color("#f4d27c"))
	dungeon_stack.add_child(dungeon_title)
	var dungeon_status := DungeonRules.status(game_state.data)
	var dungeon_floor := Label.new()
	dungeon_floor.text = "Andar %d · %d/3 entradas" % [int(dungeon_status.get("floor", 1)), int(dungeon_status.get("remaining", 0))]
	dungeon_floor.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dungeon_floor.add_theme_font_size_override("font_size", 9)
	dungeon_floor.add_theme_color_override("font_color", Color("#ffffff"))
	dungeon_stack.add_child(dungeon_floor)
	var dungeon_enter := _make_button("ABRIR MASMORRA")
	dungeon_enter.name = "HomeDungeon"
	dungeon_enter.pressed.connect(func() -> void: _navigate("dungeon"))
	dungeon_stack.add_child(dungeon_enter)

	# Existing equipped heroes are shown along the lower edge, not in a new system.
	var team_panel := PanelContainer.new()
	team_panel.name = "HomeTeamStrip"
	team_panel.add_theme_stylebox_override("panel", _panel_style(Color("#17112b"), Color("#d8b35d")))
	canvas.add_child(team_panel)
	_place_home_control(team_panel, 0.20, 0.70, 0.74, 0.99)
	var team_row := HBoxContainer.new()
	team_row.add_theme_constant_override("separation", 5)
	team_panel.add_child(team_row)
	var team_ids: Array = game_state.data.get("team", [])
	for slot in range(4):
		var hero_id := str(team_ids[slot]) if slot < team_ids.size() and team_ids[slot] != null else ""
		var hero_column := VBoxContainer.new()
		hero_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hero_column.add_theme_constant_override("separation", 1)
		team_row.add_child(hero_column)
		if hero_id.is_empty() or not EterTowerRules.HEROES.has(hero_id):
			var empty_slot := Label.new()
			empty_slot.text = "＋\nVAZIO"
			empty_slot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			empty_slot.add_theme_font_size_override("font_size", 9)
			empty_slot.add_theme_color_override("font_color", Color("#b6a9cb"))
			hero_column.add_child(empty_slot)
			continue
		var hero: Dictionary = EterTowerRules.HEROES[hero_id]
		var portrait := CharacterSprite.new()
		portrait.name = "HomeHero_" + hero_id
		portrait.custom_minimum_size = Vector2(0, 60)
		portrait.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		portrait.set_character(hero_id)
		hero_column.add_child(portrait)
		var hero_name := Label.new()
		hero_name.text = str(hero.get("name", hero_id))
		hero_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hero_name.add_theme_font_size_override("font_size", 8)
		hero_name.add_theme_color_override("font_color", Color("#fff0c0"))
		hero_column.add_child(hero_name)

	# The active companion occupies the left side, like the mascot in the reference.
	var pet := PetArt.new()
	pet.name = "HomeActivePet"
	pet.set_pet(str(game_state.data.get("active_pet", "wisp")))
	canvas.add_child(pet)
	_place_home_control(pet, 0.035, 0.69, 0.19, 0.98)


	var hint := Label.new()
	hint.name = "HomePowerSummary"
	hint.text = "NÍVEL %d  ·  PODER %s  ·  EQUIPE %d/4" % [int(game_state.data.get("level", 1)), _format_home_number(EterTowerRules.team_power(game_state.data)), team_ids.filter(func(id): return id != null).size()]
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 9)
	hint.add_theme_color_override("font_color", Color("#fff0c0"))
	canvas.add_child(hint)
	_place_home_control(hint, 0.24, 0.12, 0.72, 0.20)

	if not status_message.is_empty():
		var status := Label.new()
		status.name = "HomeStatus"
		status.text = status_message
		status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		status.add_theme_font_size_override("font_size", 8)
		status.add_theme_color_override("font_color", Color("#aee4ad"))
		canvas.add_child(status)
		_place_home_control(status, 0.22, 0.52, 0.73, 0.60)

func _format_home_number(value: int) -> String:
	if value >= 1000000:
		return "%.1fM" % (float(value) / 1000000.0)
	if value >= 1000:
		return "%.1fK" % (float(value) / 1000.0)
	return str(value)

func _start_home_auto_tower() -> void:
	_begin_tower()
	if not battle.is_empty() and not bool(battle.get("done", false)):
		_toggle_auto_battle()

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


# Compact reference-style hero index: full catalog grid plus selected-hero panel.
var selected_hero_id: String = "golem"

var active_nav_destination: String = "home"

func _navigate(destination: String) -> void:
	# Do not carry a previous screen's toast/message into an unrelated page.
	status_message = ""
	active_nav_destination = destination
	super._navigate(destination)
	_refresh_navigation_state()

func _refresh_navigation_state() -> void:
	_refresh_navigation_state_recursive(self)

func _refresh_navigation_state_recursive(node: Node) -> void:
	if node is Button and node.has_meta("nav_destination"):
		var button := node as Button
		var destination := str(button.get_meta("nav_destination"))
		var active := destination == active_nav_destination and destination != "auto"
		button.set_meta("is_active_navigation", active)
		var fill := Color("#e4bd45") if active else Color("#315e9a")
		var edge := Color("#fff0a0") if active else Color("#79a8df")
		var hover_fill := Color("#f2d06d") if active else Color("#557fc0")
		button.add_theme_stylebox_override("normal", _panel_style(fill, edge))
		button.add_theme_stylebox_override("hover", _panel_style(hover_fill, Color("#ffe28a")))
		button.add_theme_stylebox_override("pressed", _panel_style(Color("#49336e"), Color("#fff0a0")))
		button.add_theme_stylebox_override("disabled", _panel_style(Color("#302a43"), Color("#625a75")))
		button.add_theme_color_override("font_color", Color("#251a35") if active else Color("#fff9e9"))
		button.add_theme_color_override("font_hover_color", Color("#ffffff"))
		button.add_theme_color_override("font_pressed_color", Color("#fff0c0"))
		button.add_theme_color_override("font_disabled_color", Color("#a79ab9"))
	for child in node.get_children():
		_refresh_navigation_state_recursive(child)

func _owned_hero(hero_id: String) -> Dictionary:
	for entry in game_state.data.get("owned", []):
		if str(entry.get("id", "")) == hero_id:
			return entry
	return {}

func _rarity_tint(rarity: String) -> Color:
	match rarity:
		"Lendário": return Color("#d7a83e")
		"Mítico": return Color("#d56cae")
		"Secreto": return Color("#75d5e8")
		"Épico": return Color("#a77be0")
		"Raro": return Color("#6ca9e8")
		"Incomum": return Color("#72bd86")
		_: return Color("#9c91ad")

func _select_hero(hero_id: String) -> void:
	selected_hero_id = hero_id
	_show_heroes()

func _show_heroes() -> void:
	_clear_content()
	_add_title("ARQUIVO DE HERÓIS", "Selecione um guardião para consultar seus atributos, habilidades e evolução.")
	var equipped := 0
	for hero_id in game_state.data.get("team", []):
		if hero_id != null:
			equipped += 1
	var summary := _make_panel()
	summary.name = "HeroTeamSummary"
	content_host.add_child(summary)
	_add_label(summary, "EQUIPE %d/4  ·  PODER %d  ·  COLEÇÃO %d/100" % [equipped, EterTowerRules.team_power(game_state.data), game_state.data.get("owned", []).size()], 10, Color("#f2d06d"))
	var body := HBoxContainer.new()
	body.name = "HeroIndexLayout"
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 6)
	content_host.add_child(body)

	var index_panel := _make_panel()
	index_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	index_panel.size_flags_stretch_ratio = 1.8
	index_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(index_panel)
	var index_scroll := ScrollContainer.new()
	index_scroll.name = "HeroIndexScroll"
	index_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	index_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	index_panel.add_child(index_scroll)
	var grid := GridContainer.new()
	grid.name = "HeroIndexGrid"
	grid.columns = 4
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 3)
	grid.add_theme_constant_override("v_separation", 3)
	index_scroll.add_child(grid)

	var hero_ids: Array = EterTowerRules.HEROES.keys()
	hero_ids.sort()
	for hero_id_variant in hero_ids:
		var hero_id := str(hero_id_variant)
		var hero: Dictionary = EterTowerRules.HEROES[hero_id]
		var owned := _owned_hero(hero_id)
		var rarity := str(hero.get("rarity", "Comum"))
		var card := preload("res://scripts/hero_collection_card.gd").new()
		card.name = "HeroCard_" + hero_id.replace("-", "_")
		card.custom_minimum_size = Vector2(0, 88)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.setup(hero_id, hero, not owned.is_empty(), rarity, _rarity_tint(rarity), hero_id == selected_hero_id)
		card.pressed.connect(_select_hero.bind(hero_id))
		grid.add_child(card)
		if hero_id == selected_hero_id:
			index_scroll.call_deferred("ensure_control_visible", card)

	var detail_panel := _make_panel()
	detail_panel.name = "SelectedHeroDetails"
	detail_panel.custom_minimum_size.x = 164
	detail_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(detail_panel)
	var detail_scroll := ScrollContainer.new()
	detail_scroll.name = "SelectedHeroDetailsScroll"
	detail_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	detail_panel.add_child(detail_scroll)
	var detail := VBoxContainer.new()
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail.add_theme_constant_override("separation", 3)
	detail_scroll.add_child(detail)
	if not EterTowerRules.HEROES.has(selected_hero_id):
		selected_hero_id = "golem"
	var selected: Dictionary = EterTowerRules.HEROES[selected_hero_id]
	var selected_owned := _owned_hero(selected_hero_id)
	var portrait := CharacterSprite.new()
	portrait.name = "SelectedHeroPortrait"
	portrait.custom_minimum_size = Vector2(0, 72)
	portrait.set_character(selected_hero_id)
	detail.add_child(portrait)
	_add_label(detail, str(selected.get("name", selected_hero_id)), 9, _rarity_tint(str(selected.get("rarity", "Comum"))))
	_add_label(detail, "%s · %s" % [str(selected.get("rarity", "Comum")), str(selected.get("role", "Ataque"))], 7, Color("#e6d8f5"))
	_add_label(detail, "PV %d  ·  ATQ %d" % [int(selected.get("hp", 0)), int(selected.get("atk", 0))], 8, Color("#fff4d5"))
	_add_label(detail, str(selected.get("skill", "Habilidade")), 8, Color("#f2d06d"))
	_add_label(detail, str(selected.get("skillDescription", "")), 7, Color("#cfc2e7"))
	_add_label(detail, "PASSIVA · " + str(selected.get("passiveName", "")), 7, Color("#9fd6a9"))
	_add_label(detail, str(selected.get("passiveDescription", "")), 7, Color("#cfc2e7"))
	if selected_owned.is_empty():
		_add_label(detail, "AINDA NÃO DESBLOQUEADO", 8, Color("#b6a9cb"))
	else:
		_add_label(detail, "NÍVEL %d · ★ %d · ASC. %d" % [int(selected_owned.get("level", 1)), int(selected_owned.get("stars", 0)), int(selected_owned.get("ascension", 0))], 8, Color("#fff4d5"))
		_add_label(detail, "PODER %d" % EterTowerRules.hero_power(game_state.data, selected_hero_id), 8, Color("#f2d06d"))
		var equipped_now: bool = game_state.data.get("team", []).has(selected_hero_id)
		var toggle := _make_button("REMOVER" if equipped_now else "EQUIPAR", not equipped_now)
		toggle.name = "SelectedHeroToggle"
		toggle.pressed.connect(_on_toggle_hero.bind(selected_hero_id))
		detail.add_child(toggle)
		var cost := int(selected_owned.get("level", 1)) * 100
		var upgrade := _make_button("NÍVEL +1 · %d" % cost)
		upgrade.name = "SelectedHeroUpgrade"
		upgrade.disabled = int(game_state.data.get("gold", 0)) < cost
		upgrade.pressed.connect(_on_upgrade_hero.bind(selected_hero_id))
		detail.add_child(upgrade)
	_add_label(content_host, "100 guardiões no índice · os bloqueados aparecem escurecidos até serem desbloqueados.", 7, Color("#cfc2e7"))


# --- Visual quality pass 01 -------------------------------------------------
# Preserve the existing screen flow and gameplay logic while improving
# readability, spacing, depth and touch targets across every native screen.

func _build_shell() -> void:
	super._build_shell()
	var backdrop := find_child("ReferenceBackdrop", true, false) as TextureRect
	var shade := find_child("ReferenceShade", true, false) as ColorRect
	var header := find_child("ReferenceHeader", true, false) as PanelContainer
	var navigation := find_child("ReferenceNavigation", true, false) as PanelContainer
	var main_frame := find_child("ReferenceMainFrame", true, false) as PanelContainer
	var content := find_child("ReferenceContent", true, false) as VBoxContainer
	var dock := find_child("ReferenceBottomDock", true, false) as HBoxContainer
	if shade != null:
		shade.color = Color(0.025, 0.012, 0.06, 0.24)
	if header != null:
		header.custom_minimum_size = Vector2(0, 44)
		header.add_theme_stylebox_override("panel", _panel_style(Color("#17112b"), Color("#f2d06d")))
	if navigation != null:
		navigation.custom_minimum_size = Vector2(104, 0)
		navigation.add_theme_stylebox_override("panel", _panel_style(Color("#17132d"), Color("#c39b58")))
	if main_frame != null:
		main_frame.add_theme_stylebox_override("panel", _panel_style(Color(0.12, 0.075, 0.23, 0.20), Color("#e4bd62")))
	if content != null:
		content.add_theme_constant_override("separation", 8)
	if dock != null:
		dock.custom_minimum_size = Vector2(0, 44)
		dock.add_theme_constant_override("separation", 7)
	for node in [header, navigation, main_frame, dock]:
		if node == null:
			continue
		for child in node.find_children("*", "Button", true, false):
			var button := child as Button
			button.custom_minimum_size.y = 32 if node != dock else 38
			button.add_theme_font_size_override("font_size", 10)
	if backdrop != null:
		backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var brand := find_child("ReferenceHeader", true, false)
	if brand != null:
		var brand_label := brand.find_child("*", "Label", true, false) as Label
		if brand_label != null and brand_label.name == "": 
			brand_label.add_theme_font_size_override("font_size", 16)

func _add_label(parent: Control, text: String, font_size: int = 10, color: Color = Color.WHITE) -> Label:
	var readable_size := maxi(font_size + 1, 9)
	var label: Label = super._add_label(parent, text, readable_size, color)
	label.add_theme_color_override("font_shadow_color", Color(0.04, 0.02, 0.08, 0.75))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	return label

func _add_title(title: String, subtitle: String) -> void:
	var ribbon := PanelContainer.new()
	ribbon.name = "ScreenTitleBar"
	ribbon.custom_minimum_size = Vector2(0, 36)
	ribbon.add_theme_stylebox_override("panel", _panel_style(Color("#edc95d"), Color("#fff2b0")))
	content_host.add_child(ribbon)
	var title_label := Label.new()
	title_label.text = title
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 16)
	title_label.add_theme_color_override("font_color", Color("#21172f"))
	title_label.add_theme_color_override("font_outline_color", Color("#fff0b5"))
	title_label.add_theme_constant_override("outline_size", 1)
	ribbon.add_child(title_label)
	var sub := Label.new()
	sub.text = subtitle
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.add_theme_font_size_override("font_size", 9)
	sub.add_theme_color_override("font_color", Color("#f0e5ff"))
	content_host.add_child(sub)

func _make_button(text: String, primary: bool = false) -> Button:
	var button: Button = super._make_button(text, primary)
	button.custom_minimum_size.y = 32
	button.add_theme_font_size_override("font_size", 10)
	button.add_theme_constant_override("h_separation", 6)
	button.add_theme_color_override("font_shadow_color", Color(0.04, 0.02, 0.08, 0.6))
	return button

func _make_panel() -> PanelContainer:
	var panel: PanelContainer = super._make_panel()
	panel.add_theme_stylebox_override("panel", _panel_style(Color("#302251"), Color("#b28cce")))
	return panel

func _panel_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(2)
	style.content_margin_left = 9
	style.content_margin_right = 9
	style.content_margin_top = 7
	style.content_margin_bottom = 7
	style.shadow_color = Color(0.025, 0.01, 0.055, 0.78)
	style.shadow_size = 4
	style.shadow_offset = Vector2(2, 2)
	return style
