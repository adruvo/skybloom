class_name CameraRig
extends Node3D
## The one camera of the game and the places it stands. Moves between them with a glide, or
## with a cut when motion is reduced. Once it has arrived it stands perfectly still.

const SECONDS: float = 1.1
## Degrees kept free above a bloom.
const SKY_OVER: float = 1.6
## Water below the horizon: a share of the sky in the picture, within these degrees.
const WATER_SHARE: float = 0.45
const WATER_LEAST: float = 5.0
const WATER_MOST: float = 11.0
## Of the picture, from left to right, that blooms may fill.
const ACROSS: float = 0.94
const NARROWEST: float = 20.0
const WIDEST: float = 66.0

## name: [position, look at, field of view]. Workshop shots are relative to the workshop.
const SHOTS: Dictionary[String, Array] = {
	"hatch": [Vector3(0.0, 1.6, 0.75), Vector3(0.0, 1.5, -1.2), 27.0],
	# The same counter a step to the side: nobody is a passport picture all year.
	"hatch_left": [Vector3(-0.62, 1.63, 0.62), Vector3(0.03, 1.49, -1.2), 26.0],
	"hatch_right": [Vector3(0.66, 1.58, 0.6), Vector3(-0.04, 1.5, -1.2), 26.0],
	# For what somebody really came to say.
	"hatch_near": [Vector3(0.1, 1.57, 0.5), Vector3(0.0, 1.52, -1.2), 22.0],
	"bench": [Vector3(0.0, 1.84, 0.56), Vector3(0.0, 0.97, -0.05), 43.0],
	"ball": [Vector3(0.0, 1.5, 1.08), Vector3(0.0, 1.25, 0.0), 42.0],
	"room": [Vector3(0.75, 1.82, 3.3), Vector3(0.05, 1.3, -0.8), 62.0],
	"book": [Vector3(-0.16, 1.7, 0.27), Vector3(-0.33, 0.95, -0.38), 38.0],
}
const OUTSIDE: Dictionary[String, Array] = {
	"pier": [Vector3(0.0, 3.7, -8.5), Vector3(0.0, 27.0, -330.0), 60.0],
	# At the end of the pier, with nothing between the eye and the water.
	"tip": [Vector3(-1.6, 3.35, -20.6), Vector3(0.0, 27.0, -330.0), 60.0],
	"menu": [Vector3(0.6, 3.5, -12.5), Vector3(-92.0, 62.0, -330.0), 60.0],
	"crowd": [Vector3(11.5, 2.6, 3.0), Vector3(-20.0, 58.0, -330.0), 42.0],
	# From the water, on whoever looks up, with the lit town behind them.
	"awe": [Vector3(0.28, 2.62, -14.1), Vector3(0.92, 2.93, -11.6), 27.0],
	"face": [Vector3(0.85, 3.08, -9.5), Vector3(1.32, 2.78, -11.6), 36.0],
	# The same distance and height as "face", walked round the customer.
	"face_town": [Vector3(2.61, 3.08, -10.31), Vector3(1.16, 2.78, -11.9), 36.0],
	"face_light": [Vector3(-0.72, 3.08, -10.33), Vector3(1.19, 2.78, -11.32), 36.0],
	# Closer, for somebody who came alone.
	"face_near": [Vector3(0.89, 3.06, -9.67), Vector3(1.24, 2.85, -11.6), 28.0],
	"face_town_near": [Vector3(2.5, 3.06, -10.43), Vector3(1.1, 2.85, -11.83), 28.0],
	"face_light_near": [Vector3(-0.57, 3.06, -10.43), Vector3(1.11, 2.85, -11.36), 28.0],
	"pier_beach": [Vector3(0.0, 3.7, -8.5), Vector3(-52.0, 27.0, -236.0), 72.0],
	"crowd_beach": [Vector3(11.5, 2.6, 3.0), Vector3(-68.0, 49.0, -236.0), 53.0],
	"pier_boat": [Vector3(0.0, 3.7, -8.5), Vector3(0.0, 27.0, -285.0), 64.0],
	"crowd_boat": [Vector3(11.5, 2.6, 3.0), Vector3(-18.0, 54.0, -285.0), 46.0],
	"pier_mole": [Vector3(0.0, 3.7, -8.5), Vector3(66.0, 27.0, -240.0), 72.0],
	"crowd_mole": [Vector3(11.5, 2.6, 3.0), Vector3(48.0, 50.0, -240.0), 53.0],
	"pier_castle": [Vector3(0.0, 3.7, -8.5), Vector3(-84.0, 62.0, -415.0), 54.0],
	"crowd_castle": [Vector3(11.5, 2.6, 3.0), Vector3(-98.0, 80.0, -415.0), 40.0],
	"pier_hill": [Vector3(0.0, 3.7, -8.5), Vector3(-205.0, 96.0, -330.0), 58.0],
	"crowd_hill": [Vector3(11.5, 2.6, 3.0), Vector3(-215.0, 108.0, -330.0), 46.0],
	"tip_beach": [Vector3(-1.6, 3.35, -20.6), Vector3(-52.0, 27.0, -236.0), 72.0],
	"tip_boat": [Vector3(-1.6, 3.35, -20.6), Vector3(0.0, 27.0, -285.0), 64.0],
	"tip_mole": [Vector3(-1.6, 3.35, -20.6), Vector3(66.0, 27.0, -240.0), 72.0],
	"tip_castle": [Vector3(-1.6, 3.35, -20.6), Vector3(-84.0, 62.0, -415.0), 54.0],
	"tip_hill": [Vector3(-1.6, 3.35, -20.6), Vector3(-205.0, 96.0, -330.0), 58.0],
}

