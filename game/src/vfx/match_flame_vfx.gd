class_name MatchFlameVfx
extends FxNode
## 4번째 성냥불 연출 (게임 오리지널, 사용자 제공 영상은 참고만):
##  0.00  단테 둘레로 검은 잿빛 연기 자락이 일고, 불티가 떠오른다
##  0.12  바라보는 쪽에서 시작해 둘레를 크게 휩쓰는 불길 띠 (주황 → 노랑 심) + 불꽃 덩이 꼬리
##  0.18  반경 전체가 주황빛으로 물들고, 가로로 긴 불빛 줄이 스친다
##  0.45  바닥이 타오른다: 불씨 타원 + 일렁이는 불꽃 혀 + 떠오르는 불티, 서서히 꺼짐

const SWEEP_T0 := 0.12
const SWEEP_T := 0.32
var radius := 130.0
var dir := Vector2.RIGHT
var _smoke: Array = []   ## [위치, 크기, 위상]
var _embers: Array = []  ## [위치, 속도, 지연, 크기]
var _tongues: Array = [] ## 바닥 불꽃 혀 [위치, 높이, 위상]
var _lines: Array = []   ## 가로 불빛 줄 [y, 길이, 지연]


static func spawn(parent: Node, at: Vector2, r: float, facing: Vector2) -> MatchFlameVfx:
	var v := MatchFlameVfx.new()
	v.life = 1.8
	v.radius = r
	v.dir = facing.normalized() if facing.length() > 0.01 else Vector2.RIGHT
	v.global_position = at
	v.z_index = 6
	for i in 14:
		var a := randf() * TAU
		v._smoke.append([Vector2(cos(a), sin(a) * 0.5) * randf_range(8, 26) + Vector2(0, randf_range(-14, 4)), randf_range(7, 13), randf() * TAU])
	for i in 40:
		v._embers.append([Vector2(randf_range(-r, r), randf_range(-r * 0.4, r * 0.4)), Vector2(randf_range(-15, 15), randf_range(-60, -20)), randf_range(0.0, 1.0), randf_range(1.0, 2.2)])
	for i in 22:
		var a := randf() * TAU
		var d := sqrt(randf()) * r * 0.9
		v._tongues.append([Vector2(cos(a) * d, sin(a) * d * 0.42 + 4), randf_range(6, 14), randf() * TAU])
	for i in 7:
		v._lines.append([randf_range(-r * 0.35, r * 0.3), randf_range(r * 0.8, r * 1.8), randf_range(0.15, 0.35)])
	parent.add_child(v)
	Sparks.burst(parent, at, Color(1.0, 0.55, 0.15), 26, 60.0, 220.0, 0.7, Vector2.ZERO, PI, 1.3, Vector2(0, -30), 2.5)
	Shockwave.spawn(parent, at, r, 0.016, 0.55)
	return v


func _fade() -> float:
	return 1.0 - clampf((t - 1.25) / 0.55, 0.0, 1.0)


## 기울어진 타원 위의 점 (바라보는 쪽에서 시작)
func _ring_pt(a: float, r: float) -> Vector2:
	var b := dir.angle()
	return Vector2(cos(a + b) * r, sin(a + b) * r * 0.42) + Vector2(0, -6)


func _draw_base() -> void:
	var f := _fade()
	# 검은 잿빛 연기 자락 (단테 둘레, 위로 흩어짐)
	var sf := 1.0 - clampf((t - 0.35) / 0.5, 0.0, 1.0)
	if sf > 0.0:
		for s: Array in _smoke:
			var grow := 1.0 + t * 1.2
			var pos: Vector2 = s[0] * grow + Vector2(sin(t * 3.0 + float(s[2])) * 3.0, -t * 26.0)
			draw_circle(pos, float(s[1]) * grow, Color(0.06, 0.05, 0.05, 0.55 * sf))
			draw_circle(pos + Vector2(2, -2), float(s[1]) * grow * 0.6, Color(0.16, 0.14, 0.14, 0.5 * sf))
	# 그을린 바닥
	if t > SWEEP_T0:
		var ga := clampf((t - SWEEP_T0) / 0.25, 0.0, 1.0) * f
		var poly := PackedVector2Array()
		for i in 32:
			var a := TAU * i / 32.0
			poly.append(Vector2(cos(a) * radius * 0.95, sin(a) * radius * 0.4 + 4))
		draw_colored_polygon(poly, Color(0.12, 0.04, 0.02, 0.3 * ga))


