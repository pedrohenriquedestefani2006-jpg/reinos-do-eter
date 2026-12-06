extends Control

const WolfArt = preload("res://scripts/pixel_wolf.gd")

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
		"heroes", "pets", "inventory", "settings": _show_placeholder(page)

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
	var enter := _make_button("ABRIR TORRE DO INFINITO  ›", true)
	enter.pressed.connect(_show_tower)
	copy.add_child(enter)
	_add_label(content_host, status_message, 10, COLORS["green"])
	_add_label(content_host, "A versão web continua preservada como referência de regras e conteúdo.", 9, COLORS["muted"])

func _show_tower() -> void:
	_clear_content()
	_add_title("TORRE DO INFINITO", "O desafio continua. Cada onda aumenta a força dos inimigos.")
	var wave := int(game_state.data["wave"])
	var summary := _make_panel()
	content_host.add_child(summary)
	_add_label(summary, "MELHOR ONDA  ·  %d" % wave, 14, COLORS["gold"])
	_add_label(summary, "Equipe: Golem de Pedra · Cavaleiro Carmesim · Monge de Jade", 9, COLORS["muted"])
	_add_label(summary, "Poder de referência: %d  |  Mascote: Fagulha Etérea" % EterTowerRules.team_power(game_state.data), 9, COLORS["text"])
	var encounter := EterTowerRules.new_encounter(game_state.data)
	var enemy: Dictionary = encounter["enemy"]
	var enemy_panel := _make_panel()
	content_host.add_child(enemy_panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	enemy_panel.add_child(row)
	var art := WolfArt.new()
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
	_add_title("TORRE · ONDA %d" % (int(battle["wave"]) + 1), "Combate por turnos · cada ação provoca a resposta do inimigo.")
	var enemy: Dictionary = battle["enemy"]
	var enemy_panel := _make_panel()
	content_host.add_child(enemy_panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	enemy_panel.add_child(row)
	var art := WolfArt.new()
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
	var hero := _make_button("PUNHO SÍSMICO (%d)" % battle["skill_cooldown"] if int(battle["skill_cooldown"]) > 0 else "HABILIDADE DO HERÓI")
	hero.disabled = bool(battle["done"]) or int(battle["skill_cooldown"]) > 0
	hero.pressed.connect(_on_hero_skill)
	buttons.add_child(hero)
	var pet := _make_button("CHAMA ETÉREA (%d)" % battle["pet_skill_cooldown"] if int(battle["pet_skill_cooldown"]) > 0 else "HABILIDADE DO MASCOTE")
	pet.disabled = bool(battle["done"]) or int(battle["pet_skill_cooldown"]) > 0
	pet.pressed.connect(_on_pet_skill)
	buttons.add_child(pet)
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
		var reward := EterTowerRules.claim_victory(game_state.data, battle)
		if reward.has("error"):
			status_message = str(reward["error"])
		else:
			if game_state.save_game():
				status_message = "VITÓRIA! +%d cristais · +%d ouro · +%d XP. Progresso salvo." % [reward["gems"], reward["gold"], reward["xp"]]
			else:
				status_message = "VITÓRIA! Recompensas na sessão atual, mas o save falhou. Não feche o jogo antes de tentar novamente."
		battle.clear()
		_update_resources()
		_show_tower()
	elif bool(result.get("lost", false)):
		status_message = "Sua equipe foi derrotada. Fortaleça os guardiões e tente novamente."
		_show_battle()
	else:
		_show_battle()

func _on_retreat() -> void:
	EterTowerRules.retreat(battle)
	battle.clear()
	status_message = "Você recuou. O progresso e os recursos não foram alterados."
	_show_tower()

func _show_placeholder(section: String) -> void:
	_clear_content()
	var titles := {"heroes": "HERÓIS", "pets": "MASCOTES", "inventory": "INVENTÁRIO", "settings": "CONFIGURAÇÕES"}
	_add_title(titles[section], "Esta seção será migrada em uma etapa própria, após a validação da Torre.")
	var panel := _make_panel()
	content_host.add_child(panel)
	_add_label(panel, "A implementação web permanece como referência. Nenhum sistema existente foi removido.", 10, COLORS["muted"])
	var back := _make_button("VOLTAR AO INÍCIO", true)
	back.pressed.connect(_show_home)
	content_host.add_child(back)

func _update_resources() -> void:
	if is_instance_valid(resource_label):
		resource_label.text = "💎 %d   🪙 %d   🎟 %d" % [game_state.data["gems"], game_state.data["gold"], game_state.data["tickets"]]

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
