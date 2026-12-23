class_name FilmFeats
extends RefCounted
## The pictures of the achievements before store/make.py frames them: the shell that earns it, alone
## before black, or a few shells over the bay in the right season and from the right place.

const FAR: float = 330.0
const AROUND: float = 2.3
## A shell looks its best this long after it opened, if nothing else is said: a share of its light.
const BEST: float = 0.4
## Feat: commission whose known plan is shown, and that share where it is another one.
const ALONE: Dictionary[String, Array] = {
	Feats.FIRST_BLOOM: ["MARTA_OVEN", BEST],
	Feats.MOVED: ["ODA_LAMP", 0.2],
	Feats.PRACTICE: ["TWINS_RACE", BEST],
	Feats.HEART: ["ADA_SCHOOL", BEST],
	Feats.SPIRAL: ["ADA_JONAS", BEST],
	Feats.LETTER: ["RASMUS_NAME", BEST],
	Feats.NO_MOULD: ["ANSELM_CLOCK", BEST],
	Feats.FROM_BEHIND: ["INES_BEHIND", BEST],
	Feats.DOLL: ["SIGNE_EGGS", 0.62],
	Feats.THOUSAND: ["CASIMIR_THOUSAND", BEST],
	Feats.TWELVE_INCH: ["HOLM_TWELVE", 0.5],
	Feats.WHISPER: ["SIGNE_SHELTER", 0.5],
	Feats.THUNDER: ["ANSELM_LOUD", 0.5],
	Feats.TURNS: ["INES_FERRY", 0.62],
	Feats.SIXTY: ["LENE_SPEC", BEST],
	Feats.WHEEL: ["ADA_PETALS", BEST],
	Feats.THEME: ["BIRGIT_CROWN", BEST],
	Feats.POST_OUT: ["TORVALD_HOOK", BEST],
	Feats.POST_IN: ["EDVIN_COMPASS", BEST],
}
## Feat: place, snow, ice, green, and what hangs in the sky: [commission, metres to the side].
const OVER_THE_BAY: Dictionary[String, Array] = {
	Feats.FIRST_SHOW:
	[Shows.Place.PIER, 0.0, 0.0, 0.0, [["TWINS_RACE", -60.0], ["MARTA_OVEN", 40.0]]],
	Feats.AUTUMN: [Shows.Place.BEACH, 0.0, 0.0, 0.0, [["EDVIN_HARBOUR", -10.0]]],
	Feats.WINTER: [Shows.Place.BOAT, 1.0, 1.0, 0.0, [["INES_ICE", -30.0], ["CASIMIR_COPY", 70.0]]],
	Feats.SPRING: [Shows.Place.HILL, 0.0, 0.0, 0.6, [["ADA_PETALS", -20.0], ["SIGNE_FORM", 70.0]]],
	Feats.SUMMER:
	[
		Shows.Place.PIER,
		0.0,
		0.0,
		1.0,
		[["CASIMIR_LENE", -20.0], ["TWINS_RACE", -120.0], ["BIRGIT_MINUTES", 110.0]]
	],
	Feats.WATER: [Shows.Place.PIER, 0.0, 0.0, 0.0, [["ANSELM_WILLOW", 0.0]]],
	Feats.BY_HAND: [Shows.Place.PIER, 0.0, 0.0, 0.0, [["BIRGIT_BUDGET", 0.0]]],
	Feats.ANSWER: [Shows.Place.PIER, 0.0, 0.0, 0.0, [["ANSELM_MINUTE", 0.0]]],
	Feats.THREE_HORNS:
	[
		Shows.Place.PIER,
		0.0,
		0.0,
		0.0,
		[["ANSELM_WILLOW", -80.0], ["ANSELM_WILLOW", 0.0], ["ANSELM_WILLOW", 80.0]]
	],
	Feats.FULL_HOUSE:
	[
		Shows.Place.BOAT,
		0.0,
		0.0,
		0.0,
		[["ANSELM_LOUD", 0.0], ["TWINS_TWO", -120.0], ["BIRGIT_AGENDA", 120.0]]
	],
	Feats.SIX_PLACES: [Shows.Place.CASTLE, 0.0, 0.0, 0.0, [["ODA_FEET", 0.0]]],
	Feats.OPEN_BAY: [Shows.Place.MOLE, 0.0, 0.0, 0.0, [["ADA_RAINBOW", 0.0]]],
	Feats.OWN_NIGHT:
	[Shows.Place.BEACH, 0.0, 0.0, 0.0, [["TWINS_QUARREL", -50.0], ["LENE_TREMBLE", 50.0]]],
}
const PIER_VIEW: Array[Vector3] = [Vector3(9.0, 4.4, 8.0), Vector3(-10.0, 58.0, -330.0)]
const PIER_FOV: float = 38.0
const START: float = 9.0

var _bay: Bay
var _camera: Camera3D
var _still: Callable


func _init(bay: Bay, camera: Camera3D, still: Callable) -> void:
	_bay = bay
	_camera = camera
	_still = still


static func _shell(wish_id: String) -> Bloom:
	return BloomBuilder.build(PlanPacker.pack(KnownPlans.of(wish_id), Wishes.find(wish_id)).design)


func over_the_bay() -> void:
	_camera.position = PIER_VIEW[0]
	_camera.look_at(PIER_VIEW[1])
	_camera.fov = PIER_FOV
	for feat: String in OVER_THE_BAY:
		var row: Array = OVER_THE_BAY[feat]
		var place: Shows.Place = row[0]
		var shells: Array = row[4]
		_bay.sky.clear()
		_bay.set_place(place)
		_bay.set_season(float(str(row[1])), float(str(row[2])), float(str(row[3])))
		for shell: Array in shells:
			var bloom: Bloom = _shell(str(shell[0]))
			var aside: Vector3 = Vector3(float(str(shell[1])) - 10.0, 0.0, 0.0)
			var at: float = START - bloom.burst_at - bloom.duration * BEST
			_bay.sky.launch(bloom, Bay.mortar(1, 3) + aside, at)
		await _picture(START, feat)
	_bay.sky.clear()
	_bay.set_place(Shows.Place.PIER)
	_bay.set_season(0.0, 0.0)


## Needs a black world, see FilmPlates.
func alone() -> void:
	var middle: Vector3 = Vector3(0.0, 100.0, -FAR)
	for feat: String in ALONE:
		var bloom: Bloom = _shell(str(ALONE[feat][0]))
		var share: float = ALONE[feat][1]
		_bay.sky.clear()
		_bay.sky.launch(bloom, middle - bloom.burst_point, 0.0)
		_camera.position = middle + Vector3(0.0, 0.0, FAR)
		_camera.look_at(middle)
		_camera.fov = rad_to_deg(2.0 * atan(maxf(bloom.radius, 24.0) * AROUND * 0.5 / FAR))
		await _picture(bloom.burst_at + bloom.duration * share, feat)


func _picture(time: float, name: String) -> void:
	_bay.set_time(time)
	for frame: int in 6:
		await RenderingServer.frame_post_draw
	await _still.call(name)
