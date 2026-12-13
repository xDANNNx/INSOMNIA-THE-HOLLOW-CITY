extends Node
## Optional bundled typography loader. Missing font assets fall back safely to Godot's default font.

const FONT_DIR := "res://fonts/"
const BODY_FONT := "NotoSans.ttf"
const MONO_FONT := "NotoSansMono.ttf"
const FALLBACK_FILES := [
	"NotoSansArabic.ttf",
	"NotoSansSC.ttf",
	"NotoSansJP.ttf",
	"NotoSansKR.ttf"
]

var body_font: Font
var mono_font: Font
var fallback_fonts: Array[Font] = []

func _ready() -> void:
	_load_fonts()
	_apply_default_theme()

func _load_fonts() -> void:
	body_font = _load_font(BODY_FONT)
	mono_font = _load_font(MONO_FONT)
	for file_name in FALLBACK_FILES:
		var font := _load_font(file_name)
		if font != null:
			fallback_fonts.append(font)
	if body_font is FontFile:
		(body_font as FontFile).fallbacks = fallback_fonts
	if mono_font is FontFile:
		(mono_font as FontFile).fallbacks = fallback_fonts

func _load_font(file_name: String) -> Font:
	var path := FONT_DIR + file_name
	if not ResourceLoader.exists(path):
		push_warning("Optional bundled font is not installed yet: " + path)
		return null
	var resource := load(path)
	if resource is Font:
		return resource as Font
	push_warning("Font resource could not be loaded: " + path)
	return null

func _apply_default_theme() -> void:
	if body_font == null and mono_font == null:
		return
	var theme := Theme.new()
	theme.default_font = body_font if body_font != null else mono_font
	theme.default_font_size = 12
	if mono_font != null:
		theme.set_font("font", "Label", mono_font)
		theme.set_font("font", "Button", mono_font)
		theme.set_font("font", "OptionButton", mono_font)
		theme.set_font("font", "CheckButton", mono_font)
	get_tree().root.theme = theme
