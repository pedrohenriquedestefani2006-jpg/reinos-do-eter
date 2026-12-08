extends "res://scripts/app.gd"

const ArenaArt = preload("res://scripts/pixel_arena.gd")
const WorldArt = preload("res://scripts/pixel_world_art.gd")
const CharacterSprite = preload("res://scripts/pixel_character_sprite.gd")
const GuardianArt = preload("res://scripts/pixel_guardian.gd")
const GearArt = preload("res://scripts/pixel_gear.gd")
const GachaRules = preload("res://scripts/gacha_rules.gd")
const WebSaveImporter = preload("res://scripts/web_save_importer.gd")
const EquipmentRules = preload("res://scripts/equipment_rules.gd")
const EquipmentCatalog = preload("res://scripts/equipment_catalog.gd")
const TeamAutomation = preload("res://scripts/team_automation.gd")
const CampaignRules = preload("res://scripts/campaign_rules.gd")
const DungeonRules = preload("res://scripts/dungeon_rules.gd")
const DungeonArt = preload("res://scripts/pixel_dungeon_enemy.gd")
const SummonPortalArt = preload("res://scripts/pixel_summon_portal.gd")
const CombatAutomation = preload("res://scripts/combat_automation.gd")

var auto_battle_enabled := false
var auto_battle_mode := ""
var auto_battle_timer: Timer

func _ready() -> void:
	super._ready()
	auto_battle_timer = Timer.new()
	auto_battle_timer.name = "AutoBattleTimer"
	auto_battle_timer.wait_time = 0.75
	auto_battle_timer.one_shot = false
	auto_battle_timer.timeout.connect(_on_auto_battle_tick)
	add_child(auto_battle_timer)

func _stop_auto_battle() -> void:
	auto_battle_enabled = false
	auto_battle_mode = ""
	if is_instance_valid(auto_battle_timer):
		auto_battle_timer.stop()

func _toggle_auto_battle() -> void:
	if auto_battle_enabled:
		_stop_auto_battle()
		status_message = "Automação pausada. Você voltou ao controle manual."
	else:
		if battle.is_empty() or bool(battle.get("done", false)):
			status_message = "Inicie um encontro antes de ativar a automação."
			_show_battle()
			return
		auto_battle_enabled = true
		auto_battle_mode = str(battle.get("kind", "tower"))
		status_message = "Automação ativa: combate e avanço automático. Toque em AUTO para parar."
		auto_battle_timer.start()
	_show_battle()

func _on_auto_battle_tick() -> void:
	if not auto_battle_enabled:
		return
	if battle.is_empty():
		match auto_battle_mode:
			"tower": _begin_tower()
			"story": _begin_campaign_stage()
			"dungeon": _begin_dungeon_floor()
			_: _stop_auto_battle()
		if battle.is_empty():
			_stop_auto_battle()
		return
	if bool(battle.get("done", false)):
		_stop_auto_battle()
		return
	match CombatAutomation.choose_action(game_state.data, battle):
		"hero_skill": _on_hero_skill()
		"pet_skill": _on_pet_skill()
		"attack": _on_attack()
		_: _stop_auto_battle()

# Full-bleed landscape presentation inspired by the supplied gameplay reference.
# All combat rules and state transitions remain in the parent application.

var selected_equipment_hero: String = ""
var pending_hero_action: String = ""
var pending_enemy_action: String = ""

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
	nav.add_theme_constant_override("separation", 2)
	nav_panel.add_child(nav)
	_add_landscape_nav(nav, "⚔ JOGAR", "home")
	_add_landscape_nav(nav, "📜 CAMP.", "campaign")
	_add_landscape_nav(nav, "♜ MASM.", "dungeon")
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
	button.name = "LandscapeNavForge" if caption.contains("FORJA") else "LandscapeNavInventory" if caption.contains("INVENTÁRIO") else "LandscapeNav" + destination.capitalize()
	button.custom_minimum_size = Vector2(0, 27)
	button.add_theme_font_size_override("font_size", 8)
	button.pressed.connect(func() -> void: _navigate(destination))
	parent.add_child(button)

func _show_home() -> void:
	super._show_home()
	var world := WorldArt.new()
	world.name = "WisteriaWorldArt"
	world.set_region("wisteria")
	world.custom_minimum_size = Vector2(0, 104)
	world.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_host.add_child(world)
	content_host.move_child(world, 1)

