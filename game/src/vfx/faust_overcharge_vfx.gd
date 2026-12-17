class_name FaustOverchargeVfx
extends FxNode
## 과충전 (W사 2등급 정리 요원 파우스트) 연출. 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  검푸른 잔상을 남기며 돌진
##  0.10  파란 줄기 + 대상에서 주황 폭발 (화면 번쩍·흔들림)
##  0.30  보라·파랑 칼날 가로 베기
##  0.45  주황 폭발 한 번 더 + 파란 불똥 + 위로 솟구치는 돌 조각
##  0.70  파랑·빨강 X자 교차 베기
##  0.90  세로 분홍 광선 + 청록 고리 + 파란 번개
##  1.10  바닥에서 솟는 큰 파란 번개 (충전을 많이 쏟을수록 크고 많음), 바닥 피 자국
##  과열(행동 불가) 동안의 몸 전류는 OverheatSparksVfx

const BLUE := Color(0.25, 0.6, 1.0)
const CYAN := Color(0.45, 0.95, 1.0)
const PURPLE := Color(0.6, 0.35, 1.0)
const PINK := Color(1.0, 0.3, 0.6)
const RED := Color(1.0, 0.2, 0.25)
const ORANGE := Color(1.0, 0.6, 0.15)
const YELLOW := Color(1.0, 0.88, 0.4)
const T_BOOM1 := 0.1
const T_SLASH := 0.3
const T_BOOM2 := 0.45
const T_X := 0.7
const T_BEAM := 0.9
const T_BOLT := 1.1
var facing := Vector2.RIGHT
var dash := 64.0
var power := 0.0
var _rocks: Array = []
var _sparks: Array = []
var _rays: Array = []
var _bolts: Array = []
var _fired := {}


static func spawn(parent: Node, at: Vector2, dir: Vector2, dash_v: float, spent: int) -> FaustOverchargeVfx:
	var v := FaustOverchargeVfx.new()
	v.life = 2.0
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.dash = dash_v
	v.power = clampf(spent / 20.0, 0.0, 1.0)
	v.z_index = 22
	v._build()
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_fa_w", "ready"), at, v.facing, Color(0.12, 0.2, 0.45, 0.8), 4, 10.0)
	return v


func _build() -> void:
	for i in 14:
		_rocks.append([randf_range(-PI * 0.8, -PI * 0.2), randf_range(60.0, 130.0), randf_range(1.5, 3.2), randf() * TAU])
	for i in 22:
		_sparks.append([randf() * TAU, randf_range(30.0, 100.0), randf_range(2.0, 6.0)])
	for i in 20:
		_rays.append([TAU * i / 20.0 + randf_range(-0.1, 0.1), randf_range(25.0, 55.0)])
	var n := 3 + int(power * 4.0)
	for i in n:
		var base := _p(dash * 0.5 + randf_range(-30.0, 40.0), randf_range(8.0, 16.0))
		_bolts.append(_bolt(base, -PI * 0.5 + randf_range(-0.7, 0.7), randf_range(40.0, 70.0) * (1.0 + power * 0.6)))


func _bolt(from: Vector2, ang: float, length: float) -> PackedVector2Array:
	var pts := PackedVector2Array([from])
	var d := Vector2.RIGHT.rotated(ang)
	var n := 8
	for k in n:
		pts.append(from + d * length * (k + 1) / n + Vector2(-d.y, d.x) * randf_range(-6.0, 6.0))
	return pts


func _p(x: float, y: float) -> Vector2:
	return facing * x + Vector2(0, y) + Vector2(0, -10)


func _target() -> Vector2:
	return _p(dash * 0.75 + 6.0, 0.0)


func _shake(v: float) -> void:
	var cam := get_viewport().get_camera_2d() if get_viewport() else null
	if cam and cam.has_method("shake"):
		cam.call("shake", v)


func _update(_delta: float) -> void:
	if t >= T_BOOM1 and not _fired.has("b1"):
		_fired["b1"] = true
		_shake(3.0)
		Gfx.flash(get_parent(), global_position + _target(), ORANGE, 1.2, 1.5, 0.25)
	if t >= T_BOOM2 and not _fired.has("b2"):
		_fired["b2"] = true
		_shake(3.5)
		Gfx.flash(get_parent(), global_position + _target(), ORANGE, 1.3, 1.6, 0.25)
		Fx.ghosts(get_parent(), IdentityArt.pose_texture("id_fa_w", "strike"), global_position + _p(dash * 0.6, 10.0), facing, Color(0.3, 0.6, 1.0, 0.7), 3, 8.0)
	if t >= T_BEAM and not _fired.has("beam"):
		_fired["beam"] = true
		_shake(2.5)
		Gfx.flash(get_parent(), global_position + _target(), PINK, 1.2, 1.5, 0.25)
	if t >= T_BOLT and not _fired.has("bolt"):
		_fired["bolt"] = true
		_shake(4.0 + power * 5.0)
		Gfx.flash(get_parent(), global_position + _p(dash * 0.5, 0.0), BLUE, 1.5 + power, 2.0, 0.35)
		if Gfx.high:
			Shockwave.spawn(get_parent(), global_position + _p(dash * 0.5, 8.0), 36.0, 0.014, 0.35)


