class_name ShareCode
extends RefCounted
## A shell or a whole show as one line of text to send to somebody. It says exactly what the
## save file says, so the friend sees the same bloom, spark by spark.
##
## SKY<version><S or P>-<base64url of: check sum, unpacked size, deflated body>
##
## A code comes from a stranger. Nothing in it is believed: sizes are bounded before memory is
## taken, every number is brought into its range, and whatever does not add up is refused as a
## whole. Problem says why, in words the player can act on.

enum Problem { NONE, NOT_A_CODE, DAMAGED, TOO_NEW }

const PROBLEM_KEYS: PackedStringArray = ["", "CODE_NOT_ONE", "CODE_DAMAGED", "CODE_TOO_NEW"]
## Newest version of each kind. Version 2 of a show knows the nights of the story and boards that
## load faster; a shell is still written as in the first one.
const VERSIONS: Dictionary[String, int] = {SHELL: 1, SHOW: 2}
const HEAD: String = "SKY"
const SHELL: String = "S"
const SHOW: String = "P"
## Longer texts are not even looked at.
const LONGEST: int = 400000
const MOST_BYTES: int = 1200000
const HEAD_BYTES: int = 8

var problem: Problem = Problem.NONE
## One of these when there is no problem.
var shell: Recipe
var show: OpenNight


static func of_shell(recipe: Recipe) -> String:
	var body: StreamPeerBuffer = StreamPeerBuffer.new()
	ShareWriter.write_recipe(body, recipe)
	return sealed(SHELL, body.data_array)


static func of_show(night: OpenNight) -> String:
	var body: StreamPeerBuffer = StreamPeerBuffer.new()
	ShareWriter.write_night(body, night)
	return sealed(SHOW, body.data_array)


## Reads what somebody has pasted, with whatever lies around it.
static func read(pasted: String) -> ShareCode:
	var result: ShareCode = ShareCode.new()
	result.problem = result._open(pasted.strip_edges())
	if result.problem != Problem.NONE:
		result.shell = null
		result.show = null
	return result


func _open(text: String) -> Problem:
	var dash: int = text.find("-")
	if text.length() > LONGEST or not text.begins_with(HEAD) or dash < HEAD.length() + 2:
		return Problem.NOT_A_CODE
	var version: String = text.substr(HEAD.length(), dash - HEAD.length() - 1)
	var kind: String = text[dash - 1]
	if not version.is_valid_int() or version.to_int() < 1 or not kind in [SHELL, SHOW]:
		return Problem.NOT_A_CODE
	if version.to_int() > VERSIONS[kind]:
		return Problem.TOO_NEW
	var body: PackedByteArray = _unsealed(text.substr(dash + 1))
	if body.is_empty():
		return Problem.DAMAGED
	var reader: ShareReader = ShareReader.new(body)
	if kind == SHELL:
		shell = reader.recipe()
	else:
		show = reader.night(version.to_int())
	return Problem.NONE if reader.is_fine() else Problem.DAMAGED


static func sealed(kind: String, body: PackedByteArray) -> String:
	var packed: PackedByteArray = body.compress(FileAccess.COMPRESSION_DEFLATE)
	var head: PackedByteArray = PackedByteArray()
	head.resize(HEAD_BYTES)
	head.encode_u32(4, body.size())
	var all: PackedByteArray = head + packed
	all.encode_u32(0, check_of(all))
	var text: String = Marshalls.raw_to_base64(all)
	text = text.replace("+", "-").replace("/", "_").rstrip("=")
	return "%s%d%s-%s" % [HEAD, VERSIONS[kind], kind, text]


## Empty when the text was cut, mistyped or made up.
static func _unsealed(text: String) -> PackedByteArray:
	var nothing: PackedByteArray = PackedByteArray()
	var plain: String = ""
	for line: String in text.split("\n"):
		plain += line.strip_edges()
	for index: int in plain.length():
		if not _is_letter(plain.unicode_at(index)):
			return nothing
	if plain.length() % 4 == 1:
		return nothing
	plain = plain.replace("-", "+").replace("_", "/")
	plain += "=".repeat((4 - plain.length() % 4) % 4)
	var all: PackedByteArray = Marshalls.base64_to_raw(plain)
	if all.size() <= HEAD_BYTES or all.decode_u32(0) != check_of(all):
		return nothing
	var size: int = all.decode_u32(4)
	if size < 1 or size > MOST_BYTES:
		return nothing
	var body: PackedByteArray = all.slice(HEAD_BYTES).decompress(
		size, FileAccess.COMPRESSION_DEFLATE
	)
	return body if body.size() == size else nothing


static func _is_letter(code: int) -> bool:
	return (
		(code >= 48 and code <= 57)
		or (code >= 65 and code <= 90)
		or (code >= 97 and code <= 122)
		or code == 45
		or code == 95
	)


## FNV-1a over everything after the check sum itself.
static func check_of(bytes: PackedByteArray) -> int:
	var result: int = 2166136261
	for index: int in range(4, bytes.size()):
		result = ((result ^ bytes[index]) * 16777619) & 0xFFFFFFFF
	return result
