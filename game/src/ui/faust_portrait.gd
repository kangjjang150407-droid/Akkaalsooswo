class_name FaustPortrait
extends Control
## 튜토리얼 안내역 파우스트 초상화. 픽셀이 아니라 곡선·그라데이션·안티에일리어싱 선으로 그려서
## 화면 해상도(canvas_items 스트레치)대로 매끈하게 나온다. 절차적 그림 (원본 이미지는 쓰지 않음).
## 참고한 특징(사용자 제공 일러스트): 은발 단발·옆으로 흐르는 앞머리, 옅은 청회색의 차분한 눈,
## 갈색 꽈배기 터틀넥, 어깨에 걸친 검은 코트와 붉은 표식, 벨트 달린 조끼.
## 그림 좌표는 200x260 상자 기준이고 Control 크기에 맞춰 늘어난다.

const BOX := Vector2(200, 260)

const HAIR := Color("#eef0f6")
const HAIR_SH := Color("#c8ccdb")
const HAIR_DEEP := Color("#9fa4b9")
const HAIR_LINE := Color("#7f8499")
const SKIN := Color("#fbefe9")
const SKIN_SH := Color("#efd6cf")
const SKIN_LINE := Color("#c79a92")
const EYE_TOP := Color("#435c72")
const EYE_BOT := Color("#b4d6e6")
const LASH := Color("#2f2a36")
const KNIT := Color("#8f735f")
const KNIT_SH := Color("#6f5646")
const KNIT_HI := Color("#a88d7b")
const COAT := Color("#1b1b22")
const COAT_HI := Color("#3b3c48")
const VEST := Color("#2b2c35")
const METAL := Color("#c3c7d1")
const RED := Color("#c8362f")

var blink := false
var mouth_open := 0.0  ## 0~1 말하는 입 모양


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_d: float) -> void:
	# 가끔 눈을 깜박인다 (4초마다 0.12초)
	var t := Time.get_ticks_msec() % 4000
	var b := t < 120
	if b != blink:
		blink = b
		queue_redraw()


## 매끈한 곡선 (Catmull-Rom). closed 면 닫힌 모양.
static func smooth(pts: Array, closed := true, seg := 6) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := pts.size()
	var count := n if closed else n - 1
	for i in count:
		var p0: Vector2 = pts[(i - 1 + n) % n] if closed or i > 0 else pts[0]
		var p1: Vector2 = pts[i]
		var p2: Vector2 = pts[(i + 1) % n]
		var p3: Vector2 = pts[(i + 2) % n] if closed or i + 2 < n else pts[n - 1]
		for s in seg:
			var t := float(s) / seg
			var t2 := t * t
			var t3 := t2 * t
			out.append(0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3))
	if not closed:
		out.append(pts[n - 1])
	return out


func _k() -> float:
	return minf(size.x / BOX.x, size.y / BOX.y)


func _o() -> Vector2:
	return (size - BOX * _k()) * 0.5


func _tr(pts: PackedVector2Array) -> PackedVector2Array:
	var k := _k()
	var o := _o()
	var out := PackedVector2Array()
	for p in pts:
		out.append(o + p * k)
	return out


func _fill(pts: Array, col: Color, line := Color(0, 0, 0, 0), w := 1.2, seg := 6) -> void:
	var poly := _tr(smooth(pts, true, seg))
	draw_colored_polygon(poly, col)
	if line.a > 0.0:
		var closed := poly.duplicate()
		closed.append(poly[0])
		draw_polyline(closed, line, w * _k() * 0.5, true)


func _grad(pts: Array, top: Color, bot: Color, seg := 6) -> void:
	var poly := _tr(smooth(pts, true, seg))
	var y0 := INF
	var y1 := -INF
	for p in poly:
		y0 = minf(y0, p.y)
		y1 = maxf(y1, p.y)
	var cols := PackedColorArray()
	for p in poly:
		cols.append(top.lerp(bot, (p.y - y0) / maxf(1.0, y1 - y0)))
	draw_polygon(poly, cols)


func _line(pts: Array, col: Color, w: float, seg := 6) -> void:
	draw_polyline(_tr(smooth(pts, false, seg)), col, maxf(1.0, w * _k() * 0.5), true)


func _circle(c: Vector2, r: float, col: Color) -> void:
	draw_circle(_o() + c * _k(), r * _k(), col)


