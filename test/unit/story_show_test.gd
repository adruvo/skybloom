extends GdUnitTestSuite
## The shows of the story stay whole: what flew, from where, how well it was fired.

const EARLY: float = -0.2


## A story at its first show with three shells of its own. The fifth of the night is of the town.
func _story() -> Campaign:
	var story: Campaign = Campaign.new()
	story.recipes = Shells.recipes(3)
	story.evening = Calendar.evening_of("FIRST_LIGHT")
	story.go_on()
	story.programme.add(0, 8.0, 0, 1)
	story.programme.add(1, 12.0, 1, 3)
	story.programme.add(5, 14.5, 2, 1)
	return story


## Fires the first shell a little early, the second one never, and the rest on time.
func _play(story: Campaign, by_hand: bool) -> void:
	story.go_on()
	var run: ShowRun = ShowRun.new(story.programme, story.show_recipes(), by_hand)
	while not run.is_over():
		run.step(0.01)
		var next: ShowRun.Shot = run.next()
		if not by_hand or next == null:
			continue
		var number: int = run.shots.find(next)
		if number != 1 and run.time >= next.due + (EARLY if number == 0 else 0.0):
			run.fire()
	story.finish_show(run)


func _stored(story: Campaign) -> Campaign:
	var data: Dictionary = JSON.parse_string(JSON.stringify(story.to_dict()))
	return Campaign.from_dict(data)


func test_a_show_is_kept_as_it_was_played() -> void:
	var story: Campaign = _story()
	_play(story, true)
	var show: StoryShow = _stored(story).kept["FIRST_LIGHT"]
	assert_int(show.night.place).is_equal(Shows.place("FIRST_LIGHT"))
	assert_float(show.night.programme().seconds).is_equal(60.0)
	assert_int(show.night.mortars).is_equal(3)
	assert_int(show.night.weather_evening()).is_equal(story.evening)
	assert_int(show.score).is_equal(story.show_score)
	assert_bool(show.by_hand).is_true()
	assert_int(show.hits).is_equal(2)
	assert_int(show.presses()).is_equal(3)
	assert_str(show.title_key()).is_equal("SHOW_FIRST_LIGHT_TITLE")


func test_it_flies_again_the_way_the_hand_sent_it() -> void:
	var story: Campaign = _story()
	_play(story, true)
	var before: ShowTape = story.tape
	var again: ShowTape = _stored(story).kept["FIRST_LIGHT"].tape()
	assert_int(again.shots.size()).is_equal(before.shots.size())
	for index: int in before.shots.size():
		assert_float(again.shots[index].at).is_equal_approx(before.shots[index].at, 0.02)
		assert_int(again.shots[index].mortar).is_equal(before.shots[index].mortar)
		assert_int(again.shots[index].volley).is_equal(before.shots[index].volley)
	assert_int(_stored(story).kept["FIRST_LIGHT"].run().hits()).is_equal(2)


func test_the_board_alone_is_kept_too() -> void:
	var story: Campaign = _story()
	_play(story, false)
	var show: StoryShow = _stored(story).kept["FIRST_LIGHT"]
	assert_bool(show.by_hand).is_false()
	assert_float(show.tape().ends_at()).is_equal_approx(story.tape.ends_at(), 0.001)


func test_another_try_takes_its_place() -> void:
	var story: Campaign = _story()
	_play(story, false)
	story.plan_again()
	assert_dict(story.kept).is_empty()
	story.programme.add(2, 20.0, 0, 5)
	_play(story, false)
	assert_int(story.kept.size()).is_equal(1)
	assert_int(story.kept["FIRST_LIGHT"].presses()).is_equal(4)


func test_shells_are_named_and_not_copied() -> void:
	var story: Campaign = _story()
	_play(story, true)
	var stored: Dictionary = story.kept["FIRST_LIGHT"].to_dict(story.recipes)
	assert_array(Fields.list(stored, "shells")).contains_exactly(["0", "1", TownStock.ids()[2]])
	assert_int(JSON.stringify(stored).length()).is_less(400)


func test_a_story_from_before_still_knows_its_last_show() -> void:
	var story: Campaign = _story()
	_play(story, true)
	var old: Dictionary = story.to_dict()
	old.erase("kept_shows")
	var show: StoryShow = Campaign.from_dict(old).kept["FIRST_LIGHT"]
	assert_int(show.presses()).is_equal(3)
	assert_int(show.hits).is_equal(2)
	assert_array(Array(show.late)).is_empty()
	assert_int(show.tape().shots.size()).is_equal(3)
	story.go_on()
	story.go_on()
	old = story.to_dict()
	old.erase("kept_shows")
	assert_dict(Campaign.from_dict(old).kept).is_empty()
	assert_int(Campaign.from_dict(old).shows["FIRST_LIGHT"]).is_equal(show.score)


