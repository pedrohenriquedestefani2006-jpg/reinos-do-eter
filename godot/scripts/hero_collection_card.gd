extends Button

const GuardianArt = preload("res://scripts/pixel_guardian.gd")

func setup(hero_id: String, hero: Dictionary, is_owned: bool, rarity: String, rarity_color: Color) -> void:
	focus_mode = Control.FOCUS_NONE
	clip_contents = true
	var base := Color("#382754") if is_owned else Color("#1d192c")
	_add_style("normal", base, rarity_color.darkened(0.08))
	_add_style("hover", Color("#554071"), Color("#fff0a0"))
	_add_style("pressed", Color("#241a42"), Color("#fff0a0"))
	_add_style("disabled", Color("#211b2e"), Color("#51465f"))

	var stack := VBoxContainer.new()
	stack.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_theme_constant_override("separation", 0)
	add_child(stack)

	var portrait_frame := CenterContainer.new()
	portrait_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	portrait_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_child(portrait_frame)
	var portrait := GuardianArt.new()
	portrait.name = "HeroPixelPortrait"
	portrait.custom_minimum_size = Vector2(40, 48)
	portrait.set_guardian(hero_id, str(hero.get("role", "Ataque")))
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait_frame.add_child(portrait)

	var name_label := Label.new()
	name_label.text = str(hero.get("name", hero_id))
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.clip_text = true
	name_label.add_theme_font_size_override("font_size", 7)
	name_label.add_theme_color_override("font_color", Color("#fff4d5") if is_owned else Color("#a79ab9"))
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_child(name_label)

	var rarity_label := Label.new()
	rarity_label.text = rarity.to_upper() if is_owned else "??? · " + rarity.to_upper()
	rarity_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rarity_label.add_theme_font_size_override("font_size", 6)
	rarity_label.add_theme_color_override("font_color", rarity_color)
	rarity_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_child(rarity_label)

func _add_style(state: String, fill: Color, edge: Color) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(2)
	style.set_corner_radius_all(0)
	style.content_margin_left = 2
	style.content_margin_right = 2
	style.content_margin_top = 2
	style.content_margin_bottom = 2
	style.shadow_color = Color(0.04, 0.02, 0.08, 0.75)
	style.shadow_size = 2
	style.shadow_offset = Vector2(1, 1)
	add_theme_stylebox_override(state, style)
