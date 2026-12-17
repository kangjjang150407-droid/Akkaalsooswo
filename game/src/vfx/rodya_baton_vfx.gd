class_name RodyaBatonVfx
extends FxNode
## 제압 (LCCB 대리 로쟈) 연출. 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  보랏빛 실루엣 잔상을 줄줄이 남기며 달려든다
##  0.18  전기 진압봉을 위에서 내려친다: 겹겹의 청록 초승달(노란 테두리, 따라 튀는 전기 번개)
##        + 대상에서 주황 불꽃 폭발·붉은 고리·불똥, 화면 흔들림
##  0.45  대상 둘레에 가는 노란 고리가 지직거리며 남는다 (작은 번개 가지)
##  0.70  진압봉으로 찌른다: 화면이 주황으로 번쩍, 가로로 뻗는 굵은 청록 빛줄기(흰 심·속도선·감기는 번개)
##        + 주황 별 폭발 → 붉은 가시 고리 → 주황 가시 고리, 돌 조각·불똥, 크게 흔들림
##  지나간 바닥에 붉은 핏자국이 길게 남는다

const PURPLE := Color(0.32, 0.26, 0.48)
const CYAN := Color(0.3, 0.9, 1.0)
const CYAN_DK := Color(0.1, 0.5, 0.65)
const YELLOW := Color(1.0, 0.84, 0.2)
const ORANGE := Color(1.0, 0.52, 0.12)
const RED := Color(1.0, 0.16, 0.16)
const WHITE := Color(0.92, 1.0, 1.0)
const T_SLAM := 0.18
const T_RING := 0.45
const T_THRUST := 0.7
var facing := Vector2.RIGHT
var dash := 36.0
var _rocks: Array = []   ## [각도, 속도, 크기, 회전]
var _sparks: Array = []  ## [시각, 각도, 속도, 길이]
var _speed: Array = []   ## 속도선 [세로, 길이, 지연]
var _fired := {}


static func spawn(parent: Node, at: Vector2, dir: Vector2, dash_v: float) -> RodyaBatonVfx:
	var v := RodyaBatonVfx.new()
	v.life = 1.7
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.dash = dash_v
	v.z_index = 22
	v._build()
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_ro_lccb", "ready"), at + v.facing * dash_v, v.facing, Color(0.45, 0.35, 0.75, 0.75), 5, 9.0)
	return v


func _build() -> void:
	for i in 12:
		_rocks.append([randf_range(-1.3, 0.4), randf_range(40.0, 110.0), randf_range(1.5, 3.2), randf() * TAU])
	for i in 28:
		_sparks.append([T_SLAM if i < 12 else T_THRUST, randf() * TAU, randf_range(30.0, 100.0), randf_range(2.0, 5.0)])
	for i in 9:
		_speed.append([randf_range(-9.0, 9.0), randf_range(30.0, 70.0), randf() * 0.08])


## 앞 방향 기준 좌표 (x: 앞, y: 아래)
func _p(x: float, y: float) -> Vector2:
	return facing * x + Vector2(-facing.y, facing.x) * y * (1.0 if facing.x >= 0.0 else -1.0) + Vector2(0, -10)


func _target() -> Vector2:
	return _p(dash + 16.0, 0.0)


func _update(_delta: float) -> void:
	_once("slam", T_SLAM, 2.5, ORANGE)
	_once("thrust", T_THRUST, 4.0, CYAN)


func _once(key: String, at_t: float, shake: float, col: Color) -> void:
	if t < at_t or _fired.has(key):
		return
	_fired[key] = true
	var cam := get_viewport().get_camera_2d() if get_viewport() else null
	if cam and cam.has_method("shake"):
		cam.call("shake", shake)
	Gfx.flash(get_parent(), global_position + _target(), col, 1.3, 1.6, 0.3)


## 지직거리는 번개 (a → b, 매 프레임 모양이 바뀐다)
func _bolt(ci: CanvasItem, a: Vector2, b: Vector2, jag: float, col: Color, w: float) -> void:
	var pts := PackedVector2Array([a])
	var n := 6
	var side := (b - a).orthogonal().normalized()
	for k in range(1, n):
		pts.append(a.lerp(b, float(k) / n) + side * randf_range(-jag, jag))
	pts.append(b)
	ci.draw_polyline(pts, col, w)
	ci.draw_polyline(pts, Color(WHITE, col.a * 0.8), maxf(0.6, w * 0.4))


## 들쭉날쭉한 가시 고리
func _spiky(ci: CanvasItem, c: Vector2, r: float, col: Color, w: float, rot: float) -> void:
	var n := 18
	var pts := PackedVector2Array()
	for k in n * 2 + 1:
		var ang := TAU * k / (n * 2) + rot
		pts.append(c + Vector2.RIGHT.rotated(ang) * r * (1.3 if k % 2 == 0 else 0.9))
	ci.draw_polyline(pts, col, w)


