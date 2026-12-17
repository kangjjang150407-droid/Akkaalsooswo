class_name IshmaelBreathVfx
extends FxNode
## 숨고르기 (남부 시 협회 5과 이스마엘) 연출. 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  칼을 쥐고 몸을 낮춘다: 어두운 잔상, 흰 숨결 입자가 몸으로 빨려 들며 숨을 고른다
##  0.22  단번에 뽑아 베며 지나간다: 화면 검붉게 번쩍, 넓은 검은 초승달(붉은 테두리) + 길게 뻗는 주황 찌르기 선
##        + 불똥·돌 조각, 흔들림
##  0.85  반대 방향으로 한 번 더 베고 지나간다: 검은 호 + 붉은 테두리, 흩날리는 핏방울·불똥, 흔들림
##  바닥에 붉은 핏자국이 길게 남는다
##  체력 25% 미만(호흡 피해 증가·회복)일 때: 몸에 붉은 기운이 돌고, 벨 때마다 초록 회복 빛이 몸으로 모인다

const INK := Color(0.06, 0.04, 0.06)
const RED := Color(0.9, 0.12, 0.14)
const ORANGE := Color(1.0, 0.52, 0.12)
const YELLOW := Color(1.0, 0.85, 0.4)
const BREATH := Color(0.85, 0.95, 1.0)
const HEAL := Color(0.4, 1.0, 0.55)
const BLOOD := Color(0.55, 0.04, 0.06)
const T_CUT1 := 0.22
const T_CUT2 := 0.85
var facing := Vector2.RIGHT
var dash := 72.0
var low := false
var _breath: Array = []  ## [각도, 거리, 지연]
var _rocks: Array = []   ## [각도, 속도, 크기, 회전]
var _blood: Array = []   ## [각도, 속도, 크기]
var _sparks: Array = []  ## [베기 번호, 각도, 속도, 길이]
var _fired := {}


static func spawn(parent: Node, at: Vector2, dir: Vector2, dash_v: float, low_v: bool = false) -> IshmaelBreathVfx:
	var v := IshmaelBreathVfx.new()
	v.life = 1.8
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.dash = dash_v
	v.low = low_v
	v.z_index = 22
	v._build()
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_is_south", "ready"), at, v.facing, Color(0.25, 0.1, 0.1, 0.8), 3, 7.0)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_is_south", "strike"), at + v.facing * dash_v, v.facing, Color(0.6, 0.15, 0.1, 0.7), 5, 13.0)
	return v


func _build() -> void:
	for i in 16:
		_breath.append([randf() * TAU, randf_range(18.0, 34.0), randf() * 0.12])
	for i in 12:
		_rocks.append([randf_range(-1.3, 0.3), randf_range(40.0, 110.0), randf_range(1.5, 3.2), randf() * TAU])
	for i in 24:
		_blood.append([randf_range(-PI * 0.95, -PI * 0.05), randf_range(30.0, 90.0), randf_range(1.0, 2.4)])
	for i in 24:
		_sparks.append([0 if i < 12 else 1, randf() * TAU, randf_range(30.0, 90.0), randf_range(2.0, 6.0)])


## 앞 방향 기준 좌표 (x: 앞, y: 아래)
func _p(x: float, y: float) -> Vector2:
	return facing * x + Vector2(-facing.y, facing.x) * y * (1.0 if facing.x >= 0.0 else -1.0) + Vector2(0, -10)


func _mid() -> Vector2:
	return _p(dash * 0.5, 0.0)


func _update(_delta: float) -> void:
	_once("c1", T_CUT1, 3.5, RED)
	_once("c2", T_CUT2, 4.0, ORANGE)


func _once(key: String, at_t: float, shake: float, col: Color) -> void:
	if t < at_t or _fired.has(key):
		return
	_fired[key] = true
	var cam := get_viewport().get_camera_2d() if get_viewport() else null
	if cam and cam.has_method("shake"):
		cam.call("shake", shake)
	Gfx.flash(get_parent(), global_position + _mid(), col, 1.3, 1.8, 0.3)


