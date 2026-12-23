class_name ThemeBuilder
extends RefCounted
## Builds the UI theme in code. tools/build_theme.gd saves the result to main_theme.tres,
## which the project uses as its default theme. Edit here, rebuild, commit both.

const SAVED_PATH: String = "res://src/ui/theme/main_theme.tres"
const TITLE_FONT: String = "res://assets/fonts/Fraunces-Variable.ttf"
const BODY_FONT: String = "res://assets/fonts/AlegreyaSans-Regular.ttf"
const MEDIUM_FONT: String = "res://assets/fonts/AlegreyaSans-Medium.ttf"
const BOLD_FONT: String = "res://assets/fonts/AlegreyaSans-Bold.ttf"
const HAND_FONT: String = "res://assets/fonts/Caveat-Variable.ttf"
const EASY_FONT: String = "res://assets/fonts/AtkinsonNext-Variable.ttf"
## The faces for a script that ours do not have, by the job they do. tools/build_fonts.py cuts
## them down to what the texts of the game use.
const FAR_SANS: String = "res://assets/fonts/Sans-%s.ttf"
const FAR_SERIF: String = "res://assets/fonts/Serif-%s.ttf"
const FAR_HAND: String = "res://assets/fonts/Hand-%s.ttf"
const FAR_SCRIPTS: PackedStringArray = ["zh_CN", "ja"]
const META_PATH: StringName = &"own_font"
const META_WEIGHT: StringName = &"own_weight"
const FONT_SIZE: int = 32
const FONT_SIZE_SMALL: int = 28
const FONT_SIZE_HEADER: int = 58
const FONT_SIZE_TITLE: int = 168
const FAR_WEIGHTS: Dictionary[String, int] = {
	TITLE_FONT: 600,
	BOLD_FONT: 700,
	MEDIUM_FONT: 500,
}
## A label with the name of a language in its own script.
const NAMES: StringName = &"LanguageLabel"
const RADIUS: int = 10


static func build() -> Theme:
	var theme: Theme = Theme.new()
	var body: Font = _font(BODY_FONT, 0)
	var medium: Font = _font(MEDIUM_FONT, 0)
	var bold: Font = _font(BOLD_FONT, 0)
	var title: Font = _font(TITLE_FONT, 560)
	var hand: Font = _font(HAND_FONT, 560)
	theme.default_font = body
	theme.default_font_size = FONT_SIZE
	_labels(theme, medium, title, hand)
	_buttons(theme, medium, bold)
	_panels(theme)
	_paper(theme, body, medium, title, hand)
	_sliders(theme)
	_switches(theme)
	_scrolling(theme)
	return theme


## Gives every font of the theme the face for a language, and the easy to read one if somebody
## wants it. A far script comes first in its own language, so that its marks have their full width.
## In all others only the names of the languages get it: a font makes every line as high as its
## highest fallback.
static func use_fonts(theme: Theme, easy: bool, locale: String) -> void:
	var far: Array[Font] = [load(FAR_SANS % FAR_SCRIPTS[0]), load(FAR_SANS % FAR_SCRIPTS[1])]
	var names: Font = names_font(theme)
	for font: FontVariation in fonts_of(theme):
		var own: String = font.get_meta(META_PATH, BODY_FONT)
		var near: Font = load(EASY_FONT if easy else own)
		var weight: int = font.get_meta(META_WEIGHT, 0)
		if easy:
			weight = 650 if own in [TITLE_FONT, BOLD_FONT, HAND_FONT] else 450
		if FAR_SCRIPTS.has(locale):
			font.base_font = _far_face(own, easy, locale)
			font.fallbacks = [near]
			weight = FAR_WEIGHTS.get(own, 400)
		else:
			font.base_font = near
			font.fallbacks = []
		if font == names:
			font.fallbacks = font.fallbacks + far
		font.variation_opentype = {_weight_tag(): weight} if weight > 0 else {}


static func _far_face(own: String, easy: bool, locale: String) -> Font:
	var face: String = FAR_SANS
	if own == TITLE_FONT and not easy:
		face = FAR_SERIF
	elif own == HAND_FONT and not easy:
		face = FAR_HAND
	return load(face % locale)


