class_name UiTheme
extends RefCounted
## 공용 UI 테마. 한글 픽셀 폰트 Galmuri11 (SIL OFL 1.1) 사용.

const FONT_PATH := "res://assets/fonts/Galmuri11.ttf"
const FONT_SIZE := 11

const COL_TEXT := Color("#e8e6df")
const COL_DIM := Color("#9a98a0")
const COL_PANEL := Color(0.06, 0.06, 0.08, 0.92)
const COL_LINE := Color("#4a4a58")
const COL_ACCENT := Color("#c9a227")
const COL_HP := Color("#c0392b")
const COL_SP := Color("#3d7fc4")

static var _font: Font
static var _theme: Theme


static func font() -> Font:
	if _font == null:
		var f: Variant = load(FONT_PATH)
		if f is FontFile:
			var ff := f as FontFile
			ff.antialiasing = TextServer.FONT_ANTIALIASING_NONE
			ff.hinting = TextServer.HINTING_NONE
			ff.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
			_font = ff
		else:
			_font = ThemeDB.fallback_font
	return _font


static func panel_style(bg: Color = COL_PANEL, border: Color = COL_LINE) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(2)
	sb.content_margin_left = 6
	sb.content_margin_right = 6
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	return sb


static func theme() -> Theme:
	if _theme == null:
		var t := Theme.new()
		t.default_font = font()
		t.default_font_size = FONT_SIZE
		t.set_color("font_color", "Label", COL_TEXT)
		t.set_color("font_color", "Button", COL_TEXT)
		t.set_stylebox("panel", "Panel", panel_style())
		t.set_stylebox("panel", "PanelContainer", panel_style())
		t.set_stylebox("normal", "Button", panel_style(Color("#1c1c24"), COL_LINE))
		t.set_stylebox("hover", "Button", panel_style(Color("#262632"), COL_ACCENT))
		t.set_stylebox("pressed", "Button", panel_style(Color("#33333f"), COL_ACCENT))
		t.set_stylebox("disabled", "Button", panel_style(Color("#15151a"), Color("#2a2a33")))
		t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
		_theme = t
	return _theme


static func label_settings(size: int = FONT_SIZE, color: Color = COL_TEXT) -> LabelSettings:
	var ls := LabelSettings.new()
	ls.font = font()
	ls.font_size = size
	ls.font_color = color
	ls.outline_size = 3
	ls.outline_color = Color(0, 0, 0, 0.9)
	return ls
