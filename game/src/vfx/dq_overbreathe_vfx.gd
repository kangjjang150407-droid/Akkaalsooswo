class_name DqOverbreatheVfx
extends FxNode
## 과호흡 (남부 시 협회 5과 부장 돈키호테) 연출. 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  몸을 낮추고 숨을 몰아쉰다: 발치에 검붉은 소용돌이 고리가 가로로 휘감긴다
##  0.22  대상을 꿰뚫고 지나간다: 검은 초승달 베기(붉은 테두리) + 앞으로 뻗는 주황 찌르기 선 + 주황 불티가 앞으로 날아간다
##  0.40  지나간 길에 바닥 붉은 자국이 남고, 검은 초승달이 천천히 흩어진다

const INK := Color(0.07, 0.05, 0.08)
const RED := Color(0.85, 0.12, 0.12)
const ORANGE := Color(1.0, 0.5, 0.12)
const BLOOD := Color(0.5, 0.05, 0.06)
const T_THRUST := 0.22
var facing := Vector2.RIGHT
var dash := 56.0
var _embers: Array = []  ## [y, 속도, 지연, 길이]


static func spawn(parent: Node, at: Vector2, dir: Vector2, dash_v: float) -> DqOverbreatheVfx:
	var v := DqOverbreatheVfx.new()
	v.life = 1.3
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.dash = dash_v
	v.z_index = 22
	v._build()
	parent.add_child(v)
	return v


func _build() -> void:
	for i in 16:
		_embers.append([randf_range(-16.0, 6.0), randf_range(60.0, 130.0), T_THRUST + randf() * 0.12, randf_range(3.0, 7.0)])


## 앞 방향 기준 좌표 (x: 앞, y: 아래)
func _p(x: float, y: float) -> Vector2:
	return facing * x + Vector2(-facing.y, facing.x) * y * (1.0 if facing.x >= 0.0 else -1.0) + Vector2(0, -10)


func _draw_base() -> void:
	# 검붉은 소용돌이 (가로로 납작한 고리, 발치)
	var sq := t / 0.32
	if sq < 1.0:
		var a := 1.0 - sq * sq
		for k in 3:
			Fx.ring(self, _p(-2.0, 6.0), 14.0 + k * 5.0 + 6.0 * sq, 2.4 - k * 0.5, Color(INK, 0.9 * a), 0.28, sq * 0.6 * (1.0 if k % 2 == 0 else -1.0))
		Fx.ring(self, _p(-2.0, 6.0), 18.0 + 6.0 * sq, 1.0, Color(RED, 0.7 * a), 0.28)
	# 바닥 붉은 자국 (지나간 길)
	if t > T_THRUST:
		var q := clampf((t - T_THRUST) / 0.25, 0.0, 1.0)
		var fade := 1.0 - clampf((t - 0.95) / 0.35, 0.0, 1.0)
		var a := _p(0.0, 16.0)
		var b := _p((dash + 28.0) * q, 16.0)
		draw_line(a, b, Color(BLOOD, 0.8 * fade), 2.0)
		draw_line(a + Vector2(0, 2), a.lerp(b, 0.7) + Vector2(0, 2), Color(BLOOD, 0.5 * fade), 1.0)
	# 검은 초승달 (꿰뚫으며 휘두른 자국)
	var cq := (t - T_THRUST) / 0.75
	if cq > 0.0 and cq < 1.0:
		var a := 1.0 - cq
		var c := _p(dash * 0.3, 0.0)
		var a0 := facing.angle() - PI * 0.42 * (1.0 if facing.x >= 0.0 else -1.0)
		var pts := Fx.arc_points(c, 22.0, a0, a0 + PI * 0.84 * Fx.ease_out(minf(1.0, cq * 5.0)) * (1.0 if facing.x >= 0.0 else -1.0), 18)
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		for k in pts.size():
			ws.append(12.0 * sin(PI * k / (pts.size() - 1.0)) + 1.0)
			cs.append(Color(INK, 0.95 * a))
		Fx.ribbon(self, pts, ws, cs)


func draw_glow(ci: CanvasItem) -> void:
	var q := (t - T_THRUST) / 0.35
	if q > 0.0 and q < 1.0:
		var a := 1.0 - q
		var reach := (dash + 40.0) * Fx.ease_out(minf(1.0, q * 4.0))
		# 주황 찌르기 선
		Fx.streak(ci, _p(-10.0, 0.0), _p(reach, 0.0), 5.0 * a, Color(ORANGE, a))
		Fx.streak(ci, _p(-4.0, 0.0), _p(reach * 0.9, 0.0), 1.6 * a, Color(1.0, 0.9, 0.7, a))
		Fx.streak(ci, _p(10.0, -5.0), _p(reach * 0.7, -4.0), 1.5 * a, Color(RED, a))
		Fx.glow(ci, _p(dash * 0.55, 0.0), 22.0, Color(ORANGE, 0.5 * a))
	# 검은 초승달의 붉은 테두리
	var cq := (t - T_THRUST) / 0.45
	if cq > 0.0 and cq < 1.0:
		var a := 1.0 - cq
		var c := _p(dash * 0.3, 0.0)
		var a0 := facing.angle() - PI * 0.42 * (1.0 if facing.x >= 0.0 else -1.0)
		var pts := Fx.arc_points(c, 24.0, a0, a0 + PI * 0.84 * Fx.ease_out(minf(1.0, cq * 3.0)) * (1.0 if facing.x >= 0.0 else -1.0), 18)
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		for k in pts.size():
			ws.append(2.5 * a + 0.3)
			cs.append(Color(RED, a))
		Fx.ribbon(ci, pts, ws, cs)
	# 앞으로 날아가는 주황 불티
	for e: Array in _embers:
		var eq := (t - float(e[2])) / 0.5
		if eq <= 0.0 or eq >= 1.0:
			continue
		var x := float(e[1]) * Fx.ease_out(eq)
		var p := _p(x, float(e[0]) + 6.0 * eq)
		Fx.streak(ci, p, p - facing * float(e[3]), 1.4, Color(ORANGE, 1.0 - eq))
