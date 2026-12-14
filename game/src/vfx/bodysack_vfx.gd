class_name BodysackVfx
extends FxNode
## 시체자루 연출 (고퀄리티, 게임 오리지널, 사용자 제공 영상은 참고만):
##  0.00  단테 쪽에서 대상 위로 크게 휘두르는 자루 궤적 (짙은 올리브색 띠 + 붉은 꽃잎 덩이가 흩날림)
##  0.16  적중: 노랗고 흰 화염 섬광 + 주황 방사 광선 + 불티
##  0.20  검붉은 뾰족한 폭발 꽃이 크게 피었다 오그라듦 + 검은 파편
##  0.25  발밑에 붉은 웅덩이가 번졌다 사라짐

const T_HIT := 0.16

var to_local_target := Vector2.ZERO  ## 대상 위치 (이 노드 기준)
var _flip := 1.0
var _petals: Array = []  ## [궤적 위 비율, 크기, 회전]
var _spikes: Array = []  ## [각도, 길이, 폭]
var _bits: Array = []    ## [방향, 속도, 크기]
var _fired := false


static func spawn(parent: Node, from: Vector2, target: Vector2) -> BodysackVfx:
	var v := BodysackVfx.new()
	v.life = 1.15
	v.global_position = target
	v.z_index = 7
	v.to_local_target = Vector2.ZERO
	v._flip = 1.0 if target.x >= from.x else -1.0
	for i in 9:
		v._petals.append([randf_range(0.05, 0.85), randf_range(2.5, 5.0), randf() * TAU])
	for i in 22:
		v._spikes.append([TAU * i / 22.0 + randf_range(-0.12, 0.12), randf_range(24, 44), randf_range(0.12, 0.22)])
	for i in 10:
		v._bits.append([Vector2.from_angle(randf() * TAU), randf_range(40, 80), randf_range(2.0, 4.0)])
	parent.add_child(v)
	return v


func _update(_delta: float) -> void:
	if not _fired and t >= T_HIT:
		_fired = true
		var fx := get_parent()
		Sparks.burst(fx, global_position, Color(1.0, 0.6, 0.15), 22, 80.0, 240.0, 0.55, Vector2.ZERO, PI, 1.4, Vector2(0, 90), 3.0)
		Sparks.burst(fx, global_position, Color(0.85, 0.1, 0.08), 14, 50.0, 150.0, 0.7, Vector2.UP, 1.4, 1.6, Vector2(0, 140), 2.5)
		Shockwave.spawn(fx, global_position, 60.0, 0.016, 0.45)


## 휘두르는 궤적: 대상 뒤쪽 위에서 앞쪽 아래로 크게 도는 호
func _swing_point(u: float) -> Vector2:
	var a := lerpf(-PI * 0.95, -PI * 0.05, u)
	return Vector2(cos(a) * 34.0 * _flip, sin(a) * 26.0) + Vector2(-10.0 * _flip, 6.0)


func _draw_base() -> void:
	# 발밑 붉은 웅덩이 (불규칙한 테두리)
	var pp := clampf((t - 0.22) / 0.25, 0.0, 1.0)
	var pf := 1.0 - clampf((t - 0.75) / 0.4, 0.0, 1.0)
	if pp > 0.0 and pf > 0.0:
		var pts := PackedVector2Array()
		for i in 20:
			var a := TAU * i / 20.0
			var rr := (26.0 + 7.0 * sin(a * 5.0 + 1.3) + 4.0 * sin(a * 3.0)) * Fx.ease_out(pp)
			pts.append(Vector2(cos(a) * rr, 10.0 + sin(a) * rr * 0.32))
		draw_colored_polygon(pts, Color(0.5, 0.03, 0.04, 0.75 * pf))
	# 휘두른 자루 궤적 (짙은 올리브색 띠)
	var sp := Fx.ease_out(t / T_HIT, 2.0)
	var sf := 1.0 - clampf((t - 0.3) / 0.45, 0.0, 1.0)
	if sf > 0.0:
		var pts := PackedVector2Array()
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		for i in 17:
			var u := float(i) / 16.0 * sp
			pts.append(_swing_point(u))
			ws.append(sin(float(i) / 16.0 * PI) * 7.0 + 1.0)
			cs.append(Color(0.24, 0.26, 0.14, 0.9 * sf * (0.3 + 0.7 * float(i) / 16.0)))
		Fx.ribbon(self, pts, ws, cs)
		# 검은 파편
		var h := t - T_HIT
		if h > 0.0:
			for b: Array in _bits:
				var p := clampf(h / 0.6, 0.0, 1.0)
				var pos := (b[0] as Vector2) * float(b[1]) * Fx.ease_out(p) + Vector2(0, 30.0 * p * p - 6.0)
				Fx.shard(self, pos, b[0], float(b[2]) * (1.0 - p * 0.6), Color(0.06, 0.03, 0.03, 1.0 - p))