func _ellipse(c: Vector2, rx: float, ry: float, top: Color, bot: Color) -> void:
	var pts := PackedVector2Array()
	var cols := PackedColorArray()
	for i in 32:
		var a := TAU * i / 32.0
		var p := c + Vector2(cos(a) * rx, sin(a) * ry)
		pts.append(_o() + p * _k())
		cols.append(top.lerp(bot, (sin(a) + 1.0) * 0.5))
	draw_polygon(pts, cols)


func _draw() -> void:
	# 뒤 배경: 은은한 금빛 후광
	for i in 6:
		_circle(Vector2(100, 120), 95.0 - i * 12.0, Color(1.0, 0.82, 0.45, 0.035 + i * 0.012))
	_draw_back_hair()
	_draw_body()
	_draw_neck_face()
	_draw_eyes()
	_draw_front_hair()


func _draw_back_hair() -> void:
	_grad([Vector2(100, 16), Vector2(134, 22), Vector2(152, 48), Vector2(156, 90), Vector2(153, 128), Vector2(144, 154),
		Vector2(124, 150), Vector2(100, 154), Vector2(76, 150), Vector2(56, 154), Vector2(47, 128), Vector2(44, 90), Vector2(48, 48), Vector2(66, 22)], HAIR_SH, HAIR_DEEP)


func _draw_body() -> void:
	# 스웨터 몸통 (어깨선은 부드럽게)
	_grad([Vector2(48, 200), Vector2(66, 184), Vector2(100, 178), Vector2(134, 184), Vector2(152, 200), Vector2(156, 262), Vector2(44, 262)], KNIT_HI, KNIT_SH)
	# 꽈배기 무늬 세 줄
	for col: float in [86.0, 100.0, 114.0]:
		for k in 6:
			var y := 192.0 + k * 11.0
			_line([Vector2(col - 3, y), Vector2(col, y + 5), Vector2(col + 3, y)], Color(KNIT_SH, 0.8), 1.6, 3)
	# 조끼 (가슴 아래, 브이넥) + 벨트·버클·D링
	_grad([Vector2(64, 262), Vector2(66, 226), Vector2(84, 216), Vector2(100, 232), Vector2(116, 216), Vector2(134, 226), Vector2(136, 262)], Color("#34353f"), VEST, 3)
	_fill([Vector2(64, 244), Vector2(136, 244), Vector2(136, 251), Vector2(64, 251)], Color("#17171d"), Color(0, 0, 0, 0), 1.0, 1)
	_fill([Vector2(93, 241), Vector2(107, 241), Vector2(107, 254), Vector2(93, 254)], METAL, Color("#7c808c"), 1.0, 1)
	_fill([Vector2(97, 245), Vector2(103, 245), Vector2(103, 250), Vector2(97, 250)], Color("#17171d"), Color(0, 0, 0, 0), 1.0, 1)
	_line([Vector2(120, 226), Vector2(124, 231), Vector2(120, 236)], METAL, 2.0, 3)
	# 어깨에 걸친 검은 코트: 둥근 어깨 + 곧게 떨어지는 앞자락
	for side: float in [-1.0, 1.0]:
		var pts := [Vector2(100 + 34 * side, 180), Vector2(100 + 62 * side, 186), Vector2(100 + 86 * side, 204), Vector2(100 + 96 * side, 236), Vector2(100 + 98 * side, 262),
			Vector2(100 + 40 * side, 262), Vector2(100 + 42 * side, 222), Vector2(100 + 36 * side, 196)]
		_grad(pts, COAT_HI if side < 0 else COAT_HI.darkened(0.15), COAT, 4)
		_line([Vector2(100 + 36 * side, 196), Vector2(100 + 42 * side, 222), Vector2(100 + 40 * side, 262)], Color("#4a4b58"), 1.4, 3)  # 앞자락 모서리 빛
		_line([Vector2(100 + 40 * side, 183), Vector2(100 + 66 * side, 190), Vector2(100 + 84 * side, 206)], Color("#55566a"), 1.5, 4)  # 어깨 솔기
	# 오른쪽 어깨 붉은 표식 두 개, 왼쪽 가슴 스티치 xxxx
	_fill([Vector2(160, 214), Vector2(173, 212), Vector2(174, 218), Vector2(161, 220)], RED, Color(0, 0, 0, 0), 1.0, 1)
	_fill([Vector2(163, 226), Vector2(175, 224), Vector2(176, 230), Vector2(164, 232)], RED, Color(0, 0, 0, 0), 1.0, 1)
	for i in 4:
		var x := 30.0 + i * 6.0
		_line([Vector2(x, 230), Vector2(x + 4, 235)], COAT_HI.lightened(0.2), 1.2, 1)
		_line([Vector2(x + 4, 230), Vector2(x, 235)], COAT_HI.lightened(0.2), 1.2, 1)


