extends GdUnitTestSuite


func test_defaults_are_current_version() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	assert_int(SaveMigrations.version_of(data)).is_equal(SaveMigrations.CURRENT_VERSION)
	assert_bool(SaveMigrations.can_migrate(data)).is_true()
	assert_dict(Fields.table(data, "story")).is_empty()


func test_version_of_handles_json_numbers_and_garbage() -> void:
	assert_int(SaveMigrations.version_of({"version": 2.0})).is_equal(2)
	assert_int(SaveMigrations.version_of({"version": 2})).is_equal(2)
	assert_int(SaveMigrations.version_of({"version": 2.5})).is_equal(0)
	assert_int(SaveMigrations.version_of({"version": "3"})).is_equal(0)
	assert_int(SaveMigrations.version_of({})).is_equal(0)


func test_current_version_is_kept_and_missing_keys_filled() -> void:
	var source: Dictionary = {"version": 1.0, "extra": "kept"}
	var data: Dictionary = SaveMigrations.migrate(source)
	assert_str(str(data["extra"])).is_equal("kept")
	assert_bool(data.has("story")).is_true()
	assert_bool(source.has("story")).is_false()


func test_unknown_versions_are_rejected() -> void:
	assert_dict(SaveMigrations.migrate({"version": 99})).is_empty()
	assert_dict(SaveMigrations.migrate({"version": 0})).is_empty()
	assert_dict(SaveMigrations.migrate({"story": {}})).is_empty()
	assert_bool(SaveMigrations.can_migrate({"version": 99})).is_false()


func test_v1_shows_become_single_shells() -> void:
	var show: Dictionary = {"cues": [[0, 8.0, 1], [2, 9.5, 0]]}
	var old: Dictionary = {"version": 1, "story": {"programme": show}}
	var story: Dictionary = Fields.table(SaveMigrations.migrate(old), "story")
	var programme: ShowProgramme = ShowProgramme.new(60.0, 3, 10, 10)
	programme.read(Fields.table(story, "programme"), 3)
	assert_int(programme.cues.size()).is_equal(2)
	assert_int(programme.shells()).is_equal(2)
	assert_str(str(show)).is_equal(str({"cues": [[0, 8.0, 1], [2, 9.5, 0]]}))


func test_v2_keeps_its_volleys() -> void:
	var text: String = FileAccess.get_file_as_string("res://test/fixtures/saves/v2.json")
	var stored: Dictionary = JSON.parse_string(text)
	var story: Campaign = Campaign.from_dict(Fields.table(SaveMigrations.migrate(stored), "story"))
	assert_int(story.programme.cues.size()).is_equal(3)
	assert_int(story.programme.shells()).is_equal(9)


func test_v2_stars_keep_their_colours() -> void:
	var text: String = FileAccess.get_file_as_string("res://test/fixtures/saves/v2.json")
	var stored: Dictionary = JSON.parse_string(text)
	var story: Campaign = Campaign.from_dict(Fields.table(SaveMigrations.migrate(stored), "story"))
	var kind: int = story.recipes[0].design.lower_kinds[0]
	assert_int(kind).is_equal(StarKind.pack(StarFamilies.Id.PEONY, StarColours.Id.AMBER))
	assert_int(story.stock.star_count(kind)).is_greater(0)


func test_v3_opens_as_it_was_saved() -> void:
	var text: String = FileAccess.get_file_as_string("res://test/fixtures/saves/v3.json")
	var stored: Dictionary = JSON.parse_string(text)
	var story: Campaign = Campaign.from_dict(Fields.table(SaveMigrations.migrate(stored), "story"))
	assert_int(story.phase).is_equal(Campaign.Phase.BENCH)
	assert_str(story.wish().id).is_equal("MARTA_SHOP")
	assert_int(story.bench.old_stars).is_greater(0)
	assert_int(story.shows["FIRST_LIGHT"]).is_greater(0)


func test_v3_gets_an_empty_room_and_v4_keeps_its_comforts() -> void:
	var old: Dictionary = {"version": 3, "story": {"evening": 6}}
	var story: Dictionary = Fields.table(SaveMigrations.migrate(old), "story")
	assert_array(Fields.list(story, "comforts")).is_empty()
	var text: String = FileAccess.get_file_as_string("res://test/fixtures/saves/v4.json")
	var stored: Dictionary = JSON.parse_string(text)
	var read: Campaign = Campaign.from_dict(Fields.table(SaveMigrations.migrate(stored), "story"))
	assert_array(Array(read.goods)).contains_exactly(["GERANIUM", "KETTLE"])


func test_old_stories_know_the_bench_and_v5_keeps_what_was_learned() -> void:
	var old: Dictionary = {"version": 4, "story": {"evening": 6}}
	var known: Campaign = Campaign.from_dict(Fields.table(SaveMigrations.migrate(old), "story"))
	for lesson: int in BenchCoach.Lesson.size():
		assert_bool(known.coach.knows(lesson as BenchCoach.Lesson)).is_true()
	var text: String = FileAccess.get_file_as_string("res://test/fixtures/saves/v5.json")
	var stored: Dictionary = JSON.parse_string(text)
	var read: Campaign = Campaign.from_dict(Fields.table(SaveMigrations.migrate(stored), "story"))
	assert_bool(read.coach.knows(BenchCoach.Lesson.STAR)).is_true()
	assert_bool(read.coach.knows(BenchCoach.Lesson.WHEEL)).is_false()


func test_the_open_bay_came_with_v6() -> void:
	var old: Dictionary = {"version": 5, "story": {"evening": 6}}
	assert_dict(Fields.table(SaveMigrations.migrate(old), "bay")).is_empty()
	var text: String = FileAccess.get_file_as_string("res://test/fixtures/saves/v6.json")
	var stored: Dictionary = JSON.parse_string(text)
	var kept: Dictionary = Fields.table(SaveMigrations.migrate(stored), "bay")
	var bay: OpenBay = OpenBay.open(kept, false)
	assert_int(bay.recipes[0].title).is_equal(17)
	assert_array(bay.met).contains_exactly([2950])


func test_shows_are_kept_whole_since_v7() -> void:
	var text: String = FileAccess.get_file_as_string("res://test/fixtures/saves/v6.json")
	var old: Dictionary = JSON.parse_string(text)
	var before: Dictionary = SaveMigrations.migrate(old)
	assert_dict(Campaign.from_dict(Fields.table(before, "story")).kept).is_empty()
	assert_array(OpenBay.open(Fields.table(before, "bay"), false).story_shows()).is_empty()
	text = FileAccess.get_file_as_string("res://test/fixtures/saves/v7.json")
	var stored: Dictionary = JSON.parse_string(text)
	var read: Dictionary = SaveMigrations.migrate(stored)
	var show: StoryShow = Campaign.from_dict(Fields.table(read, "story")).kept["FIRST_LIGHT"]
	assert_int(show.hits).is_equal(2)
	assert_int(show.tape().shots.size()).is_equal(3)
	var bay: OpenBay = OpenBay.open(Fields.table(read, "bay"), false)
	assert_int(bay.story_shows().size()).is_equal(1)
	assert_bool(bay.has_lost_shows()).is_false()
