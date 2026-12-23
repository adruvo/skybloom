class_name Palette
extends RefCounted
## Colours used by code (theme builder, custom drawing). The look: night water, lamplight,
## and the cream paper everything in a fireworks workshop is wrapped in. Change them here,
## then run tools\build_theme.cmd to regenerate the theme resource.

const NIGHT_DEEP: Color = Color("040b11")
const NIGHT: Color = Color("08171f")
const SURFACE: Color = Color("0c212b")
const SURFACE_RAISED: Color = Color("143440")
const SURFACE_HOVER: Color = Color("1c4553")
const OUTLINE: Color = Color("2b5a68")
const OUTLINE_BRIGHT: Color = Color("5d94a1")
const TEXT: Color = Color("f4ecd9")
const TEXT_DIM: Color = Color("a9bcbd")
const ACCENT: Color = Color("f5a94a")
const ACCENT_BRIGHT: Color = Color("ffc87d")
## Where the keys are. Never the colour of a button, so that focus and importance differ.
const FOCUS: Color = Color("9fe3f5")
const INK_FOCUS: Color = Color("17647a")
const ACCENT_TEXT: Color = Color("241304")
const PAPER: Color = Color("efe2c6")
const PAPER_SHADE: Color = Color("d8c49c")
const INK: Color = Color("2a2019")
const INK_DIM: Color = Color("665240")
const INK_RED: Color = Color("93371f")
const BRASS_INK: Color = Color("7d5310")
const TEAL_INK: Color = Color("1f6b66")
## Meaning is carried by blue against orange and always by a word or sign as well.
const GOOD: Color = Color("6fd0c8")
const CLOSE: Color = Color("f0cf7e")
const MISS: Color = Color("e8804f")