func draw_glow(ci: CanvasItem) -> void:
	var sp := Fx.ease_out(t / T_HIT, 2.0)
	var sf := 1.0 - clampf((t - 0.3) / 0.45, 0.0, 1.0)
	# 궤적 위 붉은 꽃잎 덩이
	if sf > 0.0:
		for pt: Array in _petals:
			var u := float(pt[0])
			if u > sp:
				continue
			var pos := _swing_point(u) + Vector2(0, -4.0 * t)
			Fx.glow(ci, pos, float(pt[1]) * 2.2, Color(0.85, 0.06, 0.06, 0.7 * sf))
			Fx.star(ci, pos, float(pt[1]) * 1.6, Color(1.0, 0.25, 0.2, 0.6 * sf))
		Fx.glow(ci, _swing_point(sp), 10.0, Color(1.0, 0.4, 0.2, 0.6 * sf))
	var h := t - T_HIT
	if h <= 0.0:
		return
	# 검붉은 뾰족한 폭발 꽃
	var fp := clampf(h / 0.5, 0.0, 1.0)
	var grow := Fx.ease_out(clampf(h / 0.18, 0.0, 1.0), 3.0)
	var fa := 1.0 - clampf((h - 0.3) / 0.55, 0.0, 1.0)
	if fa > 0.0:
		for s: Array in _spikes:
			var a := float(s[0])
			var ln := float(s[1]) * grow * (1.0 - fp * 0.15)
			var w := float(s[2])
			var tip := Vector2.from_angle(a) * ln
			var l := Vector2.from_angle(a - w) * ln * 0.35
			var r := Vector2.from_angle(a + w) * ln * 0.35
			var dark := Color(0.55, 0.04, 0.04, 0.85 * fa)
			Fx.tri(ci, l, tip, r, dark, Color(0.9, 0.12, 0.08, 0.0), dark)
		Fx.glow(ci, Vector2.ZERO, 46.0 * grow, Color(0.75, 0.05, 0.05, 0.6 * fa))
	# 노랗고 흰 화염 섬광 + 주황 방사 광선
	var ff := 1.0 - clampf(h / 0.35, 0.0, 1.0)
	if ff > 0.0:
		Fx.glow(ci, Vector2.ZERO, 34.0 * (1.2 - ff * 0.4), Color(1.0, 0.6, 0.12, 0.9 * ff))
		Fx.glow(ci, Vector2.ZERO, 14.0, Color(1.0, 0.95, 0.7, ff))
		for i in 12:
			var a := TAU * i / 12.0 + 0.3
			var r0 := 6.0
			var r1 := 18.0 + 22.0 * Fx.ease_out(1.0 - ff)
			Fx.streak(ci, Vector2.from_angle(a) * r0, Vector2.from_angle(a) * r1, 3.0, Color(1.0, 0.75, 0.25, ff))
		Fx.star(ci, Vector2.ZERO, 30.0 * ff + 6.0, Color(1.0, 0.9, 0.6, 0.8 * ff))
