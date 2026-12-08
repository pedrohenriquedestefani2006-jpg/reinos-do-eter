extends Control

const WolfArt = preload("res://scripts/pixel_wolf.gd")
const EnemyArt = preload("res://scripts/pixel_enemy.gd")
const EterTeamAutomation = preload("res://scripts/team_automation.gd")
const BossRules = preload("res://scripts/boss_rules.gd")
const BossArt = preload("res://scripts/pixel_boss.gd")
const PetArt = preload("res://scripts/pixel_pet.gd")

var game_state := EterGameState.new()
var battle: Dictionary = {}
var page := "home"
var content_host: VBoxContainer
var resource_label: Label
var status_message := "A Torre do Infinito está pronta para sua primeira expedição."

const COLORS := {
	"background": Color("#100d20"),
	"panel": Color("#211a38"),
	"panel_alt": Color("#2b2148"),
	"purple": Color("#7652a6"),
	"gold": Color("#e5bd70"),
	"text": Color("#f4edff"),
	"muted": Color("#b6a9cb"),
	"green": Color("#8bd39a"),
	"red": Color("#e77d83")
}

func _ready() -> void:
	game_state.load_game()
	_build_shell()
	_show_home()

func _build_shell() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.color = COLORS["background"]
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var shell := VBoxContainer.new()
	shell.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shell.add_theme_constant_override("separation", 6)
	shell.add_theme_constant_override("margin_left", 8)
	shell.add_theme_constant_override("margin_right", 8)
	shell.add_theme_constant_override("margin_top", 8)
	shell.add_theme_constant_override("margin_bottom", 8)
	add_child(shell)

	var header := PanelContainer.new()
	header.custom_minimum_size = Vector2(0, 42)
	header.add_theme_stylebox_override("panel", _panel_style(COLORS["panel"], COLORS["gold"]))
	shell.add_child(header)
	var header_row := HBoxContainer.new()
	header_row.add_theme_constant_override("separation", 10)
	header.add_child(header_row)

	var brand := Label.new()
	brand.text = "✦ REINOS DO ÉTER"
	brand.add_theme_font_size_override("font_size", 15)
	brand.add_theme_color_override("font_color", COLORS["gold"])
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_child(brand)

	resource_label = Label.new()
	resource_label.add_theme_font_size_override("font_size", 10)
	resource_label.add_theme_color_override("font_color", COLORS["text"])
	header_row.add_child(resource_label)
	_update_resources()

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 6)
	shell.add_child(body)

	var nav_panel := PanelContainer.new()
	nav_panel.custom_minimum_size = Vector2(112, 0)
	nav_panel.add_theme_stylebox_override("panel", _panel_style(COLORS["panel"], COLORS["purple"]))
	body.add_child(nav_panel)
	var nav := VBoxContainer.new()
	nav.add_theme_constant_override("separation", 5)
	nav_panel.add_child(nav)
	_add_nav_button(nav, "⌂  INÍCIO", "home")
	_add_nav_button(nav, "♜  TORRE", "tower")
	_add_nav_button(nav, "♙  HERÓIS", "heroes")
	_add_nav_button(nav, "✧  MASCOTES", "pets")
	_add_nav_button(nav, "◈  INVENTÁRIO", "inventory")
	_add_nav_button(nav, "⚙  CONFIG.", "settings")
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	nav.add_child(spacer)
	var version := Label.new()
	version.text = "NATIVO · 4.7.2"
	version.add_theme_font_size_override("font_size", 8)
	version.add_theme_color_override("font_color", COLORS["muted"])
	nav.add_child(version)

	var main_panel := PanelContainer.new()
	main_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_panel.add_theme_stylebox_override("panel", _panel_style(COLORS["panel"], COLORS["purple"]))
	body.add_child(main_panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	main_panel.add_child(margin)
	content_host = VBoxContainer.new()
	content_host.add_theme_constant_override("separation", 8)
	margin.add_child(content_host)

func _add_nav_button(parent: VBoxContainer, caption: String, destination: String) -> void:
	var button := _make_button(caption)
	button.custom_minimum_size = Vector2(0, 34)
	button.pressed.connect(func() -> void: _navigate(destination))
	parent.add_child(button)

func _navigate(destination: String) -> void:
	if not battle.is_empty():
		battle.clear()
	page = destination
	match page:
		"home": _show_home()
		"tower": _show_tower()
		"heroes": _show_heroes()
		"pets": _show_pets()
		"inventory", "settings": _show_placeholder(page)
		"bosses": _show_bosses()

func _show_home() -> void:
	_clear_content()
	_add_title("O DESTINO DOS REINOS", "Uma nova jornada começa além das brumas de Wisteria.")
	var hero_panel := _make_panel()
	content_host.add_child(hero_panel)
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 14)
	hero_panel.add_child(body)
	var art := WolfArt.new()
	art.custom_minimum_size = Vector2(108, 112)
	body.add_child(art)
	var copy := VBoxContainer.new()
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(copy)
	_add_label(copy, "SANTUÁRIO DE WISTERIA", 12, COLORS["gold"])
	_add_label(copy, "Reúna seus guardiões e suba pela Torre do Infinito.", 10, COLORS["text"])
	_add_label(copy, "Versão nativa em construção · Godot 4.7.2", 9, COLORS["muted"])
	var enter := _make_button("ABRIR CAMPANHA  ›", true)
	enter.name = "OpenCampaign"
	enter.pressed.connect(func() -> void: _navigate("campaign"))
	copy.add_child(enter)
	var tower_enter := _make_button("TORRE DO INFINITO  ›")
	tower_enter.name = "OpenTower"
	tower_enter.pressed.connect(func() -> void: _navigate("tower"))
	copy.add_child(tower_enter)
	_add_label(content_host, status_message, 10, COLORS["green"])
	_add_label(content_host, "A versão web continua preservada como referência de regras e conteúdo.", 9, COLORS["muted"])

