class_name Season
extends RefCounted
## What the weather does to the bay, evening by evening. It follows the story: the twins ask for
## snow, and it comes; a week later the ferry stops for the ice.

## Evenings count from 0, as in Calendar.
const SNOW_LIES: int = 15
const ICE_LIES: int = 16
## In the first week of spring snow only lies in the shade and the ice has gone.
const THAW: int = 24
const LAST_SNOW: float = 0.18
const SPRING: int = 28
const FIRST_FLAKES: float = 0.25
const FRESH_SNOW: float = 0.7
## How green the hills are when the snow has gone, and the evening on which they are as green as
## they get.
const FIRST_GREEN: float = 0.35
const SUMMER: int = 40
## Chairs on the pier for a show, and at Midsummer.
const FEW_CHAIRS: int = 12
const ALL_CHAIRS: int = 100
const NIGHT_OF_CHAIRS: String = "MIDSUMMER"
const ASKED_FOR_SNOW: String = "TWINS_SNOW"


## 0 autumn, 1 everything is white.
static func snow(story: Campaign) -> float:
	var evening: int = story.weather_evening()
	var asked: Verdict = story.verdicts.get(ASKED_FOR_SNOW)
	if evening < SNOW_LIES and asked != null and asked.mood() == Verdict.Mood.MOVED:
		return FIRST_FLAKES
	return snow_on(evening)


## What lies there whether somebody has asked for it or not.
static func snow_on(evening: int) -> float:
	if evening >= THAW:
		return LAST_SNOW if evening < SPRING else 0.0
	if evening >= ICE_LIES:
		return 1.0
	return FRESH_SNOW if evening >= SNOW_LIES else 0.0


## 0 the brown grass of autumn and winter, 1 the hills of Midsummer.
static func green(story: Campaign) -> float:
	var evening: int = story.weather_evening()
	if evening < THAW:
		return 0.0
	return clampf(remap(evening, THAW, SUMMER, FIRST_GREEN, 1.0), 0.0, 1.0)


## How many chairs the town has carried onto the pier. The hundred still stand there in the
## morning.
static func chairs(story: Campaign) -> int:
	if not story.is_open_bay() and story.show_id() == NIGHT_OF_CHAIRS:
		return ALL_CHAIRS
	return FEW_CHAIRS if story.phase in Beacon.SHOW_NIGHT else 0


## 0 open water, 1 ice on both sides of the channel.
static func ice(story: Campaign) -> float:
	return ice_on(story.weather_evening())


static func ice_on(evening: int) -> float:
	return 1.0 if evening >= ICE_LIES and evening < THAW else 0.0
