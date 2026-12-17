class_name MeursaultRunupVfx
extends FxNode
## 마무리 가속 (장미스패너 공방 해결사 뫼르소) 연출. 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  망치를 끌며 달려간다: 뒤로 흙먼지 구름이 피어오른다
##  0.15  첫 타격: 굵은 분홍 초승달 + 세로로 선 흰·분홍 빛기둥 + 주황 별 불티
##  0.35  대상 자리에서 검보라 가시 폭발
##  0.55  둘째 타격: 분홍 초승달 + 큰 주황·노랑 별 폭발 (가시 빛살) + 돌 조각
##  0.80  검보라 가시 폭발
##  1.00  마무리: 분홍 초승달 + 흰 빛기둥 + 분홍 가시 고리, 흙먼지와 돌이 튄다. 바닥엔 붉은 자국이 길게 남는다

const PINK := Color(1.0, 0.45, 0.8)
const PINK_DK := Color(0.85, 0.3, 0.65)
const WHITE := Color(1.0, 0.92, 1.0)
const ORANGE := Color(1.0, 0.55, 0.12)
const YELLOW := Color(1.0, 0.9, 0.35)
const PURPLE := Color(0.22, 0.1, 0.24)
const DUST := Color(0.55, 0.47, 0.34)
const BLOOD := Color(0.55, 0.05, 0.07)
const T_HITS := [0.15, 0.55, 1.0]
const T_SPIKE := [0.35, 0.8, 1.05]
const HIT_D := 44.0
var facing := Vector2.RIGHT
var _dust: Array = []    ## [x, y, 크기, 지연]
var _rocks: Array = []   ## [방향, 속도, 크기, 지연]
var _rays: Array = []    ## [각도, 길이]
var _spikes: Array = []  ## [각도, 길이]
var _embers: Array = []  ## [방향, 속도, 지연]


static func spawn(parent: Node, at: Vector2, dir: Vector2) -> MeursaultRunupVfx:
	var v := MeursaultRunupVfx.new()
	v.life = 1.7
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.z_index = 22
	v._build()
	parent.add_child(v)
	return v


func _build() -> void:
	for i in 10:
		_dust.append([randf_range(-40.0, 0.0), randf_range(-2.0, 3.0), randf_range(5.0, 9.0), randf_range(0.0, 0.2) if i < 5 else 1.0 + randf() * 0.1])
	for i in 12:
		_rocks.append([-PI * 0.5 + randf_range(-1.3, 1.3), randf_range(40.0, 90.0), randf_range(1.2, 2.4), float(T_HITS[1 + i % 2])])
	for i in 16:
		_rays.append([TAU * i / 16.0 + randf_range(-0.12, 0.12), randf_range(14.0, 26.0) * (1.5 if i % 3 == 0 else 1.0)])
	for i in 22:
		_spikes.append([TAU * i / 22.0 + randf_range(-0.08, 0.08), randf_range(8.0, 16.0)])
	for i in 24:
		_embers.append([randf() * TAU, randf_range(26.0, 60.0), float(T_HITS[i % 3])])


func _f() -> float:
	return 1.0 if facing.x >= 0.0 else -1.0


func _hp() -> Vector2:
	return facing * HIT_D + Vector2(0, -12)


## 굵은 초승달 (바깥 호와 안쪽 호 사이를 채움)
func _crescent(ci: CanvasItem, c: Vector2, r: float, thick: float, a0: float, a1: float, col: Color) -> void:
	var pts := PackedVector2Array()
	var n := 18
	for i in n + 1:
		var a := lerpf(a0, a1, i / float(n))
		pts.append(c + Vector2.from_angle(a) * r)
	for i in n + 1:
		var a := lerpf(a1, a0, i / float(n))
		var mid := sin(PI * (1.0 - i / float(n)))
		pts.append(c + Vector2.from_angle(a) * (r - thick * mid) + Vector2(thick * 0.4 * mid * _f(), 0))
	ci.draw_colored_polygon(pts, col)


func _spike_burst(ci: CanvasItem, c: Vector2, q: float, col: Color, scale_v: float) -> void:
	var pts := PackedVector2Array()
	for i in _spikes.size():
		var s: Array = _spikes[i]
		var a := float(s[0])
		var r := (6.0 + float(s[1]) * Fx.ease_out(q)) * scale_v
		pts.append(c + Vector2.from_angle(a) * r)
		pts.append(c + Vector2.from_angle(a + PI / _spikes.size()) * r * 0.45)
	ci.draw_colored_polygon(pts, col)