func _show_battle() -> void:
	_clear_content()
	var battle_kind := str(battle.get("kind", "tower"))
	var battle_title := "CHEFE · " + str(battle.get("enemy", {}).get("name", "DESAFIO")) if battle_kind == "boss" else "CAMPANHA · FASE %02d" % int(battle.get("stage", 1)) if battle_kind == "story" else "MASMORRA · ANDAR %d" % int(battle.get("floor", 1)) if battle_kind == "dungeon" else "TORRE · ONDA %d" % (int(battle["wave"]) + 1)
	var battle_subtitle := "Fase de fúria a 50% de PV · ataques especiais aplicam efeitos persistentes." if battle_kind == "boss" else "Conclua o encontro para desbloquear a próxima fase." if battle_kind == "story" else "Cada vitória avança um andar e concede recompensas." if battle_kind == "dungeon" else "Combate por turnos · cada ação provoca a resposta do inimigo."
	_add_title(battle_title, battle_subtitle)
	var enemy: Dictionary = battle["enemy"]

	var hud := HBoxContainer.new()
	hud.name = "CombatHud"
	hud.add_theme_constant_override("separation", 8)
	content_host.add_child(hud)
	var hud_caption := "CHEFE" if battle_kind == "boss" else "FASE %02d" % int(battle.get("stage", 1)) if battle_kind == "story" else "ANDAR %d" % int(battle.get("floor", 1)) if battle_kind == "dungeon" else "ONDA %03d" % (int(battle["wave"]) + 1)
	var wave_label := _add_label(hud, hud_caption, 17, COLORS["gold"])
	wave_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var team_label := _add_label(hud, "PV %.0f%%" % float(battle["team_hp"]), 9, COLORS["green"])
	team_label.custom_minimum_size.x = 62
	team_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	var arena := _make_panel()
	arena.name = "Battlefield"
	arena.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_host.add_child(arena)
	var arena_art := ArenaArt.new()
	arena_art.name = "ArenaArt"
	arena_art.custom_minimum_size = Vector2(0, 40)
	arena_art.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	arena_art.size_flags_vertical = Control.SIZE_EXPAND_FILL
	arena.add_child(arena_art)
	var arena_row := HBoxContainer.new()
	arena_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	arena_row.add_theme_constant_override("separation", 6)
	arena_row.add_theme_constant_override("margin_left", 5)
	arena_row.add_theme_constant_override("margin_right", 5)
	arena_row.add_theme_constant_override("margin_top", 4)
	arena_row.add_theme_constant_override("margin_bottom", 4)
	arena_art.add_child(arena_row)

	_add_combat_hero_stage(arena_row)

	var enemy_art: Control
	if battle_kind == "boss":
		var boss_sprite := BossArt.new()
		boss_sprite.name = "BossPixelArt"
		boss_sprite.set_boss(str(battle.get("boss_id", "")))
		enemy_art = boss_sprite
	elif battle_kind == "dungeon":
		var dungeon_enemy := DungeonArt.new()
		dungeon_enemy.name = "DungeonEnemyArt"
		dungeon_enemy.set_floor(int(battle["floor"]))
		enemy_art = dungeon_enemy
	else:
		var standard_enemy := EnemyArt.new()
		standard_enemy.set_enemy(str(enemy["name"]))
		standard_enemy.name = "CombatEnemyArt"
		enemy_art = standard_enemy
	if not pending_enemy_action.is_empty() and enemy_art.has_method("play_action"):
		enemy_art.call("play_action", pending_enemy_action)
		pending_enemy_action = ""
	enemy_art.custom_minimum_size = Vector2(72, 36)
	enemy_art.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	arena_row.add_child(enemy_art)

	var enemy_info := VBoxContainer.new()
	enemy_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	enemy_info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	enemy_info.add_theme_constant_override("separation", 1)
	arena_row.add_child(enemy_info)
	_add_label(enemy_info, "CHEFE / INIMIGO", 8, COLORS["muted"])
	_add_label(enemy_info, str(enemy["name"]), 11, COLORS["gold"])
	_add_label(enemy_info, "PV %d/%d" % [int(enemy["hp"]), int(enemy["max_hp"])], 8, COLORS["text"])
	var hp_bar := ProgressBar.new()
	hp_bar.max_value = float(enemy["max_hp"])
	hp_bar.value = float(enemy["hp"])
	hp_bar.show_percentage = false
	hp_bar.custom_minimum_size.y = 7
	enemy_info.add_child(hp_bar)
	_add_label(enemy_info, "ATQ %d · TURNO %d" % [int(enemy["atk"]), int(battle["turn"])], 7, COLORS["muted"])

	var action_row := HBoxContainer.new()
	action_row.name = "CombatActions"
	action_row.add_theme_constant_override("separation", 5)
	content_host.add_child(action_row)
	var attack := _make_button("⚔ ATACAR", true)
	attack.custom_minimum_size.y = 24
	attack.disabled = bool(battle["done"])
	attack.pressed.connect(_on_attack)
	action_row.add_child(attack)

	var active_hero: Dictionary = EterTowerRules.hero_data(game_state.data)
	var hero_skill_name := str(active_hero["skill"])
	var hero_button_text := "%s · %d" % [hero_skill_name, int(battle["skill_cooldown"])] if int(battle["skill_cooldown"]) > 0 else hero_skill_name
	var hero_button := _make_button(hero_button_text)
	hero_button.custom_minimum_size.y = 24
	hero_button.disabled = bool(battle["done"]) or int(battle["skill_cooldown"]) > 0
	hero_button.pressed.connect(_on_hero_skill)
	action_row.add_child(hero_button)

	var active_pet: Dictionary = EterTowerRules.pet_data(game_state.data)
	var pet_skill_name := str(active_pet["skillName"])
	var pet_button_text := "%s · %d" % [pet_skill_name, int(battle["pet_skill_cooldown"])] if int(battle["pet_skill_cooldown"]) > 0 else pet_skill_name
	var pet_button := _make_button(pet_button_text)
	pet_button.custom_minimum_size.y = 24
	pet_button.disabled = bool(battle["done"]) or int(battle["pet_skill_cooldown"]) > 0
	pet_button.pressed.connect(_on_pet_skill)
	action_row.add_child(pet_button)

	var auto_button := _make_button("AUTO: LIGADO" if auto_battle_enabled else "AUTO: OFF", auto_battle_enabled)
	auto_button.name = "AutoBattleToggle"
	auto_button.custom_minimum_size.y = 24
	auto_button.pressed.connect(_toggle_auto_battle)
	action_row.add_child(auto_button)

	var retreat := _make_button("RECUAR")
	retreat.custom_minimum_size.y = 24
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
			var portrait := CharacterSprite.new()
			portrait.name = "GuardianArt_%d" % slot
			portrait.custom_minimum_size = Vector2(24, 24)
			portrait.set_character(str(hero_id))
			card_body.add_child(portrait)
			_add_label(details, str(hero.get("name", "Guardião")), 7, COLORS["gold"])
			_add_label(details, "P %d" % EterTowerRules.hero_power(game_state.data, str(hero_id)), 7, COLORS["text"])
			var hero_level := 1
			for owned_hero in game_state.data["owned"]:
				if str(owned_hero["id"]) == str(hero_id):
					hero_level = int(owned_hero["level"])
					break
			_add_label(details, "NV %d" % hero_level, 6, COLORS["muted"])

	var log := _add_label(content_host, str(battle.get("last_message", "A batalha começou!")), 8, COLORS["muted"])
	if bool(battle["done"]) and not bool(battle["won"]):
		log.add_theme_color_override("font_color", COLORS["red"])
		_add_label(content_host, "DERROTA · Nenhuma recompensa foi concedida.", 9, COLORS["red"])
		var leave_caption := "VOLTAR À CAMPANHA" if battle_kind == "story" else "VOLTAR À MASMORRA" if battle_kind == "dungeon" else "VOLTAR À TORRE"
		var leave := _make_button(leave_caption)
		leave.pressed.connect(_on_retreat)
		content_host.add_child(leave)
	elif bool(battle["done"]) and bool(battle.get("won", false)) and battle_kind in ["story", "dungeon"]:
		var claim := _make_button("RESGATAR RECOMPENSA", true)
		claim.name = "ClaimEncounterReward"
		claim.pressed.connect(_claim_encounter_reward)
		content_host.add_child(claim)


