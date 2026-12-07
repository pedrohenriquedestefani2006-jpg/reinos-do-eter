extends "res://scripts/app.gd"

const ArenaArt = preload("res://scripts/pixel_arena.gd")
const GuardianArt = preload("res://scripts/pixel_guardian.gd")

# Full-bleed landscape presentation inspired by the supplied gameplay reference.
# All combat rules and state transitions remain in the parent application.

func _build_shell() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.color = Color("#100b1e")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var shell := VBoxContainer.new()
	shell.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shell.add_theme_constant_override("separation", 4)
	add_child(shell)

	var header := PanelContainer.new()
	header.custom_minimum_size = Vector2(0, 38)
	header.add_theme_stylebox_override("panel", _panel_style(Color("#19132e"), COLORS["gold"]))
	shell.add_child(header)
	var header_row := HBoxContainer.new()
	header_row.add_theme_constant_override("separation", 8)
	header.add_child(header_row)
	var brand := Label.new()
	brand.text = "✦ REINOS DO ÉTER"
	brand.add_theme_font_size_override("font_size", 13)
	brand.add_theme_color_override("font_color", COLORS["gold"])
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_child(brand)
	resource_label = Label.new()
	resource_label.add_theme_font_size_override("font_size", 9)
	resource_label.add_theme_color_override("font_color", COLORS["text"])
	header_row.add_child(resource_label)
	_update_resources()

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 4)
	shell.add_child(body)

	var nav_panel := PanelContainer.new()
	nav_panel.custom_minimum_size = Vector2(72, 0)
	nav_panel.add_theme_stylebox_override("panel", _panel_style(Color("#19132e"), COLORS["purple"]))
	body.add_child(nav_panel)
	var nav := VBoxContainer.new()
	nav.add_theme_constant_override("separation", 4)
	nav_panel.add_child(nav)
	_add_landscape_nav(nav, "⚔ JOGAR", "home")
	_add_landscape_nav(nav, "♜ TORRE", "tower")
	_add_landscape_nav(nav, "♙ HERÓIS", "heroes")
	_add_landscape_nav(nav, "✧ MASC.", "pets")
	_add_landscape_nav(nav, "◈ BOLSA", "inventory")
	_add_landscape_nav(nav, "⚙ OPÇÕES", "settings")
	var nav_spacer := Control.new()
	nav_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	nav.add_child(nav_spacer)
	var version := Label.new()
	version.text = "4.7.2"
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	version.add_theme_font_size_override("font_size", 7)
	version.add_theme_color_override("font_color", COLORS["muted"])
	nav.add_child(version)

	var main_panel := PanelContainer.new()
	main_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_panel.add_theme_stylebox_override("panel", _panel_style(Color("#17112a"), COLORS["purple"]))
	body.add_child(main_panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 7)
	margin.add_theme_constant_override("margin_right", 7)
	margin.add_theme_constant_override("margin_top", 5)
	margin.add_theme_constant_override("margin_bottom", 5)
	main_panel.add_child(margin)
	content_host = VBoxContainer.new()
	content_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_host.add_theme_constant_override("separation", 5)
	margin.add_child(content_host)

func _add_landscape_nav(parent: VBoxContainer, caption: String, destination: String) -> void:
	var button := _make_button(caption)
	button.custom_minimum_size = Vector2(0, 38)
	button.add_theme_font_size_override("font_size", 8)
	button.pressed.connect(func() -> void: _navigate(destination))
	parent.add_child(button)