## The one that can write the name of every language.
static func names_font(theme: Theme) -> Font:
	return theme.get_font("font", NAMES)


static func fonts_of(theme: Theme) -> Array[FontVariation]:
	var result: Array[FontVariation] = []
	if theme.default_font is FontVariation:
		result.append(theme.default_font)
	for type: String in theme.get_font_type_list():
		for name: String in theme.get_font_list(type):
			var font: Font = theme.get_font(name, type)
			if font is FontVariation and not result.has(font):
				result.append(font)
	return result


static func _font(path: String, weight: int) -> FontVariation:
	var font: FontVariation = FontVariation.new()
	font.base_font = load(path)
	font.set_meta(META_PATH, path)
	font.set_meta(META_WEIGHT, weight)
	if weight > 0:
		font.variation_opentype = {_weight_tag(): weight}
	return font


static func _weight_tag() -> int:
	return TextServerManager.get_primary_interface().name_to_tag("wght")


static func _labels(theme: Theme, medium: Font, title: Font, hand: Font) -> void:
	theme.set_color("font_color", "Label", Palette.TEXT)
	_label(theme, "TitleLabel", title, FONT_SIZE_TITLE, Palette.TEXT)
	_label(theme, "HeaderLabel", title, FONT_SIZE_HEADER, Palette.TEXT)
	_label(theme, NAMES, _font(BODY_FONT, 0), FONT_SIZE, Palette.TEXT)
	_label(theme, "SectionLabel", medium, FONT_SIZE_SMALL, Palette.ACCENT)
	_label(theme, "DimLabel", theme.default_font, FONT_SIZE_SMALL, Palette.TEXT_DIM)
	_label(theme, "AccentLabel", medium, 34, Palette.ACCENT)
	_label(theme, "KeycapLabel", medium, 24, Palette.TEXT)
	_label(theme, "HandLabel", hand, 42, Palette.TEXT)
	_label(theme, "CountLabel", title, 36, Palette.TEXT)
	for type: String in ["HandLabel", "CountLabel", "DimLabel"]:
		theme.set_color("font_shadow_color", type, Color(0.0, 0.0, 0.0, 0.55))
		theme.set_constant("shadow_offset_y", type, 2)


static func _label(theme: Theme, type: String, font: Font, size: int, color: Color) -> void:
	theme.set_type_variation(type, "Label")
	theme.set_font("font", type, font)
	theme.set_font_size("font_size", type, size)
	theme.set_color("font_color", type, color)


static func _buttons(theme: Theme, font: Font, bold: Font) -> void:
	theme.set_font("font", "Button", font)
	theme.set_font_size("font_size", "Button", FONT_SIZE)
	_button_colours(theme, "Button", Palette.TEXT, Color.WHITE)
	theme.set_color("font_disabled_color", "Button", Palette.TEXT_DIM.darkened(0.35))
	_button_boxes(
		theme,
		"Button",
		_box(Color(Palette.SURFACE_RAISED, 0.92), Palette.OUTLINE, 2),
		_box(Palette.SURFACE_HOVER, Palette.OUTLINE_BRIGHT, 2),
		_box(Palette.ACCENT, Palette.ACCENT_BRIGHT, 2)
	)
	theme.set_stylebox("disabled", "Button", _box(Color(Palette.SURFACE, 0.8), Palette.SURFACE, 2))
	theme.set_stylebox("focus", "Button", _focus_ring(Palette.FOCUS))

	theme.set_type_variation("PrimaryButton", "Button")
	theme.set_font("font", "PrimaryButton", bold)
	_button_colours(theme, "PrimaryButton", Palette.ACCENT_TEXT, Palette.ACCENT_TEXT)
	_button_boxes(
		theme,
		"PrimaryButton",
		_box(Palette.ACCENT, Palette.ACCENT_BRIGHT, 2),
		_box(Palette.ACCENT_BRIGHT, Color.WHITE, 2),
		_box(Palette.ACCENT.darkened(0.15), Palette.ACCENT, 2)
	)
	theme.set_stylebox("focus", "PrimaryButton", _focus_ring(Palette.FOCUS))

	theme.set_type_variation("SmallButton", "Button")
	theme.set_font_size("font_size", "SmallButton", FONT_SIZE_SMALL)
	for state: String in ["normal", "hover", "pressed", "disabled"]:
		var small: StyleBoxFlat = theme.get_stylebox(state, "Button").duplicate()
		_margins(small, 20.0, 8.0)
		theme.set_stylebox(state, "SmallButton", small)
	theme.set_stylebox("focus", "SmallButton", _focus_ring(Palette.FOCUS))

	_trail(theme, bold)

	theme.set_type_variation("PlainButton", "Button")
	theme.set_font_size("font_size", "PlainButton", 46)
	theme.set_font("font", "PlainButton", theme.get_font("font", "HeaderLabel"))
	_button_colours(theme, "PlainButton", Palette.TEXT, Palette.ACCENT_BRIGHT)
	var clear: StyleBoxFlat = _box(Color.TRANSPARENT, Color.TRANSPARENT, 0)
	_margins(clear, 26.0, 6.0)
	var lit: StyleBoxFlat = clear.duplicate()
	lit.bg_color = Color(Palette.ACCENT, 0.14)
	lit.border_color = Palette.ACCENT
	lit.border_width_left = 5
	lit.set_corner_radius_all(3)
	_button_boxes(theme, "PlainButton", clear, lit, lit)
	theme.set_stylebox("focus", "PlainButton", lit)


