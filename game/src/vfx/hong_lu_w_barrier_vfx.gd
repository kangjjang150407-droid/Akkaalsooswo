class_name HongLuWBarrierVfx
extends FxNode
## 충전 역장 전개 (W사 2등급 정리 요원 홍루) 연출. 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  몸을 낮춰 창을 끌며 달려든다 (푸른 잔상, 창끝 푸른 빛 꼬리)
##  0.14  크게 내지르는 찌르기: 흰·파랑 전기 폭발 + 보라 번개 + 앞으로 뻗는 주황 빛줄기 + 튀는 돌 조각
##  0.42  가로 베기 두 번: 납작한 보라 원반 고리 + 지직거리는 보라 번개, 바닥 피 줄
##  0.72  다가가 세로로 크게 내리 벤다: 흰·보라 세로 빛줄기 + 보라 초승달 + 주황 불티
##  1.02  마무리: 주황·노랑 가로 빛줄기와 흰·보라 세로 기둥이 십자로 겹침,
##        땅을 따라 퍼지는 자홍 폭발 + 돌 조각 + 화면 보라 번쩍·충격파
##  1.40  남은 파란 불티가 흩날리고 자세를 되돌린다

const BLUE := Color(0.3, 0.6, 1.0)
const CYAN := Color(0.6, 0.9, 1.0)
const VIOLET := Color(0.62, 0.32, 1.0)
const MAGENTA := Color(1.0, 0.3, 0.85)
const ORANGE := Color(1.0, 0.58, 0.18)
const YELLOW := Color(1.0, 0.9, 0.45)
const WHITE := Color(0.97, 0.97, 1.0)
const T_THRUST := 0.14
const T_SLASH := 0.42
const T_VERT := 0.72
const T_FINAL := 1.02
const T_LINGER := 1.4
var facing := Vector2.RIGHT
var dash := 64.0
var _rocks: Array = []   ## [각도, 속도, 크기, 회전 속도, 시작, 꼭짓점들]
var _sparks: Array = []  ## [각도, 속도, 길이, 시작, 색 섞기]
var _motes: Array = []   ## 남은 불티 [가로, 세로, 속도, 크기]
var _dust: Array = []    ## [가로, 크기, 시작]
var _bolt_seed := 0
var _fired := {}


static func spawn(parent: Node, at: Vector2, dir: Vector2, dash_v: float) -> HongLuWBarrierVfx:
	var v := HongLuWBarrierVfx.new()
	v.life = 1.95
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.dash = dash_v
	v.z_index = 22
	v._build()
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_hl_w", "ready"), at, v.facing, Color(0.12, 0.25, 0.6, 0.8), 4, 11.0)
	return v


func _build() -> void:
	for i in 22:
		var st := T_THRUST if i < 8 else (T_VERT if i < 12 else T_FINAL)
		var verts := PackedVector2Array()
		var n := randi_range(4, 6)
		for k in n:
			verts.append(Vector2.RIGHT.rotated(k * TAU / n + randf_range(-0.3, 0.3)) * randf_range(0.6, 1.0))
		var ang := -PI * 0.5 + randf_range(-1.3, 1.3)
		_rocks.append([ang, randf_range(40.0, 95.0), randf_range(1.8, 4.0), randf_range(-12.0, 12.0), st, verts])
	for i in 56:
		var st := T_THRUST if i < 16 else (T_SLASH if i < 26 else (T_VERT if i < 38 else T_FINAL))
		_sparks.append([randf() * TAU, randf_range(30.0, 100.0), randf_range(2.0, 7.0), st, randf()])
	for i in 24:
		_motes.append([randf_range(-30.0, 30.0), randf_range(-30.0, 6.0), randf_range(8.0, 26.0), randf_range(1.0, 2.0)])
	for i in 14:
		_dust.append([randf_range(-18.0, 18.0), randf_range(5.0, 11.0), 0.0 if i < 5 else T_FINAL])


func _p(x: float, y: float) -> Vector2:
	return facing * x + Vector2(0, y) + Vector2(0, -10)


func _target() -> Vector2:
	return _p(dash * 0.75 + 8.0, 0.0)


func _shake(v: float) -> void:
	var cam := get_viewport().get_camera_2d() if get_viewport() else null
	if cam and cam.has_method("shake"):
		cam.call("shake", v)


