class_name HongLuDieciVfx
extends FxNode
## 순환하는 지식 (남부 디에치 협회 4과 홍루) 연출. 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  열쇠 지팡이를 들고 달려든다 (금빛 잔상, 지팡이 끝 금빛 고리)
##  0.14  돌진 찌르기: 뒤에서 앞으로 몰아치는 노란 속도선 + 대상에서 주황 가시 폭발·흙먼지
##  0.40  몸을 감아 도는 큰 금빛 초승달 휘두르기 (두꺼운 금빛 띠, 어두운 금빛 테두리)
##  0.66  납작한 금빛 원반 가로 쓸기 + 대상에서 주황·노랑 태양 폭발, 바닥 피 줄·돌 조각
##  0.98  머리 위로 들었다가 크게 원을 그리며 내려친다: 화면 가득한 금빛 원형 초승달 + 가시 폭발
##        (화면 노란 번쩍·충격파·크게 흔들림)
##  1.22  땅에 박힌 지팡이에서 땅을 따라 번지는 금빛 선 + 불티, 흙먼지가 가라앉는다

const GOLD := Color(1.0, 0.82, 0.2)
const GOLD_DK := Color(0.55, 0.36, 0.05)
const YELLOW := Color(1.0, 0.95, 0.5)
const ORANGE := Color(1.0, 0.5, 0.12)
const WHITE := Color(1.0, 1.0, 0.92)
const T_THRUST := 0.14
const T_SWIRL := 0.4
const T_SWEEP := 0.66
const T_SLAM := 0.98
const T_GROUND := 1.22
var facing := Vector2.RIGHT
var dash := 58.0
var _speed: Array = []   ## 속도선 [세로, 길이, 지연]
var _sparks: Array = []  ## [각도, 속도, 길이, 시작]
var _rocks: Array = []   ## [각도, 속도, 크기, 회전, 시작, 꼭짓점]
var _dust: Array = []    ## [가로, 세로, 크기, 시작]
var _spikes: Array = []  ## 가시 폭발 [각도, 길이]
var _fired := {}


static func spawn(parent: Node, at: Vector2, dir: Vector2, dash_v: float) -> HongLuDieciVfx:
	var v := HongLuDieciVfx.new()
	v.life = 1.85
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.dash = dash_v
	v.z_index = 22
	v._build()
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_hl_dieci", "ready"), at, v.facing, Color(0.5, 0.38, 0.08, 0.75), 4, 10.0)
	return v


func _build() -> void:
	for i in 18:
		_speed.append([randf_range(-16.0, 10.0), randf_range(30.0, 80.0), randf_range(0.0, 0.08)])
	for i in 60:
		var st := T_THRUST if i < 16 else (T_SWEEP if i < 30 else (T_SLAM if i < 50 else T_GROUND))
		_sparks.append([randf() * TAU, randf_range(30.0, 95.0), randf_range(2.0, 6.0), st])
	for i in 18:
		var verts := PackedVector2Array()
		var n := randi_range(4, 6)
		for k in n:
			verts.append(Vector2.RIGHT.rotated(k * TAU / n + randf_range(-0.3, 0.3)) * randf_range(0.6, 1.0))
		_rocks.append([-PI * 0.5 + randf_range(-1.2, 1.2), randf_range(40.0, 90.0), randf_range(1.6, 3.4), randf_range(-12.0, 12.0), T_SWEEP if i < 7 else T_SLAM, verts])
	for i in 18:
		var st := 0.0 if i < 5 else (T_THRUST if i < 10 else T_SLAM)
		_dust.append([randf_range(-20.0, 20.0), randf_range(-4.0, 4.0), randf_range(5.0, 12.0), st])
	for i in 14:
		_spikes.append([i * TAU / 14.0 + randf_range(-0.12, 0.12), randf_range(0.5, 1.0)])


func _p(x: float, y: float) -> Vector2:
	return facing * x + Vector2(0, y) + Vector2(0, -10)


func _target() -> Vector2:
	return _p(dash * 0.75 + 8.0, 0.0)


func _shake(v: float) -> void:
	var cam := get_viewport().get_camera_2d() if get_viewport() else null
	if cam and cam.has_method("shake"):
		cam.call("shake", v)