func _draw_base() -> void:
	# 찌르기 순간 화면 물들이기 (주황)
	var fq := (t - T_THRUST) / 0.3
	if fq > 0.0 and fq < 1.0:
		draw_rect(Rect2(-420, -260, 840, 520), Color(0.45, 0.2, 0.04, 0.3 * (1.0 - fq)))
	# 보랏빛 연기 잔상 (달려든 길)
	var gq := t / 0.5
	if gq < 1.0:
		for k in 4:
			var a := (1.0 - gq) * (0.5 - k * 0.1)
			Fx.ellipse(self, _p(-4.0 - k * 10.0 + dash * 0.3 - 8.0 * gq, -2.0 + float(k % 2) * 3.0), 6.0 + k + 4.0 * gq, Color(PURPLE, a), 1.4)
	# 바닥 핏자국 (길게)
	if t > T_SLAM:
		var fade := 1.0 - clampf((t - 1.3) / 0.4, 0.0, 1.0)
		var q := clampf((t - T_SLAM) / 0.5, 0.0, 1.0)
		draw_line(_p(-6.0, 16.0), _p((dash + 50.0) * q, 16.0), Color(0.55, 0.05, 0.06, 0.8 * fade), 2.0)
		draw_line(_p(6.0, 18.0), _p((dash + 30.0) * q, 18.0), Color(0.55, 0.05, 0.06, 0.45 * fade), 1.0)
		for k in 5:
			var x := (dash + 40.0) * q * (0.2 + k * 0.17)
			draw_rect(Rect2(_p(x, 15.0 + float(k % 2)), Vector2(2, 1)), Color(0.6, 0.06, 0.06, 0.6 * fade))
	# 겹겹의 청록 초승달 몸통 (어두운 층)
	var cq := (t - T_SLAM + 0.06) / 0.45
	if cq > 0.0 and cq < 1.0:
		var a := 1.0 - cq
		var sgn := 1.0 if facing.x >= 0.0 else -1.0
		var a0 := facing.angle() - PI * 0.8 * sgn
		var pts := Fx.arc_points(_p(dash * 0.5, 4.0), 24.0, a0, a0 + PI * 0.85 * Fx.ease_out(minf(1.0, cq * 4.0)) * sgn, 22)
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		for k in pts.size():
			ws.append(10.0 * sin(PI * k / (pts.size() - 1.0)) + 1.0)
			cs.append(Color(CYAN_DK, 0.7 * a))
		Fx.ribbon(self, pts, ws, cs)
	# 돌 조각
	for r: Array in _rocks:
		var rq := (t - T_THRUST) / 0.7
		if rq <= 0.0 or rq >= 1.0:
			continue
		var d := facing.rotated(float(r[0]) * (1.0 if facing.x >= 0.0 else -1.0))
		var p := _target() + d * float(r[1]) * Fx.ease_out(rq) + Vector2(0, 50.0 * rq * rq)
		var s := float(r[2])
		var rot := float(r[3]) + rq * 9.0
		draw_colored_polygon(PackedVector2Array([p + Vector2(s, 0).rotated(rot), p + Vector2(0, s * 0.8).rotated(rot), p + Vector2(-s, 0).rotated(rot), p + Vector2(0, -s * 0.7).rotated(rot)]), Color(0.36, 0.32, 0.3, 1.0 - rq * rq))


