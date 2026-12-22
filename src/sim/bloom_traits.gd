class_name BloomTraits
extends RefCounted
## What somebody on the shore could say about a bloom, as numbers.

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


## The strongest colour, or -1 for a dark shell.
func main_colour() -> int:
	var result: int = -1
	var most: float = 0.0
	for colour: int in palette.size():
		if palette[colour] > most:
			most = palette[colour]
			result = colour
	return result