## The names of the steps on the bench: the present one is a tab, the others are words.
static func _trail(theme: Theme, bold: Font) -> void:
	var clear: StyleBoxFlat = _box(Color.TRANSPARENT, Color.TRANSPARENT, 0)
	_margins(clear, 13.0, 3.0)
	var hover: StyleBoxFlat = clear.duplicate()
	hover.bg_color = Color(Palette.TEXT, 0.12)
	var now: StyleBoxFlat = clear.duplicate()
	now.bg_color = Color(Palette.ACCENT, 0.2)
	now.border_color = Palette.ACCENT
	now.border_width_bottom = 3
	for type: String in ["TrailButton", "TrailNowButton"]:
		theme.set_type_variation(type, "Button")
		theme.set_font_size("font_size", type, 26)
		var rest: StyleBoxFlat = now if type == "TrailNowButton" else clear
		_button_colours(theme, type, Palette.TEXT, Color.WHITE)
		_button_boxes(theme, type, rest, now if rest == now else hover, now)
		theme.set_stylebox("disabled", type, rest)
		theme.set_color("font_disabled_color", type, Color(Palette.TEXT_DIM, 0.5))
	theme.set_font("font", "TrailNowButton", bold)
	for state: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		theme.set_color(state, "TrailNowButton", Palette.ACCENT_BRIGHT)


static func _button_colours(theme: Theme, type: String, rest: Color, hot: Color) -> void:
	theme.set_color("font_color", type, rest)
	theme.set_color("font_hover_color", type, hot)
	theme.set_color("font_focus_color", type, hot)
	var down: Color = hot if type == "PlainButton" else Palette.ACCENT_TEXT
	theme.set_color("font_pressed_color", type, down)
	theme.set_color("font_hover_pressed_color", type, down)


static func _button_boxes(
	theme: Theme, type: String, normal: StyleBox, hover: StyleBox, pressed: StyleBox
) -> void:
	theme.set_stylebox("normal", type, normal)
	theme.set_stylebox("hover", type, hover)
	theme.set_stylebox("pressed", type, pressed)


