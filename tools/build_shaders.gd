extends SceneTree
## Saves the generated shader include. Run: tools\build_shaders.cmd


func _init() -> void:
	var file: FileAccess = FileAccess.open(ShaderSource.PATH, FileAccess.WRITE)
	file.store_string(ShaderSource.build())
	file.close()
	print("Wrote %s" % ShaderSource.PATH)
	quit()
