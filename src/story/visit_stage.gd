class_name VisitStage
extends Stage
## Somebody at the hatch tells what they wish for.

var _speech: SpeechBox


func _begin() -> void:
	var wish: Wish = campaign.wish()
	world.disperse_crowd()
	world.welcome(wish.person)
	world.customer.relax()
	world.go("hatch")
	Audio.play_sfx(&"door_bell")
	add_status()
	_speech = SpeechBox.new()
	_speech.line_started.connect(world.customer.talk.bind(true))
	_speech.line_ended.connect(world.customer.talk.bind(false))
	_speech.finished.connect(campaign.go_on)
	Ui.place(self, _speech, Ui.MIDDLE, Ui.END, 44)
	var lines: PackedStringArray = PackedStringArray()
	for part: String in ["L1", "L2", "L3", "ASK"]:
		lines.append(wish.text_key(part))
	_speech.say(person_key(wish.person), lines)
	Juice.fade_in(_speech, 0.4)


static func person_key(id: String) -> String:
	return "PERSON_%s" % id.to_upper()


func _exit_tree() -> void:
	if world.customer != null:
		world.customer.talk(false)
