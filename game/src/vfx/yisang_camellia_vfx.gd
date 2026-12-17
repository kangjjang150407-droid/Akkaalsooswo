class_name YiSangCamelliaVfx
extends FxNode
## 피를 머금은 향기 (개화 E.G.O::동백 이상) 연출. 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  먹빛 얼룩을 남기며 앞으로 미끄러진다 (노란 꽃잎이 흩날림)
##  0.20  대상 위로 굵은 금빛 초승달 베기
##  0.40  금빛 고리 두세 겹이 기울어진 채 대상을 감아 돌고, 노란 꽃잎·돌 조각·푸른 티끌이 튄다. 바닥엔 붉은 자국이 길게 번진다
##  0.85  화면이 노랗게 물들며 큰 대각선 노란 베기 (X), 주황 불티
##  1.05  황갈색 띠가 휘감고, 꽃잎이 천천히 떨어진다

const INK := Color(0.16, 0.12, 0.22)
const GOLD := Color(1.0, 0.72, 0.1)
const YELLOW := Color(1.0, 0.88, 0.15)
const PALE := Color(1.0, 0.97, 0.7)
const ORANGE := Color(1.0, 0.45, 0.1)
const TAN := Color(0.85, 0.62, 0.38)
const BLOOD := Color(0.62, 0.05, 0.07)
const T_ARC := 0.2
const T_SWIRL := 0.4
const T_X := 0.85
const T_TAN := 1.05
const HIT_D := 40.0
var facing := Vector2.RIGHT
var _ink: Array = []     ## [x, y, 크기]
var _petals: Array = []  ## [방향, 속도, 크기, 지연]
var _rocks: Array = []   ## [방향, 속도, 크기]
var _specks: Array = []  ## [방향, 거리]
var _blood: Array = []   ## [x, 길이, y]


static func spawn(parent: Node, at: Vector2, dir: Vector2, _reach: float = 0.0) -> YiSangCamelliaVfx:
	var v := YiSangCamelliaVfx.new()
	v.life = 1.9
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.z_index = 22
	v._build()
	parent.add_child(v)
	return v


func _build() -> void:
	for i in 9:
		_ink.append([randf_range(-34.0, 4.0), randf_range(-20.0, -2.0), randf_range(4.0, 8.0)])
	for i in 40:
		_petals.append([randf() * TAU, randf_range(18.0, 54.0), randf_range(1.3, 2.8), T_SWIRL + randf() * 0.6])
	for i in 9:
		_rocks.append([-PI * 0.5 + randf_range(-1.4, 1.4), randf_range(40.0, 80.0), randf_range(1.2, 2.2)])
	for i in 14:
		_specks.append([randf() * TAU, randf_range(14.0, 34.0)])
	for i in 6:
		_blood.append([randf_range(-30.0, 10.0), randf_range(30.0, 70.0), randf_range(1.0, 5.0)])


func _f() -> float:
	return 1.0 if facing.x >= 0.0 else -1.0


func _hp() -> Vector2:
	return facing * HIT_D + Vector2(0, -12)


func _draw_base() -> void:
	var hp := _hp()
	# 화면이 노랗게 물든다 (큰 X 베기 순간)
	var xq := (t - T_X) / 0.3
	if xq > 0.0 and xq < 1.0:
		draw_rect(Rect2(-420, -260, 840, 520), Color(0.75, 0.6, 0.12, 0.42 * (1.0 - xq)))
	# 먹빛 얼룩 (돌진 자국)
	var iq := t / 0.7
	if iq < 1.0:
		for k: Array in _ink:
			draw_circle(Vector2(float(k[0]) * _f(), float(k[1])), float(k[2]) * (0.8 + 0.4 * iq), Color(INK, 0.6 * (1.0 - iq)))
	# 바닥 붉은 자국: 대상 아래에서 가로로 길게 번진다
	if t > T_SWIRL:
		var bq := clampf((t - T_SWIRL) / 0.5, 0.0, 1.0)
		var fade := 1.0 - clampf((t - 1.5) / 0.4, 0.0, 1.0)
		for b: Array in _blood:
			var ln := float(b[1]) * Fx.ease_out(bq)
			var x := hp.x + float(b[0]) * _f()
			draw_rect(Rect2(minf(x, x - ln * _f()), 12.0 + float(b[2]), ln, 1.5), Color(BLOOD, 0.75 * fade))
		Fx.ellipse(self, hp + Vector2(0, 15), 14.0 * Fx.ease_out(bq), Color(BLOOD, 0.6 * fade), 0.25)
	# 돌 조각
	var rq := (t - T_SWIRL) / 0.6
	if rq > 0.0 and rq < 1.0:
		for r: Array in _rocks:
			var p := hp + Vector2.from_angle(float(r[0])) * float(r[1]) * rq + Vector2(0, 60.0 * rq * rq)
			var s := float(r[2])
			draw_colored_polygon(PackedVector2Array([p + Vector2(-s, 0), p + Vector2(0, -s), p + Vector2(s, 0.3), p + Vector2(0.2, s)]), Color(0.32, 0.27, 0.27, 1.0 - rq))
	# 노란 꽃잎
	for p: Array in _petals:
		var pq := (t - float(p[3])) / 0.9
		if pq <= 0.0 or pq >= 1.0:
			continue
		var pos := hp + Vector2.from_angle(float(p[0])) * float(p[1]) * Fx.ease_out(pq) + Vector2(sin(pq * 8.0 + float(p[0])) * 3.0, 18.0 * pq * pq)
		var s := float(p[2]) * (1.0 - pq * 0.3)
		draw_colored_polygon(PackedVector2Array([pos + Vector2(-s, 0), pos + Vector2(0, -s * 0.7), pos + Vector2(s, 0), pos + Vector2(0, s * 0.7)]), Color(YELLOW, 1.0 - pq * pq))