## The store stands somewhere else.
const STORE: Array = [Vector3(0.0, 1.92, 1.55), Vector3(0.16, 1.5, -1.0), 47.0]
const ALONG_SECONDS: float = 0.4
const FACE: String = "face"
## Share of the picture over its middle that a head may take, hat included.
const HEADROOM: float = 0.455
## Workshop shots keep the width of the bench in the picture on narrower screens.
const DRAWN_FOR: float = 16.0 / 9.0
## How a view looks at the other launch places: its name with the place behind it.
const SITES: PackedStringArray = ["", "_beach", "_boat", "_mole", "_castle", "_hill"]


## A bloom that has to be in the picture, and where it leaves from.
class Target:
	extends RefCounted
	var from: Vector3
	var bloom: Bloom

	func _init(mortar: Vector3, shell: Bloom) -> void:
		from = mortar
		bloom = shell


var camera: Camera3D
## Launch place of tonight. The views over the bay turn to it.
var site: Shows.Place = Shows.Place.PIER
var shot: String = ""
## Metres the view of a face stands higher for somebody tall.
var raised: float = 0.0

var _tween: Tween


func _init() -> void:
	camera = Camera3D.new()
	camera.near = 0.03
	camera.far = 2500.0
	add_child(camera)


func _ready() -> void:
	get_viewport().size_changed.connect(_fit)


## Turns up to where shells will open, close enough that they fill the picture and the shore
## still shows at the bottom.
## covered: share of the picture from the left that something else hides, below 0 from the right.
func frame(seen: Array[Target], cut: bool = false, covered: float = 0.0) -> void:
	var from: Vector3 = place(shot).origin
	var top: float = 0.0
	var sides: Vector2 = Vector2(INF, -INF)
	for target: Target in seen:
		var way: Vector3 = target.from + target.bloom.burst_point - from
		var away: float = Vector2(way.x, way.z).length()
		var half: float = rad_to_deg(atan(target.bloom.radius / away))
		var turn: float = rad_to_deg(atan2(-way.x, -way.z))
		top = maxf(top, rad_to_deg(atan((way.y + target.bloom.radius) / away)) + SKY_OVER)
		sides = Vector2(minf(sides.x, turn - half), maxf(sides.y, turn + half))
	var under: float = clampf(top * WATER_SHARE, WATER_LEAST, WATER_MOST)
	var view: float = maxf(top + under, _view_for((sides.y - sides.x) / (1.0 - absf(covered))))
	view = clampf(view, NARROWEST, WIDEST)
	var goal: Transform3D = Transform3D(Basis.IDENTITY, from)
	goal.basis = (
		Basis(Vector3.UP, deg_to_rad((sides.x + sides.y) * 0.5) + _aside(view, covered))
		* Basis(Vector3.RIGHT, deg_to_rad((top - under) * 0.5))
	)
	if cut:
		hold(goal, view)
	else:
		_glide(goal, view)


## Stands exactly here, at once.
func hold(goal: Transform3D, view: float) -> void:
	if _tween != null:
		_tween.kill()
	global_transform = goal
	camera.fov = view


