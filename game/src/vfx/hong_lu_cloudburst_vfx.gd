class_name HongLuCloudburstVfx
extends FxNode
## 구름 파열 (흑운회 와카슈 홍루) 연출. 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  몸을 낮춰 달려든다 (먹빛 잔상, 바닥에 먹 자국이 끌린다)
##  0.15  주황 가로 베기 + 주황 불티 + 굵은 흰 테두리의 큰 먹물 초승달 (갈라지는 붓끝, 먹물 방울, 돌 조각), 바닥 피 자국
##  0.38  첫 번째 먹물 소용돌이 (납작하게 한 바퀴 휘감음)
##  0.55  두 번째 먹물 소용돌이 (반대로, 더 크고 기울어짐) + 주황 베기 한 번 더
##  0.78  화면이 먹빛으로 어두워지고, 구름 소용돌이 무늬가 새겨진 커다란 흰 사선 베기 (불티·흙먼지·충격파·크게 흔들림)
##  1.05  발차기: 다리 궤적의 흰 호 + 충격 고리 + 앞으로 밀려나는 먹 번짐 + 흙먼지

const INK := Color(0.04, 0.04, 0.06)
const WHITE := Color(1.0, 1.0, 1.0)
const RIM := Color(0.92, 0.92, 0.96)
const ORANGE := Color(1.0, 0.55, 0.15)
const T_CUT := 0.15
const T_SWIRL1 := 0.38
const T_SWIRL2 := 0.55
const T_CLOUD := 0.78
const T_KICK := 1.05
var facing := Vector2.RIGHT
var dash := 60.0
var _embers: Array = []  ## [각도, 속도, 길이, 시작]
var _rocks: Array = []   ## [각도, 속도, 크기, 회전]
var _dust: Array = []    ## [가로, 크기, 시작]
var _drops: Array = []   ## 먹물 방울 [각도, 속도, 크기, 시작]
var _trail: Array = []   ## 돌진 때 바닥 먹 자국 [앞 위치, 세로, 길이]
var _fired := {}


static func spawn(parent: Node, at: Vector2, dir: Vector2, dash_v: float) -> HongLuCloudburstVfx:
	var v := HongLuCloudburstVfx.new()
	v.life = 1.8
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.dash = dash_v
	v.z_index = 22
	v._build()
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_hl_kurokumo", "ready"), at, v.facing, Color(0.05, 0.05, 0.08, 0.85), 5, 9.0)
	return v


func _build() -> void:
	for i in 30:
		var st := T_CUT if i < 10 else (T_SWIRL2 if i < 16 else T_CLOUD)
		_embers.append([randf_range(-0.7, 0.7), randf_range(30.0, 90.0), randf_range(2.0, 6.0), st])
	for i in 14:
		_rocks.append([randf_range(-PI * 0.9, -PI * 0.1), randf_range(30.0, 80.0), randf_range(1.2, 2.8), randf() * TAU])
	for i in 12:
		_dust.append([randf_range(-18.0, 18.0), randf_range(5.0, 10.0), T_CLOUD if i < 6 else T_KICK])
	for i in 26:
		var st := T_CUT if i < 10 else (T_SWIRL1 if i < 16 else T_CLOUD)
		_drops.append([randf() * TAU, randf_range(20.0, 60.0), randf_range(1.0, 2.4), st])
	for i in 5:
		_trail.append([randf_range(-8.0, dash * 0.5), randf_range(-2.0, 3.0), randf_range(14.0, 26.0)])


func _p(x: float, y: float) -> Vector2:
	return facing * x + Vector2(0, y) + Vector2(0, -10)


func _target() -> Vector2:
	return _p(dash * 0.75 + 6.0, 0.0)


func _shake(v: float) -> void:
	var cam := get_viewport().get_camera_2d() if get_viewport() else null
	if cam and cam.has_method("shake"):
		cam.call("shake", v)


