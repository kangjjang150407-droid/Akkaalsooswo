class_name HongLuBlazeFistVfx
extends FxNode
## 홍염권 (남부 리우 협회 5과 홍루) 연출. 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  몸을 낮춰 달려든다 (붉은 잔상, 뒤로 흙먼지)
##  0.15  주먹이 닿는 자리에서 주황·노랑 별꽃 폭발 + 사방으로 튀는 불티 (번쩍·흔들림)
##  0.32  주먹에서 앞으로 뻗어 나가는 불덩이 줄기 (출렁이는 불꽃 덩어리 여럿), 바닥 피 자국
##  0.65  올려치기: 세로로 솟구치는 불꽃 혀 + 큰 노란 햇살 폭발 (화면 주황 번쩍·충격파·크게 흔들림)
##  0.95  주먹에 남아 타오르는 불꽃 + 위로 떠오르는 불씨
##  1.15  뛰어올라 내려찍기: 위에서 떨어지는 불꽃 줄기 + 착지 충격 고리·흙먼지

const RED := Color(1.0, 0.25, 0.1)
const ORANGE := Color(1.0, 0.55, 0.12)
const YELLOW := Color(1.0, 0.88, 0.35)
const WHITE := Color(1.0, 0.98, 0.9)
const T_BURST := 0.15
const T_BALL := 0.32
const T_UPPER := 0.65
const T_LINGER := 0.95
const T_DROP := 1.15
var facing := Vector2.RIGHT
var dash := 56.0
var _sparks: Array = []  ## [각도, 속도, 길이, 시작]
var _balls: Array = []   ## 불덩이 [앞 거리, 세로, 크기, 지연]
var _motes: Array = []   ## 떠오르는 불씨 [가로, 속도, 크기]
var _dust: Array = []    ## [가로, 크기, 시작]
var _rays: Array = []    ## 햇살 [각도, 길이]
var _fired := {}


static func spawn(parent: Node, at: Vector2, dir: Vector2, dash_v: float) -> HongLuBlazeFistVfx:
	var v := HongLuBlazeFistVfx.new()
	v.life = 1.75
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.dash = dash_v
	v.z_index = 22
	v._build()
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_hl_liu", "ready"), at, v.facing, Color(0.35, 0.08, 0.05, 0.8), 4, 10.0)
	return v


func _build() -> void:
	for i in 34:
		var st := T_BURST if i < 16 else (T_UPPER if i < 28 else T_DROP)
		_sparks.append([randf() * TAU, randf_range(30.0, 90.0), randf_range(2.0, 6.0), st])
	for i in 7:
		_balls.append([6.0 + i * 7.0, randf_range(-3.0, 3.0), randf_range(3.0, 6.0) * (1.0 - i * 0.07), i * 0.025])
	for i in 14:
		_motes.append([randf_range(-8.0, 8.0), randf_range(20.0, 50.0), randf_range(1.0, 2.0)])
	for i in 12:
		_dust.append([randf_range(-16.0, 16.0), randf_range(5.0, 10.0), 0.0 if i < 5 else T_DROP])
	for i in 16:
		_rays.append([i * TAU / 16.0 + randf_range(-0.1, 0.1), randf_range(0.6, 1.0)])


func _p(x: float, y: float) -> Vector2:
	return facing * x + Vector2(0, y) + Vector2(0, -10)


func _target() -> Vector2:
	return _p(dash * 0.75 + 6.0, 0.0)


func _fist() -> Vector2:
	return _p(dash * 0.75 - 6.0, -2.0)


func _shake(v: float) -> void:
	var cam := get_viewport().get_camera_2d() if get_viewport() else null
	if cam and cam.has_method("shake"):
		cam.call("shake", v)


