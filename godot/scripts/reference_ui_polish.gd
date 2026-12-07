extends "res://scripts/reference_ui_app.gd"

# Normalize PanelContainer children into a vertical stack.
# The legacy screens add labels and controls directly to PanelContainer;
# Godot's PanelContainer lays those children over one another instead of
# arranging them. This compatibility layer preserves every control and
# places them in a predictable, responsive vertical layout.

func _add_label(parent: Control, text: String, font_size: int = 10, color: Color = Color.WHITE) -> Label:
	var label: Label = super._add_label(parent, text, font_size, color)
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
