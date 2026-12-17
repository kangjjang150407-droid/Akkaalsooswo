class_name IshmaelRioVfx
extends FxNode
## 이문정주 (남부 리우 협회 4과 이스마엘) 연출. 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  권법 자세: 어두운 잔상, 주먹으로 세로 불꽃 줄기가 모이고 불티가 피어오른다
##  0.25  흙먼지를 차고 들어가며 큰 노란 불꽃 폭발 (뾰족한 불꽃 덩어리 + 흰 심), 흔들림
##  0.45 / 0.60 / 0.75  팔꿈치 연타: 대상에서 주황 불꽃 덩어리가 연달아 터지고 불티가 튄다
##  0.95  큰 노란 폭발: 화면 주황 번쩍, 사방 빛살·돌 조각
##  1.20  불타는 주먹이 혜성처럼 가로로 뻗는다 (긴 불꼬리)
##  1.45  마무리: 굵은 가로 불기둥 + 대상을 세로로 가르는 불꽃 기둥, 화면 번쩍, 크게 흔들림, 불티가 흩날린다
##  바닥에 그을음과 붉은 자국

const ORANGE := Color(1.0, 0.5, 0.1)
const AMBER := Color(1.0, 0.7, 0.2)
const YELLOW := Color(1.0, 0.9, 0.4)
const WHITE := Color(1.0, 0.98, 0.9)
const DUST := Color(0.42, 0.36, 0.28)
const SCORCH := Color(0.12, 0.06, 0.04)
const T_BURST := 0.25
const T_ELBOWS := [0.45, 0.6, 0.75]
const T_BIG := 0.95
const T_COMET := 1.2
const T_FINAL := 1.45
var facing := Vector2.RIGHT
var dash := 40.0
var _embers: Array = []  ## [시각, 각도, 속도, 길이]
var _rise: Array = []    ## [앞, 속도, 지연]
var _rays: Array = []    ## [각도, 길이]
var _rocks: Array = []   ## [각도, 속도, 크기, 회전]
var _lobes: Array = []   ## 불꽃 덩어리 모양 [반지름 비율 ...]
var _fired := {}


static func spawn(parent: Node, at: Vector2, dir: Vector2, dash_v: float) -> IshmaelRioVfx:
	var v := IshmaelRioVfx.new()
	v.life = 2.1
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.dash = dash_v
	v.z_index = 22
	v._build()
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_is_rio", "ready"), at + v.facing * dash_v, v.facing, Color(0.5, 0.12, 0.1, 0.75), 4, 10.0)
	return v


func _build() -> void:
	var times: Array = [T_BURST, T_ELBOWS[0], T_ELBOWS[1], T_ELBOWS[2], T_BIG, T_FINAL]
	for tm: float in times:
		for k in (18 if tm == T_BIG or tm == T_FINAL else 9):
			_embers.append([tm, randf() * TAU, randf_range(30.0, 110.0), randf_range(2.0, 6.0)])
	for i in 12:
		_rise.append([randf_range(-6.0, 6.0), randf_range(30.0, 60.0), randf() * 0.25])
	for i in 24:
		_rays.append([TAU * i / 24.0 + randf_range(-0.08, 0.08), randf_range(40.0, 90.0)])
	for i in 12:
		_rocks.append([randf_range(-PI * 0.95, -PI * 0.05), randf_range(40.0, 100.0), randf_range(1.5, 3.2), randf() * TAU])
	for i in 18:
		_lobes.append(randf_range(0.55, 1.25))


## 앞 방향 기준 좌표 (x: 앞, y: 아래)
func _p(x: float, y: float) -> Vector2:
	return facing * x + Vector2(-facing.y, facing.x) * y * (1.0 if facing.x >= 0.0 else -1.0) + Vector2(0, -10)


func _target() -> Vector2:
	return _p(dash + 14.0, -2.0)


func _update(_delta: float) -> void:
	_once("burst", T_BURST, 2.5, _p(14.0, -2.0))
	for i in T_ELBOWS.size():
		_once("e%d" % i, T_ELBOWS[i], 1.5, _target())
	_once("big", T_BIG, 3.5, _target())
	_once("final", T_FINAL, 5.0, _target())


func _once(key: String, at_t: float, shake: float, pos: Vector2) -> void:
	if t < at_t or _fired.has(key):
		return
	_fired[key] = true
	var cam := get_viewport().get_camera_2d() if get_viewport() else null
	if cam and cam.has_method("shake"):
		cam.call("shake", shake)
	Gfx.flash(get_parent(), global_position + pos, ORANGE, 1.0 + shake * 0.12, 1.7, 0.3)


