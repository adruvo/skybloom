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
const ASKED_FOR_SNOW: String = "TWINS_SNOW"


## 0 autumn, 1 everything is white.
static func snow(story: Campaign) -> float:
	if story.weather_evening() >= THAW:
		return LAST_SNOW if story.weather_evening() < SPRING else 0.0
	if story.weather_evening() >= ICE_LIES:
		return 1.0
	if story.weather_evening() >= SNOW_LIES:
		return FRESH_SNOW
	var asked: Verdict = story.verdicts.get(ASKED_FOR_SNOW)
	if asked != null and asked.mood() == Verdict.Mood.MOVED:
		return FIRST_FLAKES
	return 0.0


## 0 open water, 1 ice on both sides of the channel.
static func ice(story: Campaign) -> float:
	return 1.0 if story.weather_evening() >= ICE_LIES and story.weather_evening() < THAW else 0.0
