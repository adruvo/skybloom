class_name ReadingTable
extends VBoxContainer
## What a wish asks for, line by line: met or not, what the sky showed, and the limit.

const MARK: float = 26.0


func _init() -> void:
	add_theme_constant_override("separation", 7)


## more: measures nobody asked for, for somebody with a gauge.
func show_wish(wish: Wish, traits: BloomTraits, more: Array[WishTrait.Kind] = []) -> void:
	Ui.clear(self)
	for asked: WishTrait in wish.traits:
		var grade: WishTrait.Grade = asked.grade(traits)
		for line: TraitReading in asked.readings(traits):
			var mark: WishTrait.Grade = line.way()
			if grade == WishTrait.Grade.NEARLY:
				mark = grade
			var limit: String = ReadingWords.limit(line)
			if line.kind == WishTrait.Kind.LIKENESS and not line.is_met():
				limit += ". " + ReadingWords.furthest(asked.least_alike(traits))
			_add(line, GradeMark.new(mark, MARK, line.has_direction()), limit)
	for kind: WishTrait.Kind in more:
		_add(TraitReading.plain(kind, traits), _nothing(), "")


func _add(line: TraitReading, mark: Control, limit: String) -> void:
	var words: VBoxContainer = Ui.column(-2)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var first: HBoxContainer = Ui.row(12)
	var what: Label = Ui.plain(ReadingWords.name(line), &"InkLabel", true)
	what.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	first.add_child(what)
	var value: Label = Ui.plain(ReadingWords.value(line), &"InkNameLabel")
	value.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	first.add_child(value)
	words.add_child(first)
	if not limit.is_empty():
		words.add_child(Ui.plain(limit, &"InkDimLabel", true))
	var row: HBoxContainer = Ui.row(12)
	row.add_child(mark)
	row.add_child(words)
	add_child(row)


static func _nothing() -> Control:
	var result: Control = Control.new()
	result.custom_minimum_size = Vector2(MARK, MARK)
	return result