func _show_bosses() -> void:
	_clear_content()
	_add_title("DESAFIOS DOS CHEFES", "Derrote os três guardiões em sequência. Cada chefe possui uma fase de fúria e um ataque especial.")
	var progress := _make_panel()
	content_host.add_child(progress)
	_add_label(progress, "CHEFES DERROTADOS  %d/3  ·  VITÓRIAS  %d" % [game_state.data.get("boss_clears", []).size(), int(game_state.data.get("boss_wins", 0))], 11, COLORS["gold"])
	for boss_variant in BossRules.BOSSES:
		var boss: Dictionary = boss_variant
		var unlocked := BossRules.is_unlocked(game_state.data, str(boss["id"]))
		var cleared: bool = game_state.data.get("boss_clears", []).has(str(boss["id"]))
		var card := _make_panel()
		card.name = "BossCard_" + str(boss["id"])
		content_host.add_child(card)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		card.add_child(row)
		var art := BossArt.new()
		art.name = "BossPixelArt_" + str(boss["id"])
		art.set_boss(str(boss["id"]))
		art.custom_minimum_size = Vector2(64, 64)
		row.add_child(art)
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(details)
		_add_label(details, str(boss["name"]) + ("  ·  CONCLUÍDO" if cleared else ""), 10, COLORS["gold"])
		_add_label(details, "PV %d  ·  ATQ %d  ·  %d cristais  ·  %d essência" % [boss["hp"], boss["atk"], boss["gems"], boss["essence"]], 8, COLORS["text"])
		var signature: Dictionary = boss["signature"]
		_add_label(details, "Especial: %s · %d de dano/turno por %d turnos" % [signature["label"], int(signature["damage"]), int(signature["turns"])], 8, COLORS["muted"])
		var challenge := _make_button("ENFRENTAR" if unlocked else "BLOQUEADO", unlocked and not cleared)
		challenge.name = "ChallengeBoss_" + str(boss["id"])
		challenge.disabled = not unlocked
		challenge.pressed.connect(_begin_boss.bind(str(boss["id"])))
		row.add_child(challenge)
	if not status_message.is_empty():
		_add_label(content_host, status_message, 8, COLORS["green"])

func _begin_boss(boss_id: String) -> void:
	battle = BossRules.new_encounter(game_state.data, boss_id)
	if battle.has("error"):
		status_message = str(battle["error"])
		_show_bosses()
		return
	status_message = "Desafio iniciado: %s." % str(battle["enemy"]["name"])
	_show_battle()