func _draw_neck_face() -> void:
	# 목
	_grad([Vector2(88, 134), Vector2(112, 134), Vector2(113, 170), Vector2(87, 170)], SKIN_SH, SKIN)
	# 터틀넥 칼라 (골지)
	_grad([Vector2(80, 160), Vector2(100, 155), Vector2(120, 160), Vector2(124, 186), Vector2(100, 190), Vector2(76, 186)], KNIT_HI, KNIT)
	for i in 9:
		var x := 82.0 + i * 4.5
		_line([Vector2(x, 160), Vector2(x - 0.5, 186)], KNIT_SH, 1.3, 1)
	# 얼굴 (갸름한 V 턱)
	_fill([Vector2(64, 76), Vector2(66, 104), Vector2(74, 126), Vector2(88, 142), Vector2(100, 148), Vector2(112, 142), Vector2(126, 126), Vector2(134, 104), Vector2(136, 76), Vector2(100, 62)], SKIN, SKIN_LINE, 1.4, 8)
	_fill([Vector2(88, 142), Vector2(100, 150), Vector2(112, 142), Vector2(112, 156), Vector2(88, 156)], Color(SKIN_SH.darkened(0.08), 0.9))  # 턱 아래 그림자
	_fill([Vector2(130, 100), Vector2(134, 104), Vector2(126, 126), Vector2(114, 140), Vector2(124, 122)], Color(SKIN_SH, 0.7))  # 오른뺨 그늘
	# 앞머리 아래 그림자
	_fill([Vector2(65, 78), Vector2(100, 70), Vector2(135, 78), Vector2(134, 92), Vector2(118, 86), Vector2(100, 94), Vector2(82, 86), Vector2(66, 94)], Color(SKIN_SH, 0.85))
	# 볼 홍조 (빗금)
	for side: float in [-1.0, 1.0]:
		var cx := 100.0 + side * 25.0
		_circle(Vector2(cx, 124), 8.0, Color(0.96, 0.7, 0.7, 0.22))
		for i in 3:
			_line([Vector2(cx - 4 + i * 3.5, 121), Vector2(cx - 6 + i * 3.5, 126)], Color(0.92, 0.55, 0.58, 0.55), 1.1, 1)
	# 코와 입
	_line([Vector2(101, 118), Vector2(99, 124), Vector2(101, 125)], SKIN_LINE, 1.2, 3)
	if mouth_open > 0.05:
		_fill([Vector2(96, 135), Vector2(104, 135), Vector2(102, 135 + 3.0 * mouth_open), Vector2(98, 135 + 3.0 * mouth_open)], Color("#c9706e"))
	else:
		_line([Vector2(95, 135), Vector2(100, 136), Vector2(105, 135)], Color("#c98a86"), 1.4, 3)


func _draw_eyes() -> void:
	for side: float in [-1.0, 1.0]:
		var c := Vector2(100.0 + side * 19.0, 106.0)
		var m := Vector2(side, 1.0)  # 바깥쪽(눈꼬리)이 +x
		# 눈썹 (가늘게, 앞머리 사이로 비침)
		_line([c + Vector2(-9, -17) * m, c + Vector2(1, -19) * m, c + Vector2(11, -16) * m], HAIR_DEEP, 1.5, 4)
		if blink:
			_line([c + Vector2(-12, 1) * m, c + Vector2(0, 4) * m, c + Vector2(13, 1) * m], LASH, 2.8, 4)
			continue
		# 흰자 (큰 아몬드형, 살짝 내리깐 차분한 눈)
		_fill([c + Vector2(-12, 2) * m, c + Vector2(-5, -6) * m, c + Vector2(7, -7) * m, c + Vector2(14, -1) * m, c + Vector2(8, 8) * m, c + Vector2(-5, 8) * m], Color("#fbfbff"))
		# 홍채 (위는 짙고 아래는 맑은 청회색) + 동공 + 빛
		_ellipse(c + Vector2(1, 1.5) * m, 8.0, 9.0, EYE_TOP, EYE_BOT)
		_ellipse(c + Vector2(1, 1.5) * m, 6.2, 7.2, EYE_TOP.lerp(EYE_BOT, 0.15), EYE_BOT.lightened(0.15))
		_ellipse(c + Vector2(1, 0.5) * m, 3.0, 4.0, Color("#1f2b38"), Color("#3a5064"))
		_fill([c + Vector2(-6, -6) * m, c + Vector2(8, -7) * m, c + Vector2(7, -2) * m, c + Vector2(-6, -2) * m], Color(EYE_TOP.darkened(0.3), 0.3))  # 윗눈꺼풀 그림자
		_circle(c + Vector2(-2.5, -2.5) * m, 2.4, Color(1, 1, 1, 0.97))
		_circle(c + Vector2(4.0, 5.0) * m, 1.2, Color(1, 1, 1, 0.85))
		# 윗눈꺼풀 (두꺼운 속눈썹 선, 눈꼬리 살짝 길게) + 쌍꺼풀 + 아랫속눈썹
		_line([c + Vector2(-13, 3) * m, c + Vector2(-6, -6.5) * m, c + Vector2(6, -7.5) * m, c + Vector2(13, -3) * m, c + Vector2(17, 0) * m], LASH, 3.8, 5)
		_line([c + Vector2(12, -3) * m, c + Vector2(16, -5) * m], LASH, 2.0, 1)  # 속눈썹 끝
		_line([c + Vector2(-9, -10.5) * m, c + Vector2(2, -12) * m, c + Vector2(12, -8) * m], SKIN_LINE, 1.1, 4)
		_line([c + Vector2(-4, 9) * m, c + Vector2(5, 9.3) * m, c + Vector2(10, 6.5) * m], Color(LASH, 0.5), 1.2, 3)