func _update(_delta: float) -> void:
	if t >= T_BURST and not _fired.has("burst"):
		_fired["burst"] = true
		_shake(3.0)
		Gfx.flash(get_parent(), global_position + _target(), ORANGE, 1.4, 1.6, 0.25)
	if t >= T_UPPER and not _fired.has("upper"):
		_fired["upper"] = true
		_shake(5.0)
		Gfx.flash(get_parent(), global_position + _target() + Vector2(0, -10), YELLOW, 2.0, 2.2, 0.35)
		Fx.ghosts(get_parent(), IdentityArt.pose_texture("id_hl_liu", "follow"), global_position + _p(dash * 0.6, 10.0), facing, Color(1.0, 0.5, 0.2, 0.7), 3, 6.0)
		if Gfx.high:
			Shockwave.spawn(get_parent(), global_position + _target(), 44.0, 0.02, 0.4)
	if t >= T_DROP + 0.18 and not _fired.has("land"):
		_fired["land"] = true
		_shake(3.5)
		Gfx.flash(get_parent(), global_position + _target() + Vector2(0, 8), ORANGE, 1.0, 1.3, 0.2)


## 불꽃 혀: 아래가 넓고 위로 갈수록 가늘게 흔들리는 불꽃 (바깥 빨강 → 안 노랑 → 가운데 흰색)
func _flame(ci: CanvasItem, base: Vector2, h: float, w: float, a: float, sway: float) -> void:
	for layer in 3:
		var k := 1.0 - layer * 0.3
		var col: Color = [RED, ORANGE, YELLOW][layer]
		var pts := PackedVector2Array()
		var n := 8
		for i in n + 1:
			var f := float(i) / n
			var x := sin(f * 3.0 + t * 18.0 + layer) * sway * f
			pts.append(base + Vector2(-w * k * (1.0 - f) + x, -h * k * f))
		for i in range(n, -1, -1):
			var f := float(i) / n
			var x := sin(f * 3.0 + t * 18.0 + layer + 1.5) * sway * f
			pts.append(base + Vector2(w * k * (1.0 - f) + x, -h * k * f))
		ci.draw_colored_polygon(pts, Color(col, a * (0.7 + layer * 0.15)))


func _draw_base() -> void:
	var tp := _target()
	# 흙먼지 (돌진·착지)
	for d: Array in _dust:
		var st := float(d[2])
		var q := (t - st) / 0.8
		if q <= 0.0 or q >= 1.0:
			continue
		var p := (_p(float(d[0]), 10.0) if st == 0.0 else tp + Vector2(float(d[0]), 10.0)) + Vector2(0, -6.0 * q)
		draw_circle(p, float(d[1]) * (0.5 + q * 0.7), Color(0.52, 0.44, 0.32, 0.5 * (1.0 - q)))
	# 올려치기 순간 화면 주황 번쩍
	var sq := (t - T_UPPER) / 0.4
	if sq > 0.0 and sq < 1.0:
		draw_rect(Rect2(-420, -260, 840, 520), Color(1.0, 0.45, 0.1, 0.22 * sin(PI * minf(1.0, sq * 1.5))))
	# 바닥 피 자국
	var bq := clampf((t - T_BALL) / 0.35, 0.0, 1.0)
	var fade := 1.0 - clampf((t - 1.35) / 0.4, 0.0, 1.0)
	if bq > 0.0:
		var a := _p(dash * 0.2, 11.0)
		draw_line(a, a + facing * (dash + 16.0) * bq, Color(0.55, 0.03, 0.05, 0.8 * fade), 1.0)