func _add_combat_hero_stage(parent: HBoxContainer) -> void:
	for hero_id_value in game_state.data.get("team", []):
		var hero_id := str(hero_id_value)
		if not EterTowerRules.HEROES.has(hero_id):
			continue
		var hero_data: Dictionary = EterTowerRules.HEROES[hero_id]
		var stage := VBoxContainer.new()
		stage.name = "ActiveHeroStage"
		stage.custom_minimum_size.x = 76
		stage.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		stage.add_theme_constant_override("separation", 1)
		parent.add_child(stage)
		_add_label(stage, "SEU HERÓI", 7, COLORS["gold"])
		var portrait := CharacterSprite.new()
		portrait.name = "CombatHeroSprite"
		portrait.custom_minimum_size = Vector2(56, 32)
		portrait.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		portrait.set_character(hero_id)
		if not pending_hero_action.is_empty():
			portrait.play_action(pending_hero_action)
			pending_hero_action = ""
		stage.add_child(portrait)
		_add_label(stage, str(hero_data.get("name", "Guardião")), 7, COLORS["text"])
		break

func _on_attack() -> void:
	var result := EterTowerRules.basic_attack(game_state.data, battle, randf(), randf(), randf())
	pending_hero_action = "" if result.has("error") else "attack"
	pending_enemy_action = "" if result.has("error") or int(result.get("incoming", 0)) <= 0 else ("skill" if result.has("effect") else "attack")
	_resolve_action(result, "Ataque básico")
	if battle.is_empty():
		pending_enemy_action = ""
		pending_hero_action = ""

func _on_hero_skill() -> void:
	var result := EterTowerRules.hero_skill(game_state.data, battle, randf())
	pending_hero_action = "" if result.has("error") else "skill"
	pending_enemy_action = "" if result.has("error") or int(result.get("incoming", 0)) <= 0 else ("skill" if result.has("effect") else "attack")
	_resolve_action(result, "Habilidade do herói")
	if battle.is_empty():
		pending_enemy_action = ""
		pending_hero_action = ""

func _on_pet_skill() -> void:
	var result := EterTowerRules.pet_skill(game_state.data, battle, randf())
	pending_enemy_action = "" if result.has("error") or int(result.get("incoming", 0)) <= 0 else ("skill" if result.has("effect") else "attack")
	_resolve_action(result, "Habilidade do mascote")
	if battle.is_empty():
		pending_enemy_action = ""

func _navigate(destination: String) -> void:
	_stop_auto_battle()
	if destination == "campaign":
		if not battle.is_empty():
			battle.clear()
		page = destination
		_show_campaign()
		return
	if destination == "dungeon":
		if not battle.is_empty():
			battle.clear()
		page = destination
		_show_dungeon()
		return
	if destination == "summon":
		if not battle.is_empty():
			battle.clear()
		page = destination
		_show_summon()
		return
	if destination == "forge":
		if not battle.is_empty():
			battle.clear()
		page = "inventory"
		_show_inventory()
		call_deferred("_focus_forge_section")
		return
	if destination == "inventory":
		if not battle.is_empty():
			battle.clear()
		page = destination
		_show_inventory()
		return
	if destination == "settings":
		if not battle.is_empty():
			battle.clear()
		page = destination
		_show_settings()
		return
	super._navigate(destination)

