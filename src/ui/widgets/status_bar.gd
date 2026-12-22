class_name StatusBar
extends PanelContainer
## Evening, money and good name, in the corner.

var _text: Label = Ui.plain("", &"AccentLabel")
var _evening: Label = Ui.plain("", &"DimLabel")


func _init() -> void:
	theme_type_variation = &"HudPanel"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var row: HBoxContainer = Ui.row(24)
	row.add_child(_evening)
	row.add_child(_text)
	add_child(row)


func show_campaign(campaign: Campaign) -> void:
	visible = not campaign.is_open_bay()
	_evening.text = Calendar.title("STATUS_EVENING", campaign.evening)
	_text.text = tr("STATUS_MONEY") % [campaign.money, campaign.reputation]
