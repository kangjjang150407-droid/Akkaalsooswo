class_name FaustLawVfx
extends FxNode
## 치안 수호 (남부 츠바이 협회 4과 파우스트) 연출. 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  붉은 갈색 잔상을 남기며 다가선다
##  0.10  몸 둘레를 노랑·파랑 호가 휘감으며 흙먼지가 인다 (강화: 화면 노랗게 번쩍)
##  0.40  노란 겹줄기를 그리며 돌진
##  0.55  주황 불티 선이 앞으로 흩날린다
##  0.70  큰 노란 초승달 베기 + 주황 가로선 + 흙먼지 (흔들림)
##  0.95  파랑·노랑 사선 베기 + 돌 조각, 바닥 피 자국

const YELLOW := Color(1.0, 0.9, 0.3)
const GOLD := Color(1.0, 0.75, 0.2)
const BLUE := Color(0.3, 0.5, 1.0)
const ORANGE := Color(1.0, 0.5, 0.12)
const T_AURA := 0.1
const T_DASH := 0.4
const T_EMBER := 0.55
const T_BIG := 0.7
const T_DIAG := 0.95
var facing := Vector2.RIGHT
var dash := 60.0
var _dust: Array = []    ## [중심, 각도, 속도, 크기, 시작]
var _embers: Array = []
var _rocks: Array = []
var _fired := {}


static func spawn(parent: Node, at: Vector2, dir: Vector2, dash_v: float) -> FaustLawVfx:
	var v := FaustLawVfx.new()
	v.life = 1.9
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.dash = dash_v
	v.z_index = 22
	v._build()
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_fa_zwei", "ready"), at, v.facing, Color(0.4, 0.18, 0.12, 0.75), 4, 10.0)
	return v


func _build() -> void:
	for i in 8:
		_dust.append([0, randf_range(PI * 0.9, PI * 1.1) if i % 2 == 0 else randf_range(-0.1, 0.1), randf_range(14.0, 30.0), randf_range(5.0, 9.0), T_AURA])
	for i in 8:
		_dust.append([1, randf_range(-PI, 0.0), randf_range(14.0, 34.0), randf_range(6.0, 11.0), T_BIG])
	for i in 18:
		_embers.append([randf(), randf_range(-10.0, 6.0), randf_range(20.0, 60.0), randf_range(3.0, 7.0)])
	for i in 12:
		_rocks.append([randf_range(-PI * 0.9, -PI * 0.1), randf_range(40.0, 100.0), randf_range(1.5, 3.2), randf() * TAU])


func _p(x: float, y: float) -> Vector2:
	return facing * x + Vector2(0, y) + Vector2(0, -10)


func _target() -> Vector2:
	return _p(dash * 0.75 + 6.0, 0.0)


func _shake(v: float) -> void:
	var cam := get_viewport().get_camera_2d() if get_viewport() else null
	if cam and cam.has_method("shake"):
		cam.call("shake", v)


func _update(_delta: float) -> void:
	if t >= T_AURA and not _fired.has("aura"):
		_fired["aura"] = true
		_shake(1.5)
		Gfx.flash(get_parent(), global_position + _p(0.0, 0.0), YELLOW, 1.0, 1.4, 0.3)
	if t >= T_BIG and not _fired.has("big"):
		_fired["big"] = true
		_shake(4.0)
		Gfx.flash(get_parent(), global_position + _target(), GOLD, 1.4, 1.7, 0.3)
		Fx.ghosts(get_parent(), IdentityArt.pose_texture("id_fa_zwei", "strike"), global_position + _p(dash * 0.5, 10.0), facing, Color(0.9, 0.75, 0.3, 0.7), 3, 8.0)
	if t >= T_DIAG and not _fired.has("diag"):
		_fired["diag"] = true
		_shake(2.5)
		Gfx.flash(get_parent(), global_position + _target(), BLUE, 1.0, 1.3, 0.25)


func _arc(ci: CanvasItem, c: Vector2, rx: float, ry: float, a0: float, a1: float, w: float, col: Color) -> void:
	var pts := Fx.arc_points(Vector2.ZERO, 1.0, a0, a1, 24)
	var ws := PackedFloat32Array()
	var cs := PackedColorArray()
	for k in pts.size():
		pts[k] = c + Vector2(pts[k].x * rx, pts[k].y * ry)
		ws.append(w * sin(PI * k / (pts.size() - 1.0)) + 0.4)
		cs.append(col)
	Fx.ribbon(ci, pts, ws, cs)


