class_name ShowWords
extends RefCounted
## A kept show in words, for the bay and for the notebook.


## "The Hill  -  Hill, 100 seconds, 204 shells"
static func line(night: OpenNight) -> String:
	return "%s  -  %s" % [TranslationServer.translate(night.name_key()), facts(night)]


static func facts(night: OpenNight) -> String:
	var board: ShowProgramme = night.programme()
	board.cues = night.cues
	var place: String = TranslationServer.translate(OpenNight.PLACE_KEYS[night.place])
	var words: String = TranslationServer.translate("BAY_NIGHT_LINE")
	return words % [place, int(board.seconds), board.shells()]


## "78 of 100. By your hand: 40 of 52 on time."
static func evening(show: StoryShow) -> String:
	var result: String = TranslationServer.translate("RESULT_SCORE") % show.score
	if show.by_hand:
		var words: String = TranslationServer.translate("BAY_BY_HAND")
		result += ". " + words % [show.hits, show.presses()]
	return result