func _update(_delta: float) -> void:
	if t >= T_CUT and not _fired.has("cut"):
		_fired["cut"] = true
		_shake(2.5)
		Gfx.flash(get_parent(), global_position + _target(), ORANGE, 1.1, 1.4, 0.22)
	if t >= T_SWIRL2 and not _fired.has("swirl"):
		_fired["swirl"] = true
		_shake(2.0)
		Gfx.flash(get_parent(), global_position + _target(), ORANGE, 0.8, 1.2, 0.18)
	if t >= T_CLOUD and not _fired.has("cloud"):
		_fired["cloud"] = true
		_shake(5.0)
		Gfx.flash(get_parent(), global_position + _target(), WHITE, 1.8, 2.0, 0.32)
		Fx.ghosts(get_parent(), IdentityArt.pose_texture("id_hl_kurokumo", "strike"), global_position + _p(dash * 0.5, 10.0), facing, Color(0.9, 0.9, 1.0, 0.75), 3, 8.0)
		if Gfx.high:
			Shockwave.spawn(get_parent(), global_position + _target(), 44.0, 0.02, 0.4)
	if t >= T_KICK and not _fired.has("kick"):
		_fired["kick"] = true
		_shake(3.0)
		Gfx.flash(get_parent(), global_position + _target() + facing * 6.0, Color(0.85, 0.85, 0.95), 0.9, 1.2, 0.2)


## 붓자국 초승달 (먹물 속 + 굵은 흰 테두리 + 갈라지는 붓끝)
func _brush(ci: CanvasItem, c: Vector2, r: float, a0: float, a1: float, w: float, fill: Color, rim: Color, grow: float, squash: float = 1.0, tilt: float = 0.0) -> void:
	var a_end := lerpf(a0, a1, clampf(grow, 0.0, 1.0))
	var raw := Fx.arc_points(Vector2.ZERO, r, a0, a_end, 28)
	var pts := PackedVector2Array()
	for q: Vector2 in raw:
		pts.append(c + Vector2(q.x, q.y * squash).rotated(tilt))
	var n := pts.size()
	var w_in := PackedFloat32Array()
	var w_rim := PackedFloat32Array()
	var c_in := PackedColorArray()
	var c_rim := PackedColorArray()
	for k in n:
		var f := float(k) / maxf(1.0, n - 1.0)
		var w0 := w * pow(sin(PI * f), 0.7) * (0.55 + 0.45 * f) + 0.5
		w_in.append(w0)
		w_rim.append(w0 + 2.5)
		c_in.append(fill)
		c_rim.append(rim)
	if rim.a > 0.0:
		Fx.ribbon(ci, pts, w_rim, c_rim)
	Fx.ribbon(ci, pts, w_in, c_in)
	# 갈라지는 붓끝: 시작 쪽 가는 먹 줄 세 가닥
	if n > 6:
		for s: float in [-1.0, 0.0, 1.0]:
			var off: Vector2 = (pts[3] - pts[2]).normalized().orthogonal() * s * w * 0.35
			var tail := PackedVector2Array([pts[0] + off * 1.6, pts[2] + off, pts[5] + off * 0.5])
			ci.draw_polyline(tail, Color(fill, fill.a * 0.8), 1.0, true)


## 구름 소용돌이 무늬: 나선 + 바깥 꼬리
func _cloud(ci: CanvasItem, c: Vector2, r: float, rot: float, col: Color, w: float = 1.0) -> void:
	var pts := PackedVector2Array()
	for k in 18:
		var a := rot + k * 0.5
		pts.append(c + Vector2.RIGHT.rotated(a) * r * (0.15 + k / 18.0))
	pts.append(pts[pts.size() - 1] + Vector2.RIGHT.rotated(rot + 9.0) * r * 0.6)
	ci.draw_polyline(pts, col, w, true)