func _draw_base() -> void:
	var tg := _target()
	for fq: float in [(t - T_BOOM1) / 0.18, (t - T_BOOM2) / 0.18]:
		if fq > 0.0 and fq < 1.0:
			draw_rect(Rect2(-420, -260, 840, 520), Color(0.4, 0.2, 0.05, 0.2 * (1.0 - fq)))
	var bq := (t - T_BOLT) / 0.6
	if bq > 0.0 and bq < 1.0:
		draw_rect(Rect2(-420, -260, 840, 520), Color(0.04, 0.1, 0.3, (0.3 + 0.15 * power) * sin(PI * bq)))
	# 바닥 피 자국
	if t > T_BOOM1:
		var fade := 1.0 - clampf((t - 1.6) / 0.4, 0.0, 1.0)
		var q := clampf((t - T_BOOM1) / 0.3, 0.0, 1.0)
		draw_line(_p(dash * 0.5, 14.0), _p(dash * 0.5 + 70.0 * q, 14.0), Color(0.55, 0.04, 0.06, 0.8 * fade), 1.5)
		draw_line(_p(dash * 0.5 + 6.0, 15.5), _p(dash * 0.5 + 50.0 * q, 15.5), Color(0.4, 0.02, 0.04, 0.6 * fade), 1.0)
	# 위로 솟구치는 돌 조각
	for r: Array in _rocks:
		var rq := (t - T_BOOM2) / 0.9
		if rq <= 0.0 or rq >= 1.0:
			continue
		var d := Vector2.RIGHT.rotated(float(r[0]))
		var p := tg + d * float(r[1]) * Fx.ease_out(rq) + Vector2(0, 90.0 * rq * rq)
		var s := float(r[2])
		var rot := float(r[3]) + rq * 9.0
		draw_colored_polygon(PackedVector2Array([p + Vector2(s, 0).rotated(rot), p + Vector2(0, s * 0.8).rotated(rot), p + Vector2(-s, 0).rotated(rot), p + Vector2(0, -s * 0.7).rotated(rot)]), Color(0.42, 0.36, 0.3, 1.0 - rq * rq))


func _crescent(ci: CanvasItem, c: Vector2, r: float, a0: float, a1: float, w: float, col: Color, core: Color) -> void:
	var pts := Fx.arc_points(c, r, a0, a1, 22)
	var ws := PackedFloat32Array()
	var cs := PackedColorArray()
	var ws2 := PackedFloat32Array()
	var cs2 := PackedColorArray()
	for k in pts.size():
		var f := sin(PI * k / (pts.size() - 1.0))
		ws.append(w * f + 0.5)
		cs.append(col)
		ws2.append(w * 0.35 * f + 0.3)
		cs2.append(core)
	Fx.ribbon(ci, pts, ws, cs)
	Fx.ribbon(ci, pts, ws2, cs2)


func _explosion(ci: CanvasItem, c: Vector2, q: float) -> void:
	var a := 1.0 - q
	var g := Fx.ease_out(minf(1.0, q * 3.0))
	Fx.glow(ci, c, 46.0 * g, Color(ORANGE, 0.7 * a))
	Fx.glow(ci, c, 20.0 * g, Color(YELLOW, a))
	Fx.glow(ci, c, 8.0, Color(1, 1, 1, a))
	Fx.star(ci, c, 24.0 * g, Color(YELLOW, a))
	for ry: Array in _rays:
		var d := Vector2.RIGHT.rotated(float(ry[0]))
		Fx.streak(ci, c + d * 8.0 * g, c + d * (8.0 + float(ry[1]) * g), 2.0 * a, Color(YELLOW.lerp(ORANGE, float(ry[1]) / 55.0), a))


func _jag(ci: CanvasItem, pts: PackedVector2Array, grow: float, col: Color, w: float) -> void:
	var n := maxi(2, int(pts.size() * grow))
	var jag := PackedVector2Array()
	for k in n:
		jag.append(pts[k] + Vector2(randf_range(-1.5, 1.5), randf_range(-1.5, 1.5)))
	ci.draw_polyline(jag, col, w + 1.5, true)
	ci.draw_polyline(jag, Color(0.9, 0.97, 1.0, col.a), w * 0.5, true)


