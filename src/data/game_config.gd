class_name GameConfig
extends RefCounted
## Ids that belong to the outside world: stores and languages. Achievements are in Feats.

## Used for file names and logs. Lower snake case.
const GAME_ID: String = "skybloom"

## Steam app id of the full game. 480 is Valve's public test app (Spacewar) until the own
## app exists.
const STEAM_APP_ID: int = STEAM_TEST_APP
const STEAM_TEST_APP: int = 480

## Steam DLC app ids by the id used in game code. No DLC is planned yet.
const DLC_APP_IDS: Dictionary[String, int] = {}

## Languages of the game, each with the name it gives itself.
const LOCALE_NAMES: Dictionary[String, String] = {
	"en": "English",
	"sk": "Slovenčina",
	"de": "Deutsch",
	"fr": "Français",
	"es": "Español (España)",
	"pt_BR": "Português (Brasil)",
}
const SUPPORTED_LOCALES: PackedStringArray = ["en", "sk", "de", "fr", "es", "pt_BR"]


## False as long as there is no store page of our own to send anybody to.
static func has_own_app() -> bool:
	return STEAM_APP_ID != STEAM_TEST_APP
