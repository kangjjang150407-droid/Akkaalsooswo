class_name RimeVfx
extends FxNode
## 얼음다리 연출 (게임 오리지널, 사용자 제공 영상은 참고만):
##  0.00  단테 쪽에서 대상 위로 높이 뛰어오르는 푸른 호 (눈발 흩날림)
##  0.20  대상 발밑이 얼어붙는다 (푸른 얼음 타원 + 금)
##  0.26  대상 둘레로 뾰족한 얼음 결정이 솟는다
##  0.40  흰빛·푸른빛 얼음 폭발 (방사형 얼음 가시) → 눈가루가 흩어지며 녹음

var target := Vector2.ZERO
var _crystals: Array = []  ## [밑동 위치, 높이, 폭, 기울기, 지연]
var _rays: Array = []      ## 폭발 가시 [각도, 길이]
var _snow: Array = []      ## [위치, 속도, 크기]
var _cracks: Array = []    ## 바닥 금 [각도, 길이]


static func spawn(parent: Node, from: Vector2, to: Vector2) -> RimeVfx:
	var v := RimeVfx.new()
	v.life = 1.4
	v.global_position = from
	v.target = to - from
	v.z_index = 21
	for i in 11:
		var a := TAU * i / 11.0 + randf_range(-0.2, 0.2)
		var d := randf_range(10, 24)
		v._crystals.append([v.target + Vector2(cos(a) * d, sin(a) * d * 0.45 + 4), randf_range(14, 28), randf_range(3.5, 6.0), cos(a) * 0.5, randf_range(0.0, 0.08)])
	for i in 24:
		v._rays.append([TAU * i / 24.0 + randf_range(-0.1, 0.1), randf_range(0.6, 1.0)])
	for i in 26:
		v._snow.append([v.target + Vector2(randf_range(-10, 10), randf_range(-14, 0)), Vector2.from_angle(randf() * TAU) * randf_range(20, 90) + Vector2(0, -20), randf_range(1.0, 2.0)])
	for i in 7:
		v._cracks.append([randf() * TAU, randf_range(16, 32)])
	parent.add_child(v)
	Sparks.burst(parent, to, Color(0.7, 0.92, 1.0), 22, 70.0, 220.0, 0.6, Vector2.ZERO, PI, 1.2, Vector2(0, 30), 2.5)
	Shockwave.spawn(parent, to, 50.0, 0.014, 0.45)
	return v


func _fade() -> float:
	return 1.0 - clampf((t - 0.95) / 0.45, 0.0, 1.0)


## 뛰어오르는 호 위의 점 (u: 0 → 1)
func _arc(u: float) -> Vector2:
	return target * u + Vector2(0, -sin(u * PI) * (40.0 + target.length() * 0.3))


func _draw_base() -> void:
	var f := _fade()
	# 얼어붙은 바닥
	var ik := t - 0.2
	if ik > 0.0:
		var g := Fx.ease_out(clampf(ik / 0.15, 0.0, 1.0), 2.0)
		var poly := PackedVector2Array()
		for i in 28:
			var a := TAU * i / 28.0
			poly.append(target + Vector2(cos(a) * 34.0 * g, sin(a) * 14.0 * g + 6))
		draw_colored_polygon(poly, Color(0.55, 0.85, 1.0, 0.45 * f))
		for ck: Array in _cracks:
			var a := float(ck[0])
			var e := target + Vector2(cos(a), sin(a) * 0.42) * float(ck[1]) * g + Vector2(0, 6)
			draw_line(target + Vector2(0, 6), e, Color(0.9, 0.98, 1.0, 0.8 * f), 1.0)
	# 얼음 결정 (솟아오름)
	var ck2 := t - 0.26
	if ck2 > 0.0:
		for c: Array in _crystals:
			var p := Fx.ease_out(clampf((ck2 - float(c[4])) / 0.1, 0.0, 1.0), 3.0)
			if p <= 0.0:
				continue
			var base: Vector2 = c[0]
			var h := float(c[1]) * p * (1.0 - clampf((t - 1.0) / 0.4, 0.0, 1.0) * 0.6)
			var w := float(c[2])
			var tip := base + Vector2(float(c[3]) * h, -h)
			draw_colored_polygon(PackedVector2Array([base + Vector2(-w, 0), tip, base + Vector2(w, 0)]), Color(0.35, 0.7, 0.95, 0.9 * f))
			draw_line(base + Vector2(-w * 0.2, 0), tip, Color(0.92, 0.99, 1.0, 0.9 * f), 1.0)


func draw_glow(ci: CanvasItem) -> void:
	var f := _fade()
	# 1) 뛰어오르는 푸른 호
	var jk := clampf(t / 0.22, 0.0, 1.0)
	var jf := 1.0 - clampf((t - 0.22) / 0.3, 0.0, 1.0)
	if jf > 0.0:
		var pts := PackedVector2Array()
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		for i in 20:
			var u := jk * float(i) / 19.0
			pts.append(_arc(u))
			ws.append((1.5 + 5.0 * float(i) / 19.0) * jf)
			cs.append(Color(0.5, 0.85, 1.0, 0.8 * float(i) / 19.0 * jf))
		Fx.ribbon(ci, pts, ws, cs)
		Fx.glow(ci, _arc(jk), 12.0 * jf, Color(0.75, 0.95, 1.0, 0.9 * jf))
	# 2) 결정 반짝임
	if t > 0.3:
		for c: Array in _crystals:
			var tw := 0.5 + 0.5 * sin(t * 16.0 + float(c[1]))
			Fx.glow(ci, (c[0] as Vector2) + Vector2(float(c[3]) * float(c[1]) * 0.7, -float(c[1]) * 0.7), 2.0, Color(0.9, 0.98, 1.0, tw * f))
	# 3) 얼음 폭발
	var bk := t - 0.4
	if bk > 0.0 and bk < 0.55:
		var g := Fx.ease_out(clampf(bk / 0.15, 0.0, 1.0), 2.0)
		var bf := 1.0 - clampf((bk - 0.1) / 0.45, 0.0, 1.0)
		var rr := 52.0 * g
		Fx.glow(ci, target, rr * 1.3, Color(0.6, 0.9, 1.0, 0.6 * bf))
		Fx.glow(ci, target, rr * 0.5, Color(1, 1, 1, 0.9 * bf))
		for ry: Array in _rays:
			var a := float(ry[0])
			Fx.streak(ci, target + Vector2.from_angle(a) * rr * 0.3, target + Vector2.from_angle(a) * rr * float(ry[1]), 2.0, Color(0.8, 0.96, 1.0, 0.85 * bf))
	# 4) 눈가루
	if t > 0.4:
		var et := t - 0.4
		for s: Array in _snow:
			var pos: Vector2 = s[0] + (s[1] as Vector2) * et + Vector2(sin(et * 6.0 + float(s[2]) * 4.0) * 3.0, 20.0 * et * et)
			Fx.glow(ci, pos, float(s[2]) * 1.4, Color(0.92, 0.98, 1.0, (1.0 - clampf(et / 0.95, 0.0, 1.0))))
