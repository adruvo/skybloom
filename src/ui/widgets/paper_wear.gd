class_name PaperWear
extends RefCounted
## What has happened to a sheet of paper. Every page of the notebook has been in an oven, so its
## edges are singed; some have a story of their own.

const SHADER: Shader = preload("res://src/ui/shaders/worn_paper.gdshader")
const SINGED: Dictionary[StringName, Variant] = {&"singed": 0.35}
## By the number of the page. The titles say the same in words.
const PAGES: Dictionary[int, Dictionary] = {
	1: {&"burnt": 0.42, &"singed": 0.3},
	2: {&"tea": 1.0, &"singed": 0.2},
	3: {&"folds": Vector2(3.0, 3.0), &"singed": 0.2},
	6: {&"folds": Vector2(1.0, 1.0)},
	7: {&"flour": 1.0, &"singed": 0.3},
	9: {&"flour": 0.7, &"singed": 0.4},
	11: {&"tea": 0.7, &"singed": 0.6},
	12: {&"folds": Vector2(2.0, 3.0), &"singed": 0.2},
	13: {&"flour": 1.0, &"singed": 0.4},
	14: {&"burnt": 0.3, &"singed": 0.5},
	17: {&"tea": 0.6, &"singed": 0.2},
	20: {&"burnt": 0.5, &"singed": 0.8},
	23: {&"folds": Vector2(1.0, 2.0), &"singed": 0.9, &"burnt": 0.3},
	24: {&"singed": 1.0, &"burnt": 0.36},
	30: {&"folds": Vector2(1.0, 1.0)},
	34: {&"flour": 0.8, &"singed": 0.4},
	41: {&"flour": 1.0, &"tea": 0.8},
	44: {&"burnt": 0.34, &"singed": 1.0},
}


## Puts the marks of a page on a sheet and keeps them where they are when it grows.
static func mark(paper: Control, page: int) -> void:
	var worn: ShaderMaterial = ShaderMaterial.new()
	worn.shader = SHADER
	var marks: Dictionary = PAGES.get(page, SINGED)
	for uniform: StringName in marks:
		worn.set_shader_parameter(uniform, marks[uniform])
	paper.material = worn
	var measure: Callable = func() -> void: worn.set_shader_parameter(&"paper_size", paper.size)
	paper.resized.connect(measure)
	measure.call()