static func _panels(theme: Theme) -> void:
	var panel: StyleBoxFlat = _box(Color(Palette.SURFACE, 0.96), Palette.OUTLINE, 2)
	panel.set_corner_radius_all(14)
	panel.set_content_margin_all(44.0)
	panel.shadow_color = Color(0.0, 0.0, 0.0, 0.5)
	panel.shadow_size = 36
	panel.shadow_offset = Vector2(0.0, 12.0)
	theme.set_stylebox("panel", "PanelContainer", panel)

	var row: StyleBoxFlat = _box(Color(Palette.SURFACE_RAISED, 0.5), Color.TRANSPARENT, 0)
	_margins(row, 24.0, 8.0)
	_variation(theme, "RowPanel", row)

	var hud: StyleBoxFlat = _box(Color(Palette.NIGHT_DEEP, 0.72), Color(Palette.OUTLINE, 0.6), 1)
	_margins(hud, 24.0, 12.0)
	_variation(theme, "HudPanel", hud)

	var keycap: StyleBoxFlat = _box(Palette.SURFACE_RAISED, Palette.OUTLINE_BRIGHT, 2)
	keycap.set_corner_radius_all(8)
	keycap.border_width_bottom = 5
	_margins(keycap, 12.0, 2.0)
	_variation(theme, "KeycapPanel", keycap)

	var toast: StyleBoxFlat = _box(Palette.SURFACE_RAISED, Palette.ACCENT, 2)
	_margins(toast, 36.0, 16.0)
	toast.shadow_color = Color(0.0, 0.0, 0.0, 0.4)
	toast.shadow_size = 20
	_variation(theme, "ToastPanel", toast)

	var badge: StyleBoxFlat = _box(Color(Palette.ACCENT, 0.16), Palette.ACCENT, 2)
	_margins(badge, 16.0, 2.0)
	_variation(theme, "BadgePanel", badge)

	var line: StyleBoxLine = StyleBoxLine.new()
	line.color = Palette.OUTLINE
	line.thickness = 2
	theme.set_stylebox("separator", "HSeparator", line)
	theme.set_constant("separation", "HSeparator", 24)
	theme.set_constant("separation", "VBoxContainer", 14)
	theme.set_constant("separation", "HBoxContainer", 16)


## Things written on paper: the notebook, speech, order slips, price tags.
static func _paper(theme: Theme, body: Font, medium: Font, title: Font, hand: Font) -> void:
	var paper: StyleBoxFlat = _box(Palette.PAPER, Palette.PAPER_SHADE, 0)
	paper.set_corner_radius_all(4)
	paper.border_width_bottom = 5
	paper.set_content_margin_all(40.0)
	paper.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
	paper.shadow_size = 26
	paper.shadow_offset = Vector2(0.0, 10.0)
	_variation(theme, "PaperPanel", paper)
	var slip: StyleBoxFlat = paper.duplicate()
	slip.shadow_size = 10
	slip.shadow_offset = Vector2(0.0, 4.0)
	_margins(slip, 22.0, 12.0)
	_variation(theme, "SlipPanel", slip)
	_label(theme, "InkLabel", body, 34, Palette.INK)
	_label(theme, "InkDimLabel", body, FONT_SIZE_SMALL, Palette.INK_DIM)
	_label(theme, "CorkLabel", body, FONT_SIZE_SMALL, Palette.PAPER)
	_label(theme, "InkNameLabel", title, 38, Palette.INK_RED)
	_label(theme, "InkHeaderLabel", title, 50, Palette.INK)
	_label(theme, "InkHandLabel", hand, 42, Palette.INK)

	theme.set_type_variation("PaperButton", "Button")
	theme.set_font("font", "PaperButton", medium)
	theme.set_font_size("font_size", "PaperButton", 30)
	_button_colours(theme, "PaperButton", Palette.INK, Palette.INK_RED)
	var rest: StyleBoxFlat = _box(Color(Palette.PAPER_SHADE, 0.45), Palette.INK_DIM, 2)
	_margins(rest, 24.0, 10.0)
	var hot: StyleBoxFlat = rest.duplicate()
	hot.bg_color = Palette.PAPER_SHADE
	hot.border_color = Palette.INK_RED
	_button_boxes(theme, "PaperButton", rest, hot, hot)
	var off: StyleBoxFlat = rest.duplicate()
	off.border_color = Color(Palette.INK_DIM, 0.35)
	theme.set_stylebox("disabled", "PaperButton", off)
	theme.set_color("font_disabled_color", "PaperButton", Color(Palette.INK_DIM, 0.6))
	theme.set_stylebox("focus", "PaperButton", _focus_ring(Palette.INK_FOCUS))
	theme.set_type_variation("PaperSmallButton", "PaperButton")
	theme.set_font_size("font_size", "PaperSmallButton", 26)
	for state: String in ["normal", "hover", "pressed", "disabled"]:
		var small: StyleBoxFlat = theme.get_stylebox(state, "PaperButton").duplicate()
		_margins(small, 10.0, 5.0)
		theme.set_stylebox(state, "PaperSmallButton", small)


