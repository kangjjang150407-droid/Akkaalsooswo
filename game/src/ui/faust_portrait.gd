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
		_circle(Vector2(100, 118), 92.0 - i * 12.0, Color(1.0, 0.82, 0.45, 0.03 + i * 0.01))
	_draw_back_hair()
	_draw_body()
	_draw_neck_face()
	_draw_eyes()
	_draw_front_hair()


func _draw_back_hair() -> void:
	# 뒷머리: 둥근 단발, 턱 아래에서 안쪽으로 말린다
	_grad([Vector2(100, 30), Vector2(130, 34), Vector2(148, 56), Vector2(153, 92), Vector2(152, 128), Vector2(147, 152), Vector2(133, 160),
		Vector2(100, 154), Vector2(67, 160), Vector2(53, 152), Vector2(48, 128), Vector2(47, 92), Vector2(52, 56), Vector2(70, 34)], HAIR_SH, HAIR_DEEP, 8)


func _draw_body() -> void:
	# 스웨터 몸통 (좁은 어깨, 완만한 경사)
	_grad([Vector2(58, 190), Vector2(80, 180), Vector2(100, 183), Vector2(120, 180), Vector2(142, 190), Vector2(152, 214), Vector2(154, 256), Vector2(46, 256), Vector2(48, 214)], KNIT_HI, KNIT_SH)
	for col: float in [92.0, 108.0]:  # 꽈배기 무늬 (옅게)
		for k in 7:
			var y := 192.0 + k * 10.0
			_line([Vector2(col - 3, y), Vector2(col, y + 4), Vector2(col + 3, y)], Color(KNIT_SH, 0.55), 1.4, 3)
	# 조끼 (브이넥) + 벨트 + 버클
	_grad([Vector2(66, 262), Vector2(66, 200), Vector2(80, 192), Vector2(100, 238), Vector2(120, 192), Vector2(134, 200), Vector2(134, 262)], Color("#383944"), VEST, 1)
	_line([Vector2(80, 192), Vector2(100, 238), Vector2(120, 192)], Color("#55566a"), 1.4, 1)
	_fill([Vector2(66, 246), Vector2(134, 246), Vector2(134, 252), Vector2(66, 252)], Color("#17171d"), Color(0, 0, 0, 0), 1.0, 1)
	_fill([Vector2(95, 243), Vector2(105, 243), Vector2(105, 255), Vector2(95, 255)], METAL, Color("#7c808c"), 1.0, 1)
	_fill([Vector2(98, 246), Vector2(102, 246), Vector2(102, 252), Vector2(98, 252)], Color("#17171d"), Color(0, 0, 0, 0), 1.0, 1)
	# 어깨에 걸친 검은 코트: 둥근 어깨 → 곧게 떨어지는 앞자락
	for side: float in [-1.0, 1.0]:
		var x := func(dx: float) -> float: return 100.0 + dx * side
		var pts := [Vector2(x.call(14), 180), Vector2(x.call(38), 181), Vector2(x.call(56), 194), Vector2(x.call(66), 222), Vector2(x.call(70), 262),
			Vector2(x.call(32), 262), Vector2(x.call(34), 228), Vector2(x.call(30), 200), Vector2(x.call(20), 188)]
		_grad(pts, COAT_HI, COAT, 5)
		_line([Vector2(x.call(20), 188), Vector2(x.call(30), 200), Vector2(x.call(34), 228), Vector2(x.call(32), 262)], Color("#5a5b6b"), 1.6, 4)  # 앞자락 가장자리 빛
		_line([Vector2(x.call(24), 182), Vector2(x.call(42), 184), Vector2(x.call(55), 196)], Color(1, 1, 1, 0.16), 2.2, 4)  # 어깨 윤기
	# 붉은 표식 두 개 (화면 오른쪽 어깨), 왼쪽 가슴 스티치
	_fill([Vector2(140, 206), Vector2(151, 203), Vector2(153, 208), Vector2(142, 211)], RED, Color(0, 0, 0, 0), 1.0, 1)
	_fill([Vector2(143, 216), Vector2(154, 213), Vector2(156, 218), Vector2(145, 221)], RED, Color(0, 0, 0, 0), 1.0, 1)
	for i in 4:
		var sx := 44.0 + i * 5.0
		_line([Vector2(sx, 232), Vector2(sx + 3.5, 236)], Color(1, 1, 1, 0.35), 1.1, 1)
		_line([Vector2(sx + 3.5, 232), Vector2(sx, 236)], Color(1, 1, 1, 0.35), 1.1, 1)