func _show_tower() -> void:
	_clear_content()
	_add_title("TORRE DO INFINITO", "O desafio continua. Cada onda aumenta a força dos inimigos.")
	var wave := int(game_state.data["wave"])
	var summary := _make_panel()
	content_host.add_child(summary)
	_add_label(summary, "MELHOR ONDA  ·  %d" % wave, 14, COLORS["gold"])
	var team_names := PackedStringArray()
	for hero_id in game_state.data["team"]:
		if hero_id != null:
			var hero_data: Dictionary = EterTowerRules.HEROES.get(str(hero_id), {})
			if not hero_data.is_empty():
				team_names.append(str(hero_data["name"]))
	_add_label(summary, "Equipe: %s" % (" · ".join(team_names) if not team_names.is_empty() else "Sem heróis equipados"), 9, COLORS["muted"])
	var active_pet: Dictionary = EterTowerRules.pet_data(game_state.data)
	_add_label(summary, "Poder: %d  |  Mascote: %s" % [EterTowerRules.team_power(game_state.data), active_pet["name"]], 9, COLORS["text"])
	var encounter := EterTowerRules.new_encounter(game_state.data)
	var enemy: Dictionary = encounter["enemy"]
	var enemy_panel := _make_panel()
	content_host.add_child(enemy_panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	enemy_panel.add_child(row)
	var art := EnemyArt.new()
	art.set_enemy(str(enemy["name"]))
	art.custom_minimum_size = Vector2(88, 88)
	row.add_child(art)
	var details := VBoxContainer.new()
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(details)
	_add_label(details, "PRÓXIMO INIMIGO", 9, COLORS["muted"])
	_add_label(details, str(enemy["name"]), 13, COLORS["text"])
	_add_label(details, "PV %d  ·  ATQ %d" % [enemy["hp"], enemy["atk"]], 10, COLORS["gold"])
	_add_label(details, "Recompensa de vitória: 30 cristais + ouro escalonado + 50 XP", 8, COLORS["muted"])
	var enter := _make_button("ENTRAR NA TORRE  ›", true)
	enter.pressed.connect(_begin_tower)
	content_host.add_child(enter)
	if not status_message.is_empty():
		_add_label(content_host, status_message, 9, COLORS["green"])

func _begin_tower() -> void:
	battle = EterTowerRules.new_encounter(game_state.data)
	status_message = "Onda %d iniciada." % (int(game_state.data["wave"]) + 1)
	_show_battle()

func _show_battle() -> void:
	_clear_content()
	if str(battle.get("kind", "")) == "boss":
		_add_title("CHEFE · %s" % str(battle.get("enemy", {}).get("name", "DESAFIO")), "Chefe em duas fases · ataques especiais aplicam efeitos persistentes.")
	else:
		_add_title("TORRE · ONDA %d" % (int(battle["wave"]) + 1), "Combate por turnos · cada ação provoca a resposta do inimigo.")
	var enemy: Dictionary = battle["enemy"]
	var enemy_panel := _make_panel()
	content_host.add_child(enemy_panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	enemy_panel.add_child(row)
	var art: Control
	if str(battle.get("kind", "")) == "boss":
		art = BossArt.new()
		art.name = "BossPixelArt"
		(art as EterPixelBoss).set_boss(str(battle.get("boss_id", "")))
	else:
		art = EnemyArt.new()
		(art as EterPixelEnemy).set_enemy(str(enemy["name"]))
	art.custom_minimum_size = Vector2(92, 92)
	row.add_child(art)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(info)
	_add_label(info, str(enemy["name"]), 13, COLORS["gold"])
	_add_label(info, "PV INIMIGO  %d / %d" % [enemy["hp"], enemy["max_hp"]], 10, COLORS["text"])
	var enemy_bar := ProgressBar.new()
	enemy_bar.max_value = float(enemy["max_hp"])
	enemy_bar.value = float(enemy["hp"])
	enemy_bar.show_percentage = false
	enemy_bar.custom_minimum_size.y = 12
	info.add_child(enemy_bar)
	_add_label(info, "INTEGRIDADE DA EQUIPE  %.1f%%  ·  TURNO %d" % [battle["team_hp"], battle["turn"]], 9, COLORS["green"])
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 5)
	content_host.add_child(buttons)
	var attack := _make_button("ATACAR", true)
	attack.disabled = bool(battle["done"])
	attack.pressed.connect(_on_attack)
	buttons.add_child(attack)
	var active_hero: Dictionary = EterTowerRules.hero_data(game_state.data)
	var hero_skill_name := str(active_hero["skill"])
	var hero_button_text := "%s (%d)" % [hero_skill_name, battle["skill_cooldown"]] if int(battle["skill_cooldown"]) > 0 else hero_skill_name
	var hero_button := _make_button(hero_button_text)
	hero_button.disabled = bool(battle["done"]) or int(battle["skill_cooldown"]) > 0
	hero_button.pressed.connect(_on_hero_skill)
	buttons.add_child(hero_button)
	var active_pet: Dictionary = EterTowerRules.pet_data(game_state.data)
	var pet_skill_name := str(active_pet["skillName"])
	var pet_button_text := "%s (%d)" % [pet_skill_name, battle["pet_skill_cooldown"]] if int(battle["pet_skill_cooldown"]) > 0 else pet_skill_name
	var pet_button := _make_button(pet_button_text)
	pet_button.disabled = bool(battle["done"]) or int(battle["pet_skill_cooldown"]) > 0
	pet_button.pressed.connect(_on_pet_skill)
	buttons.add_child(pet_button)
	var retreat := _make_button("RECUAR")
	retreat.pressed.connect(_on_retreat)
	buttons.add_child(retreat)
	var log_panel := _make_panel()
	content_host.add_child(log_panel)
	_add_label(log_panel, str(battle.get("last_message", "A batalha começou!")), 9, COLORS["text"])
	if bool(battle["done"]) and not bool(battle["won"]):
		_add_label(log_panel, "DERROTA · Nenhuma recompensa foi concedida.", 10, COLORS["red"])
		var leave := _make_button("VOLTAR À TORRE")
		leave.pressed.connect(_on_retreat)
		content_host.add_child(leave)

func _on_attack() -> void:
	var result := EterTowerRules.basic_attack(game_state.data, battle, randf(), randf(), randf())
	_resolve_action(result, "Ataque básico")

func _on_hero_skill() -> void:
	var result := EterTowerRules.hero_skill(game_state.data, battle, randf())
	_resolve_action(result, "Habilidade do herói")

func _on_pet_skill() -> void:
	var result := EterTowerRules.pet_skill(game_state.data, battle, randf())
	_resolve_action(result, "Habilidade do mascote")

func _resolve_action(result: Dictionary, action_name: String) -> void:
	if result.has("error"):
		status_message = str(result["error"])
		_show_battle()
		return
	var enemy: Dictionary = battle["enemy"]
	var message := "%s: %d de dano. Contra-ataque: %d." % [action_name, int(result.get("damage", 0)), int(result.get("incoming", 0))]
	if result.has("effect"):
		message = "%s · %s · contra-ataque: %d." % [action_name, result["effect"], int(result.get("incoming", 0))]
	battle["last_message"] = message
	if bool(result.get("won", false)):
		var is_boss := str(battle.get("kind", "")) == "boss"
		var reward := BossRules.claim_victory(game_state.data, battle) if is_boss else EterTowerRules.claim_victory(game_state.data, battle)
		if reward.has("error"):
			status_message = str(reward["error"])
		else:
			if game_state.save_game():
				status_message = "VITÓRIA! +%d cristais · +%d ouro · +%d XP. Progresso salvo." % [reward["gems"], reward["gold"], reward["xp"]]
			else:
				status_message = "VITÓRIA! Recompensas na sessão atual, mas o save falhou. Não feche o jogo antes de tentar novamente."
		battle.clear()
		_update_resources()
		if is_boss:
			_show_bosses()
		else:
			_show_tower()
	elif bool(result.get("lost", false)):
		status_message = "Sua equipe foi derrotada. Fortaleça os guardiões e tente novamente."
		_show_battle()
	else:
		_show_battle()

func _on_retreat() -> void:
	var from_boss := str(battle.get("kind", "")) == "boss"
	EterTowerRules.retreat(battle)
	battle.clear()
	status_message = "Você recuou. O progresso e os recursos não foram alterados."
	if from_boss:
		_show_bosses()
	else:
		_show_tower()

func _show_heroes() -> void:
	_clear_content()
	_add_title("HERÓIS", "Gerencie sua equipe, evolua seus guardiões e confira suas habilidades.")
	var summary := _make_panel()
	content_host.add_child(summary)
	var equipped := 0
	for hero_id in game_state.data["team"]:
		if hero_id != null:
			equipped += 1
	_add_label(summary, "EQUIPE %d/4  ·  PODER %d  ·  CATÁLOGO %d HERÓIS" % [equipped, EterTowerRules.team_power(game_state.data), EterTowerRules.HEROES.size()], 10, COLORS["gold"])
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(0, 190)
	content_host.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 5)
	scroll.add_child(list)
	for owned in game_state.data["owned"]:
		var hero_id := str(owned["id"])
		var hero: Dictionary = EterTowerRules.HEROES[hero_id]
		var card := _make_panel()
		list.add_child(card)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		card.add_child(row)
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(details)
		_add_label(details, "%s  ·  %s" % [hero["name"], hero["rarity"]], 10, COLORS["gold"])
		_add_label(details, "Nível %d  ·  ⭐ %d  ·  Ascensão %d  ·  Poder %d" % [owned["level"], owned["stars"], owned["ascension"], EterTowerRules.hero_power(game_state.data, hero_id)], 8, COLORS["text"])
		_add_label(details, "%s  |  Passiva: %s" % [hero["skillDescription"], hero["passiveName"]], 8, COLORS["muted"])
		var actions := VBoxContainer.new()
		actions.custom_minimum_size.x = 92
		row.add_child(actions)
		var is_equipped: bool = game_state.data["team"].has(hero_id)
		var toggle := _make_button("REMOVER" if is_equipped else "EQUIPAR")
		toggle.pressed.connect(_on_toggle_hero.bind(hero_id))
		actions.add_child(toggle)
		var cost := int(owned["level"]) * 100
		var upgrade := _make_button("NÍVEL +1 · %d" % cost)
		upgrade.disabled = int(game_state.data["gold"]) < cost
		upgrade.pressed.connect(_on_upgrade_hero.bind(hero_id))
		actions.add_child(upgrade)
	_add_label(content_host, "A invocação e o desbloqueio de novos heróis ainda serão migrados; os 100 registros já estão no catálogo nativo.", 8, COLORS["muted"])

