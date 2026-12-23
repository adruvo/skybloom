class_name Glow
extends RefCounted
## How bright a bloom is over time, as plain numbers. The sky asks every shell in every frame; the
## colour of the light is only looked up for the few brightest.

## One number every Bloom.LIGHT_STEP seconds: with the flash of the break, and as an eye gets used
## to it.
var full: PackedFloat32Array = PackedFloat32Array()
var soft: PackedFloat32Array = PackedFloat32Array()


func _init(bloom: Bloom) -> void:
	for step: int in bloom.light.size():
		var time: float = float(step) * Bloom.LIGHT_STEP
		full.append(bloom.light[step].get_luminance())
		soft.append(bloom.soft_light_at(time).get_luminance())