func _show_dungeon() -> void:
	_clear_content()
	var progress := DungeonRules.status(game_state.data)
	var floor_number := int(progress["floor"])
	_add_title("MASMORRA · PROVA DOS CINCO SELOS", "Três entradas por dia. Cada vitória libera o próximo andar e melhora as recompensas.")
	var summary := _make_panel()
	content_host.add_child(summary)
	_add_label(summary, "ENTRADAS RESTANTES  %d/%d  ·  ANDAR %s/5" % [int(progress["remaining"]), DungeonRules.DAILY_ENTRIES, "CONCLUÍDO" if bool(progress["completed"]) else str(floor_number)], 12, COLORS["gold"])
	_add_label(summary, "PODER DA EQUIPE %d  ·  ESSÊNCIA DE MASCOTE %d" % [EterTowerRules.team_power(game_state.data), int(game_state.data.get("pet_essence", 0))], 9, COLORS["text"])
	if bool(progress["completed"]):
		_add_label(summary, "Os cinco selos foram quebrados. Todos os andares da masmorra foram concluídos.", 8, COLORS["green"])
	else:
		_add_label(summary, "As entradas são consumidas ao iniciar o combate, mesmo se você recuar ou for derrotado. O andar permanece salvo.", 8, COLORS["muted"])
	var scroll := ScrollContainer.new()
	scroll.name = "DungeonMapScroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_host.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 4)
	scroll.add_child(list)
	for floor_id in range(1, DungeonRules.FLOOR_COUNT + 1):
		var floor_data: Dictionary = DungeonRules.FLOORS[floor_id - 1]
		var card := _make_panel()
		list.add_child(card)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		card.add_child(row)
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(details)
		var floor_state := "CONCLUÍDO" if floor_id < floor_number else "ATUAL" if floor_id == floor_number else "BLOQUEADO"
		var accent: Color = COLORS["green"] if floor_id < floor_number else COLORS["gold"] if floor_id == floor_number else COLORS["muted"]
		_add_label(details, "ANDAR %d · %s" % [floor_id, floor_data["name"]], 9, accent)
		_add_label(details, "PV %d · ATQ %d · %d ouro · %d cristais" % [floor_data["hp"], floor_data["atk"], floor_data["gold"], floor_data["gems"]], 7, COLORS["muted"])
		var can_enter := floor_id == floor_number and int(progress["remaining"]) > 0 and not bool(progress["completed"])
		var button_text := "ENTRAR" if can_enter else "SEM ENTRADAS" if floor_id == floor_number and not bool(progress["completed"]) else floor_state
		var enter := _make_button(button_text, can_enter)
		enter.name = "DungeonFloor_%02d" % floor_id
		enter.custom_minimum_size = Vector2(96, 30)
		enter.disabled = not can_enter
		if can_enter:
			enter.pressed.connect(_begin_dungeon_floor)
		row.add_child(enter)
	if not status_message.is_empty():
		_add_label(content_host, status_message, 8, COLORS["green"])

func _begin_dungeon_floor() -> void:
	var previous_state: Dictionary = game_state.data.duplicate(true)
	var encounter := DungeonRules.new_encounter(game_state.data)
	if encounter.has("error"):
		status_message = str(encounter["error"])
		_show_dungeon()
		return
	if not game_state.save_game():
		game_state.data = previous_state
		status_message = "Falha ao salvar a entrada. A tentativa não foi consumida."
		_show_dungeon()
		return
	battle = encounter
	status_message = "Entrada consumida. Andar %d iniciado: %s." % [int(battle["floor"]), str(battle["enemy"]["name"])]
	_update_resources()
	_show_battle()

func _show_campaign() -> void:
	_clear_content()
	var progress := CampaignRules.status(game_state.data)
	var stage_number := int(progress["stage"])
	_add_title("CAMPANHA · JORNADA DOS REINOS", "Conquiste as 12 fases em ordem. O progresso é salvo após cada vitória.")
	var summary := _make_panel()
	content_host.add_child(summary)
	if bool(progress["completed"]):
		_add_label(summary, "CAMPANHA CONCLUÍDA · 12/12 FASES", 13, COLORS["gold"])
		_add_label(summary, "Você rompeu o último selo e concluiu a jornada principal.", 9, COLORS["green"])
	else:
		var info := CampaignRules.stage_info(stage_number)
		_add_label(summary, "PROGRESSO  %02d / 12  ·  CAPÍTULO %d/3" % [int(progress["completed_count"]), int(info["chapter"])], 12, COLORS["gold"])
		_add_label(summary, str(info["chapter_name"]) + " · " + str(info["subtitle"]), 9, COLORS["text"])
		_add_label(summary, str(info["description"]), 8, COLORS["muted"])
	_add_label(summary, "PODER DA EQUIPE %d  ·  FASE ATUAL %s" % [EterTowerRules.team_power(game_state.data), "CONCLUÍDA" if bool(progress["completed"]) else "%02d" % stage_number], 9, COLORS["green"])
	var scroll := ScrollContainer.new()
	scroll.name = "CampaignMapScroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_host.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 4)
	scroll.add_child(list)
	for stage_id in range(1, CampaignRules.STAGE_COUNT + 1):
		var info := CampaignRules.stage_info(stage_id)
		if (stage_id - 1) % CampaignRules.STAGES_PER_CHAPTER == 0:
			var chapter := _make_panel()
			list.add_child(chapter)
			_add_label(chapter, "CAPÍTULO %d · %s" % [info["chapter"], info["chapter_name"]], 9, COLORS["gold"])
		var card := _make_panel()
		list.add_child(card)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		card.add_child(row)
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(details)
		var state_label := "CONCLUÍDA" if stage_id < stage_number else "DISPONÍVEL" if stage_id == stage_number else "BLOQUEADA"
		var accent: Color = COLORS["green"] if stage_id < stage_number else COLORS["gold"] if stage_id == stage_number else COLORS["muted"]
		_add_label(details, "FASE %02d · %s" % [stage_id, info["name"]], 9, accent)
		_add_label(details, "%s · %s" % [info["subtitle"], "GUARDIÃO DO CAPÍTULO" if info["boss"] else "ENCONTRO"], 7, COLORS["muted"])
		var stage_button := _make_button("JOGAR" if stage_id == stage_number else state_label, stage_id == stage_number)
		stage_button.name = "CampaignStage_%02d" % stage_id
		stage_button.custom_minimum_size = Vector2(82, 30)
		stage_button.disabled = stage_id != stage_number
		if stage_id == stage_number:
			stage_button.pressed.connect(_begin_campaign_stage)
		row.add_child(stage_button)
	if not status_message.is_empty():
		_add_label(content_host, status_message, 8, COLORS["green"])