func test_damaged_shows_are_missing_and_nothing_else() -> void:
	var story: Campaign = _story()
	_play(story, true)
	story.go_on()
	story.go_on()
	for damage: Dictionary in [
		{"shells": ["99"]},
		{"shells": ["NOBODY"]},
		{"cues": 3},
		{"cues": [[7, 1.0, 0, 1]]},
	]:
		var data: Dictionary = story.to_dict()
		Fields.table(Fields.table(data, "kept_shows"), "FIRST_LIGHT").merge(damage, true)
		assert_dict(Campaign.from_dict(data).kept).is_empty()
	var odd: Dictionary = story.to_dict()
	Fields.table(Fields.table(odd, "kept_shows"), "FIRST_LIGHT").merge(
		{"late": [1], "hits": 900, "mortars": 90, "reload": -1, "score": 1000}, true
	)
	var show: StoryShow = Campaign.from_dict(odd).kept["FIRST_LIGHT"]
	assert_int(show.hits).is_equal(3)
	assert_int(show.night.mortars).is_equal(Shows.MOST_MORTARS)
	assert_float(show.night.reload).is_equal(ShowProgramme.LEAST_RELOAD)
	assert_int(show.score).is_equal(100)
	assert_array(Array(show.late)).is_empty()


func test_they_hang_in_the_bay_beside_the_own_ones() -> void:
	var story: Campaign = _story()
	_play(story, true)
	var bay: OpenBay = OpenBay.open(OpenBay.opened_by(story, {}), false)
	assert_int(bay.story_shows().size()).is_equal(1)
	assert_bool(bay.has_lost_shows()).is_false()
	assert_array(bay.book.nights).is_empty()
	var again: OpenBay = OpenBay.open(bay.to_dict(), false)
	assert_int(again.story_shows()[0].score).is_equal(story.show_score)
	again.hang(again.story_shows()[0].night)
	again.plan_show()
	assert_int(again.programme.cues.size()).is_equal(3)
	assert_str(again.night.story).is_empty()
	assert_int(again.night.season).is_equal(0)


func test_a_bay_from_before_says_that_shows_are_missing() -> void:
	var story: Campaign = _story()
	_play(story, false)
	var old: Dictionary = OpenBay.opened_by(story, {})
	var legacy: Dictionary = Fields.table(old, "story")
	legacy.erase("kept_shows")
	assert_bool(OpenBay.lacks_shows(old)).is_true()
	assert_bool(OpenBay.open(old, false).has_lost_shows()).is_true()
	legacy.erase("shows")
	assert_bool(OpenBay.open(old, false).has_lost_shows()).is_true()
	assert_bool(OpenBay.lacks_shows({})).is_false()
	assert_bool(OpenBay.new().has_lost_shows()).is_false()


func test_the_largest_night_fits_on_a_board_of_the_bay() -> void:
	var story: Campaign = LastShow.story()
	for id: String in Shows.TABLE:
		var board: ShowProgramme = Shows.programme(id)
		board.mortars = Shows.MOST_MORTARS
		board.reload = ShowProgramme.LEAST_RELOAD
		ShowComposer.compose(board, story.show_recipes())
		var night: OpenNight = OpenNight.new()
		night.belongs_to(id)
		night.mortars = board.mortars
		night.reload = board.reload
		night.take(board, story.show_recipes())
		var own: OpenNight = night.as_own()
		var free: ShowProgramme = own.programme()
		for cue: ShowProgramme.Cue in night.cues:
			assert_object(free.add(cue.recipe, cue.at, cue.mortar, cue.volley)).is_not_null()
		var sent: ShareCode = ShareCode.read(ShareCode.of_show(night))
		assert_int(sent.problem).is_equal(ShareCode.Problem.NONE)
		assert_str(sent.show.story).is_equal(id)
		assert_int(sent.show.cues.size()).is_equal(night.cues.size())
		assert_float(sent.show.programme().seconds).is_equal(board.seconds)


func test_no_keepsake_loads_faster_than_a_code_may_say() -> void:
	var all: Dictionary[String, Verdict] = {}
	for id: String in Wishes.ids():
		all[id] = Verdict.new()
	var fastest: float = Keepsakes.total(all, Keepsakes.Effect.FASTER_RELOAD)
	assert_float(ShowProgramme.RELOAD - fastest).is_equal(ShowProgramme.LEAST_RELOAD)
