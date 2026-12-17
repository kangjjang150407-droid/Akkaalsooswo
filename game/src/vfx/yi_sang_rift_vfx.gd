class_name YiSangRiftVfx
extends FxNode
## 차원의 틈 (W사 3등급 정리 요원 이상) 연출. 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  검푸른 잔상을 남기며 사라진다
##  0.05  보라·청록 픽셀 글리치 줄기가 대상까지 뻗는다 (네모 픽셀이 흩날림)
##  0.25  주황 가로 섬광 + 보라·청록 칼날 호 + 보라 번개 + 돌 조각, 화면 번쩍·흔들림
##  0.50  보라 초승달 한 번 더
##  0.70  세로 보라·청록 호 + 길게 뻗는 주황 광선, 바닥에 붉은 피 자국
##  1.00  거대한 검보라 세로 차원 틈이 열린다 (분홍 테두리·청록 소용돌이·주황 가로선), 화면이 푸르게 물든다
##  충전을 소모해 피해가 늘었으면 틈이 더 크고 밝다

const PURPLE := Color(0.62, 0.3, 1.0)
const MAGENTA := Color(1.0, 0.25, 0.85)
const CYAN := Color(0.35, 0.85, 1.0)
const ORANGE := Color(1.0, 0.6, 0.15)
const VOID := Color(0.04, 0.0, 0.08)
const T_GLITCH := 0.05
const T_SLASH := 0.25
const T_CRES := 0.5
const T_VERT := 0.7
const T_RIFT := 1.0
var facing := Vector2.RIGHT
var dash := 70.0
var power := 0.0
var _pix: Array = []     ## 글리치 픽셀 [앞 위치 비율, 세로, 색, 크기, 흩날림 속도]
var _rocks: Array = []   ## [각도, 속도, 크기, 회전]
var _sparks: Array = []  ## [각도, 속도, 길이]
var _bolts: Array = []   ## 번개 꺾은선
var _swirl: Array = []   ## 틈 아래 소용돌이 입자 [각도, 반지름, 속도]
var _fired := {}


static func spawn(parent: Node, at: Vector2, dir: Vector2, dash_v: float, bonus: float = 0.0) -> YiSangRiftVfx:
	var v := YiSangRiftVfx.new()
	v.life = 2.0
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.dash = dash_v
	v.power = bonus
	v.z_index = 22
	v._build()
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_ys_w", "ready"), at, v.facing, Color(0.12, 0.18, 0.4, 0.8), 4, 10.0)
	return v


func _build() -> void:
	for i in 40:
		_pix.append([randf(), randf_range(-8.0, 8.0), PURPLE if randf() < 0.5 else (CYAN if randf() < 0.7 else MAGENTA), randf_range(1.0, 3.0), randf_range(-30.0, 30.0)])
	for i in 12:
		_rocks.append([randf_range(-PI * 0.95, -PI * 0.05), randf_range(40.0, 100.0), randf_range(1.5, 3.2), randf() * TAU])
	for i in 18:
		_sparks.append([randf() * TAU, randf_range(30.0, 90.0), randf_range(2.0, 6.0)])
	for i in 3:
		_bolts.append(_bolt(_target() + Vector2(randf_range(-8, 8), randf_range(-16, -4)), randf_range(-PI, 0.0), randf_range(26.0, 44.0)))
	for i in 24:
		_swirl.append([randf() * TAU, randf_range(6.0, 22.0), randf_range(2.0, 5.0)])


func _bolt(from: Vector2, ang: float, length: float) -> PackedVector2Array:
	var pts := PackedVector2Array([from])
	var d := Vector2.RIGHT.rotated(ang)
	var n := 6
	for k in n:
		var p := from + d * length * (k + 1) / n + Vector2(-d.y, d.x) * randf_range(-5.0, 5.0)
		pts.append(p)
	return pts


## 앞 방향 기준 좌표 (x: 앞, y: 아래)
func _p(x: float, y: float) -> Vector2:
	return facing * x + Vector2(0, y) + Vector2(0, -10)