## 뾰족한 불꽃 덩어리 (주황 바깥 → 노랑 → 흰 심), 매 프레임 살짝 일렁인다
func _flame_blob(ci: CanvasItem, c: Vector2, r: float, a: float, rot: float) -> void:
	for layer in 3:
		var rr := r * (1.0 - layer * 0.3)
		var col: Color = [ORANGE, AMBER, YELLOW][layer]
		var pts := PackedVector2Array()
		var n := _lobes.size()
		for k in n:
			var ang := TAU * k / n + rot
			var lobe := float(_lobes[k]) * (1.0 + 0.12 * sin(t * 30.0 + k))
			var spike := 1.35 if k % 2 == 0 else 0.75
			pts.append(c + Vector2.RIGHT.rotated(ang) * rr * lobe * spike)
		ci.draw_colored_polygon(pts, Color(col, a * (0.75 + layer * 0.1)))
	Fx.glow(ci, c, r * 0.35, Color(WHITE, a))


func _draw_base() -> void:
	# 화면 주황 번쩍 (큰 폭발·마무리)
	for tm: float in [T_BIG, T_FINAL]:
		var q := (t - tm) / 0.3
		if q > 0.0 and q < 1.0:
			draw_rect(Rect2(-420, -260, 840, 520), Color(0.5, 0.18, 0.02, 0.35 * (1.0 - q)))
	# 흙먼지 (차고 들어갈 때)
	var dq := (t - T_BURST) / 0.8
	if dq > 0.0 and dq < 1.0:
		for k in 5:
			Fx.ellipse(self, _p(-6.0 - k * 9.0 - 10.0 * dq, 10.0 - (k % 2) * 3.0), (5.0 + k * 1.6) * (1.0 + dq), Color(DUST, (0.5 - k * 0.07) * (1.0 - dq)), 0.6)
	# 바닥 그을음·붉은 자국
	if t > T_BURST:
		var fade := 1.0 - clampf((t - 1.7) / 0.4, 0.0, 1.0)
		var q := clampf((t - T_BURST) / 0.4, 0.0, 1.0)
		Fx.ellipse(self, _target() + Vector2(0, 22), 22.0 * q, Color(SCORCH, 0.55 * fade), 0.22)
		draw_line(_p(-4.0, 16.0), _p((dash + 30.0) * q, 16.0), Color(0.55, 0.05, 0.06, 0.7 * fade), 1.5)
	# 돌 조각 (큰 폭발)
	for r: Array in _rocks:
		var rq := (t - T_BIG) / 0.75
		if rq <= 0.0 or rq >= 1.0:
			continue
		var d := Vector2.RIGHT.rotated(float(r[0]))
		var p := _target() + d * float(r[1]) * Fx.ease_out(rq) + Vector2(0, 55.0 * rq * rq)
		var s := float(r[2])
		var rot := float(r[3]) + rq * 9.0
		draw_colored_polygon(PackedVector2Array([p + Vector2(s, 0).rotated(rot), p + Vector2(0, s * 0.8).rotated(rot), p + Vector2(-s, 0).rotated(rot), p + Vector2(0, -s * 0.7).rotated(rot)]), Color(0.36, 0.32, 0.3, 1.0 - rq * rq))


