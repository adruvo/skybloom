class_name ScreenFit
extends RefCounted
## Looks at a screen like somebody who wants to read all of it: every button and every word has to
## lie on the screen, nothing covers anything and no text is cut.

const SCALES: Array[float] = [1.0, 1.1, 1.25, 1.3, 1.5]
const WINDOWS: Array[Vector2i] = [Vector2i(1920, 1080), Vector2i(1280, 800)]
## Edges may touch.
const SLACK: float = 2.0


## Everything wrong with what is on the screen now.
static func faults(screen: Node) -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	var parts: Array[Control] = []
	for node: Node in screen.find_children("*", "Control", true, false):
		var part: Control = node
		if _is_seen(part) and _area(part).has_area():
			parts.append(part)
	for part: Control in parts:
		if not part.get_viewport_rect().grow(SLACK).encloses(_area(part)):
			result.append("%s leaves the screen: %s" % [_name(part), _area(part)])
		var least: Vector2 = part.get_combined_minimum_size()
		if part.size.x + SLACK < least.x or part.size.y + SLACK < least.y:
			result.append("%s is cut: %s of %s" % [_name(part), part.size, least])
	for one: int in parts.size():
		for other: int in range(one + 1, parts.size()):
			var both: Rect2 = _area(parts[one]).intersection(_area(parts[other]))
			if both.size.x > SLACK and both.size.y > SLACK:
				if not parts[one].is_ancestor_of(parts[other]):
					result.append(
						"%s covers %s: %s" % [_name(parts[other]), _name(parts[one]), both]
					)
	return result


## What is read, pressed or looked at. Papers and rows only hold these, and a jar on the shelf of
## the store is a part of the picture.
static func _is_seen(part: Control) -> bool:
	if not part.is_visible_in_tree():
		return false
	if part is Label:
		return not (part as Label).text.is_empty()
	if part is StoreGood:
		return false
	return part is Button or part is PlanBoard or part is PlanCards or part is GlyphIcon


## Its place on the screen, without what a scroll hides.
static func _area(part: Control) -> Rect2:
	var result: Rect2 = part.get_global_rect()
	var above: Node = part.get_parent()
	while above is Control:
		if above is ScrollContainer:
			result = result.intersection((above as Control).get_global_rect())
		above = above.get_parent()
	return result


static func _name(part: Control) -> String:
	if part is Label:
		return '"%s"' % (part as Label).text.left(40)
	if part is Button:
		return "[%s]" % (part as Button).text
	return str(part)
