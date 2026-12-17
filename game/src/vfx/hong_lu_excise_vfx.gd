class_name HongLuExciseVfx
extends FxNode
## 대상 적출 (K사 3등급 적출직 홍루) 연출. 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  언월도를 끌며 달려든다 (짙은 녹색 잔상, 뒤로 흙먼지)
##  0.15  머리 위 가로 회전 베기: 납작한 초록 타원 고리 + 회색 바람 줄기, 흙먼지가 튄다
##  0.40  크게 원을 그리는 초록 초승달 베기 + 주황 불티 + 초록 안개 (번쩍·흔들림)
##  0.75  초록 가로 속도선 다발 + 노랑·주황 빛줄기로 꿰뚫는 찌르기 (화면 번쩍·충격파)
##  0.95  두 번째 초록 초승달 원 + 떨어지는 초록 방울, 바닥 피 자국

const GREEN := Color(0.45, 1.0, 0.25)
const LIME := Color(0.75, 1.0, 0.4)
const DEEP := Color(0.15, 0.6, 0.1)
const ORANGE := Color(1.0, 0.55, 0.15)
const YELLOW := Color(1.0, 0.9, 0.4)
const T_SPIN := 0.15
const T_MOON := 0.4
const T_THRUST := 0.75
const T_MOON2 := 0.95
var facing := Vector2.RIGHT
var dash := 62.0
var _dust: Array = []    ## [앞 위치, 세로, 크기]
var _winds: Array = []   ## [세로, 길이, 지연]
var _embers: Array = []  ## [각도, 속도, 길이]
var _speed: Array = []   ## [세로, 길이, 지연]
var _drops: Array = []   ## [가로, 속도, 크기]
var _fired := {}


static func spawn(parent: Node, at: Vector2, dir: Vector2, dash_v: float) -> HongLuExciseVfx:
	var v := HongLuExciseVfx.new()
	v.life = 1.8
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.dash = dash_v
	v.z_index = 22
	v._build()
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_hl_kcorp", "ready"), at, v.facing, Color(0.1, 0.3, 0.1, 0.8), 4, 10.0)
	return v


func _build() -> void:
	for i in 10:
		_dust.append([randf_range(-10.0, dash * 0.6), randf_range(-2.0, 4.0), randf_range(4.0, 8.0)])
	for i in 6:
		_winds.append([randf_range(-26.0, -14.0), randf_range(30.0, 50.0), i * 0.02])
	for i in 18:
		_embers.append([randf_range(-PI, PI), randf_range(30.0, 80.0), randf_range(2.0, 5.0)])
	for i in 14:
		_speed.append([randf_range(-10.0, 10.0), randf_range(30.0, 70.0), randf() * 0.08])
	for i in 10:
		_drops.append([randf_range(-16.0, 16.0), randf_range(20.0, 40.0), randf_range(1.0, 2.0)])


func _p(x: float, y: float) -> Vector2:
	return facing * x + Vector2(0, y) + Vector2(0, -10)


func _target() -> Vector2:
	return _p(dash * 0.75 + 6.0, 0.0)


func _shake(v: float) -> void:
	var cam := get_viewport().get_camera_2d() if get_viewport() else null
	if cam and cam.has_method("shake"):
		cam.call("shake", v)


func _update(_delta: float) -> void:
	if t >= T_SPIN and not _fired.has("spin"):
		_fired["spin"] = true
		_shake(1.5)
	if t >= T_MOON and not _fired.has("moon"):
		_fired["moon"] = true
		_shake(3.0)
		Gfx.flash(get_parent(), global_position + _target(), GREEN, 1.3, 1.6, 0.25)
		Fx.ghosts(get_parent(), IdentityArt.pose_texture("id_hl_kcorp", "strike"), global_position + _p(dash * 0.5, 10.0), facing, Color(0.4, 1.0, 0.3, 0.7), 3, 8.0)
	if t >= T_THRUST and not _fired.has("thrust"):
		_fired["thrust"] = true
		_shake(4.0)
		Gfx.flash(get_parent(), global_position + _target(), YELLOW, 1.6, 1.8, 0.3)
		if Gfx.high:
			Shockwave.spawn(get_parent(), global_position + _target(), 36.0, 0.016, 0.35)
	if t >= T_MOON2 and not _fired.has("moon2"):
		_fired["moon2"] = true
		_shake(2.0)
		Gfx.flash(get_parent(), global_position + _target(), GREEN, 1.0, 1.3, 0.25)


## 굵기가 가운데서 가장 넓은 초승달 띠 (가운데 c, 반지름 r, a0 → a1 까지 grow 만큼)
func _moon(ci: CanvasItem, c: Vector2, r: float, a0: float, a1: float, w: float, col: Color, grow: float) -> void:
	var a_end := lerpf(a0, a1, clampf(grow, 0.0, 1.0))
	var pts := Fx.arc_points(c, r, a0, a_end, 24)
	var ws := PackedFloat32Array()
	var cs := PackedColorArray()
	for k in pts.size():
		var f := float(k) / maxf(1.0, pts.size() - 1.0)
		ws.append(w * sin(PI * f) + 0.5)
		cs.append(Color(col.lerp(LIME, f * 0.6), col.a * (0.4 + 0.6 * f)))
	Fx.ribbon(ci, pts, ws, cs)