func draw_glow(ci: CanvasItem) -> void:
	var tg := _target()
	var sgn := 1.0 if facing.x >= 0.0 else -1.0
	# 돌진하는 파란 줄기
	var dq := t / 0.3
	if dq < 1.0:
		var a := 1.0 - dq
		var reach := Fx.ease_out(minf(1.0, dq * 3.0))
		for k in 3:
			var y := -4.0 + k * 4.0
			Fx.streak(ci, _p(0.0, y), _p((dash * 0.75 + 6.0) * reach, y), 2.5 * a, Color(BLUE.lerp(CYAN, k / 2.0), 0.85 * a))
	# 주황 폭발 두 번
	for tb: float in [T_BOOM1, T_BOOM2]:
		var q := (t - tb) / 0.4
		if q > 0.0 and q < 1.0:
			_explosion(ci, tg + (Vector2(6, -4) if tb == T_BOOM2 else Vector2.ZERO), q)
	# 파란 불똥
	for sp: Array in _sparks:
		var q := (t - T_BOOM2) / 0.5
		if q <= 0.0 or q >= 1.0:
			continue
		var d := Vector2.RIGHT.rotated(float(sp[0]))
		var p := tg + d * float(sp[1]) * Fx.ease_out(q) + Vector2(0, 25.0 * q * q)
		Fx.streak(ci, p, p - d * float(sp[2]), 1.3, Color(CYAN.lerp(ORANGE, q * 0.5), 1.0 - q))
	# 보라·파랑 가로 베기
	var sq := (t - T_SLASH) / 0.3
	if sq > 0.0 and sq < 1.0:
		var a := 1.0 - sq
		var a0 := facing.angle() - PI * 0.4 * sgn
		var a1 := a0 + PI * 0.9 * Fx.ease_out(minf(1.0, sq * 4.0)) * sgn
		_crescent(ci, tg + Vector2(0, 4), 28.0, a0, a1, 7.0 * a, Color(PURPLE, 0.85 * a), Color(CYAN, a))
	# 파랑·빨강 X자 교차 베기
	var xq := (t - T_X) / 0.3
	if xq > 0.0 and xq < 1.0:
		var a := 1.0 - xq
		var half := 34.0 * Fx.ease_out(minf(1.0, xq * 5.0))
		var d1 := Vector2(1, -1).normalized()
		var d2 := Vector2(1, 1).normalized()
		Fx.streak(ci, tg - d1 * half, tg + d1 * half, 3.0 * a, Color(BLUE, a))
		Fx.streak(ci, tg - d2 * half, tg + d2 * half, 3.0 * a, Color(RED, a))
		Fx.streak(ci, tg - d1 * half * 0.8, tg + d1 * half * 0.8, 1.0 * a, Color(1, 1, 1, a))
		Fx.glow(ci, tg, 12.0, Color(PINK, 0.6 * a))
	# 세로 분홍 광선 + 청록 고리 + 파란 번개
	var vq := (t - T_BEAM) / 0.35
	if vq > 0.0 and vq < 1.0:
		var a := 1.0 - vq
		var h := 60.0 * Fx.ease_out(minf(1.0, vq * 5.0))
		Fx.streak(ci, tg + Vector2(0, -h), tg + Vector2(0, h * 0.6), 6.0 * a, Color(PINK, a))
		Fx.streak(ci, tg + Vector2(0, -h * 0.9), tg + Vector2(0, h * 0.5), 2.0 * a, Color(1, 0.9, 1.0, a))
		Fx.ring(ci, tg + Vector2(0, 4), 10.0 + vq * 14.0, 2.0 * a, Color(CYAN, a), 0.35)
		for k in 2:
			var b := _bolt(tg + Vector2(0, -10), -PI * 0.5 + (k - 0.5) * 1.6, 26.0)
			_jag(ci, b, 1.0, Color(BLUE, a), 1.5)
	# 바닥에서 솟는 큰 파란 번개
	var lq := (t - T_BOLT) / 0.7
	if lq > 0.0 and lq < 1.0:
		var a := 1.0 - lq
		var grow := minf(1.0, lq * 6.0)
		for b: PackedVector2Array in _bolts:
			_jag(ci, b, grow, Color(BLUE, a), 2.0 + power)
			Fx.glow(ci, b[0], 10.0, Color(CYAN, 0.5 * a))
		Fx.glow(ci, _p(dash * 0.5, 6.0), 40.0 * (1.0 + power), Color(BLUE, 0.4 * a))
