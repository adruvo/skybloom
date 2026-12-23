class_name SystemClipboard
extends Clipboard
## The clipboard of the computer. Nothing else in the project may touch it.


func copy(text: String) -> void:
	DisplayServer.clipboard_set(text)


func paste() -> String:
	return DisplayServer.clipboard_get()