static func _variation(theme: Theme, type: String, box: StyleBox) -> void:
	theme.set_type_variation(type, "PanelContainer")
	theme.set_stylebox("panel", type, box)


static func _sliders(theme: Theme) -> void:
	theme.set_stylebox("slider", "HSlider", _bar(Palette.OUTLINE, 10))
	theme.set_stylebox("grabber_area", "HSlider", _bar(Palette.TEXT_DIM, 10))
	theme.set_stylebox("grabber_area_highlight", "HSlider", _bar(Palette.ACCENT, 10))
	theme.set_icon("grabber", "HSlider", ThemeIcons.knob(34, Palette.TEXT, Palette.SURFACE))
	var hot: Texture2D = ThemeIcons.knob(40, Palette.ACCENT, Color.WHITE)
	theme.set_icon("grabber_highlight", "HSlider", hot)
	theme.set_icon(
		"grabber_disabled", "HSlider", ThemeIcons.knob(34, Palette.OUTLINE, Palette.SURFACE)
	)


static func _switches(theme: Theme) -> void:
	var on: Texture2D = ThemeIcons.switch(true, Palette.ACCENT, Palette.ACCENT_TEXT)
	var off: Texture2D = ThemeIcons.switch(false, Palette.OUTLINE, Palette.TEXT_DIM)
	for name: String in ["checked", "checked_mirrored", "checked_disabled"]:
		theme.set_icon(name, "CheckButton", on)
	for name: String in ["unchecked", "unchecked_mirrored", "unchecked_disabled"]:
		theme.set_icon(name, "CheckButton", off)
	var empty: StyleBoxEmpty = StyleBoxEmpty.new()
	empty.set_content_margin_all(6.0)
	for state: String in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		theme.set_stylebox(state, "CheckButton", empty)
	var ring: StyleBoxFlat = _focus_ring(Palette.FOCUS)
	ring.set_corner_radius_all(24)
	ring.set_expand_margin_all(2.0)
	theme.set_stylebox("focus", "CheckButton", ring)
	theme.set_color("font_pressed_color", "CheckButton", Palette.TEXT)
	theme.set_color("font_hover_pressed_color", "CheckButton", Palette.TEXT)


static func _scrolling(theme: Theme) -> void:
	var back: StyleBoxFlat = _bar(Color(Palette.OUTLINE, 0.35), 8)
	back.content_margin_left = 4.0
	back.content_margin_right = 4.0
	theme.set_stylebox("scroll", "VScrollBar", back)
	theme.set_stylebox("grabber", "VScrollBar", _bar(Palette.OUTLINE_BRIGHT, 8))
	theme.set_stylebox("grabber_highlight", "VScrollBar", _bar(Palette.TEXT_DIM, 8))
	theme.set_stylebox("grabber_pressed", "VScrollBar", _bar(Palette.ACCENT, 8))


static func _margins(box: StyleBoxFlat, side: float, end: float) -> void:
	box.content_margin_left = side
	box.content_margin_right = side
	box.content_margin_top = end
	box.content_margin_bottom = end


static func _box(fill: Color, border: Color, border_width: int) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(border_width)
	box.set_corner_radius_all(RADIUS)
	_margins(box, 34.0, 14.0)
	box.anti_aliasing_size = 1.5
	return box


static func _focus_ring(color: Color) -> StyleBoxFlat:
	var ring: StyleBoxFlat = StyleBoxFlat.new()
	ring.draw_center = false
	ring.border_color = color
	ring.set_border_width_all(4)
	ring.set_corner_radius_all(RADIUS + 6)
	ring.set_expand_margin_all(7.0)
	ring.anti_aliasing_size = 1.5
	return ring


static func _bar(color: Color, height: int) -> StyleBoxFlat:
	var bar: StyleBoxFlat = StyleBoxFlat.new()
	bar.bg_color = color
	bar.set_corner_radius_all(height / 2)
	bar.content_margin_top = float(height) * 0.5
	bar.content_margin_bottom = float(height) * 0.5
	return bar
