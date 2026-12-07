extends "res://scripts/app.gd"

const ArenaArt = preload("res://scripts/pixel_arena.gd")
const GuardianArt = preload("res://scripts/pixel_guardian.gd")
const GachaRules = preload("res://scripts/gacha_rules.gd")
const WebSaveImporter = preload("res://scripts/web_save_importer.gd")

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
	_add_landscape_nav(nav, "✧ INVOCAR", "summon")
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


func _navigate(destination: String) -> void:
	if destination == "summon":
		if not battle.is_empty():
			battle.clear()
		page = destination
		_show_summon()
		return
	if destination == "settings":
		if not battle.is_empty():
			battle.clear()
		page = destination
		_show_settings()
		return
	super._navigate(destination)

func _show_summon() -> void:
	_clear_content()
	_add_title("PORTAL DE INVOCAÇÃO", "Reúna novos guardiões. A garantia e as duplicatas seguem as regras da versão web.")
	var summary := _make_panel()
	content_host.add_child(summary)
	_add_label(summary, "CRISTAIS %d   ·   TICKETS %d   ·   GARANTIA %d/49" % [int(game_state.data.get("gems", 0)), int(game_state.data.get("tickets", 0)), int(game_state.data.get("pity", 0))], 11, COLORS["gold"])
	_add_label(summary, "Comum 48%  ·  Incomum 25%  ·  Raro 15%  ·  Épico 8%  ·  Lendário 3%  ·  Mítico 0,9%  ·  Secreto 0,1%", 8, COLORS["text"])
	_add_label(summary, "Na 50ª tentativa sem Mítico/Secreto: 90% Mítico e 10% Secreto. Mítico ou Secreto reinicia a garantia.", 8, COLORS["muted"])
	var gem_row := HBoxContainer.new()
	gem_row.add_theme_constant_override("separation", 6)
	content_host.add_child(gem_row)
	var gem_one := _make_button("✧ INVOCAR ×1 · 100", true)
	gem_one.name = "SummonGem1"
	gem_one.disabled = int(game_state.data.get("gems", 0)) < 100
	gem_one.pressed.connect(func() -> void: _perform_summon(1, false))
	gem_row.add_child(gem_one)
	var gem_ten := _make_button("✧ INVOCAR ×10 · 900")
	gem_ten.name = "SummonGem10"
	gem_ten.disabled = int(game_state.data.get("gems", 0)) < 900
	gem_ten.pressed.connect(func() -> void: _perform_summon(10, false))
	gem_row.add_child(gem_ten)
	var ticket_row := HBoxContainer.new()
	ticket_row.add_theme_constant_override("separation", 6)
	content_host.add_child(ticket_row)
	var ticket_one := _make_button("🎟 TICKET ×1")
	ticket_one.name = "SummonTicket1"
	ticket_one.disabled = int(game_state.data.get("tickets", 0)) < 1
	ticket_one.pressed.connect(func() -> void: _perform_summon(1, true))
	ticket_row.add_child(ticket_one)
	var ticket_ten := _make_button("🎟 TICKETS ×10")
	ticket_ten.name = "SummonTicket10"
	ticket_ten.disabled = int(game_state.data.get("tickets", 0)) < 10
	ticket_ten.pressed.connect(func() -> void: _perform_summon(10, true))
	ticket_row.add_child(ticket_ten)
	if not status_message.is_empty():
		var feedback := _make_panel()
		content_host.add_child(feedback)
		_add_label(feedback, status_message, 9, COLORS["green"] if not status_message.begins_with("Falha") else COLORS["red"])

func _perform_summon(count: int, use_tickets: bool) -> void:
	var previous_state: Dictionary = game_state.data.duplicate(true)
	var outcome := GachaRules.summon(game_state.data, count, use_tickets)
	if outcome.has("error"):
		status_message = "Falha: " + str(outcome["error"])
		_show_summon()
		return
	if not game_state.save_game():
		game_state.data = previous_state
		status_message = "Falha: não foi possível salvar a invocação. Verifique o armazenamento antes de continuar."
		_show_summon()
		return
	var received := PackedStringArray()
	for result in outcome["results"]:
		var hero: Dictionary = result["hero"]
		var line := str(hero["name"]) + " · " + str(result["rarity"])
		if bool(result["duplicate"]):
			line += " · DUPLICATA"
			if int(result["stars_gained"]) > 0:
				line += " · +1 estrela"
			else:
				line += " · +50 cristais e +1 essência"
		received.append(line)
	status_message = "INVOCADO(S): " + " | ".join(received)
	_show_summon()


func _show_settings() -> void:
	_clear_content()
	_add_title("CONFIGURAÇÕES & MIGRAÇÃO", "Traga seu progresso da versão web sem descartar dados que ainda não foram portados.")
	var panel := _make_panel()
	content_host.add_child(panel)
	_add_label(panel, "IMPORTAR SAVE DA VERSÃO WEB", 12, COLORS["gold"])
	_add_label(panel, "Na versão web, abra Inventário & Forja e toque em EXPORTAR SAVE. Selecione aqui o arquivo reinos-do-eter-save.json.", 9, COLORS["text"])
	_add_label(panel, "Moedas, nível, experiência, heróis, equipe, mascotes, evolução, Torre e garantia serão transferidos para os sistemas nativos disponíveis.", 8, COLORS["muted"])
	_add_label(panel, "O JSON original completo também fica preservado no save nativo. Equipamentos, forja, campanha, masmorra e chefes ainda não estão ativos em Godot; esses dados não serão descartados, mas ainda não serão usados no jogo nativo.", 8, COLORS["muted"])
	var import_button := _make_button("IMPORTAR ARQUIVO JSON DA VERSÃO WEB", true)
	import_button.name = "ImportWebSave"
	import_button.pressed.connect(_on_import_web_save_pressed)
	content_host.add_child(import_button)
	if not status_message.is_empty():
		_add_label(content_host, status_message, 9, COLORS["green"])

func _on_import_web_save_pressed() -> void:
	var result := DisplayServer.file_dialog_show(
		"Importar save do Reinos do Éter",
		"",
		"reinos-do-eter-save.json",
		false,
		DisplayServer.FILE_DIALOG_MODE_OPEN_FILE,
		PackedStringArray(["*.json;Arquivo JSON;application/json"]),
		_on_web_save_selected
	)
	if result != OK:
		status_message = "Falha: não foi possível abrir o seletor de arquivos."
		_show_settings()

func _on_web_save_selected(status: bool, selected_paths: PackedStringArray, _filter_index: int) -> void:
	if not status or selected_paths.is_empty():
		return
	var raw_text := FileAccess.get_file_as_string(selected_paths[0])
	if raw_text.is_empty():
		status_message = "Falha: o arquivo está vazio ou não pôde ser lido."
		_show_settings()
		return
	var imported := WebSaveImporter.parse_json(raw_text)
	if imported.has("error"):
		status_message = "Falha: " + str(imported["error"])
		_show_settings()
		return
	var previous_state: Dictionary = game_state.data.duplicate(true)
	game_state.data = imported["data"]
	if not game_state.save_game():
		game_state.data = previous_state
		status_message = "Falha: não foi possível salvar a migração. O progresso anterior foi mantido."
		_show_settings()
		return
	var owned_count := int(game_state.data["owned"].size())
	var wave := int(game_state.data["wave"])
	status_message = "Importação concluída: %d heróis, onda %d. O arquivo web original completo foi preservado para os sistemas ainda não migrados." % [owned_count, wave]
	_update_resources()
	_show_settings()