func _draw_base() -> void:
	var hp := _hp()
	# 바닥 붉은 자국 (가로로 길게)
	if t > T_HITS[0]:
		var q := clampf((t - float(T_HITS[0])) / 0.6, 0.0, 1.0)
		var fade := 1.0 - clampf((t - 1.35) / 0.35, 0.0, 1.0)
		var x0 := hp.x - 6.0 * _f()
		draw_rect(Rect2(minf(x0, x0 + 60.0 * q * _f()), 3.0, 60.0 * q, 2.0), Color(BLOOD, 0.8 * fade))
		draw_rect(Rect2(minf(x0, x0 + 40.0 * q * _f()), 5.0, 40.0 * q, 1.0), Color(BLOOD, 0.6 * fade))
	# 흙먼지 구름
	for d: Array in _dust:
		var dq := (t - float(d[3])) / 0.6
		if dq <= 0.0 or dq >= 1.0:
			continue
		var p := Vector2(float(d[0]) * _f(), float(d[1]) - 6.0 * dq)
		if float(d[3]) >= 1.0:
			p = hp + Vector2(float(d[0]) * 0.5 * _f(), 12.0 + float(d[1]) - 5.0 * dq)
		draw_circle(p, float(d[2]) * (0.6 + 0.7 * dq), Color(DUST, 0.75 * (1.0 - dq)))
	# 검보라 가시 폭발
	for i in 3:
		var sq := (t - float(T_SPIKE[i])) / 0.25
		if sq > 0.0 and sq < 1.0:
			_spike_burst(self, hp, sq, Color(PURPLE, 0.9 * (1.0 - sq * sq)), 1.0 + 0.2 * i)
	# 분홍 초승달 (휘두름마다)
	for i in 3:
		var cq := (t - float(T_HITS[i]) + 0.04) / 0.22
		if cq <= 0.0 or cq >= 1.0:
			continue
		var a := 1.0 - cq
		var c := hp + Vector2(-16.0 * _f(), 0)
		var a0 := -PI * 0.5 - 0.9 * _f()
		var arc := Fx.arc_points(c, 22.0 + 4.0 * i, a0, a0 + 2.1 * _f() * Fx.ease_out(minf(1.0, cq * 2.0)), 20)
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		for k in arc.size():
			ws.append(13.0 * sin(PI * k / (arc.size() - 1.0)) + 1.0)
			cs.append(Color(PINK_DK, a))
		Fx.ribbon(self, arc, ws, cs)
	# 돌 조각
	for r: Array in _rocks:
		var rq := (t - float(r[3])) / 0.6
		if rq <= 0.0 or rq >= 1.0:
			continue
		var p := hp + Vector2.from_angle(float(r[0])) * float(r[1]) * rq + Vector2(0, 70.0 * rq * rq)
		var s := float(r[2])
		draw_colored_polygon(PackedVector2Array([p + Vector2(-s, 0), p + Vector2(0, -s), p + Vector2(s, 0.3), p + Vector2(0.2, s)]), Color(0.35, 0.3, 0.27, 1.0 - rq))


func draw_glow(ci: CanvasItem) -> void:
	var hp := _hp()
	for i in 3:
		var q := (t - float(T_HITS[i])) / 0.3
		if q <= 0.0 or q >= 1.0:
			continue
		var a := 1.0 - q
		# 초승달 밝은 테두리
		var c := hp + Vector2(-16.0 * _f(), 0)
		var a0 := -PI * 0.5 - 0.9 * _f()
		var arc := Fx.arc_points(c, 20.0 + 4.0 * i, a0, a0 + 1.9 * _f(), 16)
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		for k in arc.size():
			ws.append(3.0 * a * sin(PI * k / (arc.size() - 1.0)) + 0.5)
			cs.append(Color(PINK, a))
		Fx.ribbon(ci, arc, ws, cs)
		if i != 1:  # 세로 빛기둥 (첫·마지막 타격)
			var h := 38.0 * Fx.ease_out(minf(1.0, q * 3.0))
			Fx.streak(ci, hp + Vector2(0, h), hp - Vector2(0, h), 9.0 * a, Color(PINK, a))
			Fx.streak(ci, hp + Vector2(0, h), hp - Vector2(0, h), 3.0 * a, Color(WHITE, a))
			Fx.glow(ci, hp, 22.0, Color(PINK, 0.6 * a))
		else:  # 큰 주황 별 폭발
			for r: Array in _rays:
				var dv := Vector2.from_angle(float(r[0]))
				var ln := float(r[1]) * 1.5 * (0.5 + Fx.ease_out(q))
				Fx.streak(ci, hp + dv * 3.0, hp + dv * ln, 5.0 * a, Color(ORANGE.lerp(YELLOW, absf(sin(float(r[0]) * 2.0))), a))
			Fx.glow(ci, hp, 46.0, Color(ORANGE, 0.95 * a))
			Fx.glow(ci, hp, 20.0, Color(YELLOW, a))
			Fx.star(ci, hp, 32.0 * (0.6 + 0.6 * q), Color(YELLOW, a))
		if i == 2:  # 마무리: 분홍 가시 고리
			_spike_burst(ci, hp, q, Color(PINK, 0.55 * a), 1.5)
	for e: Array in _embers:
		var eq := (t - float(e[2])) / 0.4
		if eq <= 0.0 or eq >= 1.0:
			continue
		var dv := Vector2.from_angle(float(e[0]))
		var p := hp + dv * float(e[1]) * Fx.ease_out(eq) + Vector2(0, 12.0 * eq * eq)
		Fx.streak(ci, p, p - dv * 4.0, 1.4, Color(ORANGE, 1.0 - eq))