func _show_pets() -> void:
	_clear_content()
	_add_title("MASCOTES", "Desbloqueie companheiros, equipe passivas e fortaleça habilidades.")
	var active: Dictionary = EterTowerRules.pet_data(game_state.data)
	_add_label(content_host, "ATIVO: %s  ·  Multiplicador de crescimento %.2fx" % [active["name"], EterTowerRules.pet_growth_multiplier(game_state.data)], 9, COLORS["gold"])
	var recommend_pet := _make_button("RECOMENDAR MELHOR MASCOTE")
	recommend_pet.name = "RecommendBestPet"
	recommend_pet.pressed.connect(_on_recommend_pet_preview)
	content_host.add_child(recommend_pet)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(0, 190)
	content_host.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 5)
	scroll.add_child(list)
	var costs := {"Comum": 150, "Incomum": 300, "Raro": 600, "Épico": 1200, "Lendário": 2500, "Mítico": 5000, "Secreto": 10000}
	for pet_id in EterTowerRules.PETS.keys():
		var pet: Dictionary = EterTowerRules.PETS[pet_id]
		var owned: bool = game_state.data["pets"].has(pet_id)
		var progress: Dictionary = game_state.data["pet_progress"].get(pet_id, {"level": 1, "stars": 0})
		var card := _make_panel()
		card.name = "PetCard_" + str(pet_id)
		list.add_child(card)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		card.add_child(row)
		var pet_art := PetArt.new()
		pet_art.name = "PetPixelArt_" + str(pet_id)
		pet_art.set_pet(str(pet_id))
		pet_art.custom_minimum_size = Vector2(56, 56)
		row.add_child(pet_art)
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(details)
		_add_label(details, "%s  ·  %s" % [pet["name"], pet["rarity"]], 10, COLORS["gold"])
		if owned:
			_add_label(details, "Nível %d  ·  ⭐ %d  ·  Bônus: +%d%% dano / -%d%% recebido" % [progress["level"], progress["stars"], roundi(float(pet["damageBonus"]) * 100.0), roundi(float(pet["damageReduction"]) * 100.0)], 8, COLORS["text"])
		else:
			_add_label(details, "Desbloqueio: %d ouro" % costs[pet["rarity"]], 8, COLORS["muted"])
		_add_label(details, "%s — %s" % [pet["skillName"], pet["skillDescription"]], 8, COLORS["muted"])
		var actions := VBoxContainer.new()
		actions.custom_minimum_size.x = 92
		row.add_child(actions)
		if not owned:
			var unlock := _make_button("DESBLOQUEAR")
			unlock.disabled = int(game_state.data["gold"]) < int(costs[pet["rarity"]])
			unlock.pressed.connect(_on_unlock_pet.bind(str(pet_id)))
			actions.add_child(unlock)
		else:
			var equipped := str(game_state.data["active_pet"]) == str(pet_id)
			var equip := _make_button("ATIVO" if equipped else "EQUIPAR")
			equip.disabled = equipped
			equip.pressed.connect(_on_equip_pet.bind(str(pet_id)))
			actions.add_child(equip)
			var level := int(progress["level"])
			if level < 20:
				var upgrade_cost := level * 100
				var upgrade := _make_button("NÍVEL +1 · %d" % upgrade_cost)
				upgrade.disabled = int(game_state.data["gold"]) < upgrade_cost
				upgrade.pressed.connect(_on_upgrade_pet.bind(str(pet_id)))
				actions.add_child(upgrade)
			elif int(progress["stars"]) < 5:
				var evolution_cost := 500 * (int(progress["stars"]) + 1)
				var essence_cost := 5 * (int(progress["stars"]) + 1)
				var evolve := _make_button("EVOLUIR")
				evolve.disabled = int(game_state.data["gold"]) < evolution_cost or int(game_state.data["pet_essence"]) < essence_cost
				evolve.pressed.connect(_on_evolve_pet.bind(str(pet_id)))
				actions.add_child(evolve)

