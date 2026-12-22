class_name Machine
extends RefCounted
## What the game runs on, as far as the first settings and the button pictures depend on it.

const DECK_VARIABLE: String = "SteamDeck"
## Boards of the Steam Deck: LCD and OLED.
const DECK_BOARDS: PackedStringArray = ["jupiter", "galileo"]
const BOARD_FILE: String = "/sys/devices/virtual/dmi/id/product_name"


static func is_steam_deck() -> bool:
	if OS.get_environment(DECK_VARIABLE) == "1":
		return true
	if OS.get_name() != "Linux" or not FileAccess.file_exists(BOARD_FILE):
		return false
	return is_deck_board(FileAccess.get_file_as_string(BOARD_FILE))


static func is_deck_board(product: String) -> bool:
	return DECK_BOARDS.has(product.strip_edges().to_lower())


## Quality for a first start: the Deck and cards built into the processor begin at medium.
static func first_quality() -> int:
	var card: RenderingDevice.DeviceType = RenderingServer.get_video_adapter_type()
	var is_small: bool = card != RenderingDevice.DEVICE_TYPE_DISCRETE_GPU
	return 1 if is_steam_deck() or is_small else 2