## 넓은 검은 초승달 (중심 c, 앞으로 휘는 방향 dirx)
func _crescent(ci: CanvasItem, c: Vector2, r: float, q: float, dirx: Vector2, col: Color, width: float) -> void:
	var sgn := 1.0 if dirx.x >= 0.0 else -1.0
	var a0 := dirx.angle() - PI * 0.55 * sgn
	var pts := Fx.arc_points(c, r, a0, a0 + PI * 1.1 * Fx.ease_out(minf(1.0, q * 5.0)) * sgn, 24)
	var ws := PackedFloat32Array()
	var cs := PackedColorArray()
	for k in pts.size():
		var f := float(k) / (pts.size() - 1.0)
		ws.append(width * sin(PI * f) * (0.5 + 0.5 * f) + 0.8)
		cs.append(col)
	Fx.ribbon(ci, pts, ws, cs)


func _draw_base() -> void:
	# 화면 검붉게 번쩍 (두 번)
	for tc: float in [T_CUT1, T_CUT2]:
		var q := (t - tc) / 0.25
		if q > 0.0 and q < 1.0:
			draw_rect(Rect2(-420, -260, 840, 520), Color(0.3, 0.02, 0.04, 0.4 * (1.0 - q)))
	# 바닥 핏자국 (길게)
	if t > T_CUT1:
		var fade := 1.0 - clampf((t - 1.4) / 0.4, 0.0, 1.0)
		var q := clampf((t - T_CUT1) / 0.2, 0.0, 1.0)
		draw_line(_p(-8.0, 16.0), _p((dash + 20.0) * q, 16.0), Color(BLOOD, 0.85 * fade), 2.0)
		draw_line(_p(dash * 0.2, 18.0), _p((dash + 6.0) * q, 18.0), Color(BLOOD, 0.5 * fade), 1.0)
		for k in 6:
			draw_rect(Rect2(_p(dash * (0.15 + k * 0.14) * q, 15.0 + float(k % 2) * 2.0), Vector2(2, 1)), Color(0.65, 0.05, 0.06, 0.7 * fade))
	# 검은 초승달 몸통 (첫 베기: 앞으로, 둘째: 반대로)
	var c1 := (t - T_CUT1) / 0.6
	if c1 > 0.0 and c1 < 1.0:
		_crescent(self, _mid() + Vector2(0, 2), 30.0 + 6.0 * c1, c1, facing, Color(INK, 0.95 * (1.0 - c1)), 15.0)
	var c2 := (t - T_CUT2) / 0.6
	if c2 > 0.0 and c2 < 1.0:
		_crescent(self, _mid() + Vector2(0, 2), 26.0 + 6.0 * c2, c2, -facing, Color(INK, 0.95 * (1.0 - c2)), 13.0)
	# 돌 조각
	for r: Array in _rocks:
		var rq := (t - T_CUT1) / 0.75
		if rq <= 0.0 or rq >= 1.0:
			continue
		var d := facing.rotated(float(r[0]) * (1.0 if facing.x >= 0.0 else -1.0))
		var p := _mid() + d * float(r[1]) * Fx.ease_out(rq) + Vector2(0, 55.0 * rq * rq)
		var s := float(r[2])
		var rot := float(r[3]) + rq * 9.0
		draw_colored_polygon(PackedVector2Array([p + Vector2(s, 0).rotated(rot), p + Vector2(0, s * 0.8).rotated(rot), p + Vector2(-s, 0).rotated(rot), p + Vector2(0, -s * 0.7).rotated(rot)]), Color(0.36, 0.32, 0.3, 1.0 - rq * rq))
	# 흩날리는 핏방울 (둘째 베기)
	for b: Array in _blood:
		var q := (t - T_CUT2) / 0.7
		if q <= 0.0 or q >= 1.0:
			continue
		var d := Vector2.RIGHT.rotated(float(b[0]))
		var p := _mid() + d * float(b[1]) * Fx.ease_out(q) + Vector2(0, 60.0 * q * q)
		draw_circle(p, float(b[2]), Color(0.7, 0.05, 0.08, 1.0 - q * q))


