class_name Gesture
extends RefCounted
## How somebody is moved. Everyone has their own way: one salutes, one votes, one hides it.
## The wrist goes to a place near the face and the arm finds its own bend.

## [wrist from the neck, elbow leans to, sway of the hand, pace, head nods, head tilts]
const WAYS: Dictionary[String, Array] = {
	# The hand on the cheek.
	"marta": [Vector3(-0.185, 0.0, 0.16), Vector3(-1.0, -0.6, 0.1), 0.02, 2.2, 0.0, 0.12],
	# Both arms in the air, more than once.
	"twins": [Vector3(-0.29, 0.1, 0.08), Vector3(-1.0, -0.2, -0.2), 0.05, 9.0, -0.12, 0.0],
	# The hand goes to the chest and stays there. That is all.
	"edvin": [Vector3(-0.15, -0.1, 0.22), Vector3(-1.0, -0.9, 0.0), 0.0, 1.0, 0.13, 0.0],
	# Straightens her glasses, so that nobody sees her eyes.
	"ada": [Vector3(-0.11, 0.07, 0.2), Vector3(-1.0, -0.8, 0.3), 0.008, 5.0, 0.07, -0.05],
	# Holds his own lips.
	"anselm": [Vector3(-0.09, -0.02, 0.21), Vector3(-0.8, -1.0, 0.2), 0.006, 6.0, 0.1, 0.1],
	# A salute.
	"ines": [Vector3(-0.21, 0.2, 0.12), Vector3(-1.0, 0.1, 0.1), 0.0, 1.0, -0.06, 0.0],
	# Strokes the cat, for want of anything to say.
	"signe": [Vector3(-0.05, -0.17, 0.25), Vector3(-1.0, -0.2, 0.0), 0.045, 2.4, 0.2, 0.1],
	# Rubs the back of his neck.
	"holm": [Vector3(-0.2, 0.05, -0.02), Vector3(-1.0, 0.5, 0.3), 0.014, 5.0, 0.12, -0.14],
	# A fist, small, then he looks whether anybody saw it.
	"rasmus": [Vector3(-0.24, 0.02, 0.2), Vector3(-1.0, -0.8, -0.1), 0.05, 7.0, -0.04, 0.06],
	# Votes in favour.
	"birgit": [Vector3(-0.31, 0.27, 0.06), Vector3(-1.0, -0.6, 0.0), 0.0, 1.0, -0.05, 0.0],
	# The hand on the heart and a small bow.
	"casimir": [Vector3(-0.01, -0.13, 0.2), Vector3(-1.0, -0.2, 0.2), 0.0, 1.0, 0.17, -0.08],
	# The hat goes down over the eyes.
	"torvald": [Vector3(-0.25, 0.13, 0.2), Vector3(-1.0, 0.0, 0.1), 0.012, 3.0, 0.16, 0.0],
	# Counts something off on the fingers, and stops counting.
	"lene": [Vector3(-0.21, 0.0, 0.24), Vector3(-1.0, -0.8, 0.0), 0.03, 6.0, 0.05, 0.08],
	# Both feet on the ground, one arm at the sky.
	"oda": [Vector3(-0.33, 0.3, 0.12), Vector3(-1.0, -0.4, 0.0), 0.03, 3.0, -0.12, 0.0],
}

var nod: float
var tilt: float

var _wrist: Vector3
var _elbow: Vector3
var _sway: float
var _pace: float


func _init(who: String) -> void:
	var way: Array = WAYS[who]
	_wrist = way[0]
	_elbow = way[1]
	_sway = way[2]
	_pace = way[3]
	nod = way[4]
	tilt = way[5]


## Turns of the upper arm and the forearm that bring the wrist to its place. Shoulder and
## neck in the space of the body; upper and lower are the arm at rest, joint to joint.
func reach(
	shoulder: Vector3, neck: Vector3, upper: Vector3, lower: Vector3, time: float
) -> Array[Quaternion]:
	var sway: Vector3 = Vector3(0.4, 1.0, 0.3) * sin(time * _pace) * _sway
	var way: Vector3 = neck + _wrist + sway - shoulder
	var a: float = upper.length()
	var b: float = lower.length()
	var far: float = clampf(way.length(), absf(a - b) * 1.05, (a + b) * 0.98)
	var along: Vector3 = way.normalized()
	var aside: Vector3 = (_elbow - along * _elbow.dot(along)).normalized()
	var part: float = (a * a - b * b + far * far) / (2.0 * far)
	var elbow: Vector3 = along * part + aside * sqrt(maxf(a * a - part * part, 0.0))
	var arm: Quaternion = Quaternion(upper.normalized(), elbow.normalized())
	var rest: Vector3 = arm.inverse() * (along * far - elbow)
	return [arm, Quaternion(lower.normalized(), rest.normalized())]
