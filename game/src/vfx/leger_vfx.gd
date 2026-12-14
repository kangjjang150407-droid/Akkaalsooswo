class_name LegerVfx
extends FxNode
## 눈속임 연출 (게임 오리지널, 사용자 제공 영상은 참고만):
##  0.00  단테 앞에 빛나는 노란 열매 덩이가 맺힌다
##  0.10  대상 쪽으로 크게 휘두르는 금빛 호 (노랑 → 흰 심)
##  0.22  노란 섬광
##  0.25  대상 자리에 금빛 조각이 흩뿌려지며 바닥을 따라 번진다 → 진동 고리가 퍼짐

var target := Vector2.ZERO
var _flakes: Array = []  ## [위치, 속도, 크기, 회전]


static func spawn(parent: Node, from: Vector2, to: Vector2) -> LegerVfx:
	var v := LegerVfx.new()
	v.life = 1.25
	v.global_position = from
	v.target = to - from
	v.z_index = 21
	var dirx := signf(v.target.x) if absf(v.target.x) > 1.0 else 1.0
	for i in 34:
		v._flakes.append([v.target + Vector2(randf_range(-8, 8), randf_range(-10, 4)), Vector2(dirx * randf_range(20, 110), randf_range(-70, 10)), randf_range(2.0, 4.5), randf() * TAU])
	parent.add_child(v)
	Sparks.burst(parent, to, Color(1.0, 0.85, 0.25), 20, 70.0, 220.0, 0.55, Vector2.ZERO, PI, 1.2, Vector2(0, 40), 2.5)
	return v


func _fade() -> float:
	return 1.0 - clampf((t - 0.8) / 0.45, 0.0, 1.0)


func _draw_base() -> void:
	var f := _fade()
	# 금빛 조각 (각진 덩이, 바닥으로 떨어져 번짐)
	var fk := t - 0.25
	if fk > 0.0:
		for fl: Array in _flakes:
			var pos: Vector2 = fl[0] + (fl[1] as Vector2) * fk + Vector2(0, 90.0 * fk * fk)
			pos.y = minf(pos.y, target.y + 10.0)
			var s := float(fl[2])
			var rot := float(fl[3]) + fk * 5.0
			var pts := PackedVector2Array()
			for k in 5:
				pts.append(pos + Vector2.from_angle(rot + TAU * k / 5.0) * s * (0.7 + 0.3 * (k % 2)))
			draw_colored_polygon(pts, Color(0.95, 0.7, 0.12, 0.9 * f))
			draw_circle(pos, s * 0.35, Color(1.0, 0.95, 0.55, 0.9 * f))


func draw_glow(ci: CanvasItem) -> void:
	var f := _fade()
	# 1) 빛나는 노란 열매
	var of := 1.0 - clampf((t - 0.15) / 0.12, 0.0, 1.0)
	if of > 0.0:
		var g := Fx.ease_out(clampf(t / 0.1, 0.0, 1.0), 2.0)
		var p := target.normalized() * 10.0 if target.length() > 1.0 else Vector2(10, 0)
		Fx.glow(ci, p, 16.0 * g, Color(1.0, 0.9, 0.2, 0.8 * of))
		Fx.glow(ci, p, 6.0 * g, Color(1.0, 1.0, 0.8, of))
	# 2) 금빛 휘두름 호
	var sk := (t - 0.1) / 0.12
	var sf := 1.0 - clampf((t - 0.22) / 0.25, 0.0, 1.0)
	if sk > 0.0 and sf > 0.0:
		var sp := Fx.ease_out(clampf(sk, 0.0, 1.0), 2.0)
		var mid := target * 0.5
		var ang := target.angle()
		var r := maxf(18.0, target.length() * 0.6)
		var pts := PackedVector2Array()
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		var ws2 := PackedFloat32Array()
		var cs2 := PackedColorArray()
		for i in 24:
			var u := float(i) / 23.0
			var a := ang - PI * 0.8 + PI * 1.1 * sp * u
			pts.append(mid + Vector2(cos(a) * r, sin(a) * r * 0.6))
			ws.append((2.0 + 9.0 * u) * sf)
			cs.append(Color(1.0, 0.8, 0.15, 0.85 * u * sf))
			ws2.append((1.0 + 3.0 * u) * sf)
			cs2.append(Color(1.0, 1.0, 0.8, u * sf))
		Fx.ribbon(ci, pts, ws, cs)
		Fx.ribbon(ci, pts, ws2, cs2)
	# 3) 노란 섬광
	if t > 0.2 and t < 0.36:
		var q := (t - 0.2) / 0.16
		Fx.glow(ci, target, 50.0, Color(1.0, 0.85, 0.2, 0.6 * (1.0 - q)))
		Fx.glow(ci, target, 16.0, Color(1, 1, 0.85, 1.0 - q))
	# 4) 진동 고리 (두 겹)
	for j in 2:
		var rk := (t - 0.28 - j * 0.12) / 0.4
		if rk > 0.0 and rk < 1.0:
			Fx.ring(ci, target + Vector2(0, 6), 10.0 + 34.0 * rk, 1.6, Color(1.0, 0.85, 0.3, 0.8 * (1.0 - rk)), 0.45)
	# 5) 조각 빛
	if t > 0.25:
		var fk := t - 0.25
		for fl: Array in _flakes:
			var pos: Vector2 = fl[0] + (fl[1] as Vector2) * fk + Vector2(0, 90.0 * fk * fk)
			pos.y = minf(pos.y, target.y + 10.0)
			Fx.glow(ci, pos, float(fl[2]) * 1.4, Color(1.0, 0.75, 0.2, 0.4 * f))
