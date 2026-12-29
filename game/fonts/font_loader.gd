extends RefCounted
## Carregador das fontes OFL do jogo (display almendra-bold, corpo alegreya-sans,
## números jetbrainsmono-bold, fallbacks symbols/symbols-b). Uso:
## const Fonts := preload("res://fonts/font_loader.gd")
## $Titulo.add_theme_font_override("font", Fonts.get_font("almendra-bold"))

const FILES: Dictionary = {
	"almendra-bold": "almendra-bold.ttf",
	"alegreya-sans": "alegreya-sans.ttf",
	"alegreya-sans-bold": "alegreya-sans-bold.ttf",
	"jetbrainsmono-bold": "jetbrainsmono-bold.ttf",
	"symbols": "symbols.ttf",
	"symbols-b": "symbols-b.ttf",
}

const DISPLAY_ID: String = "almendra-bold"
const BODY_ID: String = "alegreya-sans"
const BODY_BOLD_ID: String = "alegreya-sans-bold"
const NUMERIC_ID: String = "jetbrainsmono-bold"

static var _cache: Dictionary = {}


static func get_font(id: String) -> FontFile:
	if _cache.has(id):
		return _cache[id]
	if not FILES.has(id):
		push_error("Fonte desconhecida: " + id)
		return null
	var font: FontFile = load("res://fonts/files/" + String(FILES[id]))
	if id != "symbols" and id != "symbols-b":
		font.fallbacks = [get_font("symbols"), get_font("symbols-b")]
	_cache[id] = font
	return font


static func label_settings(id: String, size: int, color: Color, outline_size: int = 0, outline_color: Color = Color(0, 0, 0, 0.85)) -> LabelSettings:
	var ls := LabelSettings.new()
	ls.font = get_font(id)
	ls.font_size = size
	ls.font_color = color
	ls.outline_size = outline_size
	ls.outline_color = outline_color
	return ls


static func apply_theme(control: Control, body_id: String = BODY_ID, body_size: int = 22) -> void:
	var theme := Theme.new()
	theme.default_font = get_font(body_id)
	theme.default_font_size = body_size
	control.theme = theme