func _draw_neck_face() -> void:
	# 목 (짧게) + 턱 그림자
	_grad([Vector2(90, 136), Vector2(110, 136), Vector2(111, 166), Vector2(89, 166)], SKIN_SH.darkened(0.05), SKIN_SH, 1)
	# 터틀넥 칼라 (접힌 골지)
	_grad([Vector2(81, 162), Vector2(100, 157), Vector2(119, 162), Vector2(122, 175), Vector2(118, 186), Vector2(100, 189), Vector2(82, 186), Vector2(78, 175)], KNIT_HI, KNIT, 5)
	for i in 8:
		var lx := 85.0 + i * 4.3
		_line([Vector2(lx, 163), Vector2(lx, 185)], Color(KNIT_SH, 0.5), 1.1, 1)
	# 얼굴: 부드러운 갸름한 턱
	_fill([Vector2(68, 84), Vector2(69, 108), Vector2(76, 128), Vector2(88, 142), Vector2(100, 148), Vector2(112, 142), Vector2(124, 128), Vector2(131, 108), Vector2(132, 84), Vector2(118, 64), Vector2(100, 60), Vector2(82, 64)], SKIN, Color(SKIN_LINE, 0.8), 1.2, 8)
	# 앞머리가 드리운 그림자
	_fill([Vector2(69, 86), Vector2(100, 80), Vector2(131, 86), Vector2(130, 100), Vector2(116, 96), Vector2(100, 104), Vector2(84, 96), Vector2(70, 100)], Color(SKIN_SH, 0.7), Color(0, 0, 0, 0), 1.0, 6)
	# 볼 홍조 (은은하게)
	for side: float in [-1.0, 1.0]:
		var cx := 100.0 + side * 21.0
		_ellipse(Vector2(cx, 127), 8.0, 4.0, Color(0.97, 0.66, 0.68, 0.22), Color(0.97, 0.66, 0.68, 0.16))
		for i in 2:
			_line([Vector2(cx - 2 + i * 4, 125), Vector2(cx - 3.5 + i * 4, 128.5)], Color(0.92, 0.55, 0.58, 0.35), 1.0, 1)
	# 코와 입 (작게)
	_line([Vector2(100.5, 126), Vector2(99.5, 129.5)], Color(SKIN_LINE, 0.8), 1.1, 1)
	if mouth_open > 0.05:
		_fill([Vector2(96.5, 137), Vector2(103.5, 137), Vector2(102, 137 + 3.5 * mouth_open), Vector2(98, 137 + 3.5 * mouth_open)], Color("#c76f6f"))
	else:
		_line([Vector2(96, 137.5), Vector2(100, 138.5), Vector2(104, 137.5)], Color("#c4807d"), 1.3, 3)


func _draw_eyes() -> void:
	for side: float in [-1.0, 1.0]:
		var c := Vector2(100.0 + side * 16.0, 113.0)
		var m := Vector2(side, 1.0)  # 바깥쪽(눈꼬리)이 +x
		if blink:
			_line([c + Vector2(-10, 1) * m, c + Vector2(0, 3.5) * m, c + Vector2(11, 0) * m], LASH, 2.4, 4)
			continue
		# 흰자 (아몬드형)
		_fill([c + Vector2(-10, 1.5) * m, c + Vector2(-5, -5) * m, c + Vector2(5, -6.5) * m, c + Vector2(11, -2) * m, c + Vector2(9, 5) * m, c + Vector2(1, 9) * m, c + Vector2(-7, 7) * m], Color("#fbfbff"), Color(0, 0, 0, 0), 1.0, 5)
		# 홍채: 위는 짙은 청회색, 아래로 맑아진다
		_ellipse(c + Vector2(0.5, 1.4) * m, 7.0, 7.8, EYE_TOP, EYE_BOT)
		_ellipse(c + Vector2(0.5, 2.0) * m, 5.2, 5.8, Color(EYE_TOP.lerp(EYE_BOT, 0.35), 0.9), Color(EYE_BOT.lightened(0.25), 0.9))
		_ellipse(c + Vector2(0.5, 0.8) * m, 2.6, 3.4, Color("#22303e"), Color("#3a5064"))
		_fill([c + Vector2(-6, -5.5) * m, c + Vector2(7, -6.5) * m, c + Vector2(7, -3) * m, c + Vector2(-6, -2.5) * m], Color(EYE_TOP.darkened(0.2), 0.25), Color(0, 0, 0, 0), 1.0, 3)
		_circle(c + Vector2(-2.3, -2.2) * m, 2.1, Color(1, 1, 1, 0.97))
		_circle(c + Vector2(3.2, 4.2) * m, 1.0, Color(1, 1, 1, 0.8))
		# 윗속눈썹 선 + 눈꼬리, 쌍꺼풀, 아랫속눈썹
		_line([c + Vector2(-11, 2) * m, c + Vector2(-6, -5.2) * m, c + Vector2(4, -7) * m, c + Vector2(11, -3) * m, c + Vector2(13, -0.5) * m], LASH, 2.8, 5)
		_line([c + Vector2(10.5, -3) * m, c + Vector2(14, -5.5) * m], LASH, 1.5, 1)
		_line([c + Vector2(-6, -9.5) * m, c + Vector2(3, -10.5) * m, c + Vector2(10, -7.5) * m], Color(SKIN_LINE, 0.55), 1.0, 4)
		_line([c + Vector2(-3, 9) * m, c + Vector2(4, 9.2) * m, c + Vector2(9, 6) * m], Color(LASH, 0.35), 1.0, 3)