func _strand(root: Vector2, mid: Vector2, tip: Vector2, w: float, col: Color, line: Color) -> void:
	var d := (tip - root).normalized().orthogonal()
	_fill([root - d * w, mid - d * w * 0.7, tip, mid + d * w * 0.7, root + d * w], col, line, 1.1, 5)


func _draw_front_hair() -> void:
	# 얼굴에 붙어 흐르는 옆머리 (턱선 아래까지, 끝이 가늘다)
	for side: float in [-1.0, 1.0]:
		_strand(Vector2(100 + 46 * side, 66), Vector2(100 + 42 * side, 112), Vector2(100 + 33 * side, 158), 8.0, HAIR, HAIR_LINE)
		_strand(Vector2(100 + 36 * side, 80), Vector2(100 + 34 * side, 116), Vector2(100 + 27 * side, 146), 4.5, HAIR.lerp(HAIR_SH, 0.5), HAIR_LINE)
	# 정수리와 앞머리 한 덩어리: 아래 끝이 들쭉날쭉한 가닥 끝 (화면 왼쪽으로 쓸려 흐른다)
	var bang := [Vector2(52, 74), Vector2(58, 42), Vector2(78, 24), Vector2(100, 19), Vector2(124, 23), Vector2(143, 40), Vector2(150, 74),
		Vector2(146, 98), Vector2(139, 80), Vector2(131, 102), Vector2(122, 84), Vector2(113, 100), Vector2(103, 83),
		Vector2(92, 99), Vector2(83, 84), Vector2(72, 101), Vector2(64, 85), Vector2(56, 96)]
	_grad(bang, HAIR, HAIR.lerp(HAIR_SH, 0.6), 3)
	_fill(bang, Color(0, 0, 0, 0), HAIR_LINE, 1.2, 3)
	# 가닥 결: 정수리에서 각 끝으로 흐르는 선
	var crown := Vector2(112, 22)
	for tip: Vector2 in [Vector2(146, 98), Vector2(131, 102), Vector2(113, 100), Vector2(92, 99), Vector2(72, 101), Vector2(56, 96)]:
		var mid := crown.lerp(tip, 0.55) + Vector2(-8, 0)
		_line([crown.lerp(tip, 0.25), mid, tip.lerp(mid, 0.12)], Color(HAIR_DEEP, 0.55), 1.1, 4)
	# 앞머리 사이 그림자 (끝 사이 홈)
	for notch: Vector2 in [Vector2(139, 80), Vector2(122, 84), Vector2(103, 83), Vector2(83, 84), Vector2(64, 85)]:
		_line([notch + Vector2(4, -14), notch], Color(HAIR_DEEP, 0.6), 1.4, 1)
	# 천사의 고리 같은 윤기
	_line([Vector2(66, 40), Vector2(84, 31), Vector2(104, 29), Vector2(124, 32), Vector2(138, 42)], Color(1, 1, 1, 0.9), 4.0, 5)
	_line([Vector2(72, 46), Vector2(86, 40)], Color(1, 1, 1, 0.7), 2.0, 1)
