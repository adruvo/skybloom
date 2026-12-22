class_name BenchStep
extends RefCounted
## One step of the craft: what the hand does while it lasts. Subclasses override what they
## need. They change the shell only through BenchState.

var view: BenchView


func _init(bench: BenchView) -> void:
	view = bench


## Camera place, see CameraRig.
func shot() -> String:
	return "bench"


## Key of the one line that says what to do.
func help_key() -> String:
	return ""


## What the hand reads off at this moment: how much, how many, or why not. Already translated.
func reads() -> String:
	return ""


## True when the use button is held for the work, not tapped.
func is_held() -> bool:
	return false


## True when the hand is over the work itself, so it takes nothing that lies behind it.
func is_over_work() -> bool:
	return false


func enter() -> void:
	pass


func leave() -> void:
	pass


## The shell changed.
func refresh() -> void:
	pass


## Every frame.
func hover(_delta: float) -> void:
	pass


func press() -> void:
	pass


## Every frame while the use button is down.
func hold(_delta: float) -> void:
	pass


func release() -> void:
	pass


## Other input. True when used.
func handle(_event: InputEvent) -> bool:
	return false
