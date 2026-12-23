extends GdUnitTestSuite
## A code brings back exactly what was sent, and nothing a stranger writes can do harm.

const MUTATIONS: int = 4000
const SEED: int = 20261222

var _dice: RandomNumberGenerator = RandomNumberGenerator.new()


func before_test() -> void:
	_dice.seed = SEED


func test_every_known_shell_survives_the_trip() -> void:
	for id: String in Wishes.ids():
		var sent: Recipe = Recipe.new(id, _shell(id), 0.0)
		var code: ShareCode = ShareCode.read(ShareCode.of_shell(sent))
		assert_int(code.problem).override_failure_message(id).is_equal(ShareCode.Problem.NONE)
		assert_str(code.shell.wish_id).is_equal(id)
		assert_dict(code.shell.design.to_dict()).override_failure_message(id).is_equal(
			sent.design.to_dict()
		)


func test_shell_in_shell_and_own_name_survive() -> void:
	var sent: Recipe = Recipe.new("", _nested(), 0.0)
	sent.title = 17
	var got: Recipe = ShareCode.read(ShareCode.of_shell(sent)).shell
	assert_int(got.title).is_equal(17)
	assert_str(got.wish_id).is_empty()
	assert_int(got.design.inner_at.size()).is_equal(sent.design.inner_at.size())
	assert_int(got.design.fingerprint()).is_equal(sent.design.fingerprint())


func test_a_show_survives_with_its_shells() -> void:
	var sent: OpenNight = _night()
	var got: OpenNight = ShareCode.read(ShareCode.of_show(sent)).show
	assert_int(got.place).is_equal(sent.place)
	assert_int(got.length).is_equal(sent.length)
	assert_int(got.mortars).is_equal(sent.mortars)
	assert_int(got.season).is_equal(sent.season)
	assert_int(got.shells.size()).is_equal(sent.shells.size())
	assert_int(got.cues.size()).is_equal(sent.cues.size())
	for index: int in sent.cues.size():
		assert_float(got.cues[index].at).is_equal(sent.cues[index].at)
		assert_int(got.cues[index].recipe).is_equal(sent.cues[index].recipe)
		assert_int(got.cues[index].volley).is_equal(sent.cues[index].volley)


func test_a_code_may_be_broken_into_lines() -> void:
	var text: String = ShareCode.of_shell(Recipe.new("", _nested(), 0.0))
	var broken: String = "  \n"
	for from: int in range(0, text.length(), 60):
		broken += text.substr(from, 60) + "\r\n"
	assert_int(ShareCode.read(broken).problem).is_equal(ShareCode.Problem.NONE)


func test_a_shell_fits_into_a_message() -> void:
	var full: ShellPlan = KnownPlans.of("BAY_MANY")
	var design: ShellDesign = PlanPacker.pack(full).design
	assert_int(design.star_count()).is_greater(700)
	assert_int(ShareCode.of_shell(Recipe.new("", design, 0.0)).length()).is_less(4000)


func test_other_texts_are_told_apart() -> void:
	var good: String = ShareCode.of_shell(Recipe.new("", _nested(), 0.0))
	for text: String in ["", "SKY", "-", "SKY1S", "SKY-abc", "SKY1X-abcd", "SKY0S-abcd", "hello"]:
		assert_int(ShareCode.read(text).problem).is_equal(ShareCode.Problem.NOT_A_CODE)
	assert_int(ShareCode.read(good.replace("SKY1", "SKY2")).problem).is_equal(
		ShareCode.Problem.TOO_NEW
	)
	for text: String in ["SKY1S-", "SKY1S-a", "SKY1S-äöü", good.left(good.length() - 9)]:
		assert_int(ShareCode.read(text).problem).is_equal(ShareCode.Problem.DAMAGED)
	assert_int(ShareCode.read("S".repeat(ShareCode.LONGEST + 1)).problem).is_equal(
		ShareCode.Problem.NOT_A_CODE
	)


func test_a_shell_is_not_read_as_a_show() -> void:
	var shell: String = ShareCode.of_shell(Recipe.new("", _nested(), 0.0))
	assert_int(ShareCode.read(shell.replace("SKY1S", "SKY1P")).problem).is_equal(
		ShareCode.Problem.DAMAGED
	)


## Letters changed, cut out and put in: the check sum finds them.
func test_mistyped_codes_are_refused() -> void:
	var good: String = ShareCode.of_show(_night())
	for round_of: int in MUTATIONS / 10:
		var at: int = _dice.randi_range(6, good.length() - 1)
		var letter: String = char(_dice.randi_range(33, 126))
		var text: String = good.left(at) + letter + good.substr(at + 1)
		if text != good:
			assert_int(ShareCode.read(text).problem).is_not_equal(ShareCode.Problem.NONE)