func _update(_delta: float) -> void:
	_bolt_seed = int(t * 30.0)  # 번개는 초당 30번 모양이 바뀐다
	var tp := global_position + _target()
	if t >= T_THRUST and not _fired.has("thrust"):
		_fired["thrust"] = true
		_shake(4.0)
		Gfx.flash(get_parent(), tp, CYAN, 1.6, 1.8, 0.25)
		if Gfx.high:
			Shockwave.spawn(get_parent(), tp, 34.0, 0.015, 0.3)
	if t >= T_SLASH and not _fired.has("slash"):
		_fired["slash"] = true
		_shake(2.5)
		Gfx.flash(get_parent(), tp, VIOLET, 1.2, 1.5, 0.2)
	if t >= T_VERT and not _fired.has("vert"):
		_fired["vert"] = true
		_shake(3.5)
		Gfx.flash(get_parent(), tp + Vector2(0, -12), WHITE, 1.4, 1.6, 0.22)
		Fx.ghosts(get_parent(), IdentityArt.pose_texture("id_hl_w", "strike"), global_position + _p(dash * 0.55, 0.0), facing, Color(0.45, 0.25, 0.9, 0.7), 3, 7.0)
	if t >= T_FINAL and not _fired.has("final"):
		_fired["final"] = true
		_shake(6.5)
		Gfx.flash(get_parent(), tp, MAGENTA, 2.2, 2.4, 0.4)
		Gfx.flash(get_parent(), tp + Vector2(0, -20), ORANGE, 1.4, 1.6, 0.3)
		if Gfx.high:
			Shockwave.spawn(get_parent(), tp, 56.0, 0.025, 0.45)


