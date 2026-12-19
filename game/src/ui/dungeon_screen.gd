class_name DungeonScreen
extends Control
## 거울 던전 전용 화면 (사용자 요청: 선택지를 작은 창이 아니라 따로 된 화면에서).
## 전체 화면을 덮는 거울 조각 배경 위에 방 그림 + 선택 카드를 늘어놓는다. 모양·색은 게임 오리지널.
## kind: map(갈림길) / combat·elite·boss·shop·rest·treasure·event·gift·card·floor·finish (방 화면)
## options: [글, Callable, 켜짐?, 설명?, 아이콘?, 작게?] — 작게(true)면 아래 줄 작은 버튼 (던전 포기·나간다 등)

const BG_TOP := Color("#0b0a12")
const BG_BOT := Color("#1a1022")
const SHARD := Color("#8fa8c8")
const ROOM_COL := {
	"combat": Color("#c84a3a"), "elite": Color("#e08a2a"), "boss": Color("#d8304a"), "shop": Color("#e0c040"),
	"rest": Color("#6ac88a"), "treasure": Color("#f0d060"), "event": Color("#a070e0"), "gift": Color("#e8a8f0"),
	"card": Color("#7ab8ff"), "floor": Color("#c9a227"), "finish": Color("#ffe08a"), "map": Color("#8fa8c8"),
	"repair": Color("#a8b0b8"), "leave": Color("#9a98a0"), "unknown": Color("#6a6878"),
}

var kind := "map"
var title := ""
var body := ""
var options: Array = []
var extra := {}
var on_choose: Callable
var _t := 0.0
var _shards: Array = []  ## 배경 거울 조각 [중심, 크기, 각도, 속도, 밝기]
var _card_rects: Array = []  ## 그리기용: 각 선택 카드의 Rect2 (자식 버튼과 같은 자리)


func setup(k: String, t: String, b: String, opts: Array, ex: Dictionary, choose: Callable) -> void:
	kind = k
	title = t
	body = b
	options = opts
	extra = ex
	on_choose = choose
	set_meta("body", b)
	set_meta("title", t)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var r := RandomNumberGenerator.new()
	r.seed = hash(title)
	for i in 26:
		_shards.append([Vector2(r.randf(), r.randf()), r.randf_range(10.0, 46.0), r.randf() * TAU, r.randf_range(-0.15, 0.15), r.randf_range(0.04, 0.14)])
	_build()


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


# ───────────────── 배치 ─────────────────

