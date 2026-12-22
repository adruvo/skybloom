class_name WeekPlayer
extends RefCounted
## Plays the story from the menu on with real input, as many evenings as asked. The shells
## it packs are the ones the solver found, so it also proves that a hand can make them. It
## cannot say whether that is fun.

## Crowns the bot keeps for the stars of the next evening.
const RESERVE: int = 190

## Seconds after which the credits have to be over.
const CREDITS_LAST: float = 240.0

## How many evenings to play from the first one.
var evenings: int = Calendar.WEEK
var eyes: PlayerEyes

var _hands: PlayerHands
var _bench: BenchPlayer
var _show: ShowPlayer


func _init(hands: PlayerHands, shot: Callable) -> void:
	_hands = hands
	eyes = PlayerEyes.new(hands, shot)
	_bench = BenchPlayer.new(eyes)
	_show = ShowPlayer.new(eyes)


func play() -> void:
	# A new story begins on evening 0, a story that goes on somewhere later.
	for evening: int in range(eyes.campaign().evening, evenings):
		var began: int = Time.get_ticks_msec()
		await _evening(evening)
		if not eyes.is_fine():
			return
		var seconds: int = roundi(float(Time.get_ticks_msec() - began) * 0.001)
		var story: Campaign = eyes.campaign()
		var numbers: Array = [evening + 1, story.money, story.reputation, seconds]
		print("EVENING %d: %d crowns, name %d, %d s" % numbers)
		if evening + 1 < evenings and not Calendar.show_of(evening).is_empty():
			await _hands.click_button(eyes.game(), "WEEK_NEXT")
	if evenings == Calendar.size():
		await _ending()


func _evening(evening: int) -> void:
	var begun: Callable = func() -> bool:
		return eyes.campaign().evening == evening and not SceneRouter.is_transitioning
	if not await _hands.until(begun, PlayerEyes.PATIENCE):
		eyes.fail("evening %d never came" % (evening + 1))
		return
	if eyes.campaign().phase == Campaign.Phase.PAGE:
		await _hands.wait(2.2)
		await eyes.shot.call("page_%d" % (evening + 1))
		await _hands.key(KEY_ENTER)
	if not Calendar.show_of(evening).is_empty():
		if eyes.campaign().phase != Campaign.Phase.WEEK_END:
			await _show.play()
		return
	if eyes.campaign().phase != Campaign.Phase.SHOP:
		for visit: int in range(eyes.campaign().visit, Calendar.visits(evening).size()):
			await _visit(visit)
			if not eyes.is_fine():
				return
	await _shop(evening)


func _visit(visit: int) -> void:
	if eyes.campaign().phase == Campaign.Phase.REACTION:
		await _react(eyes.campaign().wish().id.to_lower())
		return
	if eyes.campaign().phase != Campaign.Phase.BENCH:
		await _listen(visit)
	var name: String = eyes.campaign().wish().id.to_lower()
	await _bench.pack(name)
	if eyes.is_fine():
		await _react(name)


func _listen(visit: int) -> void:
	await eyes.expect(Campaign.Phase.VISIT)
	var name: String = eyes.campaign().wish().id.to_lower()
	await _hands.wait(1.6)
	await eyes.shot.call(name + "_visit")
	var turn: int = 0
	while eyes.campaign().phase == Campaign.Phase.VISIT and turn < 20:
		turn += 1
		# Alternate the devices: every one has to work.
		if visit == 0:
			await _hands.key(KEY_ENTER)
		else:
			await _hands.pad(JOY_BUTTON_A)
		await _hands.wait(0.15)


func _react(name: String) -> void:
	await eyes.expect(Campaign.Phase.REACTION)
	await _hands.wait(0.3)
	await eyes.flight(name + "_flight")
	var speech: SpeechBox = null
	var waited: float = 0.0
	while speech == null and waited < PlayerEyes.PATIENCE:
		await _hands.wait(0.1)
		waited += 0.1
		speech = _find_speech()
	await _hands.wait(1.7)
	await eyes.shot.call(name + "_reaction")
	var story: Campaign = eyes.campaign()
	var verdict: Verdict = story.verdicts[story.wish().id]
	print("PLAYED %s: %.2f %s" % [name, verdict.total, Verdict.Mood.keys()[verdict.mood()]])
	if verdict.mood() != Verdict.Mood.MOVED:
		eyes.fail("%s was only %.2f" % [name, verdict.total])
	var turn: int = 0
	while story.phase == Campaign.Phase.REACTION and turn < 40:
		turn += 1
		if speech.current_line().ends_with("LEAVE") and not speech.is_speaking():
			await eyes.shot.call(name + "_verdict")
		await _hands.key(KEY_ENTER)
		await _hands.wait(0.1)


## The last page, the people who are only passing, and every shell once more.
func _ending() -> void:
	await _hands.key(KEY_ENTER)
	await eyes.expect(Campaign.Phase.ENDING)
	await _hands.wait(3.0)
	await eyes.shot.call("ending_page")
	await _hands.key(KEY_ENTER)
	var turn: int = 0
	while eyes.campaign().phase == Campaign.Phase.ENDING and turn < 60:
		turn += 1
		await _hands.wait(1.2)
		await eyes.shot.call("ending_%d" % turn)
		await _hands.key(KEY_ENTER)
	await eyes.expect(Campaign.Phase.CREDITS)
	var waited: float = 0.0
	while _find_leave() == null and waited < CREDITS_LAST:
		await _hands.wait(15.0)
		waited += 15.0
		await eyes.shot.call("credits_%d" % roundi(waited))
	if _find_leave() == null:
		eyes.fail("the credits never end")


func _find_leave() -> Button:
	for button: Button in eyes.game().stage.find_children("*", "Button", true, false):
		if button.text == "PAUSE_TO_MENU":
			return button
	return null


func _shop(evening: int) -> void:
	await eyes.expect(Campaign.Phase.SHOP)
	await _hands.wait(1.5)
	await _hands.key(KEY_RIGHT)
	await _hands.wait(0.6)
	await eyes.shot.call("shop_%d" % (evening + 1))
	await _treat_yourself(evening)
	await _hands.click_button(eyes.game(), "SHOP_LEAVE")


## Buys something for the workshop as soon as enough is left for the next evening.
func _treat_yourself(evening: int) -> void:
	var story: Campaign = eyes.campaign()
	var shelf: Till.Shelf = Till.Shelf.GOODS
	for comfort: int in Goods.on_sale(evening, story.goods):
		if not Till.is_trusted(story, shelf, comfort):
			continue
		if story.money - Till.price(story, Till.Shelf.GOODS, comfort) < RESERVE:
			continue
		var view: StoreView = eyes.game().stage.get_child(0)
		view.good_of(comfort, shelf).grab_focus()
		await _hands.wait(0.9)
		await eyes.shot.call("comfort_%s" % Goods.name_of(comfort).to_lower())
		await _hands.key(KEY_ENTER)
		await _hands.wait(0.8)
		if not story.goods.has(Goods.name_of(comfort)):
			eyes.fail("the store kept the money and the %s" % Goods.name_of(comfort))


func _find_speech() -> SpeechBox:
	var found: Array[Node] = eyes.game().stage.find_children("*", "SpeechBox", true, false)
	return null if found.is_empty() else found[0] as SpeechBox
