class_name Recipe
extends RefCounted
## A shell that was made and delivered, kept in the notebook. Shows are built from these.

## Names a shell can have that was made for nobody.
const TITLES: int = 60

## The commission it was made for, "" in the open bay.
var wish_id: String
## Which name it has when there was no customer to give it one.
var title: int = 0
var design: ShellDesign
var total: float

var _bloom: Bloom
var _traits: BloomTraits


func _init(id: String, shell: ShellDesign, score: float) -> void:
	wish_id = id
	design = shell
	total = score


## Key of the name the customer gave the shell.
func rename() -> void:
	title = (title + 1) % TITLES


func name_key() -> String:
	if wish_id.is_empty():
		return title_key(title)
	return "WISH_%s_SHELL" % wish_id


func bloom() -> Bloom:
	if _bloom == null:
		_bloom = BloomBuilder.build(design)
	return _bloom


func traits() -> BloomTraits:
	if _traits == null:
		_traits = BloomAnalyser.measure(bloom())
	return _traits


func is_measured() -> bool:
	return _traits != null


## Somebody else has done the work, see ShellMeasure. What was already there stays.
func know(built: Bloom, measured: BloomTraits) -> void:
	if _bloom == null:
		_bloom = built
	if _traits == null:
		_traits = measured


func to_dict() -> Dictionary:
	var result: Dictionary = {"wish": wish_id, "design": design.to_dict(), "total": total}
	if wish_id.is_empty():
		result["title"] = title
	return result


static func from_dict(data: Dictionary) -> Recipe:
	var shell: ShellDesign = ShellDesign.from_dict(Fields.table(data, "design"))
	var result: Recipe = Recipe.new(Fields.text(data, "wish"), shell, Fields.number(data, "total"))
	result.title = posmod(Fields.whole(data, "title"), TITLES)
	return result


static func title_key(number: int) -> String:
	return "NAME_%02d" % number


## Whether a shell of this id has a name in this game.
static func is_known(id: String) -> bool:
	return Wishes.ids().has(id) or TownStock.ids().has(id)
