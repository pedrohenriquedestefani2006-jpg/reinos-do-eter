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
	shade.color = Color(0.035, 0.018, 0.075, 0.0)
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
	_add_landscape_nav(nav, "☠ CHEFES", "bosses")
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

func _navigate(destination: String) -> void:
	# Do not carry a previous screen's toast/message into an unrelated page.
	status_message = ""
	super._navigate(destination)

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
	var portrait := GuardianArt.new()
	portrait.name = "SelectedHeroPortrait"
	portrait.custom_minimum_size = Vector2(0, 72)
	portrait.set_guardian(selected_hero_id, str(selected.get("role", "Ataque")))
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