func _build() -> void:
	var vp := get_viewport_rect().size
	var big: Array = []
	var small: Array = []
	for i in options.size():
		var o: Array = options[i]
		if o.size() > 5 and bool(o[5]):
			small.append(i)
		else:
			big.append(i)
	# 큰 선택 카드: 가운데 아래에 가로로 (많으면 두 줄)
	var per_row := mini(big.size(), 4)
	var rows := ceili(float(big.size()) / maxf(1.0, per_row))
	var cw := clampf((vp.x - 40.0 - (per_row - 1) * 10.0) / maxf(1.0, per_row), 110.0, 196.0)
	var has_hard := false  # 고난이 붙은 보상 (option[6]): 카드 아래에 붉은 줄로
	for i: int in big:
		has_hard = has_hard or (options[i].size() > 6 and str(options[i][6]) != "")
	var top := 160.0 if kind == "map" else 132.0
	if rows > 1:
		top = 120.0
	# 한 줄이면 아래 작은 버튼 줄(vp.y - 30) 위까지 카드를 키워 설명이 들어갈 자리를 넓힌다
	# 제약 칸(오른쪽 아래)이 있으면 그 위까지만, 지도는 원래 높이 그대로
	var bottom := vp.y - 36.0
	var chip_rows := _chip_rows(vp)
	if chip_rows > 0:
		bottom = vp.y - 52.0 - 17.0 * (chip_rows - 1)
	var ch := 118.0 + (30.0 if has_hard else 0.0)
	if rows <= 1 and kind != "map":
		ch = bottom - top if chip_rows > 0 else maxf(ch, bottom - top)
	elif rows > 1:
		ch = 74.0
	var hard_h := 30.0 if has_hard else 0.0
	_card_rects.clear()
	for n in big.size():
		var row := n / maxi(1, per_row)
		var col := n % maxi(1, per_row)
		var in_row := mini(per_row, big.size() - row * per_row)
		var total_w := in_row * cw + (in_row - 1) * 10.0
		var x := vp.x * 0.5 - total_w * 0.5 + col * (cw + 10.0)
		var y := top + row * (ch + 8.0)
		var rect := Rect2(x, y, cw, ch)
		_card_rects.append([rect, big[n]])
		var btn := Button.new()
		btn.flat = true
		btn.focus_mode = Control.FOCUS_NONE
		btn.position = rect.position
		btn.size = rect.size
		btn.disabled = not _enabled(big[n])
		btn.pressed.connect(_pick.bind(big[n]))
		btn.mouse_entered.connect(queue_redraw)
		add_child(btn)
		var box := VBoxContainer.new()
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var box_y := 54.0 if rows <= 1 else 30.0
		var box_h := ch - box_y - (hard_h + 2.0 if rows <= 1 else 2.0)
		box.position = Vector2(5, box_y)
		box.size = Vector2(cw - 10, box_h)
		box.clip_contents = true  # 글이 카드 밖(고난 줄·다른 카드)으로 넘치지 않게
		box.add_theme_constant_override("separation", 1)
		btn.add_child(box)
		var name_l := Label.new()
		name_l.text = str(options[big[n]][0])
		var name_h := _fit_label(name_l, cw - 10, box_h * 0.45 if rows <= 1 else box_h, 9)
		name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_l.add_theme_color_override("font_color", UiTheme.COL_TEXT if _enabled(big[n]) else Color(1, 1, 1, 0.35))
		name_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(name_l)
		var desc := str(options[big[n]][3]) if options[big[n]].size() > 3 else ""
		if desc != "" and rows <= 1:
			var d := Label.new()
			d.text = desc
			d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			d.add_theme_color_override("font_color", UiTheme.COL_DIM if _enabled(big[n]) else Color(1, 1, 1, 0.25))
			d.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_fit_label(d, cw - 10, box_h - name_h - 1.0, 8)
			box.add_child(d)
		var hard := str(options[big[n]][6]) if options[big[n]].size() > 6 else ""
		if hard != "":
			var hl := Label.new()
			hl.text = hard
			hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			hl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			hl.add_theme_color_override("font_color", Color("#e86a5a"))
			hl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			hl.position = Vector2(4, ch - hard_h)
			hl.size = Vector2(cw - 8, hard_h - 2.0)
			hl.clip_contents = true
			_fit_label(hl, cw - 8, hard_h - 2.0, 8)
			btn.add_child(hl)
	# 작은 버튼: 아래 왼쪽부터
	var sx := 16.0
	for i: int in small:
		var b := Button.new()
		b.text = str(options[i][0])
		b.focus_mode = Control.FOCUS_NONE
		b.disabled = not _enabled(i)
		b.pressed.connect(_pick.bind(i))
		add_child(b)
		b.size = Vector2(maxf(90.0, UiTheme.font().get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, UiTheme.FONT_SIZE).x + 16.0), 22)
		b.position = Vector2(sx, vp.y - 30.0)
		sx += b.size.x + 8.0
	# 본문 (방 설명)
	if body != "":
		var bl := Label.new()
		bl.text = body
		bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if kind != "map" else HORIZONTAL_ALIGNMENT_LEFT
		bl.add_theme_color_override("font_color", Color("#d8d0c0"))
		bl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		bl.add_theme_constant_override("outline_size", 3)
		bl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if kind == "map":  # 카드(160) 위까지만
			bl.position = Vector2(16, 104)
			bl.size = Vector2(vp.x - 32, 40)
			_fit_label(bl, vp.x - 32, 54.0, 8)
		else:
			bl.position = Vector2(60, 84)
			bl.size = Vector2(vp.x - 120, 44)
			_fit_label(bl, vp.x - 120, 46.0, 8)
		add_child(bl)