func _begin_campaign_stage() -> void:
	var encounter := CampaignRules.new_encounter(game_state.data)
	if encounter.has("error"):
		status_message = str(encounter["error"])
		_show_campaign()
		return
	battle = encounter
	status_message = "Fase %02d iniciada. Derrote %s." % [int(battle["stage"]), str(battle["enemy"]["name"])]
	_show_battle()

func _resolve_action(result: Dictionary, action_name: String) -> void:
	var battle_kind := str(battle.get("kind", ""))
	if battle_kind == "dungeon":
		if result.has("error"):
			_stop_auto_battle()
			status_message = str(result["error"])
			_show_battle()
			return
		var dungeon_message := "%s: %d de dano. Contra-ataque: %d." % [action_name, int(result.get("damage", 0)), int(result.get("incoming", 0))]
		if result.has("effect"):
			dungeon_message = "%s · %s · contra-ataque: %d." % [action_name, str(result["effect"]), int(result.get("incoming", 0))]
		battle["last_message"] = dungeon_message
		if bool(result.get("won", false)):
			_claim_encounter_reward()
		elif bool(result.get("lost", false)):
			_stop_auto_battle()
			status_message = "Sua equipe foi derrotada. A entrada foi consumida; o andar continua disponível na próxima tentativa."
			_show_battle()
		else:
			_show_battle()
		return
	if battle_kind != "story":
		super._resolve_action(result, action_name)
		if bool(result.get("lost", false)):
			_stop_auto_battle()
			_show_battle()
		elif bool(result.get("won", false)) and status_message.to_lower().contains("save falhou"):
			_stop_auto_battle()
		return
	if result.has("error"):
		status_message = str(result["error"])
		_show_battle()
		return
	var message := "%s: %d de dano. Contra-ataque: %d." % [action_name, int(result.get("damage", 0)), int(result.get("incoming", 0))]
	if result.has("effect"):
		message = "%s · %s · contra-ataque: %d." % [action_name, str(result["effect"]), int(result.get("incoming", 0))]
	battle["last_message"] = message
	if bool(result.get("won", false)):
		_claim_encounter_reward()
	elif bool(result.get("lost", false)):
		_stop_auto_battle()
		status_message = "Sua equipe foi derrotada. A fase continua disponível; fortaleça os guardiões e tente novamente."
		_show_battle()
	else:
		_show_battle()

func _claim_encounter_reward() -> void:
	var battle_kind := str(battle.get("kind", ""))
	var previous_state: Dictionary = game_state.data.duplicate(true)
	var reward := CampaignRules.claim_victory(game_state.data, battle) if battle_kind == "story" else DungeonRules.claim_victory(game_state.data, battle)
	if reward.has("error"):
		_stop_auto_battle()
		status_message = str(reward["error"])
		_show_battle()
		return
	if not game_state.save_game():
		_stop_auto_battle()
		game_state.data = previous_state
		battle["reward_claimed"] = false
		battle["last_message"] = "Vitória confirmada, mas o save falhou. Tente resgatar novamente."
		status_message = "Falha ao salvar a recompensa. Seu progresso anterior foi preservado."
		_show_battle()
		return
	if battle_kind == "story":
		var completed := int(reward["stage_completed"])
		var next_stage := int(reward["next_stage"])
		if bool(reward["campaign_completed"]):
			status_message = "JORNADA CONCLUÍDA! +%d ouro · +%d cristais · +%d XP." % [reward["gold"], reward["gems"], reward["xp"]]
		else:
			status_message = "FASE %02d CONCLUÍDA! +%d ouro · +%d cristais · +%d XP. Fase %02d desbloqueada." % [completed, reward["gold"], reward["gems"], reward["xp"], next_stage]
	else:
		status_message = "ANDAR %d CONCLUÍDO! +%d ouro · +%d cristais · +%d XP · +%d essência de mascote. Próximo andar: %d." % [reward["floor_completed"], reward["gold"], reward["gems"], reward["xp"], reward["pet_essence"], reward["next_floor"]]
	battle.clear()
	_update_resources()
	if battle_kind == "story":
		_show_campaign()
	else:
		_show_dungeon()

func _on_retreat() -> void:
	_stop_auto_battle()
	if str(battle.get("kind", "")) == "story":
		EterTowerRules.retreat(battle)
		battle.clear()
		status_message = "Você recuou. A fase %02d continua disponível e nenhum recurso foi alterado." % int(game_state.data.get("stage", 1))
		_show_campaign()
		return
	if str(battle.get("kind", "")) == "dungeon":
		EterTowerRules.retreat(battle)
		battle.clear()
		status_message = "Você recuou. A entrada já foi consumida; o andar %d continua disponível." % int(game_state.data.get("dungeon", {}).get("floor", 1))
		_show_dungeon()
		return
	super._on_retreat()