## Bodies written by somebody who knows the format and seals them right. Whatever is accepted
## has to be a shell or a show the game could have made, and has to open in the sky.
func test_hostile_bodies_never_break_the_rules() -> void:
	var shell: StreamPeerBuffer = StreamPeerBuffer.new()
	ShareWriter.write_recipe(shell, Recipe.new("", _nested(), 0.0))
	var night: StreamPeerBuffer = StreamPeerBuffer.new()
	ShareWriter.write_night(night, _night("THE_HILL"))
	for round_of: int in MUTATIONS:
		var is_show: bool = round_of % 4 == 0
		var body: PackedByteArray = _hurt(night.data_array if is_show else shell.data_array)
		var code: ShareCode = ShareCode.read(
			ShareCode.sealed(ShareCode.SHOW if is_show else ShareCode.SHELL, body)
		)
		if code.shell != null:
			_assert_lawful(code.shell.design)
		if code.show != null:
			for recipe: Recipe in code.show.shells:
				_assert_lawful(recipe.design)
			assert_int(code.show.cues.size()).is_less_equal(ShareReader.MOST_CUES)
			assert_bool(code.show.story in ([""] + Shows.TABLE.keys())).is_true()
			assert_float(code.show.reload).is_between(
				ShowProgramme.LEAST_RELOAD, ShowProgramme.RELOAD
			)


## The first version said nothing about the story and about how fast the rails load.
func test_a_show_of_the_first_version_is_still_read() -> void:
	var body: StreamPeerBuffer = StreamPeerBuffer.new()
	for number: int in [3, Shows.Place.HILL, 1, 4, 2]:
		body.put_u8(number)
	body.put_u16(1)
	ShareWriter.write_recipe(body, Recipe.new("", _nested(), 0.0))
	body.put_u16(1)
	body.put_u16(0)
	body.put_u16(40)
	body.put_u8(3)
	body.put_u8(5)
	var newest: String = ShareCode.sealed(ShareCode.SHOW, body.data_array)
	assert_int(ShareCode.read(newest).problem).is_equal(ShareCode.Problem.DAMAGED)
	var first: OpenNight = ShareCode.read(newest.replace("SKY2P", "SKY1P")).show
	assert_float(first.cues[0].at).is_equal(10.0)
	assert_int(first.mortars).is_equal(4)
	assert_float(first.reload).is_equal(ShowProgramme.RELOAD)
	assert_str(first.story).is_empty()
	var code: String = ShareCode.of_show(first)
	assert_int(ShareCode.read(code.replace("SKY2P", "SKY3P")).problem).is_equal(
		ShareCode.Problem.TOO_NEW
	)


## A few letters that would unpack into a mountain, and a size that is a lie.
func test_a_bomb_is_not_unpacked() -> void:
	var zeros: PackedByteArray = PackedByteArray()
	zeros.resize(ShareCode.MOST_BYTES + 1)
	assert_int(ShareCode.read(ShareCode.sealed(ShareCode.SHELL, zeros)).problem).is_equal(
		ShareCode.Problem.DAMAGED
	)
	zeros.resize(ShareCode.MOST_BYTES)
	assert_int(ShareCode.read(ShareCode.sealed(ShareCode.SHELL, zeros)).problem).is_equal(
		ShareCode.Problem.DAMAGED
	)


func _hurt(good: PackedByteArray) -> PackedByteArray:
	var body: PackedByteArray = good.duplicate()
	for step: int in _dice.randi_range(1, 4):
		var at: int = _dice.randi_range(0, body.size() - 1)
		if _dice.randf() < 0.5:
			at = _dice.randi_range(0, mini(40, body.size() - 1))
		match _dice.randi_range(0, 3):
			0:
				body[at] = _dice.randi_range(0, 255)
			1:
				body[at] = 255
			2:
				body = body.slice(0, maxi(at, 1))
			3:
				body.insert(at, _dice.randi_range(0, 255))
	return body


func _assert_lawful(design: ShellDesign) -> void:
	assert_bool(design.is_empty()).is_false()
	assert_int(design.lower.size()).is_less_equal(design.half_capacity())
	assert_int(design.upper.size()).is_less_equal(design.half_capacity())
	assert_int(design.lower.size()).is_equal(design.lower_kinds.size())
	assert_int(design.upper.size()).is_equal(design.upper_kinds.size())
	for kind: int in design.kinds():
		assert_bool(StarKind.is_valid(kind)).is_true()
	for point: Vector3 in design.positions():
		assert_bool(point.is_finite() and point.length() <= ShareReader.FARTHEST).is_true()
	assert_int(design.inner_at.size()).is_less_equal(InnerShells.MOST[design.casing])


func _shell(id: String) -> ShellDesign:
	return PlanPacker.pack(KnownPlans.of(id), Wishes.find(id)).design


func _nested() -> ShellDesign:
	var kind: int = StarKind.pack(StarFamilies.Id.WILLOW, StarColours.Id.GOLD)
	var design: ShellDesign = ShellDesign.ball(Casings.Id.EIGHT, kind, 150)
	design.charge = 0.613
	design.fuse = 0.37
	design.inner = ShellDesign.ball(Casings.Id.THREE, kind, 40)
	for place: Vector3 in [Vector3(0.4, 0.0, 0.2), Vector3(-0.45, 0.0, 0.0)]:
		design.inner_at.append(place)
	return design


func _night(story: String = "") -> OpenNight:
	var night: OpenNight = OpenNight.new()
	night.place = Shows.Place.HILL
	if not story.is_empty():
		night.belongs_to(story)
	night.length = 3
	night.mortars = 7
	night.season = 1
	var box: Array[Recipe] = TownStock.recipes()
	box.append(Recipe.new("", _nested(), 0.0))
	var board: ShowProgramme = night.programme()
	for index: int in 40:
		board.add(index % box.size(), 1.0 + float(index) * 2.5, index % 7, 1 + 2 * (index % 3))
	night.take(board, box)
	return night
