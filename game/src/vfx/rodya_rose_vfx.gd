class_name RodyaRoseVfx
extends FxNode
## 한탕 해볼까 (장미스패너 공방 대표 로쟈) 연출. 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  분홍빛 찌르기 광선이 앞으로 뻗고, 끝에서 주황·노랑 별 모양 폭발이 터진다 (돌 조각이 튄다)
##  0.30  스패너로 대상을 물어 세 번 갈아 댄다: 매번 자홍 톱니 고리가 돌며 피가 튀고 주황 불똥이 흩어진다
##        바닥엔 붉은 핏자국이 번진다
##  0.85  마무리 돌진: 분홍 호가 길게 휩쓸고(노란 심), 끝에서 큰 자홍 톱니 고리가 터지며 발치에 흙먼지 구름

const PINK := Color(1.0, 0.35, 0.75)
const MAGENTA := Color(1.0, 0.15, 0.55)
const ORANGE := Color(1.0, 0.55, 0.15)
const YELLOW := Color(1.0, 0.9, 0.4)
const BLOOD := Color(0.6, 0.04, 0.06)
const T_GRIND := [0.3, 0.48, 0.66]
const T_FINAL := 0.85
const HIT_D := 40.0  ## 대상까지 거리
var facing := Vector2.RIGHT
var _rays: Array = []    ## 별 폭발 빛살 [각도, 길이]
var _rocks: Array = []   ## [방향, 속도, 크기]
var _sparks: Array = []  ## [방향, 속도, 지연]
var _blood: Array = []   ## [방향, 속도, 크기, 지연]
var _dust: Array = []    ## [x, 크기, 지연]


static func spawn(parent: Node, at: Vector2, dir: Vector2) -> RodyaRoseVfx:
	var v := RodyaRoseVfx.new()
	v.life = 1.45
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.z_index = 22
	v._build()
	parent.add_child(v)
	return v


func _build() -> void:
	for i in 14:
		_rays.append([TAU * i / 14.0 + randf_range(-0.15, 0.15), randf_range(10.0, 24.0) * (1.6 if i % 3 == 0 else 1.0)])
	for i in 7:
		_rocks.append([-PI * 0.5 + randf_range(-1.1, 1.1), randf_range(40.0, 80.0), randf_range(1.2, 2.4)])
	for i in 18:
		_sparks.append([randf() * TAU, randf_range(30.0, 70.0), float(T_GRIND[i % 3])])
	for i in 15:
		_blood.append([randf() * TAU, randf_range(14.0, 34.0), randf_range(1.2, 2.6), float(T_GRIND[i % 3])])
	for i in 6:
		_dust.append([randf_range(-26.0, 4.0), randf_range(5.0, 9.0), T_FINAL + randf() * 0.1])


func _f() -> float:
	return 1.0 if facing.x >= 0.0 else -1.0


func _hit_pos() -> Vector2:
	return facing * HIT_D


## 톱니 고리: 바깥으로 삐죽한 가시가 도는 원
func _gear(ci: CanvasItem, c: Vector2, r: float, spin: float, col: Color, w: float) -> void:
	var pts := PackedVector2Array()
	var n := 18
	for i in n * 2 + 1:
		var a := spin + TAU * i / (n * 2)
		var rr := r * (1.35 if i % 2 == 0 else 1.0)
		pts.append(c + Vector2(cos(a), sin(a)) * rr)
	ci.draw_polyline(pts, col, w)


func _draw_base() -> void:
	var hp := _hit_pos()
	# 바닥 핏자국
	if t > T_GRIND[0]:
		var q := clampf((t - float(T_GRIND[0])) / 0.4, 0.0, 1.0)
		var fade := 1.0 - clampf((t - 1.15) / 0.3, 0.0, 1.0)
		Fx.ellipse(self, Vector2(hp.x + 6.0 * _f(), 4), 16.0 * Fx.ease_out(q), Color(BLOOD, 0.75 * fade), 0.22)
		Fx.ellipse(self, Vector2(hp.x - 12.0 * _f(), 5), 9.0 * Fx.ease_out(q), Color(BLOOD, 0.6 * fade), 0.2)
	# 튀는 피
	for b: Array in _blood:
		var bq := (t - float(b[3])) / 0.4
		if bq <= 0.0 or bq >= 1.0:
			continue
		var p := hp + Vector2(0, -10) + Vector2.from_angle(float(b[0])) * float(b[1]) * Fx.ease_out(bq) + Vector2(0, 18.0 * bq * bq)
		draw_circle(p, float(b[2]) * (1.0 - bq * 0.5), Color(BLOOD.lightened(0.15), 1.0 - bq))
	# 흙먼지 구름
	for d: Array in _dust:
		var dq := (t - float(d[2])) / 0.55
		if dq <= 0.0 or dq >= 1.0:
			continue
		var p := Vector2(float(d[0]) * _f() - 10.0 * dq * _f(), 1.0 - 4.0 * dq)
		draw_circle(p, float(d[1]) * (0.6 + 0.6 * dq), Color(0.5, 0.42, 0.3, 0.6 * (1.0 - dq)))
	# 돌 조각
	var rq := t / 0.6
	if rq < 1.0:
		for r: Array in _rocks:
			var p := Vector2(0, -10) + Vector2.from_angle(float(r[0])) * float(r[1]) * rq + Vector2(0, 60.0 * rq * rq)
			var s := float(r[2])
			draw_colored_polygon(PackedVector2Array([p + Vector2(-s, 0), p + Vector2(0, -s), p + Vector2(s, 0.3), p + Vector2(0.2, s)]), Color(0.4, 0.34, 0.28, 1.0 - rq))