## 글이 너비 w·높이 max_h 안에 들어가게 글자 크기를 줄이고 (최소 min_size), 그래도 넘치면 줄 수를 잘라 '…' 로 끝낸다.
## 실제로 차지할 높이를 돌려준다.
func _fit_label(l: Label, w: float, max_h: float, min_size: int) -> float:
	var f := UiTheme.font()
	var ls := float(l.get_theme_constant("line_spacing"))
	var fs := UiTheme.FONT_SIZE
	var lines := _line_count(f, l.text, w, fs)
	while lines * (f.get_height(fs) + ls) > max_h and fs > min_size:
		fs -= 1
		lines = _line_count(f, l.text, w, fs)
	var line_h := f.get_height(fs) + ls
	l.add_theme_font_size_override("font_size", fs)
	l.custom_minimum_size = Vector2(w, 0)
	var fit := maxi(1, int(floor((max_h + ls) / maxf(1.0, line_h))))
	if lines > fit:
		lines = fit
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.max_lines_visible = lines
	return lines * line_h


## 너비 w 에서 자동 줄바꿈했을 때 줄 수
func _line_count(f: Font, text: String, w: float, fs: int) -> int:
	var tl := TextParagraph.new()
	tl.add_string(text, f, fs)
	tl.width = w
	tl.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	return maxi(1, tl.get_line_count())


func _enabled(i: int) -> bool:
	var o: Array = options[i]
	return not (o.size() > 2 and not bool(o[2]))


func _icon_of(i: int) -> String:
	var o: Array = options[i]
	return str(o[4]) if o.size() > 4 and str(o[4]) != "" else kind


func _pick(i: int) -> void:
	if on_choose.is_valid():
		on_choose.call(i)


# ───────────────── 그리기 ─────────────────