func _show_battle() -> void:
	_clear_content()
	var enemy: Dictionary = battle["enemy"]

	var hud := HBoxContainer.new()
	hud.name = "CombatHud"
	hud.add_theme_constant_override("separation", 8)
	content_host.add_child(hud)
	var wave_label := _add_label(hud, "ONDA %03d" % (int(battle["wave"]) + 1), 17, COLORS["gold"])
	wave_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var team_label := _add_label(hud, "EQUIPE  %.0f%%" % float(battle["team_hp"]), 10, COLORS["green"])
	team_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	var arena := _make_panel()
	arena.name = "Battlefield"
	arena.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_host.add_child(arena)
	var arena_art := ArenaArt.new()
	arena_art.name = "ArenaArt"
	arena_art.custom_minimum_size = Vector2(0, 150)
	arena_art.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	arena_art.size_flags_vertical = Control.SIZE_EXPAND_FILL
	arena.add_child(arena_art)
	var arena_row := HBoxContainer.new()
	arena_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	arena_row.add_theme_constant_override("separation", 14)
	arena_row.add_theme_constant_override("margin_left", 10)
	arena_row.add_theme_constant_override("margin_right", 10)
	arena_row.add_theme_constant_override("margin_top", 4)
	arena_row.add_theme_constant_override("margin_bottom", 4)
	arena_art.add_child(arena_row)

	var enemy_art := EnemyArt.new()
	enemy_art.set_enemy(str(enemy["name"]))
	enemy_art.custom_minimum_size = Vector2(190, 150)
	enemy_art.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	arena_row.add_child(enemy_art)

	var enemy_info := VBoxContainer.new()
	enemy_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	enemy_info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	enemy_info.add_theme_constant_override("separation", 4)
	arena_row.add_child(enemy_info)
	_add_label(enemy_info, "CHEFE / INIMIGO", 8, COLORS["muted"])
	_add_label(enemy_info, str(enemy["name"]), 15, COLORS["gold"])
	_add_label(enemy_info, "PV  %d / %d" % [int(enemy["hp"]), int(enemy["max_hp"])], 10, COLORS["text"])
	var hp_bar := ProgressBar.new()
	hp_bar.max_value = float(enemy["max_hp"])
	hp_bar.value = float(enemy["hp"])
	hp_bar.show_percentage = false
	hp_bar.custom_minimum_size.y = 11
	enemy_info.add_child(hp_bar)
	_add_label(enemy_info, "ATQ %d   ·   TURNO %d" % [int(enemy["atk"]), int(battle["turn"])], 9, COLORS["muted"])

	var action_row := HBoxContainer.new()
	action_row.name = "CombatActions"
	action_row.add_theme_constant_override("separation", 5)
	content_host.add_child(action_row)
	var attack := _make_button("⚔ ATACAR", true)
	attack.custom_minimum_size.y = 36
	attack.disabled = bool(battle["done"])
	attack.pressed.connect(_on_attack)
	action_row.add_child(attack)

	var active_hero: Dictionary = EterTowerRules.hero_data(game_state.data)
	var hero_skill_name := str(active_hero["skill"])
	var hero_button_text := "%s · %d" % [hero_skill_name, int(battle["skill_cooldown"])] if int(battle["skill_cooldown"]) > 0 else hero_skill_name
	var hero_button := _make_button(hero_button_text)
	hero_button.custom_minimum_size.y = 36
	hero_button.disabled = bool(battle["done"]) or int(battle["skill_cooldown"]) > 0
	hero_button.pressed.connect(_on_hero_skill)
	action_row.add_child(hero_button)

	var active_pet: Dictionary = EterTowerRules.pet_data(game_state.data)
	var pet_skill_name := str(active_pet["skillName"])
	var pet_button_text := "%s · %d" % [pet_skill_name, int(battle["pet_skill_cooldown"])] if int(battle["pet_skill_cooldown"]) > 0 else pet_skill_name
	var pet_button := _make_button(pet_button_text)
	pet_button.custom_minimum_size.y = 36
	pet_button.disabled = bool(battle["done"]) or int(battle["pet_skill_cooldown"]) > 0
	pet_button.pressed.connect(_on_pet_skill)
	action_row.add_child(pet_button)

	var retreat := _make_button("RECUAR")
	retreat.custom_minimum_size.y = 36
	retreat.pressed.connect(_on_retreat)
	action_row.add_child(retreat)

	var party_panel := _make_panel()
	party_panel.name = "PartyRoster"
	content_host.add_child(party_panel)
	var party := HBoxContainer.new()
	party.add_theme_constant_override("separation", 5)
	party_panel.add_child(party)
	for slot in range(4):
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", _panel_style(Color("#241b3d"), COLORS["purple"]))
		party.add_child(card)
		var hero_id = game_state.data["team"][slot] if slot < game_state.data["team"].size() else null
		var card_body := HBoxContainer.new()
		card_body.add_theme_constant_override("separation", 4)
		card.add_child(card_body)
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		details.add_theme_constant_override("separation", 2)
		card_body.add_child(details)
		if hero_id == null:
			_add_label(details, "VAGA %d" % (slot + 1), 8, COLORS["muted"])
			_add_label(details, "LIVRE", 10, COLORS["text"])
		else:
			var hero: Dictionary = EterTowerRules.HEROES.get(str(hero_id), {})
			var guardian := GuardianArt.new()
			guardian.name = "GuardianArt_%d" % slot
			guardian.custom_minimum_size = Vector2(42, 58)
			guardian.set_guardian(str(hero_id), str(hero.get("role", "Ataque")))
			card_body.add_child(guardian)
			_add_label(details, str(hero.get("name", "Guardião")), 9, COLORS["gold"])
			_add_label(details, "PODER %d" % EterTowerRules.hero_power(game_state.data, str(hero_id)), 8, COLORS["text"])
			var hero_level := 1
			for owned_hero in game_state.data["owned"]:
				if str(owned_hero["id"]) == str(hero_id):
					hero_level = int(owned_hero["level"])
					break
			_add_label(details, "NÍVEL %d" % hero_level, 7, COLORS["muted"])

	var log := _add_label(content_host, str(battle.get("last_message", "A batalha começou!")), 8, COLORS["muted"])
	if bool(battle["done"]) and not bool(battle["won"]):
		log.add_theme_color_override("font_color", COLORS["red"])
		_add_label(content_host, "DERROTA · Nenhuma recompensa foi concedida.", 9, COLORS["red"])
		var leave := _make_button("VOLTAR À TORRE")
		leave.pressed.connect(_on_retreat)
		content_host.add_child(leave)
