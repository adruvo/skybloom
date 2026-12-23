class_name Notebook
extends Control
## The workshop notebook over the game: the wish of the evening, the shells made so far,
## the shows as they were played, what people's words turned out to mean, and Ilse's pages.

signal closed

enum Tab { WISH, SHELLS, SHOWS, WORDS, PAGES }

const TAB_KEYS: PackedStringArray = [
	"BOOK_WISH", "BOOK_SHELLS", "BOOK_SHOWS", "BOOK_WORDS", "BOOK_PAGES"
]
const WIDE: float = 1240.0
const TALL: float = 700.0
const MARGIN: float = 24.0

var _campaign: Campaign
var _tabs: Array[Button] = []
var _body: VBoxContainer = Ui.column(20)
var _shown: Tab = Tab.WISH


func _init(campaign: Campaign) -> void:
	_campaign = campaign
	name = "NotebookOverlay"
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(Palette.NIGHT_DEEP, 0.7)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var column: VBoxContainer = Ui.column(20)
	# In some languages the names need two rows.
	var heads: HBoxContainer = Ui.row(10)
	var names: HFlowContainer = HFlowContainer.new()
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heads.add_child(names)
	for tab: int in TAB_KEYS.size():
		var button: Button = Ui.button(TAB_KEYS[tab], _show_tab.bind(tab), &"PaperButton")
		button.toggle_mode = true
		names.add_child(button)
		_tabs.append(button)
	var back: Button = Ui.button("COMMON_BACK", close, &"PaperButton")
	back.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	heads.add_child(back)
	column.add_child(heads)
	var paper: PanelContainer = Ui.panel(&"PaperPanel", column)
	var page: ReadingScroll = ReadingScroll.new(_body, paper, MARGIN)
	page.fixed_height = TALL
	page.custom_minimum_size.x = minf(WIDE, get_viewport_rect().size.x - MARGIN * 6.0)
	column.add_child(page)
	Ui.place(self, paper, Ui.MIDDLE, Ui.MIDDLE, 0)
	Audio.play_sfx(&"page")
	var is_asked: bool = _campaign.wish() != null or _campaign.phase == Campaign.Phase.SHOW_PLAN
	_show_tab(Tab.WISH if is_asked else Tab.SHELLS)
	UiOverlay.focus(_tabs[_shown])
	Juice.fade_in(self, 0.14)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"notebook"):
		get_viewport().set_input_as_handled()
		close()


func close() -> void:
	if is_queued_for_deletion():
		return
	Audio.play_sfx(&"page")
	UiOverlay.close(self)
	closed.emit()


func _show_tab(tab: Tab) -> void:
	_shown = tab
	for index: int in _tabs.size():
		_tabs[index].set_pressed_no_signal(index == tab)
	Ui.clear(_body)
	match tab:
		Tab.WISH:
			_show_wish()
		Tab.SHELLS:
			_show_shells()
		Tab.SHOWS:
			_show_shows()
		Tab.WORDS:
			_show_words()
		Tab.PAGES:
			_show_pages()
	if _body.get_child_count() == 0:
		_body.add_child(Ui.label("BOOK_EMPTY", &"InkDimLabel", true))


func _show_wish() -> void:
	if _campaign.phase == Campaign.Phase.SHOW_PLAN:
		var show: String = _campaign.show_id()
		_body.add_child(Ui.label(Shows.text_key(show, "TITLE"), &"InkNameLabel", true))
		_body.add_child(Ui.label(Shows.text_key(show, "TEXT"), &"InkHandLabel", true))
		return
	var wish: Wish = _campaign.wish()
	if wish == null or _campaign.phase == Campaign.Phase.SHOP:
		return
	_body.add_child(Ui.label(VisitStage.person_key(wish.person), &"InkNameLabel"))
	for part: String in ["L1", "L2", "L3", "ASK"]:
		_body.add_child(Ui.label(wish.text_key(part), &"InkLabel", true))
	var card: Control = SketchCard.of_wish(wish, 260.0)
	if card != null:
		_body.add_child(card)
	_body.add_child(Ui.label("BOOK_HINT", &"InkDimLabel"))
	_body.add_child(Ui.label(wish.text_key("HINT"), &"InkHandLabel", true))


func _show_shells() -> void:
	for recipe: Recipe in _campaign.recipes:
		var row: HBoxContainer = Ui.row(24)
		row.add_child(BloomPicture.new(recipe.bloom(), 170.0))
		var words: VBoxContainer = Ui.column(4)
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.add_child(Ui.label(recipe.name_key(), &"InkNameLabel"))
		words.add_child(Ui.plain(TraitWords.sentence(recipe.traits()), &"InkLabel", true))
		words.add_child(Ui.plain(contents(recipe.design), &"InkDimLabel", true))
		row.add_child(words)
		if _campaign.phase == Campaign.Phase.BENCH and _campaign.bench.old_stars == 0:
			row.add_child(Ui.button("BOOK_USE", _use.bind(recipe), &"PaperButton"))
		_body.add_child(row)


## The latest first. Each of them hangs in the open bay as well.
func _show_shows() -> void:
	for evening: int in range(_campaign.evening, -1, -1):
		var show: StoryShow = _campaign.kept.get(Calendar.show_of(evening))
		if show == null:
			continue
		var row: HBoxContainer = Ui.row(24)
		var words: VBoxContainer = Ui.column(4)
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.add_child(Ui.label(show.title_key(), &"InkNameLabel", true))
		words.add_child(Ui.plain(ShowWords.facts(show.night), &"InkLabel", true))
		words.add_child(Ui.plain(ShowWords.evening(show), &"InkDimLabel", true))
		row.add_child(words)
		var copy: Button = Ui.button("BAY_COPY", _copy.bind(show), &"PaperSmallButton")
		copy.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(copy)
		_body.add_child(row)


func _copy(show: StoryShow) -> void:
	Platform.clipboard.copy(ShareCode.of_show(show.night))
	Platform.note([Feats.POST_OUT])
	Events.toast_requested.emit("CODE_COPIED")


func _show_words() -> void:
	for note: String in _campaign.notes:
		_body.add_child(Ui.label(note, &"InkHandLabel", true))


func _show_pages() -> void:
	for evening: int in _campaign.evening + 1:
		var page: String = Calendar.page(evening)
		_body.add_child(Ui.label(page + "_TITLE", &"InkNameLabel", true))
		_body.add_child(Ui.label(page + "_TEXT", &"InkHandLabel", true))


## Puts a known shell on the bench again.
func _use(recipe: Recipe) -> void:
	_campaign.bench.load_design(recipe.design)
	close()


## "3 inch, 120 x Peony, red" - what went into a shell.
static func contents(design: ShellDesign) -> String:
	var parts: PackedStringArray = [TranslationServer.translate(Casings.name_key(design.casing))]
	var used: Dictionary[int, int] = design.used()
	for kind: int in used:
		parts.append("%d x %s" % [used[kind], Ui.star_name(kind)])
	return "; ".join(parts)
