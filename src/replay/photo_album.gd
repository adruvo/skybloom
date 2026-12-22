class_name PhotoAlbum
extends RefCounted
## Puts photographs where the player keeps pictures, and says where.

const FOLDER: String = "Skybloom"

## Tests use their own folder.
static var root: String = ""


## Name of the file, or "" when it could not be written.
static func keep(picture: Image) -> String:
	var folder: String = _root().path_join(FOLDER)
	if picture == null or picture.is_empty() or DirAccess.make_dir_recursive_absolute(folder) != OK:
		return ""
	var stamp: String = Time.get_datetime_string_from_system(false, true)
	stamp = stamp.replace(":", "-").replace(" ", "_")
	var file: String = "skybloom_%s.png" % stamp
	var number: int = 2
	while FileAccess.file_exists(folder.path_join(file)):
		file = "skybloom_%s_%d.png" % [stamp, number]
		number += 1
	return file if picture.save_png(folder.path_join(file)) == OK else ""


static func _root() -> String:
	if not root.is_empty():
		return root
	var pictures: String = OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	return pictures if not pictures.is_empty() else OS.get_user_data_dir()