func _target() -> Vector2:
	return _p(dash * 0.75 + 6.0, 0.0)


func _shake(v: float) -> void:
	var cam := get_viewport().get_camera_2d() if get_viewport() else null
	if cam and cam.has_method("shake"):
		cam.call("shake", v)


func _update(_delta: float) -> void:
	if t >= T_SLASH and not _fired.has("slash"):
		_fired["slash"] = true
		_shake(3.5)
		Gfx.flash(get_parent(), global_position + _target(), ORANGE, 1.2, 1.6, 0.25)
		Fx.ghosts(get_parent(), IdentityArt.pose_texture("id_ys_w", "strike"), global_position + _p(dash, 10.0), facing, Color(0.5, 0.3, 1.0, 0.7), 3, 8.0)
	if t >= T_VERT and not _fired.has("vert"):
		_fired["vert"] = true
		_shake(2.5)
		Gfx.flash(get_parent(), global_position + _target(), PURPLE, 1.0, 1.4, 0.25)
	if t >= T_RIFT and not _fired.has("rift"):
		_fired["rift"] = true
		_shake(5.0 + power * 6.0)
		Gfx.flash(get_parent(), global_position + _target(), MAGENTA, 1.6 + power, 2.0, 0.4)
		if Gfx.high:
			Shockwave.spawn(get_parent(), global_position + _target(), 44.0, 0.018, 0.4)


func _rift_open() -> float:
	var q := (t - T_RIFT) / 0.85
	if q <= 0.0 or q >= 1.0:
		return 0.0
	return Fx.ease_out(minf(1.0, q * 5.0)) * (1.0 - pow(maxf(0.0, (q - 0.6) / 0.4), 2.0))


func _draw_base() -> void:
	var tg := _target()
	var big := 1.0 + power
	# 첫 섬광 때 주황 번쩍, 차원 틈 때 화면이 푸르게
	var fq := (t - T_SLASH) / 0.2
	if fq > 0.0 and fq < 1.0:
		draw_rect(Rect2(-420, -260, 840, 520), Color(0.4, 0.18, 0.05, 0.25 * (1.0 - fq)))
	var bq := (t - T_RIFT) / 0.9
	if bq > 0.0 and bq < 1.0:
		draw_rect(Rect2(-420, -260, 840, 520), Color(0.05, 0.08, 0.3, 0.38 * sin(PI * bq)))
	# 바닥 피 자국
	if t > T_VERT:
		var fade := 1.0 - clampf((t - 1.6) / 0.4, 0.0, 1.0)
		var q := clampf((t - T_VERT) / 0.25, 0.0, 1.0)
		for k in 3:
			var y := 14.0 + k * 1.5
			draw_line(_p(dash - 30.0 + k * 6.0, y), _p(dash - 30.0 + (60.0 - k * 10.0) * q, y), Color(0.55, 0.04, 0.06, (0.8 - k * 0.2) * fade), 1.5)
	# 돌 조각
	for r: Array in _rocks:
		var rq := (t - T_SLASH) / 0.75
		if rq <= 0.0 or rq >= 1.0:
			continue
		var d := Vector2.RIGHT.rotated(float(r[0]))
		var p := tg + d * float(r[1]) * Fx.ease_out(rq) + Vector2(0, 55.0 * rq * rq)
		var s := float(r[2])
		var rot := float(r[3]) + rq * 9.0
		draw_colored_polygon(PackedVector2Array([p + Vector2(s, 0).rotated(rot), p + Vector2(0, s * 0.8).rotated(rot), p + Vector2(-s, 0).rotated(rot), p + Vector2(0, -s * 0.7).rotated(rot)]), Color(0.42, 0.36, 0.32, 1.0 - rq * rq))
	# 차원 틈의 검은 속 (보통 혼합으로 진하게)
	var o := _rift_open()
	if o > 0.0:
		var h := 70.0 * big * (0.4 + 0.6 * o)
		var w := 12.0 * big * o
		var pts := PackedVector2Array()
		for k in 24:
			var a := TAU * k / 24.0
			pts.append(tg + Vector2(cos(a) * w * (1.0 + 0.15 * sin(t * 30.0 + k)), sin(a) * h))
		draw_colored_polygon(pts, Color(VOID, 0.92))
		draw_colored_polygon(_scale_pts(pts, tg, 0.6), Color(0.0, 0.0, 0.0, 0.95))