func _update(_delta: float) -> void:
	var tp := global_position + _target()
	if t >= T_THRUST and not _fired.has("thrust"):
		_fired["thrust"] = true
		_shake(3.5)
		Gfx.flash(get_parent(), tp, ORANGE, 1.4, 1.6, 0.25)
	if t >= T_SWIRL and not _fired.has("swirl"):
		_fired["swirl"] = true
		_shake(2.0)
		Gfx.flash(get_parent(), global_position + _p(dash * 0.6, -6.0), GOLD, 1.2, 1.5, 0.2)
	if t >= T_SWEEP and not _fired.has("sweep"):
		_fired["sweep"] = true
		_shake(3.5)
		Gfx.flash(get_parent(), tp, YELLOW, 1.6, 1.8, 0.25)
		if Gfx.high:
			Shockwave.spawn(get_parent(), tp, 36.0, 0.015, 0.3)
	if t >= T_SLAM and not _fired.has("slam"):
		_fired["slam"] = true
		_shake(6.5)
		Gfx.flash(get_parent(), tp, GOLD, 2.4, 2.5, 0.4)
		Fx.ghosts(get_parent(), IdentityArt.pose_texture("id_hl_dieci", "follow"), global_position + _p(dash * 0.55, 0.0), facing, Color(1.0, 0.8, 0.25, 0.7), 3, 6.0)
		if Gfx.high:
			Shockwave.spawn(get_parent(), tp, 60.0, 0.025, 0.45)


## 두꺼운 초승달 띠 (가운데가 두껍고 양 끝이 가늘다). squash로 납작하게
func _band(ci: CanvasItem, c: Vector2, r: float, a0: float, a1: float, thick: float, col: Color, squash: float) -> void:
	var n := 28
	var pts := PackedVector2Array()
	for i in n + 1:
		var a := lerpf(a0, a1, float(i) / n)
		pts.append(c + Vector2(cos(a) * r, sin(a) * r * squash))
	for i in range(n, -1, -1):
		var f := float(i) / n
		var a := lerpf(a0, a1, f)
		var rr := r - thick * sin(PI * f)
		pts.append(c + Vector2(cos(a) * rr, sin(a) * rr * squash))
	ci.draw_colored_polygon(pts, col)


func _dir_angle(a: float) -> float:
	## 오른쪽 기준 각도를 바라보는 방향에 맞게 뒤집는다
	return a if facing.x >= 0.0 else PI - a


func _draw_base() -> void:
	var tp := _target()
	# 흙먼지 (돌진·찌르기·내려치기)
	for d: Array in _dust:
		var st := float(d[3])
		var q := (t - st) / 0.9
		if q <= 0.0 or q >= 1.0:
			continue
		var c := _p(float(d[0]), 9.0) if st == 0.0 else tp + Vector2(float(d[0]) * (1.0 if st == T_THRUST else 2.2), 8.0 + float(d[1]))
		draw_circle(c + Vector2(0, -8.0 * q), float(d[2]) * (0.5 + q), Color(0.38, 0.32, 0.22, 0.55 * (1.0 - q)))
	# 화면 금빛 번쩍 (내려치기)
	var sq := (t - T_SLAM) / 0.45
	if sq > 0.0 and sq < 1.0:
		draw_rect(Rect2(-420, -260, 840, 520), Color(1.0, 0.75, 0.15, 0.22 * sin(PI * minf(1.0, sq * 1.4))))
	# 금빛 띠의 어두운 테두리 (일반 블렌드라 밝은 바닥에서도 모양이 보인다)
	var wq := (t - T_SWIRL) / 0.38
	if wq > 0.0 and wq < 1.0:
		var g := Fx.ease_out(minf(1.0, wq * 2.5))
		var c := _p(dash * 0.55, -8.0)
		var a0 := _dir_angle(PI * 0.75)
		var a1 := _dir_angle(PI * 0.75 - TAU * 0.85 * g)
		_band(self, c, 30.0, a0, a1, 10.0, Color(GOLD_DK, 0.55 * (1.0 - wq)), 1.0)
	var mq := (t - T_SLAM) / 0.42
	if mq > 0.0 and mq < 1.0:
		var g := Fx.ease_out(minf(1.0, mq * 3.0))
		var c := tp + Vector2(-facing.x * 14.0, -16.0)
		_band(self, c, 46.0, _dir_angle(-PI * 0.7), _dir_angle(-PI * 0.7 + TAU * 0.8 * g), 15.0, Color(GOLD_DK, 0.6 * (1.0 - mq)), 1.0)
	# 바닥 피 줄
	var bq := clampf((t - T_SWEEP) / 0.3, 0.0, 1.0)
	var fade := 1.0 - clampf((t - 1.6) / 0.25, 0.0, 1.0)
	if bq > 0.0:
		var a := _p(dash * 0.2, 11.0)
		draw_line(a, a + facing * (dash + 24.0) * bq, Color(0.55, 0.03, 0.05, 0.85 * fade), 1.0)
	# 돌 조각
	for r: Array in _rocks:
		var q := (t - float(r[4])) / 0.75
		if q <= 0.0 or q >= 1.0:
			continue
		var ang := float(r[0])
		var dirv := Vector2(cos(ang) * (1.0 if facing.x >= 0.0 else -1.0), sin(ang))
		var p := tp + Vector2(0, 8) + dirv * float(r[1]) * q + Vector2(0, 110.0 * q * q)
		var verts: PackedVector2Array = r[5]
		var poly := PackedVector2Array()
		for v in verts:
			poly.append(p + v.rotated(float(r[3]) * q) * float(r[2]))
		var a := 1.0 - maxf(0.0, q - 0.7) / 0.3
		draw_colored_polygon(poly, Color(0.26, 0.22, 0.18, a))
		poly.append(poly[0])
		draw_polyline(poly, Color(0.85, 0.75, 0.5, 0.8 * a), 0.6)