func _draw_base() -> void:
	var tp := _target()
	var sgn := 1.0 if facing.x >= 0.0 else -1.0
	var fa := facing.angle()
	# 흰 사선 베기 순간 화면이 먹빛으로 어두워짐
	var dq := (t - T_CLOUD) / 0.45
	if dq > 0.0 and dq < 1.0:
		draw_rect(Rect2(-420, -260, 840, 520), Color(0.0, 0.0, 0.02, 0.42 * sin(PI * minf(1.0, dq * 1.4))))
	# 돌진 때 바닥에 끌리는 먹 자국 (흰 테두리)
	var tq := t / 0.6
	if tq < 1.0:
		var a := 1.0 - tq
		for tr: Array in _trail:
			var s := _p(float(tr[0]), 10.0 + float(tr[1]))
			var e := s + facing * float(tr[2]) * minf(1.0, t * 6.0)
			draw_line(s, e, Color(RIM, 0.5 * a), 3.0)
			draw_line(s, e, Color(INK, 0.9 * a), 1.5)
	# 큰 먹물 초승달 (주황 베기와 함께)
	var cq := (t - T_CUT) / 0.42
	if cq > 0.0 and cq < 1.0:
		var a := 1.0 - cq * cq * cq
		var a0 := fa + PI * 0.75 * sgn
		_brush(self, tp, 24.0, a0, a0 - PI * 1.55 * sgn, 9.0, Color(INK, a), Color(RIM, a), cq * 3.5)
	# 먹물 소용돌이 두 번 (방향·크기·기울기가 다름)
	var s1 := (t - T_SWIRL1) / 0.4
	if s1 > 0.0 and s1 < 1.0:
		var a := 1.0 - s1 * s1 * s1
		var a0 := fa - PI * 0.2 * sgn
		_brush(self, tp + Vector2(-2, 2), 20.0, a0, a0 + PI * 1.85 * sgn, 7.0, Color(INK, a), Color(RIM, a), s1 * 3.0, 0.55, 0.0)
	var s2 := (t - T_SWIRL2) / 0.42
	if s2 > 0.0 and s2 < 1.0:
		var a := 1.0 - s2 * s2 * s2
		var a0 := fa + PI * 0.9 * sgn
		_brush(self, tp + Vector2(2, -1), 28.0, a0, a0 - PI * 1.9 * sgn, 8.0, Color(INK, a), Color(RIM, a), s2 * 3.0, 0.65, -0.45 * sgn)
	# 구름 무늬가 새겨진 커다란 흰 사선 베기 (불투명한 날 + 먹 테두리 + 안쪽 구름 소용돌이)
	var wq := (t - T_CLOUD) / 0.42
	if wq > 0.0 and wq < 1.0:
		var a := 1.0 - wq * wq * wq
		var grow := wq * 4.0
		var a0 := fa - PI * 0.6 * sgn
		var a1 := a0 + PI * 1.0 * sgn
		var c := tp + Vector2(0, -2)
		var tilt := -0.35 * sgn
		_brush(self, c, 34.0, a0, a1, 13.0, Color(WHITE, a), Color(INK, a), grow, 0.5, tilt)
		var arc := Fx.arc_points(Vector2.ZERO, 34.0, a0, a1, 7)
		for k in range(1, arc.size() - 1):
			if float(k) / (arc.size() - 1.0) > grow:
				break
			var q := c + Vector2(arc[k].x, arc[k].y * 0.5).rotated(tilt)
			_cloud(self, q, 4.5, k * 1.7, Color(INK, a), 1.2)
	# 흙먼지 (흰 베기·발차기)
	for d: Array in _dust:
		var q := (t - float(d[2])) / 0.8
		if q <= 0.0 or q >= 1.0:
			continue
		var p := tp + Vector2(float(d[0]), 10.0 - 6.0 * q) + facing * 10.0 * q
		draw_circle(p, float(d[1]) * (0.6 + q * 0.7), Color(0.52, 0.45, 0.32, 0.5 * (1.0 - q)))
	# 먹물 방울 (흰 테두리)
	for dp: Array in _drops:
		var q := (t - float(dp[3])) / 0.55
		if q <= 0.0 or q >= 1.0:
			continue
		var d := Vector2.RIGHT.rotated(float(dp[0]))
		var p := tp + d * float(dp[1]) * Fx.ease_out(q) + Vector2(0, 40.0 * q * q)
		var r := float(dp[2]) * (1.0 - q * 0.5)
		draw_circle(p, r + 0.8, Color(RIM, 0.8 * (1.0 - q)))
		draw_circle(p, r, Color(INK, 1.0 - q))
	# 돌 조각
	for rk: Array in _rocks:
		var q := (t - T_CUT) / 0.8
		if q <= 0.0 or q >= 1.0:
			continue
		var d := Vector2.RIGHT.rotated(float(rk[0]))
		var p := tp + d * float(rk[1]) * Fx.ease_out(q) + Vector2(0, 55.0 * q * q)
		var s := float(rk[2])
		var rot := float(rk[3]) + q * 8.0
		draw_colored_polygon(PackedVector2Array([p + Vector2(s, 0).rotated(rot), p + Vector2(0, s).rotated(rot), p + Vector2(-s, 0).rotated(rot), p + Vector2(0, -s).rotated(rot)]), Color(0.42, 0.38, 0.34, 1.0 - q * q))
	# 발차기에 앞으로 밀려나는 먹 번짐
	var kq := (t - T_KICK) / 0.45
	if kq > 0.0 and kq < 1.0:
		var a := 1.0 - kq
		for k in 4:
			var y := -6.0 + k * 4.0
			var s := tp + Vector2(0, y) + facing * 4.0
			var e := s + facing * (20.0 + k * 6.0) * Fx.ease_out(kq)
			draw_line(s, e, Color(RIM, 0.45 * a), 3.5 - k * 0.5)
			draw_line(s, e, Color(INK, 0.85 * a), 2.0 - k * 0.3)
	# 바닥 피 자국 (길게 끌린)
	var bq := clampf((t - T_CUT) / 0.4, 0.0, 1.0)
	var fade := 1.0 - clampf((t - 1.35) / 0.4, 0.0, 1.0)
	if bq > 0.0:
		var b := _p(-6.0, 11.0)
		draw_line(b, b + facing * (dash + 24.0) * bq, Color(0.55, 0.03, 0.05, 0.85 * fade), 1.0)
		for k in 5:
			draw_circle(tp + Vector2(0, 11) + facing * (k * 6.0 - 8.0) * bq, 0.9 + (k % 2) * 0.4, Color(0.55, 0.04, 0.06, 0.8 * fade))


