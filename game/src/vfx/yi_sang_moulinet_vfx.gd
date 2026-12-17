class_name YiSangMoulinetVfx
extends FxNode
## 뮬리네 (남부 세븐 협회 6과 이상) 연출. 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  어두운 잔상을 남기며 다가선다
##  0.15  검을 휘돌린다: 머리 위로 꺾인 각진 흰·청록 베기선
##  0.35  청록 실루엣이 달려들며 대상에서 큰 주황·노란 폭발, 화면 번쩍, 흔들림, 돌 조각
##  0.50~0.80  가늘고 긴 청록 X자 베기가 연달아 교차하고, 청록 초승달이 휘감는다
##  0.90  각진 흰 베기들이 대상 발치에 빛나는 '7' 표식을 새긴다 (오래 남았다 사라짐)
##  1.10  뒤로 크게 꺾인 흰 호를 그리며 검을 거둔다
##  바닥에 붉은 자국

const CYAN := Color(0.35, 0.95, 0.9)
const TEAL := Color(0.1, 0.55, 0.5)
const WHITE := Color(0.92, 1.0, 1.0)
const ORANGE := Color(1.0, 0.52, 0.12)
const YELLOW := Color(1.0, 0.88, 0.4)
const T_SPIN := 0.15
const T_BOOM := 0.35
const T_X := [0.5, 0.58, 0.66, 0.74]
const T_CRES := 0.78
const T_SEVEN := 0.9
const T_BACK := 1.1
var facing := Vector2.RIGHT
var dash := 44.0
var _xs: Array = []      ## [각도, 길이]
var _rocks: Array = []   ## [각도, 속도, 크기, 회전]
var _sparks: Array = []  ## [각도, 속도, 길이]
var _rays: Array = []    ## [각도, 길이]
var _kinks: Array = []   ## 각진 호의 꺾임 [반지름 비율]
var _fired := {}


static func spawn(parent: Node, at: Vector2, dir: Vector2, dash_v: float) -> YiSangMoulinetVfx:
	var v := YiSangMoulinetVfx.new()
	v.life = 2.0
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.dash = dash_v
	v.z_index = 22
	v._build()
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_ys_seven", "ready"), at, v.facing, Color(0.15, 0.25, 0.25, 0.8), 3, 8.0)
	return v


func _build() -> void:
	for i in T_X.size():
		_xs.append([randf_range(-0.9, 0.9) + (0.0 if i % 2 == 0 else PI * 0.5), randf_range(50.0, 70.0)])
	for i in 12:
		_rocks.append([randf_range(-PI * 0.95, -PI * 0.05), randf_range(40.0, 100.0), randf_range(1.5, 3.0), randf() * TAU])
	for i in 20:
		_sparks.append([randf() * TAU, randf_range(30.0, 100.0), randf_range(2.0, 6.0)])
	for i in 22:
		_rays.append([TAU * i / 22.0 + randf_range(-0.1, 0.1), randf_range(30.0, 70.0)])
	for i in 7:
		_kinks.append(randf_range(0.85, 1.15))


## 앞 방향 기준 좌표 (x: 앞, y: 아래)
func _p(x: float, y: float) -> Vector2:
	return facing * x + Vector2(-facing.y, facing.x) * y * (1.0 if facing.x >= 0.0 else -1.0) + Vector2(0, -10)


func _target() -> Vector2:
	return _p(dash + 14.0, 0.0)


func _update(_delta: float) -> void:
	if t >= T_BOOM and not _fired.has("boom"):
		_fired["boom"] = true
		var cam := get_viewport().get_camera_2d() if get_viewport() else null
		if cam and cam.has_method("shake"):
			cam.call("shake", 4.0)
		Gfx.flash(get_parent(), global_position + _target(), ORANGE, 1.4, 1.8, 0.3)
		Fx.ghosts(get_parent(), IdentityArt.pose_texture("id_ys_seven", "strike"), global_position + _p(dash, 10.0), facing, Color(0.2, 0.9, 0.8, 0.75), 4, 9.0)
	if t >= T_SEVEN and not _fired.has("seven"):
		_fired["seven"] = true
		var cam := get_viewport().get_camera_2d() if get_viewport() else null
		if cam and cam.has_method("shake"):
			cam.call("shake", 2.0)
		Gfx.flash(get_parent(), global_position + _target(), CYAN, 1.0, 1.4, 0.3)


