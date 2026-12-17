class_name IshmaelSuppressVfx
extends FxNode
## 진압 (LCCB 대리 이스마엘) 연출. 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  방패를 앞세워 돌진: 뒤로 흙먼지 구름, 부딪치는 순간 붉은·분홍 충격 섬광
##  0.14  남색 휘두름 자국이 앞으로 크게 휩쓸고 주황 불티와 돌 조각이 앞으로 튄다
##  0.55  권총 사격: 총구 불꽃 + 주황 총알 줄기 → 대상에서 주황 별 폭발
##  0.80  한 발 더 (작은 별 폭발)
##  1.05  마지막 한 발: 대상에서 큰 노란 폭발, 돌 조각이 흩어진다

const NAVY := Color(0.1, 0.2, 0.32)
const NAVY_HI := Color(0.2, 0.42, 0.6)
const PINK := Color(1.0, 0.3, 0.42)
const ORANGE := Color(1.0, 0.55, 0.12)
const YELLOW := Color(1.0, 0.86, 0.25)
const DUST := Color(0.42, 0.36, 0.28)
const ROCK := Color(0.32, 0.3, 0.3)
const T_BASH := 0.12
const SHOTS := [0.55, 0.8, 1.05]
var facing := Vector2.RIGHT
var dash := 40.0
var _embers: Array = []  ## [y, 속도, 지연, 길이]
var _rocks: Array = []   ## [각도, 속도, 지연, 크기]


static func spawn(parent: Node, at: Vector2, dir: Vector2, dash_v: float) -> IshmaelSuppressVfx:
	var v := IshmaelSuppressVfx.new()
	v.life = 1.7
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.dash = dash_v
	v.z_index = 22
	v._build()
	parent.add_child(v)
	return v


func _build() -> void:
	for i in 14:
		_embers.append([randf_range(-18.0, 8.0), randf_range(50.0, 120.0), T_BASH + randf() * 0.15, randf_range(3.0, 6.0)])
	for i in 10:  # 앞 두 무리: 돌진 때, 마지막 폭발 때
		_rocks.append([randf_range(-1.1, 0.5), randf_range(50.0, 110.0), T_BASH + 0.05 if i < 5 else SHOTS[2], randf_range(1.5, 3.0)])


## 앞 방향 기준 좌표 (x: 앞, y: 아래)
func _p(x: float, y: float) -> Vector2:
	return facing * x + Vector2(-facing.y, facing.x) * y * (1.0 if facing.x >= 0.0 else -1.0) + Vector2(0, -10)


func _target() -> Vector2:
	return _p(dash + 22.0, 0.0)


func _draw_base() -> void:
	# 뒤로 일어나는 흙먼지 구름
	var dq := t / 0.6
	if dq < 1.0:
		var a := 1.0 - dq
		for k in 4:
			Fx.ellipse(self, _p(-8.0 - k * 9.0 - 10.0 * dq, 8.0 - k), 6.0 + k * 2.0 + 6.0 * dq, Color(DUST, 0.45 * a), 0.55)
	# 남색 휘두름 자국 (앞으로 크게 휩쓴다)
	var sq := (t - T_BASH) / 0.5
	if sq > 0.0 and sq < 1.0:
		var a := 1.0 - sq
		var sgn := 1.0 if facing.x >= 0.0 else -1.0
		var c := _p(dash * 0.6, 2.0)
		var a0 := facing.angle() - PI * 0.6 * sgn
		var pts := Fx.arc_points(c, 26.0 + 6.0 * sq, a0, a0 + PI * 1.0 * Fx.ease_out(minf(1.0, sq * 4.0)) * sgn, 20)
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		for k in pts.size():
			ws.append(14.0 * sin(PI * k / (pts.size() - 1.0)) + 1.0)
			cs.append(Color(NAVY, 0.9 * a))
		Fx.ribbon(self, pts, ws, cs)
	# 바닥 붉은 자국
	if t > T_BASH:
		var fade := 1.0 - clampf((t - 1.3) / 0.4, 0.0, 1.0)
		var q := clampf((t - T_BASH) / 0.3, 0.0, 1.0)
		draw_line(_p(0.0, 16.0), _p((dash + 30.0) * q, 16.0), Color(0.5, 0.05, 0.06, 0.7 * fade), 1.5)
	# 돌 조각
	for r: Array in _rocks:
		var rq := (t - float(r[2])) / 0.6
		if rq <= 0.0 or rq >= 1.0:
			continue
		var base := _p(dash * 0.5, 0.0) if float(r[2]) < 0.5 else _target()
		var dir := facing.rotated(float(r[0]) * (1.0 if facing.x >= 0.0 else -1.0))
		var p := base + dir * float(r[1]) * Fx.ease_out(rq) + Vector2(0, 40.0 * rq * rq)
		draw_rect(Rect2(p - Vector2.ONE * float(r[3]) * 0.5, Vector2.ONE * float(r[3])), Color(ROCK, 1.0 - rq * rq))