func draw_glow(ci: CanvasItem) -> void:
	# 숨 고르기: 흰 숨결 입자가 몸으로 빨려 든다
	for br: Array in _breath:
		var q := (t - float(br[2])) / 0.22
		if q <= 0.0 or q >= 1.0:
			continue
		var d := Vector2.RIGHT.rotated(float(br[0]))
		var p := _p(0.0, -4.0) + d * float(br[1]) * (1.0 - Fx.ease_out(q))
		Fx.streak(ci, p, p + d * 4.0, 1.2, Color(BREATH, 0.8 * sin(PI * q)))
	if t < T_CUT1:
		Fx.glow(ci, _p(0.0, -4.0), 10.0 + 8.0 * (t / T_CUT1), Color(BREATH, 0.3 * (t / T_CUT1)))
	# 체력 25% 미만: 붉은 기운
	if low and t < 1.3:
		var a := sin(PI * clampf(t / 1.3, 0.0, 1.0))
		Fx.glow(ci, _p(0.0, -4.0), 22.0, Color(RED, 0.4 * a))
		Fx.glow(ci, _p(dash, -4.0), 22.0, Color(RED, 0.4 * a))
	# 첫 베기: 주황 찌르기 선 + 붉은 테두리
	var sq := (t - T_CUT1) / 0.35
	if sq > 0.0 and sq < 1.0:
		var a := 1.0 - sq
		var reach := (dash + 40.0) * Fx.ease_out(minf(1.0, sq * 5.0))
		Fx.glow(ci, _mid(), 34.0, Color(ORANGE, 0.45 * a))
		Fx.streak(ci, _p(-14.0, 0.0), _p(reach, 0.0), 6.0 * a, Color(ORANGE, a))
		Fx.streak(ci, _p(-6.0, 0.0), _p(reach * 0.95, 0.0), 2.0 * a, Color(YELLOW, a))
		Fx.streak(ci, _p(4.0, -5.0), _p(reach * 0.7, -5.0), 1.4 * a, Color(RED, a))
		_crescent(ci, _mid() + Vector2(0, 2), 36.0 + 6.0 * sq, sq, facing, Color(RED, a), 2.4)
	# 둘째 베기: 붉은 테두리 + 반대로 그어지는 붉은 선
	var s2 := (t - T_CUT2) / 0.35
	if s2 > 0.0 and s2 < 1.0:
		var a := 1.0 - s2
		var reach := (dash + 20.0) * Fx.ease_out(minf(1.0, s2 * 5.0))
		Fx.glow(ci, _mid(), 30.0, Color(RED, 0.5 * a))
		Fx.streak(ci, _p(dash + 10.0, -2.0), _p(dash + 10.0 - reach, -2.0), 4.0 * a, Color(RED, a))
		Fx.streak(ci, _p(dash + 6.0, -2.0), _p(dash + 10.0 - reach * 0.9, -2.0), 1.4 * a, Color(YELLOW, a))
		_crescent(ci, _mid() + Vector2(0, 2), 32.0 + 6.0 * s2, s2, -facing, Color(RED, a), 2.2)
	# 불똥
	for sp: Array in _sparks:
		var tc := T_CUT1 if int(sp[0]) == 0 else T_CUT2
		var q := (t - tc) / 0.5
		if q <= 0.0 or q >= 1.0:
			continue
		var d := Vector2.RIGHT.rotated(float(sp[1]))
		var p := _mid() + d * float(sp[2]) * Fx.ease_out(q) + Vector2(0, 25.0 * q * q)
		Fx.streak(ci, p, p - d * float(sp[3]), 1.3, Color(ORANGE.lerp(YELLOW, q), 1.0 - q))
	# 체력 25% 미만: 벨 때마다 초록 회복 빛이 몸으로 모인다
	if low:
		for tc: float in [T_CUT1, T_CUT2]:
			var q := (t - tc - 0.1) / 0.5
			if q <= 0.0 or q >= 1.0:
				continue
			var me := _p(dash, -6.0)
			for k in 6:
				var from := _mid() + Vector2.RIGHT.rotated(TAU * k / 6.0) * 14.0
				var p := from.lerp(me, Fx.ease_out(q))
				Fx.glow(ci, p, 4.0, Color(HEAL, 0.9 * (1.0 - q)))
			Fx.glow(ci, me, 16.0 * q, Color(HEAL, 0.5 * sin(PI * q)))
