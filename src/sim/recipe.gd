class_name Recipe
extends RefCounted
## A shell that was made and delivered, kept in the notebook. Shows are built from these.

var wish_id: String
var design: ShellDesign
var total: float

var _bloom: Bloom
var _traits: BloomTraits


func _init(id: String, shell: ShellDesign, score: float) -> void:
	wish_id = id
	design = shell
	total = score


## Key of the name the customer gave the shell.
func name_key() -> String:
	return "WISH_%s_SHELL" % wish_id


func bloom() -> Bloom:
	if _bloom == null:
		_bloom = BloomBuilder.build(design)
	return _bloom


func traits() -> BloomTraits:
	if _traits == null:
		_traits = BloomAnalyser.measure(bloom())
	return _traits


func to_dict() -> Dictionary:
	return {"wish": wish_id, "design": design.to_dict(), "total": total}


static func from_dict(data: Dictionary) -> Recipe:
	var shell: ShellDesign = ShellDesign.from_dict(Fields.table(data, "design"))
	return Recipe.new(Fields.text(data, "wish"), shell, Fields.number(data, "total"))
