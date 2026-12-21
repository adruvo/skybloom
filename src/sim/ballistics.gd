class_name Ballistics
extends RefCounted
## The one formula a star follows, as a pure function of time (architecture decision 1).
##
## The text constants are the formula itself. tools/build_shaders.gd copies them into
## src/fireworks/shaders/ballistics.gdshaderinc for the graphics card; the functions below
## are the same lines for the analyser. A test evaluates the text and compares both.

const GRAVITY: Vector3 = Vector3(0.0, -9.8, 0.0)
## Steady breeze over the bay, metres per second.
const WIND: Vector3 = Vector3(1.6, 0.0, 0.35)
## Seconds a star takes to reach full light, and the share of its burn it fades over.
const LIGHT_UP: float = 0.05
const FADE_SHARE: float = 0.38

## Metres flown per metre per second of start speed after t seconds of drag k.
const REACH_TEXT: String = "(1.0 - exp(-k * t)) / k"
const POSITION_TEXT: String = "origin + velocity * reach + (GRAVITY / k + WIND) * (t - reach)"
const VELOCITY_TEXT: String = "(velocity - GRAVITY / k - WIND) * exp(-k * t) + GRAVITY / k + WIND"
const SWAY_ANGLE_TEXT: String = "6.2831853 * (hz * t + seed)"
const SWAY_TEXT: String = "vec3(sin(a), 0.3 * cos(2.0 * a), cos(a)) * size * min(t * 0.8, 1.0)"
const LIGHT_TEXT: String = (
	"smoothstep(ignite, ignite + LIGHT_UP, t)"
	+ " * (1.0 - smoothstep(end - FADE_SHARE * (end - ignite), end, t))"
)


static func reach(k: float, t: float) -> float:
	return (1.0 - exp(-k * t)) / k


static func position(origin: Vector3, velocity: Vector3, k: float, t: float) -> Vector3:
	var flown: float = reach(k, t)
	return origin + velocity * flown + (GRAVITY / k + WIND) * (t - flown)


static func velocity_at(velocity: Vector3, k: float, t: float) -> Vector3:
	return (velocity - GRAVITY / k - WIND) * exp(-k * t) + GRAVITY / k + WIND


static func sway(size: float, hz: float, seed: float, t: float) -> Vector3:
	var a: float = 6.2831853 * (hz * t + seed)
	return Vector3(sin(a), 0.3 * cos(2.0 * a), cos(a)) * size * minf(t * 0.8, 1.0)


## Share of full brightness at t for a star that lights at ignite and is gone at end.
static func light(ignite: float, end: float, t: float) -> float:
	return (
		smoothstep(ignite, ignite + LIGHT_UP, t)
		* (1.0 - smoothstep(end - FADE_SHARE * (end - ignite), end, t))
	)


## Start speed that makes a shell with drag k turn at the given height.
static func climb_speed(height: float, k: float) -> float:
	var low: float = 0.0
	var high: float = 400.0
	for step: int in 40:
		var middle: float = (low + high) * 0.5
		if climb_height(middle, k) < height:
			low = middle
		else:
			high = middle
	return high


static func climb_seconds(speed: float, k: float) -> float:
	return log(1.0 + speed * k / -GRAVITY.y) / k


static func climb_height(speed: float, k: float) -> float:
	var t: float = climb_seconds(speed, k)
	return position(Vector3.ZERO, Vector3.UP * speed, k, t).y