func _draw_base() -> void:
	var tp := _target()
	# 흙먼지 (달려드는 발밑, 회전 베기 때 튀어오름)
	for d: Array in _dust:
		var q := t / 1.0
		if q >= 1.0:
			continue
		var p := _p(float(d[0]), 10.0 + float(d[1]) - 6.0 * q)
		draw_circle(p, float(d[2]) * (0.5 + q * 0.7), Color(0.5, 0.43, 0.3, 0.5 * (1.0 - q)))
	# 초록 안개 (초승달 베기 뒤)
	var mq := (t - T_MOON) / 0.8
	if mq > 0.0 and mq < 1.0:
		for k in 4:
			draw_circle(tp + Vector2(k * 4.0 - 6.0, -2.0 - mq * 6.0 + k), 6.0 + mq * 8.0, Color(0.2, 0.6, 0.15, 0.22 * (1.0 - mq)))
	# 바닥 피 자국
	var bq := clampf((t - T_MOON) / 0.3, 0.0, 1.0)
	var fade := 1.0 - clampf((t - 1.4) / 0.4, 0.0, 1.0)
	if bq > 0.0:
		var a := _p(dash * 0.3, 11.0)
		draw_line(a, a + facing * (dash * 0.9 * bq), Color(0.5, 0.03, 0.05, 0.75 * fade), 1.0)
		for k in 5:
			draw_circle(tp + Vector2(0, 11) + facing * (k * 5.0 - 4.0) * bq, 0.8 + (k % 2) * 0.5, Color(0.55, 0.04, 0.06, 0.8 * fade))


func draw_glow(ci: CanvasItem) -> void:
	var tp := _target()
	var sgn := 1.0 if facing.x >= 0.0 else -1.0
	var fa := facing.angle()
	# 머리 위 가로 회전 베기 (납작한 초록 고리 + 회색 바람 줄기)
	var sq := (t - T_SPIN) / 0.3
	if sq > 0.0 and sq < 1.0:
		var a := 1.0 - sq
		var c := _p(dash * 0.55, -18.0)
		Fx.ring(ci, c, 18.0 + sq * 8.0, 3.0 * a, Color(GREEN, a), 0.3, 0.0)
		Fx.ring(ci, c, 12.0 + sq * 6.0, 1.5 * a, Color(LIME, a), 0.3, 0.0)
		for w: Array in _winds:
			var wq := clampf((t - T_SPIN - float(w[2])) / 0.25, 0.0, 1.0)
			var y := float(w[0])
			var s := _p(dash * 0.2, y)
			Fx.streak(ci, s, s + facing * float(w[1]) * Fx.ease_out(wq), 1.2, Color(0.75, 0.78, 0.8, 0.6 * a))
	# 크게 원을 그리는 초록 초승달 + 주황 불티
	var mq := (t - T_MOON) / 0.35
	if mq > 0.0 and mq < 1.0:
		var a := 1.0 - mq * mq
		var a0 := fa + PI * 0.75 * sgn
		_moon(ci, tp, 20.0, a0, a0 - PI * 1.7 * sgn, 7.0, Color(GREEN, a), mq * 3.0)
		_moon(ci, tp, 15.0, a0, a0 - PI * 1.6 * sgn, 3.0, Color(DEEP.lightened(0.3), a * 0.8), mq * 3.0)
		Fx.glow(ci, tp, 18.0 * (1.0 - mq), Color(GREEN, 0.5 * a))
	for e: Array in _embers:
		var q := (t - T_MOON) / 0.5
		if q <= 0.0 or q >= 1.0:
			continue
		var d := Vector2.RIGHT.rotated(float(e[0]))
		var p := tp + d * float(e[1]) * Fx.ease_out(q) + Vector2(0, 30.0 * q * q)
		Fx.streak(ci, p, p - d * float(e[2]), 1.2, Color(ORANGE, 1.0 - q))
	# 찌르기: 초록 가로 속도선 + 노랑·주황 빛줄기
	var tq := (t - T_THRUST) / 0.3
	if tq > 0.0 and tq < 1.0:
		var a := 1.0 - tq
		for sp: Array in _speed:
			var sq2 := clampf((t - T_THRUST - float(sp[2])) / 0.15, 0.0, 1.0)
			var s := _p(-10.0, float(sp[0]))
			Fx.streak(ci, s, s + facing * (float(sp[1]) + dash) * sq2, 1.6, Color(GREEN.lerp(LIME, randf() * 0.5), a))
		var b0 := _p(0.0, 0.0)
		var b1 := tp + facing * 40.0 * Fx.ease_out(minf(1.0, tq * 4.0))
		Fx.streak(ci, b0, b1, 4.0 * a, Color(ORANGE, a))
		Fx.streak(ci, b0, b1, 2.0 * a, Color(YELLOW, a))
		Fx.star(ci, tp, 16.0 * a, Color(YELLOW, a))
	# 두 번째 초록 초승달 원 + 떨어지는 초록 방울
	var m2 := (t - T_MOON2) / 0.4
	if m2 > 0.0 and m2 < 1.0:
		var a := 1.0 - m2
		var a0 := fa - PI * 0.6 * sgn
		_moon(ci, tp + Vector2(0, 2), 18.0, a0, a0 + PI * 1.8 * sgn, 6.0, Color(GREEN, a), m2 * 3.0)
		for dp: Array in _drops:
			var p := tp + Vector2(float(dp[0]), 6.0 + float(dp[1]) * m2 * m2)
			ci.draw_rect(Rect2(p, Vector2(1.0, float(dp[2]) + 1.0)), Color(GREEN, a))
