class_name SaveMigrations
extends RefCounted
## Save format versions and the chain that upgrades old files step by step.
##
## To change the format: bump CURRENT_VERSION, add _vN_to_vN+1, run it in migrate(),
## add test/fixtures/saves/vN+1.json and a test. Never edit an old step.
##
## v1: {version, story: Campaign.to_dict(), empty before the first evening}
## v2: every row of story.programme.cues got a fourth number, the size of the volley
## v3: star kinds are packed with five bits a field instead of four; story.shows holds the
##     score of every show by id
## v4: story.goods names what was bought for the workshop
## v5: story.coach counts what the player has already done at the bench
## v6: bay is what OpenBay.to_dict() says, empty until the story has ended once
## v7: story.kept_shows holds every show as it was played, by id, see StoryShow; bay.story takes it
##     along with the scores

const CURRENT_VERSION: int = 7


static func defaults() -> Dictionary:
	return {"version": CURRENT_VERSION, "story": {}, "bay": {}}


## Version stored in the data, 0 when missing or not a whole number.
static func version_of(data: Dictionary) -> int:
	var raw: Variant = data.get("version", 0)
	if raw is int:
		var whole: int = raw
		return whole
	if raw is float:
		var number: float = raw
		if number == floor(number):
			return int(number)
	return 0


static func can_migrate(data: Dictionary) -> bool:
	var version: int = version_of(data)
	return version >= 1 and version <= CURRENT_VERSION


## Returns upgraded data at CURRENT_VERSION, or an empty dictionary when the version is
## unknown (missing, zero, or newer than this build).
static func migrate(data: Dictionary) -> Dictionary:
	if not can_migrate(data):
		return {}
	var result: Dictionary = data.duplicate(true)
	if version_of(result) < 2:
		_v1_to_v2(result)
	if version_of(result) < 3:
		_v2_to_v3(result)
	if version_of(result) < 4:
		_v3_to_v4(result)
	if version_of(result) < 5:
		_v4_to_v5(result)
	if version_of(result) < 6:
		_v5_to_v6(result)
	if version_of(result) < 7:
		_v6_to_v7(result)
	return _fill_missing(result, defaults())


static func _v1_to_v2(data: Dictionary) -> void:
	var programme: Dictionary = Fields.table(Fields.table(data, "story"), "programme")
	for row: Variant in Fields.list(programme, "cues"):
		if row is Array:
			var numbers: Array = row
			numbers.append(1)
	data["version"] = 2


static func _v2_to_v3(data: Dictionary) -> void:
	var story: Dictionary = Fields.table(data, "story")
	_widen_design(Fields.table(Fields.table(story, "bench"), "design"))
	for row: Variant in Fields.list(story, "recipes"):
		if row is Dictionary:
			var recipe: Dictionary = row
			_widen_design(Fields.table(recipe, "design"))
	var stars: Array = Fields.list(Fields.table(story, "stock"), "stars")
	for index: int in range(0, stars.size() - 1, 2):
		stars[index] = _widened(Fields.to_int(stars[index]))
	var score: int = Fields.whole(story, "show_score")
	if score > 0:
		story["shows"] = {"FIRST_LIGHT": score}
	data["version"] = 3


static func _v3_to_v4(data: Dictionary) -> void:
	var story: Dictionary = Fields.table(data, "story")
	if not story.is_empty():
		story["comforts"] = []
	data["version"] = 4


## Whoever has a story knows the bench.
static func _v4_to_v5(data: Dictionary) -> void:
	var story: Dictionary = Fields.table(data, "story")
	if not story.is_empty():
		story["coach"] = BenchCoach.knowing_all()
	data["version"] = 5


static func _v5_to_v6(data: Dictionary) -> void:
	data["bay"] = {}
	data["version"] = 6


## Shows are kept whole from here on. What can still be told about earlier ones is worked out where
## a story is read, see CampaignSave.
static func _v6_to_v7(data: Dictionary) -> void:
	var story: Dictionary = Fields.table(data, "story")
	if not story.is_empty():
		story["kept_shows"] = {}
	data["version"] = 7


static func _widen_design(design: Dictionary) -> void:
	for key: String in ["lower_kinds", "upper_kinds"]:
		var kinds: Array = Fields.list(design, key)
		for index: int in kinds.size():
			kinds[index] = _widened(Fields.to_int(kinds[index]))


## Family 5 bits, then three colours that grew from 4 to 5 bits; all ones means "the same".
static func _widened(kind: int) -> int:
	var result: int = kind & 31
	for stage: int in 3:
		var colour: int = (kind >> (5 + stage * 4)) & 15
		result |= (31 if colour == 15 else colour) << (5 + stage * 5)
	return result


## Adds keys that exist in the template but not in the data. Keeps everything else.
static func _fill_missing(data: Dictionary, template: Dictionary) -> Dictionary:
	for key: Variant in template:
		if not data.has(key):
			data[key] = template[key]
		elif data[key] is Dictionary and template[key] is Dictionary:
			var child: Dictionary = data[key]
			var child_template: Dictionary = template[key]
			data[key] = _fill_missing(child, child_template)
	return data