func _draw() -> void:
	var vp := get_viewport_rect().size
	# 배경: 어두운 세로 그라데이션 + 떠도는 거울 조각 + 테두리 어둡게
	var steps := 24
	for k in steps:
		var y0 := vp.y * k / steps
		draw_rect(Rect2(0, y0, vp.x, vp.y / steps + 1.0), BG_TOP.lerp(BG_BOT, float(k) / steps))
	for s: Array in _shards:
		var c: Vector2 = (s[0] as Vector2) * vp + Vector2(sin(_t * 0.3 + s[2]) * 6.0, cos(_t * 0.25 + s[2]) * 4.0)
		var size: float = s[1]
		var ang: float = s[2] + _t * float(s[3])
		var pts := PackedVector2Array([c + Vector2(size, 0).rotated(ang), c + Vector2(-size * 0.4, size * 0.55).rotated(ang), c + Vector2(-size * 0.6, -size * 0.35).rotated(ang)])
		var a: float = float(s[4]) * (0.7 + 0.3 * sin(_t * 1.3 + s[2] * 3.0))
		draw_colored_polygon(pts, Color(SHARD, a * 0.5))
		pts.append(pts[0])
		draw_polyline(pts, Color(SHARD, a * 1.6), 1.0)
	for k in 10:  # 비네트
		var w := 3.0 + k * 3.0
		draw_rect(Rect2(Vector2.ZERO, vp).grow(-k * 3.0), Color(0, 0, 0, 0.06), false, w)
	# 제목 띠
	var accent: Color = ROOM_COL.get(kind, UiTheme.COL_ACCENT)
	draw_rect(Rect2(0, 6, vp.x, 26), Color(0, 0, 0, 0.55))
	draw_line(Vector2(0, 32), Vector2(vp.x, 32), Color(accent, 0.8), 1.0)
	var f := UiTheme.font()
	_str(f, Vector2(0, 24), title, Color("#f0e8d8"), HORIZONTAL_ALIGNMENT_CENTER, vp.x)
	# 오른쪽 위 정보 (체력·광기)
	if extra.has("info"):
		_str(f, Vector2(vp.x - 214, 24), str(extra["info"]), Color("#c8c0b0"), HORIZONTAL_ALIGNMENT_RIGHT, 200)
	if kind == "map":
		_draw_track(vp)
	else:
		_draw_room_art(Vector2(vp.x * 0.5, 60), kind, 1.6, accent)
	# 기프트 줄 (아이콘)
	var gifts: Array = extra.get("gifts", [])
	for gi in gifts.size():
		var tex := PlaceholderArt.gift_icon(str(gifts[gi]))
		if tex:
			draw_texture_rect(tex, Rect2(vp.x - 20 - gi * 16, vp.y - 26, 14, 14), false)
	_draw_constraints(vp, f)
	# 선택 카드 테두리·아이콘
	var hover := get_local_mouse_position()
	for cr: Array in _card_rects:
		var rect: Rect2 = cr[0]
		var i: int = cr[1]
		var on := _enabled(i)
		var col: Color = ROOM_COL.get(_icon_of(i), accent)
		var hot := on and rect.has_point(hover)
		var lift := -2.0 if hot else 0.0
		var r2 := Rect2(rect.position + Vector2(0, lift), rect.size)
		draw_rect(r2, Color(0.05, 0.04, 0.07, 0.92 if on else 0.75))
		draw_rect(Rect2(r2.position, Vector2(r2.size.x, 50 if r2.size.y > 90.0 else 28)), Color(col, 0.16 if on else 0.05))
		draw_rect(r2, Color(col, (0.95 if hot else 0.6) if on else 0.2), false, 2.0 if hot else 1.0)
		# 모서리 장식
		for cx in [r2.position.x, r2.end.x]:
			for cy in [r2.position.y, r2.end.y]:
				draw_rect(Rect2(Vector2(cx, cy) - Vector2(2, 2), Vector2(4, 4)), Color(col, 0.9 if on else 0.3))
		var art_y := r2.position.y + (26.0 if r2.size.y > 90.0 else 15.0) + (sin(_t * 3.0) * 1.5 if hot else 0.0)
		_draw_room_art(Vector2(r2.position.x + r2.size.x * 0.5, art_y), _icon_of(i), 1.15 if r2.size.y > 90.0 else 0.6, col if on else Color(0.4, 0.4, 0.45))


## 제약 칸이 차지하는 줄 수 (_draw_constraints 와 같은 배치 규칙)
func _chip_rows(vp: Vector2) -> int:
	var list: Array = extra.get("constraints", [])
	if list.is_empty():
		return 0
	var f := UiTheme.font()
	var rows := 1
	var x := vp.x - 8.0
	for ch: Array in MirrorDungeon.constraint_chips(list):
		var txt := str(ch[0]) + (" ×%d" % int(ch[1]) if int(ch[1]) > 1 else "")
		var w := f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, UiTheme.FONT_SIZE).x + 10.0
		if x - w < vp.x * 0.42:
			x = vp.x - 8.0
			rows += 1
		x -= w + 4.0
	return rows