func _show_summon() -> void:
	_clear_content()
	_add_title("PORTAL DE INVOCAÇÃO", "Reúna novos guardiões. A garantia e as duplicatas seguem as regras da versão web.")
	var summary := _make_panel()
	content_host.add_child(summary)
	_add_label(summary, "CRISTAIS %d   ·   TICKETS %d   ·   GARANTIA %d/49" % [int(game_state.data.get("gems", 0)), int(game_state.data.get("tickets", 0)), int(game_state.data.get("pity", 0))], 11, COLORS["gold"])
	_add_label(summary, "Comum 48%  ·  Incomum 25%  ·  Raro 15%  ·  Épico 8%  ·  Lendário 3%  ·  Mítico 0,9%  ·  Secreto 0,1%", 8, COLORS["text"])
	_add_label(summary, "Na 50ª tentativa sem Mítico/Secreto: 90% Mítico e 10% Secreto. Mítico ou Secreto reinicia a garantia.", 8, COLORS["muted"])
	var feature_panel := _make_panel()
	feature_panel.name = "SummonFeaturePanel"
	feature_panel.custom_minimum_size = Vector2(0, 112)
	feature_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	content_host.add_child(feature_panel)
	var portal := TextureRect.new()
	portal.name = "SummonPortalArt"
	portal.texture = load("res://assets/backgrounds/summon_wisteria_banner.png")
	portal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portal.stretch_mode = TextureRect.STRETCH_SCALE
	portal.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	portal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portal.custom_minimum_size = Vector2(0, 106)
	portal.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	feature_panel.add_child(portal)
	var banner_shade := ColorRect.new()
	banner_shade.name = "SummonBannerShade"
	banner_shade.color = Color(0.025, 0.012, 0.055, 0.24)
	banner_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	banner_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portal.add_child(banner_shade)
	var feature_row := HBoxContainer.new()
	feature_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	feature_row.add_theme_constant_override("separation", 12)
	feature_row.add_theme_constant_override("margin_left", 12)
	feature_row.add_theme_constant_override("margin_right", 12)
	feature_row.add_theme_constant_override("margin_top", 5)
	feature_row.add_theme_constant_override("margin_bottom", 5)
	portal.add_child(feature_row)
	var feature_copy := VBoxContainer.new()
	feature_copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	feature_copy.add_theme_constant_override("separation", 3)
	feature_row.add_child(feature_copy)
	var featured_guardian := GuardianArt.new()
	featured_guardian.name = "FeaturedSummonGuardian"
	featured_guardian.custom_minimum_size = Vector2(76, 94)
	featured_guardian.set_guardian("astral-empress", "Suporte")
	feature_row.add_child(featured_guardian)
	_add_label(feature_copy, "PORTAL DO ÉTER", 10, COLORS["gold"])
	_add_label(feature_copy, "Ecos de Wisteria", 15, COLORS["text"])
	_add_label(feature_copy, "GUARDIÃ EM DESTAQUE · RARIDADE MÍTICA", 8, Color("#e2b9f3"))
	_add_label(feature_copy, "Cada invocação consome cristais ou tickets. A garantia permanece salva.", 7, COLORS["muted"])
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
	_add_label(panel, "O JSON original completo também fica preservado no save nativo. Campanha (12 fases), masmorra (cinco andares e três entradas diárias), equipamentos e inventário são importados para os sistemas nativos quando os dados são válidos; bosses especiais e Chefe Mundial ainda aguardam migração jogável.", 8, COLORS["muted"])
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


