class_name ShellSieve
extends RefCounted
## Which shells stay on the board: by colour, and by what somebody on the shore would say about
## them. Loudness and length are the three words of TraitWords, size is the casing.

const ANY: int = -1

var colours: PackedInt32Array = PackedInt32Array()
var loudness: int = ANY
var duration: int = ANY
var casing: int = ANY
var shape: int = ANY


## True when a shell has to be measured before it can be told whether it passes.
func is_measuring() -> bool:
	return loudness != ANY or duration != ANY or shape != ANY


func passes(recipe: Recipe) -> bool:
	if casing != ANY and recipe.design.casing != casing:
		return false
	if not has_colour(recipe, colours):
		return false
	if not is_measuring():
		return true
	var traits: BloomTraits = recipe.traits()
	return (
		loudness in [ANY, TraitWords.step_of("LOUDNESS", traits.loudness)]
		and duration in [ANY, TraitWords.step_of("DURATION", traits.duration)]
		and shape in [ANY, traits.shape]
	)


## True when the shell burns in one of the colours. Every shell does when none is given.
static func has_colour(recipe: Recipe, wanted: PackedInt32Array) -> bool:
	if wanted.is_empty():
		return true
	for kind: int in recipe.design.kinds():
		if wanted.has(StarKind.colour(kind)) or wanted.has(StarKind.second(kind)):
			return true
	return false