func draw_glow(ci: CanvasItem) -> void:
	var f := _fade()
	# 반경 전체를 물들이는 주황빛
	var tint := clampf((t - 0.1) / 0.15, 0.0, 1.0) * (1.0 - clampf((t - 0.5) / 1.0, 0.0, 1.0))
	if tint > 0.0:
		Fx.glow(ci, Vector2(0, -4), radius * 1.5, Color(1.0, 0.35, 0.08, 0.35 * tint))
	# 불길 띠 휩쓸기
	var k := (t - SWEEP_T0) / SWEEP_T
	if k > 0.0:
		var sp := Fx.ease_out(clampf(k, 0.0, 1.0), 2.0)
		var ff := 1.0 - clampf((t - SWEEP_T0 - SWEEP_T) / 0.4, 0.0, 1.0)
		if ff > 0.0:
			var r := radius * 0.8
			var a0 := -PI * 0.15
			var a1 := a0 + TAU * 1.05 * sp
			var pts := PackedVector2Array()
			var ws := PackedFloat32Array()
			var cs := PackedColorArray()
			var ws2 := PackedFloat32Array()
			var cs2 := PackedColorArray()
			for i in 49:
				var u := float(i) / 48.0
				var a := lerpf(a0, a1, u)
				var wob := sin(u * 23.0 - t * 30.0) * 3.0 * u
				pts.append(_ring_pt(a, r + wob))
				var w := (4.0 + 16.0 * u) * ff
				ws.append(w)
				cs.append(Color(1.0, 0.38, 0.06, 0.85 * u * ff))
				ws2.append(w * 0.35)
				cs2.append(Color(1.0, 0.88, 0.45, u * ff))
			Fx.ribbon(ci, pts, ws, cs)
			Fx.ribbon(ci, pts, ws2, cs2)
			var head := _ring_pt(a1, r)
			Fx.glow(ci, head, 26.0 * ff, Color(1.0, 0.55, 0.15, 0.9 * ff))
			Fx.glow(ci, head, 10.0 * ff, Color(1.0, 0.95, 0.7, ff))
			# 불꽃 덩이 꼬리 (띠 위아래로 일렁임)
			for j in 14:
				var u := float(j) / 13.0
				var a := lerpf(a0, a1, 0.35 + 0.65 * u)
				var p := _ring_pt(a, r + sin(j * 2.7 + t * 18.0) * 9.0) + Vector2(0, -6.0 - 8.0 * absf(sin(j * 1.9 + t * 11.0)))
				Fx.glow(ci, p, 7.0 + 5.0 * u, Color(1.0, 0.5 + 0.3 * u, 0.12, 0.75 * u * ff))
	# 가로로 긴 불빛 줄
	for ln: Array in _lines:
		var lt := t - float(ln[2])
		if lt <= 0.0 or lt > 0.35:
			continue
		var q := lt / 0.35
		var ll := float(ln[1])
		var x := lerpf(-radius * 1.2, radius * 1.2, q) * signf(dir.x if absf(dir.x) > 0.1 else 1.0)
		var y := float(ln[0]) * 0.42
		Fx.streak(ci, Vector2(x - ll * 0.5, y), Vector2(x + ll * 0.5, y), 1.6, Color(1.0, 0.6, 0.2, 0.8 * (1.0 - q)))
	# 타오르는 바닥: 불씨 타원 + 불꽃 혀
	var bk := t - 0.4
	if bk > 0.0:
		var ba := clampf(bk / 0.2, 0.0, 1.0) * f
		Fx.ring(ci, Vector2(0, 4), radius * 0.92, 3.0, Color(1.0, 0.4, 0.1, 0.6 * ba), 0.42)
		Fx.glow(ci, Vector2(0, 4), radius * 0.8, Color(0.9, 0.25, 0.05, 0.22 * ba))
		for tg: Array in _tongues:
			var h := float(tg[1]) * (0.7 + 0.3 * sin(t * 13.0 + float(tg[2]))) * ba
			var p: Vector2 = tg[0]
			var sway := sin(t * 9.0 + float(tg[2])) * 2.0
			Fx.tri(ci, p + Vector2(-3, 0), p + Vector2(3, 0), p + Vector2(sway, -h),
				Color(1.0, 0.35, 0.05, 0.8 * ba), Color(1.0, 0.35, 0.05, 0.8 * ba), Color(1.0, 0.85, 0.4, 0.0))
			Fx.glow(ci, p + Vector2(0, -h * 0.3), 4.0, Color(1.0, 0.6, 0.2, 0.5 * ba))
	# 떠오르는 불티
	for e: Array in _embers:
		var et := t - float(e[2]) * 0.8
		if et <= 0.0:
			continue
		var q := clampf(et / 0.9, 0.0, 1.0)
		if q >= 1.0:
			continue
		var pos: Vector2 = e[0] * Vector2(1, 0.42) + (e[1] as Vector2) * et + Vector2(sin(et * 8.0 + float(e[3]) * 5.0) * 3.0, 0)
		Fx.glow(ci, pos, float(e[3]) * 1.6, Color(1.0, 0.6 + 0.3 * (1.0 - q), 0.2, (1.0 - q) * f))