func _show_inventory() -> void:
	_clear_content()
	_add_title("INVENTÁRIO & FORJA", "Equipe armas, armaduras e relíquias. Aprimore até o nível 20.")
	var outer_scroll := ScrollContainer.new()
	outer_scroll.name = "InventoryScroll"
	outer_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_host.add_child(outer_scroll)
	var screen := VBoxContainer.new()
	screen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	screen.add_theme_constant_override("separation", 6)
	outer_scroll.add_child(screen)
	var summary := _make_panel()
	screen.add_child(summary)
	_add_label(summary, "OURO %d  ·  EQUIPAMENTOS %d/9  ·  PODER DA EQUIPE %d" % [int(game_state.data["gold"]), game_state.data["equipment"].size(), EterTowerRules.team_power(game_state.data)], 10, COLORS["gold"])
	var recommend_team_button := _make_button("MONTAR MELHOR EQUIPE")
	recommend_team_button.name = "RecommendBestTeam"
	recommend_team_button.pressed.connect(_on_recommend_team_preview)
	summary.add_child(recommend_team_button)
	var hero_panel := _make_panel()
	screen.add_child(hero_panel)
	_add_label(hero_panel, "GUARDIÃO PARA EQUIPAR", 9, COLORS["gold"])
	var hero_select := OptionButton.new()
	hero_select.name = "EquipmentHeroSelect"
	hero_select.custom_minimum_size = Vector2(0, 30)
	for owned in game_state.data["owned"]:
		var hero_id := str(owned["id"])
		var hero: Dictionary = EterTowerRules.HEROES[hero_id]
		hero_select.add_item(str(hero["name"]))
		hero_select.set_item_metadata(hero_select.item_count - 1, hero_id)
	hero_panel.add_child(hero_select)
	if hero_select.item_count > 0:
		var selected_index := 0
		for index in range(hero_select.item_count):
			if str(hero_select.get_item_metadata(index)) == selected_equipment_hero:
				selected_index = index
				break
		hero_select.select(selected_index)
		selected_equipment_hero = str(hero_select.get_item_metadata(selected_index))
	var auto_gear_button := _make_button("EQUIPAR MELHORES PEÇAS")
	auto_gear_button.name = "AutoEquipBest"
	auto_gear_button.disabled = hero_select.item_count == 0 or game_state.data["equipment"].is_empty()
	auto_gear_button.pressed.connect(_on_auto_equip_preview)
	hero_panel.add_child(auto_gear_button)
	var slots_panel := _make_panel()
	screen.add_child(slots_panel)
	_add_label(slots_panel, "EQUIPAMENTO DO GUARDIÃO", 9, COLORS["gold"])
	if hero_select.item_count > 0:
		var selected_hero: String = selected_equipment_hero
		var equipped_slots: Dictionary = game_state.data["equipped"].get(selected_hero, {})
		for slot in EquipmentCatalog.SLOTS:
			var uid := str(equipped_slots.get(slot, ""))
			var gear := EquipmentRules.owned_item(game_state.data, uid)
			var def: Dictionary = EquipmentRules.definition(str(gear.get("itemId", "")))
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 5)
			slots_panel.add_child(row)
			var slot_art := GearArt.new()
			slot_art.name = "EquippedSlotArt_" + str(slot)
			slot_art.custom_minimum_size = Vector2(36, 36)
			slot_art.set_item(str(gear.get("itemId", "empty")), str(slot), str(def.get("rarity", "Comum")))
			row.add_child(slot_art)
			var label := "%s: vazio" % EquipmentCatalog.SLOT_NAMES[slot]
			if not gear.is_empty():
				label = "%s: %s · Nv.%d" % [EquipmentCatalog.SLOT_NAMES[slot], def["name"], gear["level"]]
			var item_label := Label.new()
			item_label.text = label
			item_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			item_label.add_theme_font_size_override("font_size", 8)
			item_label.add_theme_color_override("font_color", COLORS["text"])
			row.add_child(item_label)
			if not gear.is_empty():
				var remove := _make_button("RETIRAR")
				remove.name = "Unequip_" + slot
				remove.pressed.connect(_on_unequip_gear.bind(selected_hero, slot))
				row.add_child(remove)
	hero_select.item_selected.connect(func(index: int) -> void:
		selected_equipment_hero = str(hero_select.get_item_metadata(index))
		_show_inventory()
	)
	var gear_panel := _make_panel()
	screen.add_child(gear_panel)
	_add_label(gear_panel, "SEU EQUIPAMENTO", 9, COLORS["gold"])
	var gear_scroll := ScrollContainer.new()
	gear_scroll.custom_minimum_size = Vector2(0, 88)
	gear_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gear_panel.add_child(gear_scroll)
	var gear_list := VBoxContainer.new()
	gear_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gear_scroll.add_child(gear_list)
	if game_state.data["equipment"].is_empty():
		_add_label(gear_list, "Ainda não há peças forjadas.", 8, COLORS["muted"])
	for item in game_state.data["equipment"]:
		var def: Dictionary = EquipmentRules.definition(str(item["itemId"]))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		gear_list.add_child(row)
		var gear_art := GearArt.new()
		gear_art.name = "OwnedGearArt_" + str(item["itemId"])
		gear_art.custom_minimum_size = Vector2(36, 36)
		gear_art.set_item(str(item["itemId"]), str(def["slot"]), str(def["rarity"]))
		row.add_child(gear_art)
		var text_label := Label.new()
		text_label.text = "%s · Nv.%d · %s" % [def["name"], item["level"], def["description"]]
		text_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text_label.add_theme_font_size_override("font_size", 8)
		text_label.add_theme_color_override("font_color", COLORS["text"])
		row.add_child(text_label)
		var equip_button := _make_button("EQUIPAR")
		equip_button.name = "EquipGear_" + str(item["itemId"])
		equip_button.disabled = hero_select.item_count == 0
		equip_button.pressed.connect(_on_equip_gear.bind(str(item["uid"]), hero_select))
		row.add_child(equip_button)
		var upgrade_cost := EquipmentRules.upgrade_cost(game_state.data, str(item["uid"]))
		var upgrade_button := _make_button("＋ %d" % maxi(0, upgrade_cost))
		upgrade_button.name = "UpgradeGear_" + str(item["itemId"])
		upgrade_button.disabled = upgrade_cost < 0 or int(game_state.data["gold"]) < upgrade_cost
		upgrade_button.pressed.connect(_on_upgrade_gear.bind(str(item["uid"])))
		row.add_child(upgrade_button)
	var forge_panel := _make_panel()
	forge_panel.name = "ForgeProjectsPanel"
	screen.add_child(forge_panel)
	_add_label(forge_panel, "FORJA · PROJETOS DISPONÍVEIS", 9, COLORS["gold"])
	var forge_scroll := ScrollContainer.new()
	forge_scroll.custom_minimum_size = Vector2(0, 110)
	forge_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	forge_panel.add_child(forge_scroll)
	var forge_list := VBoxContainer.new()
	forge_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	forge_scroll.add_child(forge_list)
	for item_id in EquipmentCatalog.ITEMS.keys():
		var def: Dictionary = EquipmentCatalog.ITEMS[item_id]
		var owned_item := false
		for owned_gear in game_state.data["equipment"]:
			if str(owned_gear["itemId"]) == str(item_id):
				owned_item = true
				break
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		forge_list.add_child(row)
		var forge_art := GearArt.new()
		forge_art.name = "ForgeArt_" + str(item_id)
		forge_art.custom_minimum_size = Vector2(36, 36)
		forge_art.set_item(str(item_id), str(def["slot"]), str(def["rarity"]))
		row.add_child(forge_art)
		var info := Label.new()
		info.text = "%s · %s · %s · %d ouro" % [def["name"], def["rarity"], EquipmentCatalog.SLOT_NAMES[def["slot"]], def["cost"]]
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_font_size_override("font_size", 8)
		info.add_theme_color_override("font_color", COLORS["text"])
		row.add_child(info)
		var forge_button := _make_button("FORJAR" if not owned_item else "CRIADO")
		forge_button.name = "Forge_" + str(item_id)
		forge_button.disabled = owned_item or int(game_state.data["gold"]) < int(def["cost"])
		forge_button.pressed.connect(_on_forge_gear.bind(str(item_id)))
		row.add_child(forge_button)
	if not status_message.is_empty():
		_add_label(screen, status_message, 8, COLORS["green"])


func _focus_forge_section() -> void:
	var scroll := find_child("InventoryScroll", true, false) as ScrollContainer
	var forge_panel := find_child("ForgeProjectsPanel", true, false) as Control
	if scroll != null and forge_panel != null:
		scroll.scroll_vertical = maxi(0, int(forge_panel.position.y + forge_panel.size.y - scroll.size.y))


