class_name GameConfig
extends RefCounted
## Ids that belong to the outside world: stores, achievements, languages.

## Used for file names and logs. Lower snake case.
const GAME_ID: String = "skybloom"

## Steam app id of the full game. 480 is Valve's public test app (Spacewar) until the own
## app exists.
const STEAM_APP_ID: int = STEAM_TEST_APP
const STEAM_TEST_APP: int = 480

## Steam DLC app ids by the id used in game code. No DLC is planned yet.
const DLC_APP_IDS: Dictionary[String, int] = {}

## Achievement and stat api names exactly as created in Steamworks.
const ACHIEVEMENT_FIRST_BLOOM: String = "ACH_FIRST_BLOOM"
const ACHIEVEMENT_FIRST_SHOW: String = "ACH_FIRST_SHOW"
const STAT_SHELLS_LAUNCHED: String = "stat_shells_launched"

const SUPPORTED_LOCALES: PackedStringArray = ["en", "sk"]


## False as long as there is no store page of our own to send anybody to.
static func has_own_app() -> bool:
	return STEAM_APP_ID != STEAM_TEST_APP