## 익스트림 제약 (사용자 요청: 던전 화면에서 보이게): 기프트 줄 위에 붉은 칸으로, 오른쪽부터 채우고 넘치면 위로 한 줄 더
func _draw_constraints(vp: Vector2, f: Font) -> void:
	var list: Array = extra.get("constraints", [])
	if list.is_empty():
		return
	var chips := MirrorDungeon.constraint_chips(list)
	var red := Color("#e0504a")
	var x := vp.x - 8.0
	var y := vp.y - 46.0
	var row_left := vp.x * 0.42  # 왼쪽 아래 작은 버튼과 겹치지 않게
	for ch: Array in chips:
		var txt := str(ch[0]) + (" ×%d" % int(ch[1]) if int(ch[1]) > 1 else "")
		var w := f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, UiTheme.FONT_SIZE).x + 10.0
		if x - w < row_left:
			x = vp.x - 8.0
			y -= 17.0
		var r := Rect2(x - w, y, w, 15)
		draw_rect(r, Color(0.18, 0.03, 0.04, 0.88))
		draw_rect(r, Color(red, 0.85), false, 1.0)
		_str(f, Vector2(r.position.x + 5, r.position.y + 12), txt, Color("#ffd0c8"), HORIZONTAL_ALIGNMENT_LEFT, w)
		x -= w + 4.0
	_str(f, Vector2(x - 74, y + 12), "제약 %d/%d" % [list.size(), MirrorDungeon.CONSTRAINT_MAX], red, HORIZONTAL_ALIGNMENT_RIGHT, 70)


func _str(f: Font, pos: Vector2, s: String, col: Color, align: HorizontalAlignment, width: float) -> void:
	draw_string_outline(f, pos, s, align, width, UiTheme.FONT_SIZE, 3, Color(0, 0, 0, 0.9))
	draw_string(f, pos, s, align, width, UiTheme.FONT_SIZE, col)


## 갈림길 화면: 이번 층의 길 (지난 방 → 지금 고를 자리 → 남은 방 → 보스) + 층 표시
func _draw_track(vp: Vector2) -> void:
	var steps_n: int = int(extra.get("steps", 5))
	var path: Array = extra.get("path", [])
	var step: int = int(extra.get("step", 0))
	var y := 70.0
	var x0 := 70.0
	var x1 := vp.x - 70.0
	var gap := (x1 - x0) / maxf(1.0, steps_n - 1)
	draw_line(Vector2(x0, y), Vector2(x1, y), Color(SHARD, 0.35), 2.0)
	for k in steps_n:
		var p := Vector2(x0 + k * gap, y)
		var room := "unknown"
		if k < path.size():
			room = str(path[k])
		elif k == steps_n - 1:
			room = "boss"
		var col: Color = ROOM_COL.get(room, Color.WHITE)
		if k < step:  # 지난 방
			draw_line(Vector2(x0 + (k) * gap, y), Vector2(x0 + (k + 1) * gap, y), Color(UiTheme.COL_ACCENT, 0.7), 2.0)
			draw_circle(p, 12.0, Color(0.08, 0.07, 0.1))
			draw_arc(p, 12.0, 0, TAU, 24, Color(col, 0.7), 1.5)
			_draw_room_art(p, room, 0.42, Color(col, 0.75))
		elif k == step:  # 지금 고를 자리: 빛나며 맥동
			var pulse := 0.5 + 0.5 * sin(_t * 4.0)
			draw_circle(p, 16.0 + pulse * 2.0, Color(UiTheme.COL_ACCENT, 0.12 + 0.1 * pulse))
			draw_circle(p, 13.0, Color(0.1, 0.08, 0.04))
			draw_arc(p, 13.0, 0, TAU, 28, UiTheme.COL_ACCENT, 2.0)
			_draw_room_art(p, "unknown", 0.35, Color("#ffe08a"))
			_str(UiTheme.font(), p + Vector2(-20, -18), "지금", Color("#ffe08a"), HORIZONTAL_ALIGNMENT_CENTER, 40)
			# 고를 카드 쪽으로 점선
			for d in 6:
				draw_line(p + Vector2(0, 16 + d * 8), p + Vector2(0, 20 + d * 8), Color(UiTheme.COL_ACCENT, 0.5 - d * 0.07), 1.0)
		else:
			draw_circle(p, 11.0, Color(0.06, 0.05, 0.08))
			draw_arc(p, 11.0, 0, TAU, 24, Color(col, 0.45 if room == "boss" else 0.3), 1.2)
			if room == "boss":
				_draw_room_art(p, "boss", 0.42, Color(col, 0.7))
			else:
				_str(UiTheme.font(), p + Vector2(-10, 4), "?", Color(1, 1, 1, 0.35), HORIZONTAL_ALIGNMENT_CENTER, 20)
	# 층 표시 (왼쪽 위 제목 줄 안: 익스트림 15층까지 '지금' 표시와 겹치지 않게)
	var floors: int = int(extra.get("floors", 3))
	var floor_no: int = int(extra.get("floor", 1))
	for k in floors:
		var c := Vector2(18 + k * 12, 16)
		var done := k + 1 < floor_no
		var now := k + 1 == floor_no
		var pts := PackedVector2Array([c + Vector2(0, -6), c + Vector2(5, 0), c + Vector2(0, 6), c + Vector2(-5, 0)])
		draw_colored_polygon(pts, UiTheme.COL_ACCENT if done else (Color("#ffe08a") if now else Color(1, 1, 1, 0.15)))