func draw_glow(ci: CanvasItem) -> void:
	var hp := _hp()
	# 금빛 초승달 베기 (대상 위)
	var aq := (t - T_ARC) / 0.3
	if aq > 0.0 and aq < 1.0:
		var a := 1.0 - aq
		var a0 := -PI * 0.5 - 1.2 * _f()
		var pts := Fx.arc_points(hp + Vector2(-4.0 * _f(), 2), 24.0, a0, a0 + 2.0 * _f() * Fx.ease_out(minf(1.0, aq * 2.5)), 18)
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		for k in pts.size():
			ws.append(9.0 * a * sin(PI * k / (pts.size() - 1.0)) + 1.0)
			cs.append(Color(GOLD, a))
		Fx.ribbon(ci, pts, ws, cs)
	# 금빛 고리 회오리 (기울어진 타원 고리가 돈다)
	var sq := (t - T_SWIRL) / 0.45
	if sq > 0.0 and sq < 1.0:
		var a := 1.0 - sq * sq
		for k in 3:
			var rot := -0.5 * _f() + k * 0.35 * _f() + sq * 2.0 * _f()
			Fx.ring(ci, hp, 14.0 + 6.0 * k + 6.0 * sq, 3.0 - k * 0.6, Color(GOLD.lerp(PALE, k * 0.3), a), 0.38, rot)
		Fx.glow(ci, hp, 26.0, Color(GOLD, 0.55 * a))
		for s: Array in _specks:
			var p := hp + Vector2.from_angle(float(s[0]) + sq * 3.0) * float(s[1]) * (0.6 + sq)
			Fx.glow(ci, p, 2.2, Color(0.6, 0.85, 1.0, a))
	# 큰 대각선 노란 X 베기 + 주황 불티
	var xq := (t - T_X) / 0.28
	if xq > 0.0 and xq < 1.0:
		var a := 1.0 - xq
		var ln := 52.0 * Fx.ease_out(minf(1.0, xq * 3.0))
		var d1 := Vector2(0.7 * _f(), -1.0).normalized()
		var d2 := Vector2(-0.9 * _f(), -0.6).normalized()
		Fx.streak(ci, hp - d1 * ln, hp + d1 * ln, 10.0 * a, Color(YELLOW, a))
		Fx.streak(ci, hp - d1 * ln, hp + d1 * ln, 3.5 * a, Color(PALE, a))
		Fx.streak(ci, hp - d2 * ln * 0.7, hp + d2 * ln * 0.7, 5.0 * a, Color(GOLD, a))
		for i in 8:
			var dv := Vector2.from_angle(-PI * 0.9 * _f() + i * 0.35 * _f())
			var p := hp + dv * (10.0 + 30.0 * Fx.ease_out(xq))
			Fx.streak(ci, p, p + dv * 6.0, 1.5, Color(ORANGE, a))
		Fx.glow(ci, hp, 36.0, Color(YELLOW, 0.6 * a))
	# 황갈색 띠가 휘감는다
	var tq := (t - T_TAN) / 0.35
	if tq > 0.0 and tq < 1.0:
		var a := 1.0 - tq
		var pts := PackedVector2Array()
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		for k in 20:
			var s := k / 19.0
			var ang := -PI * 0.2 * _f() + s * 4.0 * _f() * Fx.ease_out(tq)
			pts.append(hp + Vector2(cos(ang) * 16.0, sin(ang) * 22.0 - s * 6.0))
			ws.append(3.0 * a * sin(PI * s) + 0.4)
			cs.append(Color(TAN, a))
		Fx.ribbon(ci, pts, ws, cs)