func _draw_base() -> void:
	var tg := _target()
	var aq := (t - T_AURA) / 0.3
	if aq > 0.0 and aq < 1.0:
		draw_rect(Rect2(-420, -260, 840, 520), Color(0.35, 0.28, 0.05, 0.18 * (1.0 - aq)))
	# 흙먼지
	for d: Array in _dust:
		var q := (t - float(d[4])) / 0.8
		if q <= 0.0 or q >= 1.0:
			continue
		var c := _p(0.0, 10.0) if int(d[0]) == 0 else tg + Vector2(0, 10)
		var dir := Vector2.RIGHT.rotated(float(d[1]))
		var p := c + dir * float(d[2]) * Fx.ease_out(q) + Vector2(0, -6.0 * q)
		draw_circle(p, float(d[3]) * (0.6 + q * 0.6), Color(0.45, 0.38, 0.28, 0.5 * (1.0 - q)))
	# 바닥 피 자국
	if t > T_BIG:
		var fade := 1.0 - clampf((t - 1.5) / 0.4, 0.0, 1.0)
		var q := clampf((t - T_BIG) / 0.3, 0.0, 1.0)
		draw_line(_p(dash * 0.4, 14.0), _p(dash * 0.4 + 80.0 * q, 14.0), Color(0.55, 0.04, 0.06, 0.8 * fade), 1.5)
		draw_line(_p(dash * 0.5, 15.5), _p(dash * 0.5 + 50.0 * q, 15.5), Color(0.4, 0.02, 0.04, 0.6 * fade), 1.0)
	# 돌 조각
	for r: Array in _rocks:
		var rq := (t - T_DIAG) / 0.8
		if rq <= 0.0 or rq >= 1.0:
			continue
		var d := Vector2.RIGHT.rotated(float(r[0]))
		var p := tg + d * float(r[1]) * Fx.ease_out(rq) + Vector2(0, 60.0 * rq * rq)
		var s := float(r[2])
		var rot := float(r[3]) + rq * 9.0
		draw_colored_polygon(PackedVector2Array([p + Vector2(s, 0).rotated(rot), p + Vector2(0, s * 0.8).rotated(rot), p + Vector2(-s, 0).rotated(rot), p + Vector2(0, -s * 0.7).rotated(rot)]), Color(0.42, 0.36, 0.3, 1.0 - rq * rq))


func draw_glow(ci: CanvasItem) -> void:
	var tg := _target()
	var sgn := 1.0 if facing.x >= 0.0 else -1.0
	var me := _p(0.0, 0.0)
	# 몸을 휘감는 노랑·파랑 호 (강화)
	var aq := (t - T_AURA) / 0.4
	if aq > 0.0 and aq < 1.0:
		var a := 1.0 - aq
		var spin := aq * 5.0
		for k in 3:
			var a0 := -PI * 0.9 + spin + k * 2.1
			_arc(ci, me, 16.0 + k * 3.0, 18.0 + k * 2.0, a0, a0 + 2.2, 3.5 * a, Color(YELLOW if k != 1 else BLUE, a))
		Fx.glow(ci, me, 26.0, Color(GOLD, 0.4 * a))
		Fx.ring(ci, _p(0.0, 12.0), 10.0 + aq * 20.0, 2.0 * a, Color(YELLOW, a), 0.3)
	# 노란 겹줄기 돌진
	var dq := (t - T_DASH) / 0.3
	if dq > 0.0 and dq < 1.0:
		var a := 1.0 - dq
		var reach := Fx.ease_out(minf(1.0, dq * 4.0))
		for k in 2:
			var y := -8.0 + k * 12.0
			Fx.streak(ci, _p(-10.0, y), _p(-10.0 + (dash + 30.0) * reach, y - 2.0), 4.0 * a, Color(YELLOW, a))
			Fx.streak(ci, _p(-10.0, y + 2.0), _p(-10.0 + (dash + 10.0) * reach, y), 1.5 * a, Color(BLUE, 0.8 * a))
	# 주황 불티 선
	for e: Array in _embers:
		var q := (t - T_EMBER) / 0.5
		if q <= 0.0 or q >= 1.0:
			continue
		var p := _p((dash + 40.0) * float(e[0]), float(e[1])) + facing * float(e[2]) * q
		Fx.streak(ci, p, p - facing * float(e[3]), 1.5, Color(ORANGE, 1.0 - q))
	# 큰 노란 초승달 베기 + 주황 가로선
	var bq := (t - T_BIG) / 0.4
	if bq > 0.0 and bq < 1.0:
		var a := 1.0 - bq
		var a0 := facing.angle() - PI * 0.7 * sgn
		var a1 := a0 + PI * 1.1 * Fx.ease_out(minf(1.0, bq * 4.0)) * sgn
		_arc(ci, tg, 34.0, 30.0, a0, a1, 10.0 * a, Color(GOLD, 0.85 * a))
		_arc(ci, tg, 34.0, 30.0, a0, a1, 3.5 * a, Color(1.0, 0.98, 0.85, a))
		_arc(ci, tg + Vector2(-4, 4), 28.0, 24.0, a0 + 0.2 * sgn, a1, 3.0 * a, Color(BLUE, 0.7 * a))
		Fx.streak(ci, tg - facing * 70.0 + Vector2(0, -6), tg + facing * 70.0 * Fx.ease_out(minf(1.0, bq * 5.0)) + Vector2(0, -8), 3.0 * a, Color(ORANGE, a))
		Fx.glow(ci, tg, 36.0, Color(GOLD, 0.5 * a))
	# 파랑·노랑 사선 베기
	var gq := (t - T_DIAG) / 0.35
	if gq > 0.0 and gq < 1.0:
		var a := 1.0 - gq
		var d := Vector2(facing.x * 0.6, -0.8).normalized()
		var half := 38.0 * Fx.ease_out(minf(1.0, gq * 5.0))
		for k in 3:
			var off := Vector2(facing.x * (k - 1) * 4.0, 0)
			Fx.streak(ci, tg + off - d * half, tg + off + d * half, (3.0 - k * 0.6) * a, Color(BLUE if k == 1 else YELLOW, a))
		Fx.glow(ci, tg, 16.0, Color(BLUE, 0.5 * a))