func draw_glow(ci: CanvasItem) -> void:
	var tg := _target()
	var fist := _p(12.0, -2.0)
	# 주먹으로 모이는 세로 불꽃 줄기 + 피어오르는 불티
	var gq := t / T_BURST
	if gq < 1.0:
		Fx.streak(ci, fist + Vector2(0, -40.0 * (1.0 - gq)), fist + Vector2(0, 30.0 * (1.0 - gq)), 2.0 + 2.0 * gq, Color(ORANGE, 0.8 * gq))
		Fx.glow(ci, fist, 6.0 + 8.0 * gq, Color(AMBER, gq))
	for rs: Array in _rise:
		var q := (t - float(rs[2])) / 0.5
		if q <= 0.0 or q >= 1.0:
			continue
		var p := fist + Vector2(float(rs[0]), -float(rs[1]) * q)
		Fx.streak(ci, p, p + Vector2(0, 3.0), 1.2, Color(AMBER, 1.0 - q))
	# 큰 노란 불꽃 폭발 (차고 들어갈 때)
	var bq := (t - T_BURST) / 0.4
	if bq > 0.0 and bq < 1.0:
		var a := 1.0 - bq
		var r := 26.0 * Fx.ease_out(minf(1.0, bq * 3.0))
		Fx.glow(ci, _p(14.0, -2.0), r * 1.8, Color(ORANGE, 0.6 * a))
		_flame_blob(ci, _p(14.0, -2.0), r, a, bq)
	# 팔꿈치 연타: 주황 불꽃 덩어리
	for i in T_ELBOWS.size():
		var q := (t - float(T_ELBOWS[i])) / 0.3
		if q <= 0.0 or q >= 1.0:
			continue
		var a := 1.0 - q
		var off := Vector2(randf_range(-2.0, 2.0), (i - 1) * 5.0)
		_flame_blob(ci, tg + off, 14.0 * Fx.ease_out(minf(1.0, q * 3.0)), a, float(i) * 0.7)
		Fx.streak(ci, tg - facing * 18.0 + off, tg + facing * 10.0 + off, 3.0 * a, Color(YELLOW, a))
	# 큰 노란 폭발 + 빛살
	var xq := (t - T_BIG) / 0.55
	if xq > 0.0 and xq < 1.0:
		var a := 1.0 - xq
		var g := Fx.ease_out(minf(1.0, xq * 3.0))
		Fx.glow(ci, tg, 70.0 * g, Color(ORANGE, 0.6 * a))
		_flame_blob(ci, tg, 34.0 * g, a, 0.3)
		Fx.ring(ci, tg, 16.0 + 60.0 * Fx.ease_out(xq), 3.0 * a + 0.5, Color(AMBER, 0.8 * a))
		for ry: Array in _rays:
			var d := Vector2.RIGHT.rotated(float(ry[0]))
			Fx.streak(ci, tg + d * 14.0 * g, tg + d * (14.0 + float(ry[1]) * g), 2.0 * a, Color(YELLOW.lerp(ORANGE, float(ry[1]) / 90.0), a))
	# 불타는 주먹 혜성 (가로로 뻗는 긴 불꼬리)
	var cq := (t - T_COMET) / 0.3
	if cq > 0.0 and cq < 1.0:
		var a := 1.0 - cq * cq
		var head := _p(8.0, -2.0).lerp(tg, Fx.ease_out(cq))
		var tail := head - facing * (30.0 + 20.0 * cq)
		Fx.streak(ci, tail, head, 8.0 * a, Color(ORANGE, 0.85 * a))
		Fx.streak(ci, tail + facing * 10.0, head, 3.0 * a, Color(YELLOW, a))
		_flame_blob(ci, head, 9.0, a, t * 8.0)
	# 마무리: 굵은 가로 불기둥 + 세로 불꽃 기둥
	var fq := (t - T_FINAL) / 0.6
	if fq > 0.0 and fq < 1.0:
		var a := 1.0 - fq
		var g := Fx.ease_out(minf(1.0, fq * 5.0))
		var from := _p(-10.0, -2.0)
		var to := tg + facing * 70.0 * g
		Fx.glow(ci, from.lerp(to, 0.6), 50.0, Color(ORANGE, 0.4 * a))
		Fx.streak(ci, from, to, 18.0 * a, Color(ORANGE, 0.8 * a))
		Fx.streak(ci, from + facing * 8.0, to, 8.0 * a, Color(AMBER, a))
		Fx.streak(ci, from + facing * 16.0, to, 3.0 * a, Color(WHITE, a))
		var top := tg + Vector2(0, -60.0 * g)
		var bot := tg + Vector2(0, 30.0 * g)
		Fx.streak(ci, top, bot, 10.0 * a, Color(ORANGE, 0.9 * a))
		Fx.streak(ci, top + Vector2(0, 6), bot - Vector2(0, 4), 3.5 * a, Color(YELLOW, a))
		_flame_blob(ci, tg, 22.0 * g, a, 1.1)
	# 불티 (중력)
	for e: Array in _embers:
		var q := (t - float(e[0])) / 0.6
		if q <= 0.0 or q >= 1.0:
			continue
		var d := Vector2.RIGHT.rotated(float(e[1]))
		var c := _p(14.0, -2.0) if float(e[0]) == T_BURST else tg
		var p := c + d * float(e[2]) * Fx.ease_out(q) + Vector2(0, 28.0 * q * q)
		Fx.streak(ci, p, p - d * float(e[3]), 1.4, Color(AMBER.lerp(ORANGE, q), 1.0 - q))
