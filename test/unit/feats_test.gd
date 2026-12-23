extends GdUnitTestSuite
## What Steam may remember: every feat can be done, belongs to what somebody did, and is written
## down for the store.

const CRAFT: Dictionary[String, String] = {
	Feats.HEART: "ADA_SCHOOL",
	Feats.SPIRAL: "ADA_JONAS",
	Feats.LETTER: "RASMUS_NAME",
	Feats.NO_MOULD: "ANSELM_CLOCK",
	Feats.FROM_BEHIND: "INES_BEHIND",
	Feats.DOLL: "SIGNE_EGGS",
	Feats.THOUSAND: "CASIMIR_THOUSAND",
	Feats.TWELVE_INCH: "HOLM_TWELVE",
	Feats.WHISPER: "SIGNE_SHELTER",
	Feats.THUNDER: "ODA_FEET",
	Feats.TURNS: "TORVALD_SUN",
	Feats.WATER: "ANSELM_WILLOW",
	Feats.SIXTY: "LENE_SPEC",
	Feats.WHEEL: "ADA_PETALS",
}


func _of(id: String) -> PackedStringArray:
	var design: ShellDesign = PlanPacker.pack(KnownPlans.of(id), Wishes.find(id)).design
	var result: PackedStringArray = PackedStringArray()
	Feats.of_shell(result, Recipe.new(id, design, 1.0))
	return result


func test_every_feat_of_the_bench_is_somebodys_wish() -> void:
	for feat: String in CRAFT:
		assert_array(Array(_of(CRAFT[feat]))).override_failure_message(feat).contains([feat])
	assert_array(Array(_of("TWINS_RACE"))).not_contains([Feats.FROM_BEHIND, Feats.LETTER])


func test_a_story_gives_what_was_done_in_it() -> void:
	var story: Campaign = Campaign.new()
	assert_array(Array(Feats.earned(story))).is_empty()
	for show: String in Shows.TABLE:
		story.shows[show] = Feats.GREAT_SCORE - 1
	assert_array(Array(Feats.earned(story))).contains_exactly_in_any_order(
		[Feats.FIRST_SHOW, Feats.AUTUMN, Feats.WINTER, Feats.SPRING, Feats.SUMMER, Feats.SIX_PLACES]
	)


func test_the_open_bay_gives_the_rest_to_whoever_missed_it() -> void:
	var bay: OpenBay = OpenBay.new()
	assert_array(Array(Feats.earned(bay))).is_equal([Feats.OPEN_BAY])
	bay.recipes = Shells.recipes(3)
	for place: Shows.Place in Shows.Place.values():
		bay.plan_show()
		bay.change_night(place, 1, 5, 3)
		for shell: int in 3:
			bay.programme.add(shell, 6.0 + float(shell) * 2.0, shell)
		bay.go_on()
		var run: ShowRun = ShowRun.new(bay.programme, bay.show_recipes(), true)
		var on_time: PackedFloat32Array = PackedFloat32Array()
		on_time.resize(3)
		run.recall(bay.programme, on_time)
		run.time = run.dark_at()
		bay.finish_show(run)
		if place != Shows.Place.HILL:
			bay.go_on()
	var got: Array = Array(Feats.earned(bay))
	assert_array(got).contains([Feats.SIX_PLACES, Feats.BY_HAND, Feats.ANSWER, Feats.THREE_HORNS])
	assert_array(Array(Feats.earned(OpenBay.open(bay.to_dict(), false)))).contains(
		[Feats.SIX_PLACES]
	)


func test_a_composed_midsummer_can_reach_the_great_score() -> void:
	var story: Campaign = LastShow.story()
	story.evening = Calendar.evening_of("MIDSUMMER")
	story.programme = story.new_programme()
	ShowComposer.compose(story.programme, story.show_recipes())
	var score: int = Excitement.of(story.programme, story.show_recipes()).score
	assert_int(score).is_greater_equal(Feats.GREAT_SCORE)


func test_the_store_knows_every_one_of_them() -> void:
	var file: FileAccess = FileAccess.open("res://store/achievements.csv", FileAccess.READ)
	var head: PackedStringArray = file.get_csv_line()
	var ids: PackedStringArray = PackedStringArray()
	while not file.eof_reached():
		var row: PackedStringArray = file.get_csv_line()
		if row.size() < head.size():
			continue
		ids.append(row[0])
		for text: String in row:
			assert_str(text).override_failure_message(row[0]).is_not_empty()
	assert_array(Array(ids)).is_equal(Array(Feats.ALL))
	for locale: String in GameConfig.SUPPORTED_LOCALES:
		assert_bool(head.has("name_" + locale)).is_true()