## How far to turn so that what was in the middle stands in the middle of what is left.
func _aside(view: float, covered: float) -> float:
	var screen: Vector2 = get_viewport().get_visible_rect().size
	return atan(tan(deg_to_rad(view) * 0.5) * screen.x / screen.y * covered)


## Vertical angle with room for so many degrees from left to right.
func _view_for(degrees: float) -> float:
	var screen: Vector2 = get_viewport().get_visible_rect().size
	var wide: float = tan(deg_to_rad(minf(degrees, 150.0) * 0.5)) / ACROSS
	return rad_to_deg(2.0 * atan(wide * screen.y / screen.x))


static func place(shot_name: String) -> Transform3D:
	var row: Array = _row(shot_name)
	var from: Vector3 = row[0]
	var to: Vector3 = row[1]
	var base: Vector3 = Workshop.PLACE if SHOTS.has(shot_name) else Vector3.ZERO
	if shot_name == "store":
		base = Store.PLACE
	return Transform3D(Basis.IDENTITY, base + from).looking_at(base + to)


static func field_of_view(shot_name: String) -> float:
	return _row(shot_name)[2]


static func is_inside(shot_name: String) -> bool:
	return SHOTS.has(shot_name) or shot_name == "store"


## The view of tonight's launch place when there is one of its own.
func at_site(shot_name: String) -> String:
	var here: String = shot_name + SITES[site]
	return here if OUTSIDE.has(here) else shot_name


func cut_to(shot_name: String) -> void:
	shot = shot_name
	if _tween != null:
		_tween.kill()
	global_transform = _raised_place(shot_name)
	camera.fov = _view_of(shot_name)


func glide_to(shot_name: String, seconds: float = SECONDS) -> void:
	if shot == shot_name:
		return
	if Juice.reduced_motion or shot.is_empty():
		cut_to(shot_name)
		return
	shot = shot_name
	_glide(_raised_place(shot_name), _view_of(shot_name), seconds)


## How much higher the view has to stand so that a head that ends at this point is seen whole.
static func lift_for(shot_name: String, crown: Vector3) -> float:
	var view: Transform3D = place(shot_name)
	var up: float = asin(-view.basis.z.y) + deg_to_rad(field_of_view(shot_name)) * HEADROOM
	var away: float = Vector2(crown.x - view.origin.x, crown.z - view.origin.z).length()
	return maxf(crown.y - view.origin.y - tan(up) * away, 0.0)


func _raised_place(shot_name: String) -> Transform3D:
	var higher: float = raised if shot_name.begins_with(FACE) else 0.0
	return place(shot_name).translated(Vector3.UP * higher)


## Walks sideways past the shelves of the store.
func go_along(shot_name: String, along: float, cut: bool) -> void:
	var goal: Transform3D = place(shot_name).translated(Vector3(along, 0.0, 0.0))
	shot = shot_name
	if cut:
		cut_to(shot_name)
		global_transform = goal
	else:
		_glide(goal, field_of_view(shot_name), ALONG_SECONDS)


func is_gliding() -> bool:
	return _tween != null and _tween.is_running()


func _glide(goal: Transform3D, view: float, seconds: float = SECONDS) -> void:
	if _tween != null:
		_tween.kill()
	if Juice.reduced_motion:
		global_transform = goal
		camera.fov = view
		return
	_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE)
	_tween.set_ease(Tween.EASE_IN_OUT)
	_tween.tween_property(self, "global_transform", goal, seconds)
	_tween.tween_property(camera, "fov", view, seconds)


## Vertical angle that shows as much from left to right as a wide screen would.
static func fitted(view: float, aspect: float) -> float:
	if aspect >= DRAWN_FOR:
		return view
	return rad_to_deg(2.0 * atan(tan(deg_to_rad(view) * 0.5) * DRAWN_FOR / aspect))


func _view_of(shot_name: String) -> float:
	var view: float = field_of_view(shot_name)
	if not is_inside_tree() or not SHOTS.has(shot_name):
		return view
	var screen: Vector2 = get_viewport().get_visible_rect().size
	return fitted(view, screen.x / maxf(screen.y, 1.0))


func _fit() -> void:
	if SHOTS.has(shot) and not is_gliding():
		camera.fov = _view_of(shot)


static func _row(shot_name: String) -> Array:
	if shot_name == "store":
		return STORE
	return SHOTS[shot_name] if SHOTS.has(shot_name) else OUTSIDE[shot_name]
