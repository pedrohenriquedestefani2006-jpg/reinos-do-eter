extends "res://scripts/reference_ui_app.gd"

# Normalize PanelContainer children into a vertical stack.
# The legacy screens add labels and controls directly to PanelContainer;
# Godot's PanelContainer lays those children over one another instead of
# arranging them. This compatibility layer preserves every control and
# places them in a predictable, responsive vertical layout.

func _add_label(parent: Control, text: String, font_size: int = 10, color: Color = Color.WHITE) -> Label:
	var readable_size := maxi(font_size + 1, 9)
	var label: Label = super._add_label(parent, text, readable_size, color)
	label.add_theme_color_override("font_shadow_color", Color(0.04, 0.02, 0.08, 0.75))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	if parent is PanelContainer:
		call_deferred("_normalize_panels")
	return label

func _normalize_panels() -> void:
	_normalize_panels_recursive(self)

func _normalize_panels_recursive(node: Node) -> void:
	for child in node.get_children():
		_normalize_panels_recursive(child)
	if not node is PanelContainer or node.get_child_count() <= 1:
		return
	var existing_children: Array[Node] = []
	for child in node.get_children():
		existing_children.append(child)
	var stack := VBoxContainer.new()
	stack.name = "PanelContentStack"
	stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stack.add_theme_constant_override("separation", 3)
	node.add_child(stack)
	for child in existing_children:
		node.remove_child(child)
		stack.add_child(child)


# Visual quality pass 01: improve legibility and touch targets without
# duplicating functions in the shared base script or changing game rules.
func _build_shell() -> void:
	super._build_shell()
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