func draw_glow(ci: CanvasItem) -> void:
	var hp := _hit_pos()
	# 분홍 찌르기 광선 + 별 폭발
	var tq := t / 0.28
	if tq < 1.0:
		var ta := 1.0 - tq
		var reach := Fx.ease_out(minf(1.0, tq * 4.0))
		var a := Vector2(-14.0 * _f(), -12)
		var b := a + facing * (HIT_D + 14.0) * reach
		Fx.streak(ci, a, b, 6.0 * ta, Color(PINK, ta))
		Fx.streak(ci, a, b, 2.0 * ta, Color(1, 0.9, 1, ta))
		if tq > 0.2:
			var sq := (tq - 0.2) / 0.8
			var c := hp + Vector2(0, -12)
			for r: Array in _rays:
				var dv := Vector2.from_angle(float(r[0]))
				var ln := float(r[1]) * (0.5 + Fx.ease_out(sq))
				Fx.streak(ci, c + dv * 3.0, c + dv * ln, 3.2 * (1.0 - sq), Color(ORANGE.lerp(YELLOW, absf(sin(float(r[0])))), 1.0 - sq))
			Fx.glow(ci, c, 26.0, Color(ORANGE, 0.8 * (1.0 - sq)))
			Fx.star(ci, c, 20.0 * (0.6 + 0.6 * sq), Color(ORANGE, 1.0 - sq))
			Fx.star(ci, c, 10.0 * (0.6 + 0.6 * sq), Color(YELLOW, 1.0 - sq))
			Fx.glow(ci, c, 10.0, Color(YELLOW, 1.0 - sq))
	# 스패너로 갈기 ×3: 자홍 톱니 고리 + 불똥
	for i in 3:
		var gq := (t - float(T_GRIND[i])) / 0.24
		if gq <= 0.0 or gq >= 1.0:
			continue
		var ga := 1.0 - gq
		var c := hp + Vector2(0, -12)
		_gear(ci, c, 8.0 + 5.0 * Fx.ease_out(gq), gq * 6.0 * (1.0 if i % 2 == 0 else -1.0), Color(MAGENTA, ga), 1.6)
		_gear(ci, c, 5.0 + 3.0 * gq, -gq * 5.0, Color(PINK, 0.7 * ga), 1.0)
		Fx.glow(ci, c, 18.0, Color(MAGENTA, 0.6 * ga))
		# 스패너가 물어뜯는 비스듬한 붉은 일격
		var cut := Vector2(0.4 * _f(), -1.0).normalized().rotated(i * 0.5 * _f())
		Fx.streak(ci, c - cut * 12.0, c + cut * 12.0, 2.5 * ga, Color(1.0, 0.3, 0.15, ga))
	for s: Array in _sparks:
		var sq := (t - float(s[2])) / 0.35
		if sq <= 0.0 or sq >= 1.0:
			continue
		var dv := Vector2.from_angle(float(s[0]))
		var p := hp + Vector2(0, -12) + dv * float(s[1]) * Fx.ease_out(sq)
		Fx.streak(ci, p - dv * 4.0, p, 1.2, Color(ORANGE, 1.0 - sq))
	# 마무리 돌진: 분홍 호 + 노란 심 + 큰 톱니 고리
	var fq := (t - T_FINAL) / 0.5
	if fq > 0.0 and fq < 1.0:
		var fa := 1.0 - fq
		var reach := Fx.ease_out(minf(1.0, fq * 3.0))
		var pts := PackedVector2Array()
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		var core := PackedVector2Array()
		for i in 20:
			var f := float(i) / 19.0 * reach
			var x := lerpf(-30.0, HIT_D + 6.0, f)
			var y := -10.0 - sin(f * PI) * 12.0
			pts.append(Vector2(x * _f(), y))
			core.append(Vector2(x * _f(), y - 2.0))
			ws.append(9.0 * sin(float(i) / 19.0 * PI) * fa + 0.5)
			cs.append(Color(PINK, 0.75 * fa * (0.3 + 0.7 * float(i) / 19.0)))
		Fx.ribbon(ci, pts, ws, cs)
		var cw := PackedFloat32Array()
		var cc := PackedColorArray()
		for i in core.size():
			cw.append(1.6 * fa)
			cc.append(Color(YELLOW, fa))
		Fx.ribbon(ci, core, cw, cc)
		if fq > 0.25:
			var gq := (fq - 0.25) / 0.75
			var c := hp + Vector2(0, -12)
			_gear(ci, c, 11.0 + 6.0 * Fx.ease_out(gq), gq * 7.0, Color(MAGENTA, 1.0 - gq), 2.0)
			_gear(ci, c, 7.0 + 4.0 * gq, -gq * 6.0, Color(PINK, 0.8 * (1.0 - gq)), 1.2)
			Fx.glow(ci, c, 26.0, Color(MAGENTA, 0.7 * (1.0 - gq)))
			for k in 6:
				var dv := Vector2.from_angle(k * 1.05 + 0.3)
				Fx.streak(ci, c + dv * 8.0, c + dv * (16.0 + 14.0 * gq), 1.4, Color(ORANGE, 1.0 - gq))