## 방 그림 (절차 생성 아이콘). s: 배율
func _draw_room_art(c: Vector2, room: String, s: float, col: Color) -> void:
	var glow := Color(col, 0.18)
	draw_circle(c, 18.0 * s, glow)
	var w := maxf(1.0, 2.0 * s)
	match room:
		"combat":  # 엇갈린 두 칼
			for sgn in [-1.0, 1.0]:
				var a := c + Vector2(-12 * sgn, 12) * s
				var b := c + Vector2(12 * sgn, -12) * s
				draw_line(a, b, Color("#d8dce0"), w * 1.2)
				draw_line(a + Vector2(4 * sgn, -4) * s - Vector2(3, 3) * s * Vector2(sgn, -1), a + Vector2(4 * sgn, -4) * s + Vector2(3, 3) * s * Vector2(sgn, -1), col, w)
		"elite":  # 뿔 달린 해골
			draw_circle(c + Vector2(0, 2) * s, 9 * s, Color("#e8e0d0"))
			draw_circle(c + Vector2(-3.5, 1) * s, 2.4 * s, Color("#1a1014"))
			draw_circle(c + Vector2(3.5, 1) * s, 2.4 * s, Color("#1a1014"))
			draw_rect(Rect2(c + Vector2(-4, 8) * s, Vector2(8, 4) * s), Color("#e8e0d0"))
			for sgn in [-1.0, 1.0]:
				draw_line(c + Vector2(6 * sgn, -5) * s, c + Vector2(13 * sgn, -14) * s, col, w * 1.3)
		"boss":  # 금 간 거울 왕관
			var pts := PackedVector2Array([c + Vector2(-13, 8) * s, c + Vector2(-13, -6) * s, c + Vector2(-6, 1) * s, c + Vector2(0, -12) * s, c + Vector2(6, 1) * s, c + Vector2(13, -6) * s, c + Vector2(13, 8) * s])
			draw_colored_polygon(pts, Color(col, 0.85))
			pts.append(pts[0])
			draw_polyline(pts, Color("#ffe0e0"), w * 0.6)
			draw_line(c + Vector2(-4, 8) * s, c + Vector2(2, -2) * s, Color("#1a0810"), w * 0.6)
		"shop":  # 붉은 장미 (광기) + 저울 받침
			draw_circle(c + Vector2(0, -3) * s, 7 * s, Color("#c0283a"))
			draw_arc(c + Vector2(0, -3) * s, 4 * s, 0, TAU * 0.8, 12, Color("#ff7a8a"), w * 0.6)
			draw_line(c + Vector2(0, 4) * s, c + Vector2(0, 13) * s, Color("#3a8a3a"), w)
			draw_line(c + Vector2(-10, 13) * s, c + Vector2(10, 13) * s, col, w)
		"rest":  # 모닥불
			for k in 3:
				var fx := (k - 1) * 5.0
				var fl := 8.0 + 3.0 * sin(_t * 6.0 + k)
				draw_colored_polygon(PackedVector2Array([c + Vector2(fx - 4, 8) * s, c + Vector2(fx, 8 - fl * 1.6) * s, c + Vector2(fx + 4, 8) * s]), Color("#f0a030") if k != 1 else Color("#ffe080"))
			draw_line(c + Vector2(-11, 11) * s, c + Vector2(11, 8) * s, Color("#6a4020"), w * 1.3)
			draw_line(c + Vector2(-11, 8) * s, c + Vector2(11, 11) * s, Color("#7a4a28"), w * 1.3)
		"treasure":  # 상자
			draw_rect(Rect2(c + Vector2(-12, -3) * s, Vector2(24, 14) * s), Color("#7a4a20"))
			draw_rect(Rect2(c + Vector2(-12, -9) * s, Vector2(24, 7) * s), Color("#9a6028"))
			draw_rect(Rect2(c + Vector2(-12, -3) * s, Vector2(24, 2) * s), col)
			draw_rect(Rect2(c + Vector2(-2, -4) * s, Vector2(4, 5) * s), Color("#ffe080"))
		"event":  # 어둠 속 눈
			draw_circle(c, 13 * s, Color(0.05, 0.02, 0.08, 0.9))
			var open := 0.6 + 0.4 * absf(sin(_t * 1.7))
			draw_colored_polygon(PackedVector2Array([c + Vector2(-11, 0) * s, c + Vector2(0, -6 * open) * s, c + Vector2(11, 0) * s, c + Vector2(0, 6 * open) * s]), Color("#e8d8f0"))
			draw_circle(c, 3.4 * s, col)
			draw_circle(c, 1.4 * s, Color("#0a0410"))
		"gift":  # E.G.O 기프트: 빛나는 마름모 보석
			var pts := PackedVector2Array([c + Vector2(0, -13) * s, c + Vector2(10, 0) * s, c + Vector2(0, 13) * s, c + Vector2(-10, 0) * s])
			draw_colored_polygon(pts, Color(col, 0.9))
			draw_line(c + Vector2(0, -13) * s, c + Vector2(0, 13) * s, Color(1, 1, 1, 0.6), w * 0.5)
			draw_line(c + Vector2(-10, 0) * s, c + Vector2(10, 0) * s, Color(1, 1, 1, 0.4), w * 0.5)
		"card":  # 카드 두 장
			for k in 2:
				var o := Vector2(-4 + k * 8, -2 + k * 3) * s
				var rr := Rect2(c + o - Vector2(7, 10) * s, Vector2(14, 20) * s)
				draw_rect(rr, Color("#1a2a48") if k == 0 else Color("#2a3a68"))
				draw_rect(rr, col, false, w * 0.6)
			draw_circle(c + Vector2(4, 1) * s, 3 * s, Color("#ffe08a"))
		"floor", "finish":  # 계단 + 빛
			for k in 4:
				draw_rect(Rect2(c + Vector2(-12 + k * 6, 8 - k * 5) * s, Vector2(6, 4 + k * 5) * s), Color(col, 0.5 + k * 0.12))
			draw_circle(c + Vector2(10, -10) * s, 3.5 * s, Color("#fff0c0"))
		"repair":  # 망치
			draw_line(c + Vector2(-9, 10) * s, c + Vector2(5, -4) * s, Color("#8a6a3a"), w * 1.3)
			draw_rect(Rect2(c + Vector2(1, -12) * s, Vector2(12, 7) * s), col)
		"leave":  # 문
			draw_rect(Rect2(c + Vector2(-8, -12) * s, Vector2(16, 24) * s), Color("#3a2a20"))
			draw_rect(Rect2(c + Vector2(-8, -12) * s, Vector2(16, 24) * s), col, false, w * 0.6)
			draw_circle(c + Vector2(4, 1) * s, 1.5 * s, Color("#ffe08a"))
		_:
			draw_circle(c, 8 * s, Color(col, 0.6))