func draw_glow(ci: CanvasItem) -> void:
	var tg := _target()
	var sgn := 1.0 if facing.x >= 0.0 else -1.0
	# 보랏빛 돌진 줄기
	var dq := t / 0.22
	if dq < 1.0:
		for k in 3:
			Fx.streak(ci, _p(-14.0, float(k - 1) * 5.0), _p(dash * Fx.ease_out(dq), float(k - 1) * 5.0), (2.6 - k * 0.6) * (1.0 - dq), Color(PURPLE.lightened(0.3), 0.8 * (1.0 - dq)))
	# 위에서 내려치는 청록 초승달 세 겹 (노란 테두리) + 따라 튀는 번개
	var cq := (t - T_SLAM + 0.06) / 0.4
	if cq > 0.0 and cq < 1.0:
		var a := 1.0 - cq
		var c := _p(dash * 0.5, 4.0)
		var a0 := facing.angle() - PI * 0.8 * sgn
		var sweep := PI * 0.85 * Fx.ease_out(minf(1.0, cq * 4.0)) * sgn
		for layer in 3:
			var pts := Fx.arc_points(c, 22.0 + layer * 4.0, a0, a0 + sweep, 22)
			var ws := PackedFloat32Array()
			var cs := PackedColorArray()
			for k in pts.size():
				var s := sin(PI * k / (pts.size() - 1.0))
				ws.append((7.0 - layer * 2.0) * s * a + 0.5)
				cs.append(Color(CYAN.lerp(WHITE, layer * 0.3), (0.9 - layer * 0.15) * a))
			Fx.ribbon(ci, pts, ws, cs)
		var rim := Fx.arc_points(c, 33.0, a0, a0 + sweep, 22)
		var rw := PackedFloat32Array()
		var rc := PackedColorArray()
		for k in rim.size():
			rw.append(2.0 * a + 0.3)
			rc.append(Color(YELLOW, a))
		Fx.ribbon(ci, rim, rw, rc)
		for k in 3:  # 초승달을 따라 튀는 번개
			var i0 := randi_range(0, rim.size() - 2)
			_bolt(ci, rim[i0], rim[i0] + Vector2.RIGHT.rotated(randf() * TAU) * randf_range(8.0, 16.0), 3.0, Color(CYAN, a), 1.2)
	# 내려친 자리: 주황 불꽃 폭발 + 붉은 고리 + 빛살
	var sq := (t - T_SLAM) / 0.4
	if sq > 0.0 and sq < 1.0:
		var a := 1.0 - sq
		var g := Fx.ease_out(minf(1.0, sq * 3.0))
		var r := 20.0 * g
		Fx.glow(ci, tg, r * 2.0, Color(ORANGE, 0.8 * a))
		Fx.glow(ci, tg, r * 0.6, Color(WHITE, a))
		Fx.star(ci, tg, r * 1.2, Color(YELLOW, a))
		Fx.ring(ci, tg, r * 0.9, 3.0 * a + 0.5, Color(RED, a))
		Fx.ring(ci, tg, 10.0 + 40.0 * Fx.ease_out(sq), 1.5 * a, Color(ORANGE, 0.7 * a))
		for k in 10:
			var d := Vector2.RIGHT.rotated(TAU * k / 10.0 + 0.3)
			Fx.streak(ci, tg + d * r * 0.6, tg + d * r * (1.5 + 0.4 * float(k % 2)), 1.6 * a, Color(ORANGE, a))
	# 대상 둘레 지직거리는 노란 고리
	var rq := (t - T_RING) / 0.35
	if rq > 0.0 and rq < 1.0:
		var a := 1.0 - rq
		Fx.ring(ci, tg, 15.0 + 2.0 * rq, 1.2, Color(YELLOW, 0.95 * a))
		Fx.ring(ci, tg, 15.0 + 2.0 * rq, 3.5, Color(YELLOW, 0.25 * a))
		for k in 2:
			var d := Vector2.RIGHT.rotated(randf() * TAU)
			_bolt(ci, tg + d * 15.0, tg + d * randf_range(22.0, 28.0), 2.5, Color(YELLOW, a), 1.0)
	# 굵은 청록 빛줄기 찌르기 (흰 심 + 속도선 + 감기는 번개)
	var tq := (t - T_THRUST) / 0.45
	if tq > 0.0 and tq < 1.0:
		var a := 1.0 - tq
		var from := tg - facing * (50.0 + 30.0 * tq)
		var to := tg + facing * 10.0 * Fx.ease_out(tq)
		Fx.glow(ci, from.lerp(to, 0.6), 22.0, Color(CYAN, 0.35 * a))
		Fx.streak(ci, from, to, 9.0 * a, Color(CYAN, 0.75 * a))
		Fx.streak(ci, from + facing * 10.0, to, 3.0 * a, Color(WHITE, a))
		for sl: Array in _speed:
			var q := clampf((tq - float(sl[2])) * 1.4, 0.0, 1.0)
			var o := Vector2(-facing.y, facing.x) * float(sl[0])
			Fx.streak(ci, tg - facing * float(sl[1]) * (1.0 + q) + o, tg - facing * 6.0 + o, 1.0, Color(CYAN, 0.7 * (1.0 - q)))
		for k in 2:
			_bolt(ci, from, to, 5.0, Color(CYAN.lerp(WHITE, 0.3), a), 1.3)
	# 찌른 자리: 주황 별 폭발 → 붉은 가시 고리 → 주황 가시 고리
	var xq := (t - T_THRUST) / 0.65
	if xq > 0.0 and xq < 1.0:
		var a := 1.0 - xq
		if xq < 0.4:
			var b := 1.0 - xq / 0.4
			Fx.glow(ci, tg, 34.0, Color(ORANGE, 0.85 * b))
			Fx.glow(ci, tg, 12.0, Color(WHITE, b))
			Fx.star(ci, tg, 24.0, Color(YELLOW, b))
		var r := 10.0 + 14.0 * Fx.ease_out(xq)
		_spiky(ci, tg, r, Color(RED if xq < 0.45 else ORANGE, a), 2.4, xq * 0.6)
		_spiky(ci, tg, r * 0.75, Color(ORANGE, 0.6 * a), 1.2, -xq * 0.8)
	# 불똥 (중력)
	for sp: Array in _sparks:
		var q := (t - float(sp[0])) / 0.5
		if q <= 0.0 or q >= 1.0:
			continue
		var d := Vector2.RIGHT.rotated(float(sp[1]))
		var p := tg + d * float(sp[2]) * Fx.ease_out(q) + Vector2(0, 30.0 * q * q)
		Fx.streak(ci, p, p - d * float(sp[3]), 1.3, Color(YELLOW.lerp(ORANGE, q), 1.0 - q))