## 꺾인 각진 호 (몇 군데에서 반지름이 툭툭 바뀌어 각이 진다)
func _angular_arc(ci: CanvasItem, c: Vector2, r: float, a0: float, a1: float, w: float, col: Color) -> void:
	var pts := PackedVector2Array()
	var ws := PackedFloat32Array()
	var cs := PackedColorArray()
	var n := _kinks.size()
	for k in n:
		var f := float(k) / (n - 1)
		pts.append(c + Vector2.RIGHT.rotated(lerpf(a0, a1, f)) * r * float(_kinks[k]))
		ws.append(w * (0.4 + 0.6 * sin(PI * f)) + 0.5)
		cs.append(col)
	Fx.ribbon(ci, pts, ws, cs)


## 빛나는 '7' 표식 (위 가로획 + 비스듬한 세로획)
func _seven(ci: CanvasItem, c: Vector2, s: float, w: float, col: Color, grow: float) -> void:
	var a := c + Vector2(-s * 0.5, -s)
	var b := c + Vector2(s * 0.55, -s * 0.95)
	var d := c + Vector2(-s * 0.05, s * 0.2)
	var g1 := clampf(grow * 2.0, 0.0, 1.0)
	var g2 := clampf(grow * 2.0 - 1.0, 0.0, 1.0)
	Fx.streak(ci, a, a.lerp(b, g1), w, col)
	if g2 > 0.0:
		Fx.streak(ci, b, b.lerp(d, g2), w, col)
		Fx.streak(ci, b + Vector2(-2, 1), b.lerp(d, g2) + Vector2(-3, 0), w * 0.6, col)  # 붓 끝 갈라짐


func _draw_base() -> void:
	# 큰 폭발 때 화면 번쩍
	var fq := (t - T_BOOM) / 0.25
	if fq > 0.0 and fq < 1.0:
		draw_rect(Rect2(-420, -260, 840, 520), Color(0.45, 0.2, 0.04, 0.3 * (1.0 - fq)))
	# 바닥 붉은 자국
	if t > T_BOOM:
		var fade := 1.0 - clampf((t - 1.6) / 0.4, 0.0, 1.0)
		var q := clampf((t - T_BOOM) / 0.3, 0.0, 1.0)
		draw_line(_p(0.0, 16.0), _p((dash + 40.0) * q, 16.0), Color(0.55, 0.05, 0.06, 0.75 * fade), 1.5)
	# 돌 조각
	for r: Array in _rocks:
		var rq := (t - T_BOOM) / 0.75
		if rq <= 0.0 or rq >= 1.0:
			continue
		var d := Vector2.RIGHT.rotated(float(r[0]))
		var p := _target() + d * float(r[1]) * Fx.ease_out(rq) + Vector2(0, 55.0 * rq * rq)
		var s := float(r[2])
		var rot := float(r[3]) + rq * 9.0
		draw_colored_polygon(PackedVector2Array([p + Vector2(s, 0).rotated(rot), p + Vector2(0, s * 0.8).rotated(rot), p + Vector2(-s, 0).rotated(rot), p + Vector2(0, -s * 0.7).rotated(rot)]), Color(0.36, 0.32, 0.3, 1.0 - rq * rq))
	# 청록 초승달 몸통
	var cq := (t - T_CRES) / 0.45
	if cq > 0.0 and cq < 1.0:
		var sgn := 1.0 if facing.x >= 0.0 else -1.0
		var a0 := facing.angle() + PI * 0.35 * sgn
		var pts := Fx.arc_points(_target(), 24.0, a0, a0 - PI * 1.1 * Fx.ease_out(minf(1.0, cq * 4.0)) * sgn, 20)
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		for k in pts.size():
			ws.append(8.0 * sin(PI * k / (pts.size() - 1.0)) + 0.5)
			cs.append(Color(TEAL, 0.8 * (1.0 - cq)))
		Fx.ribbon(self, pts, ws, cs)


