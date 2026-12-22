class_name Ui
extends RefCounted
## Short builders for the controls every screen is made of. Text is a translation key.

const START: Control.SizeFlags = Control.SIZE_SHRINK_BEGIN
const MIDDLE: Control.SizeFlags = Control.SIZE_SHRINK_CENTER
const END: Control.SizeFlags = Control.SIZE_SHRINK_END
const FILL: Control.SizeFlags = Control.SIZE_EXPAND_FILL


static func label(text: String, variation: StringName = &"", wrap: bool = false) -> Label:
	var result: Label = Label.new()
	result.theme_type_variation = variation
	result.text = text
	if wrap:
		result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return result


## A label whose text is already put together and must not be looked up again.
static func plain(text: String, variation: StringName = &"", wrap: bool = false) -> Label:
	var result: Label = label(text, variation, wrap)
	result.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	return result


static func button(text: String, action: Callable, variation: StringName = &"") -> Button:
	var result: Button = Button.new()
	result.text = text
	result.theme_type_variation = variation
	result.pressed.connect(action)
	return result


static func column(separation: int = 14) -> VBoxContainer:
	var result: VBoxContainer = VBoxContainer.new()
	result.add_theme_constant_override("separation", separation)
	return result


static func row(separation: int = 14) -> HBoxContainer:
	var result: HBoxContainer = HBoxContainer.new()
	result.add_theme_constant_override("separation", separation)
	return result


static func panel(variation: StringName, content: Control) -> PanelContainer:
	var result: PanelContainer = PanelContainer.new()
	result.theme_type_variation = variation
	result.add_child(content)
	return result


static func scroll(content: Control) -> ScrollContainer:
	var result: ScrollContainer = ScrollContainer.new()
	result.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	result.follow_focus = true
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	result.add_child(content)
	return result


static func clear(parent: Node) -> void:
	for child: Node in parent.get_children():
		parent.remove_child(child)
		child.queue_free()


## Lays a control on a screen at an edge, a corner or the middle. A container does the
## work, so text that wraps gets its real height.
static func place(
	screen: Control,
	control: Control,
	across: Control.SizeFlags,
	down: Control.SizeFlags,
	margin: int = 36
) -> MarginContainer:
	var frame: MarginContainer = MarginContainer.new()
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side: String in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
		frame.add_theme_constant_override(side, margin)
	control.size_flags_horizontal = across
	control.size_flags_vertical = down
	frame.add_child(control)
	screen.add_child(frame)
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return frame


## Name of a star for people: "Willow, gold".
static func star_name(kind: int) -> String:
	var family: String = _tr(StarFamilies.name_key(StarKind.family(kind)))
	var colour: String = _tr(StarColours.KEYS[StarKind.colour(kind)])
	if StarKind.second(kind) != StarKind.colour(kind):
		colour = "%s - %s" % [colour, _tr(StarColours.KEYS[StarKind.second(kind)])]
	if StarKind.third(kind) != StarKind.second(kind):
		colour = "%s - %s" % [colour, _tr(StarColours.KEYS[StarKind.third(kind)])]
	return "%s, %s" % [family, colour]


static func _tr(key: String) -> String:
	return TranslationServer.translate(key)