## a→b 사이 지그재그 번개 (매 프레임 모양이 바뀜). 굵은 바깥 빛 + 가는 흰 심
func _bolt(ci: CanvasItem, a: Vector2, b: Vector2, jag: float, col: Color, alpha: float, salt: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = _bolt_seed * 977 + salt * 131
	var d := b - a
	var perp := Vector2(-d.y, d.x).normalized()
	var pts := PackedVector2Array([a])
	var n := 7
	for i in range(1, n):
		pts.append(a + d * (float(i) / n) + perp * rng.randf_range(-jag, jag))
	pts.append(b)
	for i in n:
		Fx.streak(ci, pts[i], pts[i + 1], 2.6, Color(col, 0.6 * alpha))
		Fx.streak(ci, pts[i], pts[i + 1], 1.0, Color(WHITE, alpha))
	# 갈래 하나
	var k := rng.randi_range(2, n - 2)
	var br := pts[k] + (d.normalized().rotated(rng.randf_range(-1.0, 1.0)) * rng.randf_range(6.0, 14.0))
	Fx.streak(ci, pts[k], br, 1.2, Color(col, 0.8 * alpha))


## 초승달 (바깥 호 + 안쪽 호로 만든 다각형)
func _crescent(ci: CanvasItem, c: Vector2, r: float, a0: float, a1: float, thick: float, col: Color, squash: float) -> void:
	var outer := Fx.arc_points(Vector2.ZERO, r, a0, a1, 24)
	var pts := PackedVector2Array()
	for i in outer.size():
		var o := outer[i]
		pts.append(c + Vector2(o.x, o.y * squash))
	for i in range(outer.size() - 1, -1, -1):
		var f := float(i) / (outer.size() - 1)
		var w := thick * sin(PI * f)
		var o := outer[i].normalized() * (r - w)
		pts.append(c + Vector2(o.x, o.y * squash))
	ci.draw_colored_polygon(pts, col)


func _draw_base() -> void:
	var tp := _target()
	# 흙먼지 (돌진·마무리)
	for d: Array in _dust:
		var st := float(d[2])
		var q := (t - st) / 0.8
		if q <= 0.0 or q >= 1.0:
			continue
		var p := (_p(float(d[0]), 10.0) if st == 0.0 else tp + Vector2(float(d[0]) * 2.0, 10.0)) + Vector2(0, -7.0 * q)
		draw_circle(p, float(d[1]) * (0.5 + q * 0.8), Color(0.4, 0.38, 0.45, 0.5 * (1.0 - q)))
	# 화면 색 번쩍 (찌르기 파랑 / 마무리 보라)
	var fq := (t - T_THRUST) / 0.25
	if fq > 0.0 and fq < 1.0:
		draw_rect(Rect2(-420, -260, 840, 520), Color(0.2, 0.4, 1.0, 0.14 * sin(PI * fq)))
	var mq := (t - T_FINAL) / 0.5
	if mq > 0.0 and mq < 1.0:
		draw_rect(Rect2(-420, -260, 840, 520), Color(0.35, 0.05, 0.45, 0.3 * sin(PI * minf(1.0, mq * 1.4))))
	# 바닥 피 줄
	var bq := clampf((t - T_SLASH) / 0.3, 0.0, 1.0)
	var fade := 1.0 - clampf((t - 1.6) / 0.35, 0.0, 1.0)
	if bq > 0.0:
		var a := _p(dash * 0.3, 11.0)
		draw_line(a, a + facing * (dash + 22.0) * bq, Color(0.55, 0.03, 0.08, 0.85 * fade), 1.0)
	# 튀는 돌 조각 (어두운 회색 + 밝은 테두리, 돌면서 떨어짐)
	for r: Array in _rocks:
		var q := (t - float(r[4])) / 0.75
		if q <= 0.0 or q >= 1.0:
			continue
		var ang := float(r[0])
		var dirv := Vector2(cos(ang) * (1.0 if facing.x >= 0.0 else -1.0), sin(ang))
		var p := tp + Vector2(0, 8) + dirv * float(r[1]) * q + Vector2(0, 110.0 * q * q)
		var rot := float(r[3]) * q
		var sz := float(r[2])
		var verts: PackedVector2Array = r[5]
		var poly := PackedVector2Array()
		for v in verts:
			poly.append(p + v.rotated(rot) * sz)
		var a := 1.0 - maxf(0.0, q - 0.7) / 0.3
		draw_colored_polygon(poly, Color(0.22, 0.2, 0.26, a))
		poly.append(poly[0])
		draw_polyline(poly, Color(0.75, 0.72, 0.85, 0.8 * a), 0.6)


func draw_glow(ci: CanvasItem) -> void:
	var tp := _target()
	var me := _p(0.0, 0.0)
	# 돌진: 창끝 푸른 빛 꼬리
	var dq := t / T_THRUST
	if dq < 1.2:
		var a := clampf(1.2 - dq, 0.0, 1.0)
		var tip := _p(dash * 0.75 * minf(1.0, dq), -2.0)
		Fx.streak(ci, _p(-10.0, -2.0), tip, 3.0 * a, Color(BLUE, 0.7 * a))
		Fx.glow(ci, tip, 8.0, Color(CYAN, a))
	# 찌르기: 흰·파랑 전기 폭발 + 보라 번개 + 앞으로 뻗는 주황 빛줄기
	var xq := (t - T_THRUST) / 0.32
	if xq > 0.0 and xq < 1.0:
		var a := 1.0 - xq
		var g := Fx.ease_out(minf(1.0, xq * 3.0))
		Fx.glow(ci, tp, 34.0 * g, Color(BLUE, 0.7 * a))
		Fx.glow(ci, tp, 14.0 * g, Color(WHITE, a))
		Fx.ring(ci, tp, 24.0 * g, 2.5 * a, Color(CYAN, a), 1.0)
		var beam_end := tp + facing * (70.0 * g)
		Fx.streak(ci, tp - facing * 30.0, beam_end, 7.0 * a, Color(ORANGE, 0.75 * a))
		Fx.streak(ci, tp - facing * 24.0, beam_end, 2.5 * a, Color(YELLOW, a))
		for k in 5:
			var ang := k * TAU / 5.0 + 0.4
			_bolt(ci, tp, tp + Vector2.RIGHT.rotated(ang) * (22.0 + 14.0 * g), 5.0, VIOLET, a, k)
		for k in 8:
			var d := Vector2.RIGHT.rotated(k * TAU / 8.0)
			Fx.streak(ci, tp + d * 5.0, tp + d * (12.0 + 16.0 * g), 1.8 * a, Color(CYAN, a))
	# 가로 베기 두 번: 납작한 보라 원반 고리 + 보라 번개
	for n in 2:
		var sq := (t - T_SLASH - n * 0.13) / 0.32
		if sq <= 0.0 or sq >= 1.0:
			continue
		var a := 1.0 - sq
		var c := tp + Vector2(0, -6 + n * 6)
		var sweep := Fx.ease_out(minf(1.0, sq * 2.5))
		var a0 := -PI * 0.9 if facing.x >= 0.0 else PI * 0.1
		_crescent(ci, c, 34.0 + n * 6.0, a0, a0 + PI * 1.8 * sweep, 7.0, Color(VIOLET, 0.75 * a), 0.28)
		_crescent(ci, c, 32.0 + n * 6.0, a0, a0 + PI * 1.8 * sweep, 3.0, Color(WHITE, 0.9 * a), 0.28)
		Fx.ring(ci, c, 40.0 + 20.0 * sq, 1.5 * a, Color(MAGENTA, 0.8 * a), 0.25)
		for k in 3:
			var ang := k * 2.1 + n
			var s := c + Vector2(cos(ang) * 34.0, sin(ang) * 9.0)
			_bolt(ci, s, s + Vector2(cos(ang + 0.6) * 18.0, -10.0), 4.0, VIOLET, a, 10 + k + n * 5)
	# 세로 베기: 흰·보라 세로 빛줄기 + 보라 초승달
	var vq := (t - T_VERT) / 0.35
	if vq > 0.0 and vq < 1.0:
		var a := 1.0 - vq
		var g := Fx.ease_out(minf(1.0, vq * 4.0))
		var top := tp + Vector2(facing.x * 10.0, -58.0)
		var bot := tp + Vector2(-facing.x * 6.0, 14.0)
		var cut := top.lerp(bot, g)
		Fx.streak(ci, top, cut, 8.0 * a, Color(VIOLET, 0.7 * a))
		Fx.streak(ci, top, cut, 2.5, Color(WHITE, a))
		var c := tp + Vector2(-facing.x * 14.0, -18.0)
		var a0 := -PI * 0.45 if facing.x >= 0.0 else PI * 1.45
		var span := PI * 0.9 * (1.0 if facing.x >= 0.0 else -1.0)
		var e0 := minf(a0, a0 + span * g)
		var e1 := maxf(a0, a0 + span * g)
		_crescent(ci, c, 38.0, e0, e1, 9.0, Color(VIOLET, 0.8 * a), 1.0)
		_crescent(ci, c, 36.0, e0, e1, 3.0, Color(WHITE, a), 1.0)
		Fx.glow(ci, tp, 20.0 * g, Color(VIOLET, 0.6 * a))
	# 마무리: 주황 가로 빛줄기 × 흰·보라 세로 기둥 + 땅을 따라 퍼지는 자홍 폭발
	var zq := (t - T_FINAL) / 0.5
	if zq > 0.0 and zq < 1.0:
		var a := 1.0 - zq * zq
		var g := Fx.ease_out(minf(1.0, zq * 3.0))
		var h := tp + Vector2(0, -4)
		Fx.streak(ci, h - facing * 90.0 * g, h + facing * 110.0 * g, 10.0 * a, Color(ORANGE, 0.75 * a))
		Fx.streak(ci, h - facing * 80.0 * g, h + facing * 100.0 * g, 3.0 * a, Color(YELLOW, a))
		Fx.streak(ci, h + Vector2(0, -80.0 * g), h + Vector2(0, 16), 14.0 * a, Color(VIOLET, 0.7 * a))
		Fx.streak(ci, h + Vector2(0, -80.0 * g), h + Vector2(0, 16), 4.0 * a, Color(WHITE, a))
		Fx.glow(ci, h, 46.0 * g, Color(MAGENTA, 0.65 * a))
		Fx.glow(ci, h, 20.0 * g, Color(WHITE, a))
		Fx.star(ci, h, 26.0 * g, Color(WHITE, a))
		var gnd := tp + Vector2(0, 10)
		Fx.ellipse(ci, gnd, 20.0 + 60.0 * g, Color(MAGENTA, 0.45 * a), 0.18)
		Fx.ring(ci, gnd, 14.0 + 70.0 * zq, 3.0 * a, Color(MAGENTA, a), 0.2)
		Fx.ring(ci, gnd, 8.0 + 46.0 * zq, 1.5 * a, Color(WHITE, a), 0.2)
		for k in 9:
			var x := (k - 4) * 12.0 * g
			var hh := (18.0 + 10.0 * sin(k * 2.3)) * a * (1.0 - absf(k - 4) / 6.0)
			Fx.streak(ci, gnd + Vector2(x, 0), gnd + Vector2(x * 1.1, -hh), 3.0 * a, Color(MAGENTA.lerp(WHITE, 0.3), a))
		for k in 6:
			var ang := k * TAU / 6.0 + 0.3
			_bolt(ci, h, h + Vector2.RIGHT.rotated(ang) * (30.0 + 20.0 * g), 7.0, BLUE if k % 2 == 0 else VIOLET, a, 30 + k)
	# 남은 파란 불티 + 창끝에 남은 전기
	var lq := (t - T_LINGER) / 0.55
	if lq > 0.0 and lq < 1.0:
		var a := 1.0 - lq
		for m: Array in _motes:
			var p := tp + Vector2(float(m[0]), float(m[1]) - float(m[2]) * lq)
			var s := float(m[3])
			ci.draw_rect(Rect2(p, Vector2(s, s)), Color(BLUE.lerp(CYAN, fmod(float(m[0]) * 0.37, 1.0)), a))
		var tip := me + _p(dash * 0.75 + 4.0, -18.0) - _p(0.0, 0.0)
		_bolt(ci, tip, tip + Vector2(0, -10), 3.0, BLUE, a * 0.8, 60)
	# 불티 (각 타격 지점에서 중력을 받으며 흩어짐)
	for s: Array in _sparks:
		var q := (t - float(s[3])) / 0.6
		if q <= 0.0 or q >= 1.0:
			continue
		var d := Vector2.RIGHT.rotated(float(s[0]))
		var p := tp + d * float(s[1]) * Fx.ease_out(q) + Vector2(0, 40.0 * q * q)
		var st := float(s[3])
		var col := CYAN if st == T_THRUST else (VIOLET if st == T_SLASH else (ORANGE if st == T_VERT else MAGENTA.lerp(YELLOW, float(s[4]))))
		Fx.streak(ci, p, p - d * float(s[2]), 1.3, Color(col, 1.0 - q))
