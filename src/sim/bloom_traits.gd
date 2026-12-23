class_name BloomTraits
extends RefCounted
## What somebody on the shore could say about a bloom, as numbers.

const MOST_ARMS: int = 12
## From here on the arms of a bloom can be counted.
const CLEAR: float = 0.5

## Share of the light in each colour, by colour id. Sums to 1.
var palette: PackedFloat32Array = PackedFloat32Array()
## -1 cold to 1 warm.
var warmth: float = 0.0
var shape: BloomShape.Id = BloomShape.Id.FREE
var shape_fits: PackedFloat32Array = PackedFloat32Array()
## How well a letter reads from the ferry, by shape id. Only for flat blooms.
var behind_fits: Dictionary[int, float] = {}
## Stars that were packed.
var lights: int = 0
## Metres above the water and seconds after the launch at which it opens.
var height: float = 0.0
var moment: float = 0.0
## Breaks: the shell itself and every small one inside it. later: seconds from the first to the
## last of them.
var openings: int = 0
var later: float = 0.0
## Metres above the water of its lowest lights.
var lowest: float = 0.0
## Light by colour at the beginning and at the end of the whole bloom, each sums to 1.
var early: PackedFloat32Array = PackedFloat32Array()
var late: PackedFloat32Array = PackedFloat32Array()
## Share of each colour that is on the left, seen from the shore.
var left: PackedFloat32Array = PackedFloat32Array()
## How clearly it has so many arms, by their number from 2 up to MOST_ARMS.
var arms: PackedFloat32Array = PackedFloat32Array()
## Metres from the middle to the edge when it is widest.
var size: float = 0.0
## Seconds it can be seen after the burst.
var duration: float = 0.0
## The rest runs from 0 to 1.
var softness: float = 0.0
var loudness: float = 0.0
var density: float = 0.0
var symmetry: float = 0.0
var surprise: float = 0.0
var contrast: float = 0.0
## Light at its brightest; 1 is a full six inch shell.
var brightness: float = 0.0


## How many arms somebody would count, 0 when there are none to count.
func clear_arms() -> int:
	var result: int = 0
	var clearest: float = CLEAR
	for number: int in arms.size():
		if arms[number] >= clearest:
			clearest = arms[number]
			result = number
	return result


## The figure that somebody on the ferry would name.
func shape_from_behind() -> BloomShape.Id:
	var result: int = BloomShape.Id.FREE
	var clearest: float = BloomShape.RECOGNISED
	for drawn: int in behind_fits:
		if behind_fits[drawn] >= clearest:
			clearest = behind_fits[drawn]
			result = drawn
	return result as BloomShape.Id


## The strongest colour, or -1 for a dark shell.
func main_colour() -> int:
	var result: int = -1
	var most: float = 0.0
	for colour: int in palette.size():
		if palette[colour] > most:
			most = palette[colour]
			result = colour
	return result
