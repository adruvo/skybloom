extends GdUnitTestSuite
## Codes go through one small door, and nobody who tests or films the game goes through the real one.

const REAL: String = "res://src/platform/system_clipboard.gd"
const FOLDERS: PackedStringArray = ["res://src", "res://tools", "res://test"]


func test_scripts_get_a_clipboard_of_their_own() -> void:
	assert_object(Clipboard.create(true)).is_not_instanceof(SystemClipboard)
	assert_object(Clipboard.create(false)).is_instanceof(SystemClipboard)
	assert_object(Platform.clipboard).is_not_instanceof(SystemClipboard)


func test_it_gives_back_what_was_copied() -> void:
	var clipboard: Clipboard = Clipboard.create(true)
	assert_str(clipboard.paste()).is_empty()
	clipboard.copy("SKY1S-abc")
	assert_str(clipboard.paste()).is_equal("SKY1S-abc")


func test_nothing_else_reaches_for_the_clipboard_of_the_computer() -> void:
	# Written in two pieces, or this file would find itself.
	var forbidden: String = "clipboard" + "_"
	var found: PackedStringArray = PackedStringArray()
	for folder: String in FOLDERS:
		for path: String in _scripts(folder):
			var text: String = FileAccess.get_file_as_string(path)
			if path != REAL and text.contains("DisplayServer." + forbidden):
				found.append(path)
	assert_array(Array(found)).is_empty()
	assert_str(FileAccess.get_file_as_string(REAL)).contains("DisplayServer." + forbidden)


func _scripts(folder: String) -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	for file: String in DirAccess.get_files_at(folder):
		if file.ends_with(".gd"):
			result.append(folder.path_join(file))
	for inner: String in DirAccess.get_directories_at(folder):
		result.append_array(_scripts(folder.path_join(inner)))
	return result