func _scale_pts(pts: PackedVector2Array, c: Vector2, k: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p: Vector2 in pts:
		out.append(c + (p - c) * Vector2(k, 0.92))
	return out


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


func draw_glow(ci: CanvasItem) -> void:
	var tg := _target()
	var sgn := 1.0 if facing.x >= 0.0 else -1.0
	var big := 1.0 + power
	# 보라·청록 픽셀 글리치 줄기
	var gq := (t - T_GLITCH) / 0.35
	if gq > 0.0 and gq < 1.0:
		var a := 1.0 - gq
		var reach := Fx.ease_out(minf(1.0, gq * 4.0))
		for k in 5:
			var y := -6.0 + k * 3.0
			Fx.streak(ci, _p(0.0, y), _p((dash + 10.0) * reach, y + randf_range(-1, 1)), 2.0 * a, Color(PURPLE.lerp(CYAN, k / 4.0), 0.8 * a))
		for px: Array in _pix:
			var f := float(px[0])
			if f > reach:
				continue
			var p := _p((dash + 10.0) * f, float(px[1])) + Vector2(0, float(px[4]) * gq)
			var s := float(px[3])
			ci.draw_rect(Rect2(p - Vector2(s, s) * 0.5, Vector2(s, s)), Color(px[2] as Color, a))
	# 주황 가로 섬광 + 보라·청록 칼날 호 + 번개
	var sq := (t - T_SLASH) / 0.4
	if sq > 0.0 and sq < 1.0:
		var a := 1.0 - sq
		var reach_len := 120.0 * Fx.ease_out(minf(1.0, sq * 5.0))
		Fx.streak(ci, tg - facing * reach_len * 0.6 + Vector2(0, 4), tg + facing * reach_len + Vector2(0, -4), 5.0 * a, Color(ORANGE, a))
		Fx.streak(ci, tg - facing * reach_len * 0.5 + Vector2(0, 4), tg + facing * reach_len * 0.9 + Vector2(0, -4), 1.5 * a, Color(1.0, 0.95, 0.8, a))
		var a0 := facing.angle() - PI * 0.75 * sgn
		var a1 := a0 + PI * 1.2 * Fx.ease_out(minf(1.0, sq * 4.0)) * sgn
		_crescent(ci, tg, 30.0, a0, a1, 9.0 * a, Color(PURPLE, 0.85 * a), Color(CYAN, a))
		Fx.glow(ci, tg, 34.0, Color(ORANGE, 0.5 * a))
		Fx.glow(ci, tg, 12.0, Color(1, 1, 1, 0.8 * a))
		for b: PackedVector2Array in _bolts:
			var jag := PackedVector2Array()
			for p: Vector2 in b:
				jag.append(p + Vector2(randf_range(-1.5, 1.5), randf_range(-1.5, 1.5)))
			ci.draw_polyline(jag, Color(MAGENTA, 0.8 * a), 2.0, true)
			ci.draw_polyline(jag, Color(0.95, 0.85, 1.0, a), 1.0, true)
	for sp: Array in _sparks:
		var q := (t - T_SLASH) / 0.5
		if q <= 0.0 or q >= 1.0:
			continue
		var d := Vector2.RIGHT.rotated(float(sp[0]))
		var p := tg + d * float(sp[1]) * Fx.ease_out(q) + Vector2(0, 25.0 * q * q)
		Fx.streak(ci, p, p - d * float(sp[2]), 1.3, Color(ORANGE.lerp(PURPLE, q), 1.0 - q))
	# 보라 초승달 한 번 더
	var cq := (t - T_CRES) / 0.3
	if cq > 0.0 and cq < 1.0:
		var a := 1.0 - cq
		var a0 := facing.angle() + PI * 0.6 * sgn
		var a1 := a0 - PI * 1.0 * Fx.ease_out(minf(1.0, cq * 4.0)) * sgn
		_crescent(ci, tg + Vector2(0, 2), 22.0, a0, a1, 6.0 * a, Color(PURPLE, 0.8 * a), Color(0.9, 0.9, 1.0, a))
	# 세로 보라·청록 호 + 길게 뻗는 주황 광선
	var vq := (t - T_VERT) / 0.35
	if vq > 0.0 and vq < 1.0:
		var a := 1.0 - vq
		var a0 := -PI * 0.5 - 0.3 * sgn
		var a1 := a0 + PI * 1.0 * Fx.ease_out(minf(1.0, vq * 4.0)) * sgn
		_crescent(ci, tg, 26.0, a0, a1, 7.0 * a, Color(CYAN, 0.8 * a), Color(PURPLE.lerp(Color.WHITE, 0.5), a))
		var reach_len := 150.0 * Fx.ease_out(minf(1.0, vq * 6.0))
		Fx.streak(ci, tg - facing * reach_len * 0.5 + Vector2(0, 2), tg + facing * reach_len + Vector2(0, -2), 3.5 * a, Color(ORANGE, a))
		for k in 6:
			var off := Vector2(randf_range(-40, 60) * sgn, randf_range(-20, 10))
			Fx.streak(ci, tg + off, tg + off + facing * 8.0, 1.5 * a, Color(ORANGE, 0.8 * a))
	# 거대한 차원 틈: 분홍·보라 테두리, 청록 소용돌이, 주황 가로선
	var o := _rift_open()
	if o > 0.0:
		var h := 70.0 * big * (0.4 + 0.6 * o)
		var w := 12.0 * big * o
		var rim := PackedVector2Array()
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		for k in 33:
			var a := TAU * k / 32.0
			rim.append(tg + Vector2(cos(a) * w * (1.0 + 0.15 * sin(t * 30.0 + k)), sin(a) * h))
			ws.append(4.0 + 2.0 * absf(cos(a)))
			cs.append(Color(MAGENTA.lerp(PURPLE, absf(sin(a))), o))
		Fx.ribbon(ci, rim, ws, cs)
		Fx.glow(ci, tg + Vector2(0, -h * 0.5), 26.0 * big, Color(PURPLE, 0.35 * o))
		Fx.glow(ci, tg + Vector2(0, h * 0.5), 26.0 * big, Color(PURPLE, 0.35 * o))
		Fx.glow(ci, tg, 40.0 * big, Color(MAGENTA, 0.3 * o))
		Fx.streak(ci, tg - facing * 110.0, tg + facing * 110.0 + Vector2(0, -6), 2.5 * o, Color(ORANGE, o))
		# 틈 밑동의 청록 소용돌이
		for sw: Array in _swirl:
			var ang := float(sw[0]) + t * float(sw[2]) * sgn
			var r := float(sw[1]) * big
			var p := tg + Vector2(cos(ang) * r * 1.6, sin(ang) * r * 0.5 + h * 0.75)
			var tail := tg + Vector2(cos(ang - 0.35 * sgn) * r * 1.6, sin(ang - 0.35 * sgn) * r * 0.5 + h * 0.75)
			Fx.streak(ci, tail, p, 1.5, Color(CYAN, 0.8 * o))
		# 흩날리는 네모 픽셀
		for k in 10:
			var p := tg + Vector2(randf_range(-30, 30), randf_range(-h, h))
			ci.draw_rect(Rect2(p, Vector2(2, 2)), Color(MAGENTA if k % 2 == 0 else CYAN, o))