func _on_recommend_team_preview() -> void:
	var preview := TeamAutomation.recommend_team(game_state.data)
	if preview.has("error"):
		status_message = str(preview["error"])
		_show_inventory()
		return
	var names: Array = []
	for hero_id in preview["team"]:
		if hero_id != null:
			names.append(str(EterTowerRules.HEROES[str(hero_id)]["name"]))
	var delta := int(preview["power_delta"])
	var delta_text := "+%d" % delta if delta >= 0 else str(delta)
	var dialog := ConfirmationDialog.new()
	dialog.name = "ConfirmRecommendedTeam"
	dialog.title = "MELHOR EQUIPE"
	dialog.dialog_text = "Equipe sugerida: %s\nPoder atual: %d\nPoder sugerido: %d (%s)\n\nDeseja aplicar esta formação?" % [", ".join(names), int(preview["current_power"]), int(preview["recommended_power"]), delta_text]
	dialog.confirmed.connect(_apply_recommended_team.bind(preview["team"]))
	add_child(dialog)
	dialog.popup_centered()

func _apply_recommended_team(team: Array) -> void:
	var previous: Dictionary = game_state.data.duplicate(true)
	game_state.data["team"] = team.duplicate()
	if not game_state.save_game():
		game_state.data = previous
		status_message = "Falha ao salvar a equipe sugerida. A formação anterior foi restaurada."
	else:
		status_message = "Melhor equipe aplicada. Nenhum recurso foi gasto."
	_update_resources()
	_show_inventory()

func _on_auto_equip_preview() -> void:
	var plan := TeamAutomation.recommend_gear(game_state.data, selected_equipment_hero)
	if plan.has("error"):
		status_message = str(plan["error"])
		_show_inventory()
		return
	var descriptions: Array = []
	for slot in plan["slots"]:
		var item := EquipmentRules.owned_item(game_state.data, str(plan["slots"][slot]))
		var definition := EquipmentRules.definition(str(item.get("itemId", "")))
		descriptions.append("%s: %s · Nv.%d" % [EquipmentCatalog.SLOT_NAMES[str(slot)], definition.get("name", "—"), int(item.get("level", 1))])
	var dialog := ConfirmationDialog.new()
	dialog.name = "ConfirmBestGear"
	dialog.title = "MELHOR EQUIPAMENTO"
	dialog.dialog_text = "Guardião: %s\n%s\n\nDeseja aplicar o equipamento recomendado? Nenhum ouro será gasto." % [EterTowerRules.HEROES[selected_equipment_hero]["name"], "\n".join(descriptions)]
	dialog.confirmed.connect(_apply_auto_gear_plan.bind(plan))
	add_child(dialog)
	dialog.popup_centered()

func _apply_auto_gear_plan(plan: Dictionary) -> void:
	var previous: Dictionary = game_state.data.duplicate(true)
	var result := TeamAutomation.apply_gear_plan(game_state.data, plan)
	if result.has("error"):
		status_message = str(result["error"])
	elif not game_state.save_game():
		game_state.data = previous
		status_message = "Falha ao salvar o equipamento recomendado. O estado anterior foi restaurado."
	else:
		status_message = "Melhor equipamento aplicado sem gastar recursos."
	_update_resources()
	_show_inventory()

func _on_forge_gear(item_id: String) -> void:
	var previous: Dictionary = game_state.data.duplicate(true)
	var uid := "%s-%s-%s" % [item_id, str(Time.get_ticks_usec()), str(randi())]
	var result := EquipmentRules.forge(game_state.data, item_id, uid)
	if result.has("error"):
		status_message = str(result["error"])
	elif not game_state.save_game():
		game_state.data = previous
		status_message = "Falha ao salvar a forja. O estado anterior foi restaurado."
	else:
		status_message = "%s forjado com sucesso." % EquipmentCatalog.ITEMS[item_id]["name"]
	_update_resources()
	_show_inventory()

func _on_upgrade_gear(uid: String) -> void:
	var previous: Dictionary = game_state.data.duplicate(true)
	var result := EquipmentRules.upgrade(game_state.data, uid)
	if result.has("error"):
		status_message = str(result["error"])
	elif not game_state.save_game():
		game_state.data = previous
		status_message = "Falha ao salvar o aprimoramento. O estado anterior foi restaurado."
	else:
		status_message = "Equipamento aprimorado para o nível %d." % result["level"]
	_update_resources()
	_show_inventory()

func _on_equip_gear(uid: String, selector: OptionButton) -> void:
	if selector.item_count == 0:
		return
	var hero_id := str(selector.get_item_metadata(selector.selected))
	var previous: Dictionary = game_state.data.duplicate(true)
	var result := EquipmentRules.equip(game_state.data, hero_id, uid)
	if result.has("error"):
		status_message = str(result["error"])
	elif not game_state.save_game():
		game_state.data = previous
		status_message = "Falha ao salvar o equipamento. O estado anterior foi restaurado."
	else:
		status_message = "%s equipado em %s." % [result["item"]["name"], EterTowerRules.HEROES[hero_id]["name"]]
	_update_resources()
	_show_inventory()

func _on_unequip_gear(hero_id: String, slot: String) -> void:
	var previous: Dictionary = game_state.data.duplicate(true)
	var result := EquipmentRules.unequip(game_state.data, hero_id, slot)
	if result.has("error"):
		status_message = str(result["error"])
	elif not game_state.save_game():
		game_state.data = previous
		status_message = "Falha ao salvar a remoção. O estado anterior foi restaurado."
	else:
		status_message = "Equipamento retirado."
	_update_resources()
	_show_inventory()
