class_name ShellBox
extends VBoxContainer
## The box with every shell there is: photographs on the board, and under them what can be done
## with the one that was picked. The sky next to it shows it at once.

signal sent(recipe: Recipe)
## The box or a name has changed.
signal changed

const WORDS_HIGH: float = 128.0

var cards: PlanCards
## What can be done here. The board adds what it can do on every page.
var actions: HFlowContainer = HFlowContainer.new()

var _bay: OpenBay
var _shells: Array[Recipe] = []
var _chosen: int = 0
var _name: Label = Ui.plain("", &"InkNameLabel", true)
var _about: Label = Ui.plain("", &"InkDimLabel", true)
var _pager: HBoxContainer = Ui.row(8)
var _page: Label = Ui.plain("", &"CorkLabel")
var _own: Array[Button] = []
var _single: Array[Button] = []


func _init(bay: OpenBay) -> void:
	_bay = bay
	_shells = bay.box()
	add_theme_constant_override("separation", 12)
	size_flags_vertical = Control.SIZE_EXPAND_FILL


func _ready() -> void:
	cards = PlanCards.new(_shells)
	cards.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cards.picked.connect(_pick)
	cards.draw.connect(_show_page)
	if not _shells.is_empty():
		var filter: ShellFilter = ShellFilter.new(_shells)
		filter.filtered.connect(cards.filter)
		add_child(filter)
	add_child(cards)
	_pager.alignment = BoxContainer.ALIGNMENT_CENTER
	_pager.add_child(Ui.button("<", cards.turn_page.bind(-1), &"PaperSmallButton"))
	_pager.add_child(_page)
	_pager.add_child(Ui.button(">", cards.turn_page.bind(1), &"PaperSmallButton"))
	add_child(_pager)
	var words: VBoxContainer = Ui.column(2)
	words.custom_minimum_size = Vector2(0.0, WORDS_HIGH)
	words.add_child(_name)
	words.add_child(_about)
	add_child(Ui.panel(&"SlipPanel", words))
	_add_actions()
	_show_chosen()


func focus_first() -> void:
	cards.grab_focus()


func chosen() -> Recipe:
	return _shells[_chosen] if _chosen < _shells.size() else null


func _add_actions() -> void:
	actions.add_theme_constant_override("h_separation", 8)
	actions.add_theme_constant_override("v_separation", 8)
	_single = [
		Ui.button("BAY_SEND", _send, &"PaperSmallButton"),
		Ui.button("BAY_CHANGE", _change, &"PaperSmallButton"),
		Ui.button("BAY_COPY", _copy, &"PaperSmallButton"),
	]
	_own = [
		Ui.button("BAY_RENAME", _rename, &"PaperSmallButton"),
		Ui.button("BAY_THROW", _throw, &"PaperSmallButton"),
	]
	for button: Button in _single + _own:
		actions.add_child(button)
	add_child(actions)


func _show_page() -> void:
	_pager.visible = cards.pages() > 1
	_page.text = "%d / %d" % [cards.page() + 1, cards.pages()]


func _pick(index: int) -> void:
	_chosen = index
	cards.chosen = index
	_show_chosen()
	_send()


func _show_chosen() -> void:
	var recipe: Recipe = chosen()
	for button: Button in _single:
		button.disabled = recipe == null
	for button: Button in _own:
		button.disabled = recipe == null or not _bay.recipes.has(recipe)
	if recipe == null:
		return
	_name.text = tr(recipe.name_key())
	var from: String = tr("BAY_OWN")
	if not recipe.wish_id.is_empty():
		from = tr("BAY_FROM_STORY") % tr(VisitStage.person_key(Wishes.find(recipe.wish_id).person))
	_about.text = "%s\n%s" % [TraitWords.sentence(recipe.traits()), from]


func _send() -> void:
	if chosen() != null:
		sent.emit(chosen())


func _change() -> void:
	_bay.make_shell(chosen().design)


func _copy() -> void:
	Platform.clipboard.copy(ShareCode.of_shell(chosen()))
	Platform.note([Feats.POST_OUT])
	Events.toast_requested.emit("CODE_COPIED")


func _rename() -> void:
	chosen().rename()
	_show_chosen()
	_bay.touched.emit()


func _throw() -> void:
	var dialog: ConfirmDialog = ConfirmDialog.create(
		"BAY_THROW_TITLE", "BAY_THROW_TEXT", "BAY_THROW"
	)
	UiOverlay.open(get_parent_control(), dialog, get_parent_control().get_parent())
	dialog.finished.connect(_on_thrown)


func _on_thrown(confirmed: bool) -> void:
	if confirmed:
		_bay.throw_away(chosen())
		changed.emit()
