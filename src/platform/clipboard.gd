class_name Clipboard
extends RefCounted
## Where codes are copied to and pasted from. This one lives only inside the game: everything a
## script drives (tests, autoplay, labs, films) gets it, so nobody loses what they had copied on the
## computer it runs on. A player gets SystemClipboard. Platform.clipboard holds the one in use.

var _text: String = ""


static func create(is_scripted: bool) -> Clipboard:
	return Clipboard.new() if is_scripted else SystemClipboard.new()


func copy(text: String) -> void:
	_text = text


func paste() -> String:
	return _text