func _save_after_management(message: String) -> void:
	if game_state.save_game():
		status_message = message
	else:
		status_message = message + " · AVISO: não foi possível salvar."
	_update_resources()

func _on_toggle_hero(hero_id: String) -> void:
	var result := EterTowerRules.toggle_team_hero(game_state.data, hero_id)
	if result.has("error"):
		status_message = str(result["error"])
	else:
		_save_after_management("Equipe atualizada.")
	_show_heroes()

func _on_upgrade_hero(hero_id: String) -> void:
	var result := EterTowerRules.upgrade_hero(game_state.data, hero_id)
	if result.has("error"):
		status_message = str(result["error"])
	else:
		_save_after_management("Herói evoluiu para o nível %d." % result["level"])
	_show_heroes()


func _on_recommend_pet_preview() -> void:
	var preview := EterTeamAutomation.recommend_pet(game_state.data)
	if preview.has("error"):
		status_message = str(preview["error"])
		_show_pets()
		return
	var pet: Dictionary = preview["pet"]
	var current: Dictionary = EterTowerRules.PETS.get(str(preview["current_pet_id"]), {})
	var current_name := str(current.get("name", "Nenhum"))
	var dialog := ConfirmationDialog.new()
	dialog.name = "ConfirmRecommendedPet"
	dialog.title = "MELHOR MASCOTE"
	dialog.dialog_text = "Mascote atual: %s\nRecomendado: %s · %s\nBônus passivos: +%d%% dano / -%d%% dano recebido\nHabilidade: %s\n\nDeseja equipar? Nenhum recurso será gasto." % [current_name, pet["name"], pet["rarity"], roundi(float(pet["damageBonus"]) * EterTowerRules.pet_growth_multiplier(game_state.data, str(preview["pet_id"])) * 100.0), roundi(float(pet["damageReduction"]) * EterTowerRules.pet_growth_multiplier(game_state.data, str(preview["pet_id"])) * 100.0), pet["skillName"]]
	dialog.confirmed.connect(_apply_recommended_pet.bind(str(preview["pet_id"])))
	add_child(dialog)
	dialog.popup_centered()