func draw_glow(ci: CanvasItem) -> void:
	# 방패가 부딪치는 붉은·분홍 충격 섬광
	var bq := (t - T_BASH) / 0.25
	if bq > 0.0 and bq < 1.0:
		var a := 1.0 - bq
		Fx.glow(ci, _p(dash * 0.5, 0.0), 26.0 * (0.6 + bq), Color(PINK, 0.8 * a))
		Fx.ellipse(ci, _p(dash * 0.5, 0.0), 12.0 + 8.0 * bq, Color(PINK, 0.6 * a), 0.7)
	# 남색 휘두름의 밝은 테두리
	var sq := (t - T_BASH) / 0.35
	if sq > 0.0 and sq < 1.0:
		var a := 1.0 - sq
		var sgn := 1.0 if facing.x >= 0.0 else -1.0
		var a0 := facing.angle() - PI * 0.6 * sgn
		var pts := Fx.arc_points(_p(dash * 0.6, 2.0), 28.0, a0, a0 + PI * Fx.ease_out(minf(1.0, sq * 3.0)) * sgn, 20)
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		for k in pts.size():
			ws.append(1.8 * a + 0.3)
			cs.append(Color(NAVY_HI, a))
		Fx.ribbon(ci, pts, ws, cs)
	# 앞으로 날아가는 주황 불티
	for e: Array in _embers:
		var eq := (t - float(e[2])) / 0.5
		if eq <= 0.0 or eq >= 1.0:
			continue
		var p := _p(dash * 0.4 + float(e[1]) * Fx.ease_out(eq), float(e[0]))
		Fx.streak(ci, p, p - facing * float(e[3]), 1.3, Color(ORANGE, 1.0 - eq))
	# 권총 사격
	for i in SHOTS.size():
		var st: float = SHOTS[i]
		var big := i == SHOTS.size() - 1
		var mq := (t - st) / 0.12
		if mq > 0.0 and mq < 1.0:  # 총구 불꽃 + 총알 줄기
			var a := 1.0 - mq
			Fx.glow(ci, _p(16.0, -2.0), 8.0, Color(ORANGE, a))
			Fx.streak(ci, _p(18.0, -2.0), _target().lerp(_p(18.0, -2.0), 1.0 - minf(1.0, mq * 3.0)), 2.0 * a, Color(YELLOW, a))
		var xq := (t - st - 0.05) / (0.55 if big else 0.3)
		if xq > 0.0 and xq < 1.0:  # 대상 폭발
			var a := 1.0 - xq
			var r := (38.0 if big else 18.0) * Fx.ease_out(minf(1.0, xq * 3.0))
			Fx.glow(ci, _target(), r * 1.4, Color(ORANGE, 0.8 * a))
			Fx.glow(ci, _target(), r * 0.8, Color(YELLOW, a))
			Fx.star(ci, _target(), r, Color(YELLOW, a))
			var n := 12 if big else 7
			for k in n:
				var ang := TAU * k / n + float(i) * 0.4
				var d := Vector2.RIGHT.rotated(ang)
				Fx.streak(ci, _target() + d * r * 0.5, _target() + d * r * (1.2 + 0.3 * float(k % 2)), 1.6 * a, Color(ORANGE, a))