func _draw_front_hair() -> void:
	# 얼굴 옆을 감싸는 옆머리 (턱 아래까지, 끝이 가늘다)
	for side: float in [-1.0, 1.0]:
		var x := func(dx: float) -> float: return 100.0 + dx * side
		var lock := [Vector2(x.call(42), 62), Vector2(x.call(28), 72), Vector2(x.call(25), 104), Vector2(x.call(28), 134), Vector2(x.call(35), 162),
			Vector2(x.call(42), 150), Vector2(x.call(47), 118), Vector2(x.call(47), 84)]
		_grad(lock, HAIR, HAIR_SH, 6)
		_line([Vector2(x.call(32), 92), Vector2(x.call(32), 122), Vector2(x.call(36), 150)], Color(HAIR_DEEP, 0.4), 1.0, 4)
	# 앞머리: 정수리 덩어리 + 끝이 뾰족한 가닥 묶음 (길이 제각각, 살짝 왼쪽으로 쓸림)
	_grad([Vector2(50, 88), Vector2(55, 54), Vector2(74, 34), Vector2(100, 28), Vector2(126, 33), Vector2(146, 52), Vector2(151, 88),
		Vector2(138, 78), Vector2(118, 72), Vector2(100, 70), Vector2(82, 72), Vector2(62, 78)], HAIR, HAIR.lerp(HAIR_SH, 0.3), 6)
	for cl: Array in [[Vector2(140, 56), Vector2(148, 100), 6.0], [Vector2(60, 56), Vector2(52, 102), 6.0],
			[Vector2(131, 44), Vector2(128, 98), 10.0], [Vector2(70, 44), Vector2(61, 97), 10.0],
			[Vector2(116, 40), Vector2(111, 94), 10.0], [Vector2(86, 40), Vector2(77, 100), 10.0], [Vector2(101, 38), Vector2(93, 104), 10.0]]:
		_clump(cl[0], cl[1], cl[2])
	# 천사의 고리: 끊긴 윤기 띠
	for seg: Array in [[Vector2(64, 50), Vector2(73, 44), Vector2(81, 41)], [Vector2(89, 39), Vector2(100, 37), Vector2(111, 38)], [Vector2(119, 40), Vector2(128, 44), Vector2(136, 50)]]:
		_line(seg, Color(1, 1, 1, 0.85), 2.6, 4)


## 끝이 뾰족한 머리카락 묶음 하나
func _clump(root: Vector2, tip: Vector2, w: float) -> void:
	var d := tip - root
	var n := d.normalized().orthogonal()
	var pts := [root - n * w, root + d * 0.55 - n * w * 0.8, root + d * 0.88 - n * w * 0.3, tip, root + d * 0.88 + n * w * 0.3, root + d * 0.55 + n * w * 0.8, root + n * w]
	_grad(pts, HAIR.lerp(HAIR_SH, 0.12), HAIR.lerp(HAIR_SH, 0.75), 4)
	_line([root + d * 0.5 - n * w * 0.82, root + d * 0.55 - n * w * 0.8, root + d * 0.88 - n * w * 0.3, tip, root + d * 0.88 + n * w * 0.3, root + d * 0.55 + n * w * 0.8, root + d * 0.5 + n * w * 0.82], Color(HAIR_LINE, 0.55), 1.0, 4)
	_line([root + d * 0.55 + n * w * 0.2, root + d * 0.85 + n * w * 0.05], Color(HAIR_DEEP, 0.3), 1.0, 1)