func _apply_recommended_pet(pet_id: String) -> void:
	var previous: Dictionary = game_state.data.duplicate(true)
	var result := EterTowerRules.equip_pet(game_state.data, pet_id)
	if result.has("error"):
		status_message = str(result["error"])
	elif not game_state.save_game():
		game_state.data = previous
		status_message = "Falha ao salvar o mascote recomendado. O mascote anterior foi restaurado."
	else:
		status_message = "Melhor mascote equipado. Nenhum recurso foi gasto."
	_update_resources()
	_show_pets()

func _on_unlock_pet(pet_id: String) -> void:
	var result := EterTowerRules.unlock_pet(game_state.data, pet_id)
	if result.has("error"):
		status_message = str(result["error"])
	else:
		_save_after_management("Mascote desbloqueado por %d ouro." % result["cost"])
	_show_pets()

func _on_equip_pet(pet_id: String) -> void:
	var result := EterTowerRules.equip_pet(game_state.data, pet_id)
	if result.has("error"):
		status_message = str(result["error"])
	else:
		_save_after_management("Mascote equipado.")
	_show_pets()

func _on_upgrade_pet(pet_id: String) -> void:
	var result := EterTowerRules.upgrade_pet(game_state.data, pet_id)
	if result.has("error"):
		status_message = str(result["error"])
	else:
		_save_after_management("Mascote evoluiu para o nível %d." % result["level"])
	_show_pets()