func draw_glow(ci: CanvasItem) -> void:
	var tp := _target()
	var sgn := 1.0 if facing.x >= 0.0 else -1.0
	var fa := facing.angle()
	# 주황 가로 베기 (두 번)
	for st: float in [T_CUT, T_SWIRL2]:
		var hq := (t - st) / 0.22
		if hq <= 0.0 or hq >= 1.0:
			continue
		var a := 1.0 - hq
		var b0 := _p(dash * 0.1, 0.0)
		var b1 := tp + facing * 34.0 * Fx.ease_out(minf(1.0, hq * 4.0))
		Fx.streak(ci, b0, b1, 4.0 * a, Color(ORANGE, a))
		Fx.streak(ci, b0, b1, 1.5 * a, Color(1.0, 0.92, 0.7, a))
		Fx.glow(ci, tp, 12.0 * a, Color(ORANGE, 0.5 * a))
	for e: Array in _embers:
		var q := (t - float(e[3])) / 0.55
		if q <= 0.0 or q >= 1.0:
			continue
		var d := facing.rotated(float(e[0]))
		var p := tp + d * float(e[1]) * Fx.ease_out(q) + Vector2(0, 28.0 * q * q)
		Fx.streak(ci, p, p - d * float(e[2]), 1.2, Color(ORANGE, 1.0 - q))
	# 흰 사선 베기의 빛 + 날 가운데 흰 줄기
	var wq := (t - T_CLOUD) / 0.42
	if wq > 0.0 and wq < 1.0:
		var a := 1.0 - wq * wq
		Fx.glow(ci, tp, 30.0 * (1.0 - wq * 0.5), Color(WHITE, 0.45 * a))
		var a0 := fa - PI * 0.6 * sgn
		var a1 := a0 + PI * 1.0 * sgn
		var raw := Fx.arc_points(Vector2.ZERO, 34.0, a0, lerpf(a0, a1, clampf(wq * 4.0, 0.0, 1.0)), 20)
		var pts := PackedVector2Array()
		for q: Vector2 in raw:
			pts.append(tp + Vector2(0, -2) + Vector2(q.x, q.y * 0.5).rotated(-0.35 * sgn))
		ci.draw_polyline(pts, Color(WHITE, a), 1.5, true)
	# 발차기: 다리 궤적의 흰 호 + 충격 고리
	var kq := (t - T_KICK) / 0.32
	if kq > 0.0 and kq < 1.0:
		var a := 1.0 - kq
		var c := _p(dash * 0.75 - 8.0, 6.0)
		var a0 := fa + PI * 0.55 * sgn
		var a1 := fa - PI * 0.15 * sgn
		var pts := Fx.arc_points(c, 12.0, a0, lerpf(a0, a1, minf(1.0, kq * 4.0)), 14)
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		for k in pts.size():
			ws.append(4.0 * sin(PI * k / maxf(1.0, pts.size() - 1.0)) + 0.4)
			cs.append(Color(0.9, 0.9, 1.0, a))
		Fx.ribbon(ci, pts, ws, cs)
		Fx.ring(ci, tp + facing * 6.0, 6.0 + kq * 16.0, 2.0 * a, Color(WHITE, a), 0.8)
		Fx.star(ci, tp + facing * 6.0, 10.0 * a, Color(WHITE, a))