func draw_glow(ci: CanvasItem) -> void:
	var tg := _target()
	var sgn := 1.0 if facing.x >= 0.0 else -1.0
	# 머리 위 각진 흰·청록 베기선 (검 휘돌리기)
	var sq := (t - T_SPIN) / 0.35
	if sq > 0.0 and sq < 1.0:
		var a := 1.0 - sq
		var a0 := facing.angle() - PI * 0.9 * sgn
		var a1 := a0 + PI * 0.95 * Fx.ease_out(minf(1.0, sq * 4.0)) * sgn
		_angular_arc(ci, _p(8.0, 0.0), 26.0, a0, a1, 6.0 * a, Color(CYAN, 0.8 * a))
		_angular_arc(ci, _p(8.0, 0.0), 26.0, a0, a1, 2.0 * a, Color(WHITE, a))
	# 큰 주황·노란 폭발 + 빛살
	var bq := (t - T_BOOM) / 0.45
	if bq > 0.0 and bq < 1.0:
		var a := 1.0 - bq
		var g := Fx.ease_out(minf(1.0, bq * 3.0))
		Fx.glow(ci, tg, 60.0 * g, Color(ORANGE, 0.7 * a))
		Fx.glow(ci, tg, 26.0 * g, Color(YELLOW, a))
		Fx.glow(ci, tg, 10.0, Color(WHITE, a))
		Fx.star(ci, tg, 30.0 * g, Color(YELLOW, a))
		for ry: Array in _rays:
			var d := Vector2.RIGHT.rotated(float(ry[0]))
			Fx.streak(ci, tg + d * 10.0 * g, tg + d * (10.0 + float(ry[1]) * g), 2.0 * a, Color(YELLOW.lerp(ORANGE, float(ry[1]) / 70.0), a))
	for sp: Array in _sparks:
		var q := (t - T_BOOM) / 0.5
		if q <= 0.0 or q >= 1.0:
			continue
		var d := Vector2.RIGHT.rotated(float(sp[0]))
		var p := tg + d * float(sp[1]) * Fx.ease_out(q) + Vector2(0, 25.0 * q * q)
		Fx.streak(ci, p, p - d * float(sp[2]), 1.3, Color(ORANGE.lerp(YELLOW, q), 1.0 - q))
	# 청록 X자 베기 연타 (가늘고 길게 교차)
	for i in T_X.size():
		var q := (t - float(T_X[i])) / 0.28
		if q <= 0.0 or q >= 1.0:
			continue
		var a := 1.0 - q
		var d := Vector2.RIGHT.rotated(float(_xs[i][0]))
		var half := float(_xs[i][1]) * Fx.ease_out(minf(1.0, q * 5.0))
		Fx.streak(ci, tg - d * half, tg + d * half, 3.0 * a, Color(CYAN, a))
		Fx.streak(ci, tg - d * half * 0.8, tg + d * half * 0.8, 1.0 * a, Color(WHITE, a))
		Fx.glow(ci, tg, 10.0, Color(CYAN, 0.5 * a))
	# 청록 초승달 테두리
	var cq := (t - T_CRES) / 0.4
	if cq > 0.0 and cq < 1.0:
		var a0 := facing.angle() + PI * 0.35 * sgn
		var pts := Fx.arc_points(tg, 27.0, a0, a0 - PI * 1.1 * Fx.ease_out(minf(1.0, cq * 4.0)) * sgn, 20)
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		for k in pts.size():
			ws.append(2.0 * (1.0 - cq) + 0.3)
			cs.append(Color(CYAN, 1.0 - cq))
		Fx.ribbon(ci, pts, ws, cs)
	# 발치에 새겨지는 빛나는 '7' 표식
	var vq := (t - T_SEVEN) / 0.25
	if vq > 0.0:
		var fade := 1.0 - clampf((t - 1.5) / 0.45, 0.0, 1.0)
		if fade > 0.0:
			var c := tg + Vector2(-facing.x * 4.0, 22.0)
			_seven(ci, c, 20.0, 5.0, Color(CYAN, 0.6 * fade), minf(1.0, vq))
			_seven(ci, c, 20.0, 2.0, Color(WHITE, fade), minf(1.0, vq))
			Fx.glow(ci, c + Vector2(0, -8), 26.0, Color(CYAN, 0.3 * fade))
	# 뒤로 크게 꺾인 흰 호 (검을 거둠)
	var kq := (t - T_BACK) / 0.6
	if kq > 0.0 and kq < 1.0:
		var a := 1.0 - kq
		var a0 := facing.angle() + PI * 0.2 * sgn
		var a1 := a0 - PI * 1.3 * Fx.ease_out(minf(1.0, kq * 3.0)) * sgn
		_angular_arc(ci, _p(dash, 0.0), 30.0, a0, a1, 7.0 * a, Color(CYAN, 0.6 * a))
		_angular_arc(ci, _p(dash, 0.0), 30.0, a0, a1, 2.5 * a, Color(WHITE, a))