## 가시 폭발 (뾰족한 주황 가시 + 가운데 흰 빛)
func _spike_burst(ci: CanvasItem, c: Vector2, size: float, a: float) -> void:
	Fx.glow(ci, c, size * 1.3, Color(ORANGE, 0.6 * a))
	for s: Array in _spikes:
		var d := Vector2.RIGHT.rotated(float(s[0]))
		var perp := Vector2(-d.y, d.x)
		var l := size * float(s[1])
		Fx.tri(ci, c + perp * 2.5, c - perp * 2.5, c + d * l, Color(ORANGE, a), Color(ORANGE, a), Color(YELLOW, 0.0))
		Fx.streak(ci, c, c + d * l * 0.7, 1.2, Color(YELLOW, a))
	Fx.glow(ci, c, size * 0.5, Color(WHITE, a))


func draw_glow(ci: CanvasItem) -> void:
	var tp := _target()
	# 돌진: 지팡이 끝 금빛 고리
	var dq := t / T_THRUST
	if dq < 1.3:
		var a := clampf(1.3 - dq, 0.0, 1.0)
		var tip := _p(dash * 0.7 * minf(1.0, dq) - 4.0, -24.0)
		Fx.ring(ci, tip, 6.0, 2.0 * a, Color(GOLD, a), 1.0)
		Fx.glow(ci, tip, 10.0, Color(YELLOW, 0.7 * a))
	# 찌르기: 노란 속도선 + 주황 가시 폭발
	var xq := (t - T_THRUST) / 0.3
	if xq > 0.0 and xq < 1.0:
		var a := 1.0 - xq
		for s: Array in _speed:
			var q := clampf((t - T_THRUST - float(s[2])) / 0.22, 0.0, 1.0)
			if q <= 0.0:
				continue
			var y := float(s[0])
			var head := tp + Vector2(0, y * 0.4) - facing * 6.0
			var tail := head - facing * float(s[1]) * (1.0 - q * 0.6)
			Fx.streak(ci, tail, head, 2.0 * a, Color(GOLD.lerp(YELLOW, absf(y) / 16.0), a))
		_spike_burst(ci, tp, 30.0 * Fx.ease_out(minf(1.0, xq * 3.0)), a)
	# 몸을 감아 도는 큰 금빛 초승달
	var wq := (t - T_SWIRL) / 0.38
	if wq > 0.0 and wq < 1.0:
		var a := 1.0 - wq
		var g := Fx.ease_out(minf(1.0, wq * 2.5))
		var c := _p(dash * 0.55, -8.0)
		var a0 := _dir_angle(PI * 0.75)
		var a1 := _dir_angle(PI * 0.75 - TAU * 0.85 * g)
		_band(ci, c, 29.0, a0, a1, 8.0, Color(GOLD, 0.85 * a), 1.0)
		_band(ci, c, 27.0, a0, a1, 3.0, Color(WHITE, a), 1.0)
		var head := c + Vector2(cos(a1), sin(a1)) * 26.0
		Fx.ring(ci, head, 4.0, 1.5 * a, Color(YELLOW, a), 1.0)
	# 납작한 금빛 원반 가로 쓸기 + 태양 폭발
	var hq := (t - T_SWEEP) / 0.4
	if hq > 0.0 and hq < 1.0:
		var a := 1.0 - hq
		var g := Fx.ease_out(minf(1.0, hq * 3.0))
		var c := tp + Vector2(-facing.x * 10.0, 2.0)
		var a0 := _dir_angle(PI * 0.9)
		var a1 := _dir_angle(PI * 0.9 - TAU * 0.9 * g)
		_band(ci, c, 44.0, a0, a1, 9.0, Color(GOLD, 0.85 * a), 0.26)
		_band(ci, c, 41.0, a0, a1, 3.0, Color(WHITE, a), 0.26)
		Fx.ring(ci, c, 48.0 + 14.0 * hq, 1.5 * a, Color(YELLOW, 0.8 * a), 0.25)
		var sun := tp + Vector2(facing.x * 6.0, -2.0)
		Fx.glow(ci, sun, 30.0 * g, Color(ORANGE, 0.7 * a))
		Fx.glow(ci, sun, 16.0 * g, Color(YELLOW, a))
		Fx.glow(ci, sun, 7.0 * g, Color(WHITE, a))
		for s: Array in _spikes:
			var d := Vector2.RIGHT.rotated(float(s[0]))
			Fx.streak(ci, sun + d * 6.0 * g, sun + d * 26.0 * float(s[1]) * g, 1.8 * a, Color(ORANGE.lerp(YELLOW, float(s[1])), a))
	# 머리 위에서 크게 원을 그리는 내려치기
	var mq := (t - T_SLAM) / 0.42
	if mq > 0.0 and mq < 1.0:
		var a := 1.0 - mq * mq
		var g := Fx.ease_out(minf(1.0, mq * 3.0))
		var c := tp + Vector2(-facing.x * 14.0, -16.0)
		var a0 := _dir_angle(-PI * 0.7)
		var a1 := _dir_angle(-PI * 0.7 + TAU * 0.8 * g)
		_band(ci, c, 45.0, a0, a1, 13.0, Color(GOLD, 0.9 * a), 1.0)
		_band(ci, c, 42.0, a0, a1, 5.0, Color(YELLOW, a), 1.0)
		_band(ci, c, 40.0, a0, a1, 2.0, Color(WHITE, a), 1.0)
		Fx.glow(ci, c, 54.0 * g, Color(GOLD, 0.35 * a))
		_spike_burst(ci, tp + Vector2(facing.x * 4.0, 0.0), 40.0 * g, a)
		Fx.ring(ci, tp, 20.0 + 40.0 * mq, 2.5 * a, Color(YELLOW, a), 1.0)
	# 땅을 따라 번지는 금빛 선
	var gq := (t - T_GROUND) / 0.6
	if gq > 0.0 and gq < 1.0:
		var a := 1.0 - gq
		var gnd := tp + Vector2(-facing.x * 10.0, 10.0)
		var span_l := 80.0 * Fx.ease_out(minf(1.0, gq * 2.0))
		Fx.streak(ci, gnd - facing * span_l * 0.6, gnd + facing * span_l, 9.0 * a, Color(ORANGE, 0.5 * a))
		Fx.streak(ci, gnd - facing * span_l * 0.6, gnd + facing * span_l, 4.0 * a, Color(GOLD, a))
		Fx.streak(ci, gnd - facing * span_l * 0.5, gnd + facing * span_l * 0.9, 1.5, Color(WHITE, a))
		for k in 6:  # 선을 따라 솟는 금빛 불꽃
			var x := (float(k) / 5.0 - 0.3) * span_l
			var hh := (10.0 + 8.0 * sin(k * 1.7)) * a
			Fx.streak(ci, gnd + facing * x, gnd + facing * x + Vector2(0, -hh), 2.0 * a, Color(YELLOW, a))
		Fx.ring(ci, gnd, 10.0 + 30.0 * gq, 1.5 * a, Color(YELLOW, a), 0.25)
		Fx.glow(ci, gnd, 14.0, Color(GOLD, 0.5 * a))
	# 불티 (중력)
	for s: Array in _sparks:
		var q := (t - float(s[3])) / 0.6
		if q <= 0.0 or q >= 1.0:
			continue
		var d := Vector2.RIGHT.rotated(float(s[0]))
		var c := tp if float(s[3]) != T_GROUND else tp + Vector2(0, 10)
		var p := c + d * float(s[1]) * Fx.ease_out(q) + Vector2(0, 40.0 * q * q)
		Fx.streak(ci, p, p - d * float(s[2]), 1.3, Color(ORANGE.lerp(YELLOW, 1.0 - q), 1.0 - q))