func _on_evolve_pet(pet_id: String) -> void:
	var result := EterTowerRules.evolve_pet(game_state.data, pet_id)
	if result.has("error"):
		status_message = str(result["error"])
	else:
		_save_after_management("Mascote evoluiu para %d estrelas." % result["stars"])
	_show_pets()

func _show_placeholder(section: String) -> void:
	_clear_content()
	var titles := {"inventory": "INVENTÁRIO", "settings": "CONFIGURAÇÕES"}
	_add_title(titles[section], "Esta seção será migrada em uma etapa própria, após a validação da Torre.")
	var panel := _make_panel()
	content_host.add_child(panel)
	_add_label(panel, "A implementação web permanece como referência. Nenhum sistema existente foi removido.", 10, COLORS["muted"])
	var back := _make_button("VOLTAR AO INÍCIO", true)
	back.pressed.connect(_show_home)
	content_host.add_child(back)

func _update_resources() -> void:
	if is_instance_valid(resource_label):
		resource_label.text = "💎 %d   🪙 %d   🎟 %d   ✧ %d/%d" % [game_state.data["gems"], game_state.data["gold"], game_state.data["tickets"], game_state.data["essence"], game_state.data["pet_essence"]]

func _clear_content() -> void:
	for child in content_host.get_children():
		child.queue_free()

func _add_title(title: String, subtitle: String) -> void:
	_add_label(content_host, title, 18, COLORS["gold"])
	_add_label(content_host, subtitle, 9, COLORS["muted"])

func _add_label(parent: Control, text: String, font_size: int = 10, color: Color = Color.WHITE) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(label)
	return label

func _make_panel() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel_style(COLORS["panel_alt"], COLORS["purple"]))
	return panel

func _make_button(text: String, primary: bool = false) -> Button:
	var button := Button.new()
	button.text = text
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size = Vector2(0, 28)
	button.focus_mode = Control.FOCUS_NONE
	var base := COLORS["purple"] if primary else COLORS["panel"]
	button.add_theme_stylebox_override("normal", _panel_style(base, COLORS["gold"] if primary else COLORS["purple"]))
	button.add_theme_stylebox_override("hover", _panel_style(COLORS["panel_alt"], COLORS["gold"]))
	button.add_theme_stylebox_override("pressed", _panel_style(Color("#3c2b5d"), COLORS["gold"]))
	button.add_theme_stylebox_override("disabled", _panel_style(Color("#332d40"), Color("#5e536e")))
	button.add_theme_color_override("font_color", COLORS["text"])
	button.add_theme_color_override("font_disabled_color", COLORS["muted"])
	button.add_theme_font_size_override("font_size", 9)
	return button

func _panel_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(3)
	style.content_margin_left = 7
	style.content_margin_right = 7
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	return style