func draw_glow(ci: CanvasItem) -> void:
	var tp := _target()
	var fist := _fist()
	# 별꽃 폭발 (뾰족한 빛살 + 가운데 흰 빛)
	var xq := (t - T_BURST) / 0.3
	if xq > 0.0 and xq < 1.0:
		var a := 1.0 - xq
		var g := Fx.ease_out(minf(1.0, xq * 3.0))
		Fx.glow(ci, tp, 26.0 * g, Color(ORANGE, 0.7 * a))
		Fx.glow(ci, tp, 12.0 * g, Color(WHITE, a))
		for k in 10:
			var d := Vector2.RIGHT.rotated(k * TAU / 10.0 + 0.2)
			Fx.streak(ci, tp + d * 4.0, tp + d * (14.0 + 12.0 * g) * (1.2 if k % 2 == 0 else 0.7), 2.0 * a, Color(YELLOW, a))
	# 앞으로 뻗는 불덩이 줄기
	for b: Array in _balls:
		var q := (t - T_BALL - float(b[3])) / 0.35
		if q <= 0.0 or q >= 1.0:
			continue
		var a := 1.0 - q
		var p := fist + facing * float(b[0]) * Fx.ease_out(minf(1.0, q * 2.0)) + Vector2(0, float(b[1]) - 4.0 * q)
		var r := float(b[2]) * (1.0 - q * 0.4)
		Fx.glow(ci, p, r * 2.2, Color(RED, 0.5 * a))
		ci.draw_circle(p, r, Color(ORANGE, 0.85 * a))
		ci.draw_circle(p + Vector2(0, -0.5), r * 0.55, Color(YELLOW, a))
	# 올려치기: 세로로 솟구치는 불꽃 혀 + 큰 햇살 폭발
	var uq := (t - T_UPPER) / 0.45
	if uq > 0.0 and uq < 1.0:
		var a := 1.0 - uq * uq
		var g := Fx.ease_out(minf(1.0, uq * 3.0))
		_flame(ci, fist + Vector2(-2, 2), 62.0 * g, 10.0, a, 5.0)
		var sun := tp + Vector2(6, -8)
		Fx.glow(ci, sun, 40.0 * g, Color(YELLOW, 0.6 * a))
		Fx.glow(ci, sun, 18.0 * g, Color(WHITE, a))
		for r: Array in _rays:
			var d := Vector2.RIGHT.rotated(float(r[0]))
			Fx.streak(ci, sun + d * 6.0 * g, sun + d * 40.0 * float(r[1]) * g, 2.5 * a, Color(YELLOW.lerp(ORANGE, float(r[1]) - 0.5), a))
		Fx.ring(ci, sun, 30.0 * g, 2.0 * a, Color(ORANGE, a), 1.0)
	# 주먹에 남아 타오르는 불꽃 + 떠오르는 불씨
	var lq := (t - T_LINGER) / 0.5
	if lq > 0.0 and lq < 1.0:
		var a := 1.0 - lq
		_flame(ci, fist + Vector2(0, 2), 26.0 * (1.0 - lq * 0.5), 5.5, a, 2.5)
		for m: Array in _motes:
			var p := fist + Vector2(float(m[0]), -float(m[1]) * lq)
			ci.draw_rect(Rect2(p, Vector2(float(m[2]), float(m[2]))), Color(ORANGE.lerp(YELLOW, randf()), a))
	# 뛰어올라 내려찍기: 위에서 떨어지는 불꽃 줄기 + 착지 충격 고리
	var dq := (t - T_DROP) / 0.2
	if dq > 0.0 and dq < 1.0:
		var top := tp + Vector2(-4, -60)
		var bot := top.lerp(tp + Vector2(0, 8), Fx.ease_out(dq))
		Fx.streak(ci, top, bot, 5.0, Color(ORANGE, 0.9))
		Fx.streak(ci, top, bot, 2.0, Color(YELLOW, 1.0))
	var gq := (t - T_DROP - 0.18) / 0.4
	if gq > 0.0 and gq < 1.0:
		var a := 1.0 - gq
		Fx.ring(ci, tp + Vector2(0, 10), 8.0 + gq * 28.0, 3.0 * a, Color(ORANGE, a), 0.4)
		Fx.ring(ci, tp + Vector2(0, 10), 4.0 + gq * 18.0, 1.5 * a, Color(YELLOW, a), 0.4)
		_flame(ci, tp + Vector2(0, 10), 14.0 * a, 10.0 * a, a, 3.0)
	# 불티 (별꽃·올려치기·착지)
	for s: Array in _sparks:
		var q := (t - float(s[3])) / 0.6
		if q <= 0.0 or q >= 1.0:
			continue
		var d := Vector2.RIGHT.rotated(float(s[0]))
		var c := tp if float(s[3]) != T_DROP else tp + Vector2(0, 8)
		var p := c + d * float(s[1]) * Fx.ease_out(q) + Vector2(0, 34.0 * q * q)
		Fx.streak(ci, p, p - d * float(s[2]), 1.3, Color(ORANGE.lerp(YELLOW, 0.5 * (1.0 - q)), 1.0 - q))
