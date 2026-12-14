class_name HeohwanVfx
extends FxNode
## 허환경 연출 (고퀄리티, 게임 오리지널): 검은 큰 칼날이 단테 둘레를 한 바퀴 크게 벤다.
## 칼날 궤적은 어두운 띠(보통 혼합) 위에 은빛 날 + 붉은 잔광(가산), 칼끝 섬광.
## 금화가 반짝이며 튀어 올랐다 떨어진다. 화면 굴절 충격파. 참고 일러스트(금화 더미 방, 검은 칼날)의 분위기.

const SWEEP_T := 0.3
var radius := 95.0
var _coins: Array = []  ## [시작 위치, 속도, 위상]


static func spawn(parent: Node, at: Vector2, r: float) -> HeohwanVfx:
	var v := HeohwanVfx.new()
	v.life = 1.1
	v.global_position = at
	v.radius = r
	v.z_index = 7
	for i in 28:
		var ang := randf() * TAU
		v._coins.append([Vector2.from_angle(ang) * randf_range(10, r * 0.9), Vector2(randf_range(-25, 25), randf_range(-90, -35)), randf() * TAU])
	parent.add_child(v)
	Shockwave.spawn(parent, at, r * 1.1, 0.018, 0.5)
	Sparks.burst(parent, at, Color(1.0, 0.82, 0.35), 22, 80.0, 240.0, 0.6, Vector2.ZERO, PI, 1.3, Vector2(0, 160), 2.5)
	return v


func _fade() -> float:
	return 1.0 - clampf((t - 0.55) / 0.55, 0.0, 1.0)


## 칼날이 지나간 띠: 각 점이 지나간 뒤 0.4초 동안 사라진다.
func _sweep(r: float, width: float, col: Color, ci: CanvasItem) -> void:
	var sw := clampf(t / SWEEP_T, 0.0, 1.0)
	if sw <= 0.01:
		return
	var n := 48
	var pts := PackedVector2Array()
	var ws := PackedFloat32Array()
	var cs := PackedColorArray()
	for i in n + 1:
		var u := float(i) / n
		var passed := t - SWEEP_T * sw * u
		var a := clampf(1.0 - passed / 0.4, 0.0, 1.0)
		pts.append(Vector2.from_angle(-PI * 0.5 + TAU * sw * u) * r)
		ws.append(width * (0.4 + 0.6 * a))
		cs.append(Color(col, col.a * a))
	Fx.ribbon(ci, pts, ws, cs)


func _coin_pos(c: Array) -> Vector2:
	return (c[0] as Vector2) + (c[1] as Vector2) * t + Vector2(0, 170.0) * t * t


func _draw_base() -> void:
	_sweep(radius * 0.8, 26.0, Color(0.04, 0.02, 0.04, 0.85), self)
	var a := _fade()
	for c: Array in _coins:
		var pos := _coin_pos(c)
		var flip := absf(sin(t * 12.0 + float(c[2])))
		draw_set_transform(pos, 0.0, Vector2(maxf(0.15, flip), 1.0))
		draw_circle(Vector2.ZERO, 2.4, Color(0.75, 0.52, 0.12, a), true, -1.0, true)
		draw_circle(Vector2(-0.4, -0.4), 1.5, Color(1.0, 0.86, 0.4, a), true, -1.0, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func draw_glow(ci: CanvasItem) -> void:
	var a := _fade()
	_sweep(radius * 0.8, 14.0, Color(0.85, 0.08, 0.12, 0.5), ci)       # 붉은 잔광
	_sweep(radius * 0.8 + 12.0, 4.0, Color(0.9, 0.92, 1.0, 1.0), ci)   # 은빛 날
	if t < SWEEP_T:
		var tip := Vector2.from_angle(-PI * 0.5 + TAU * t / SWEEP_T)
		Fx.streak(ci, tip * (radius * 0.8 - 22.0), tip * (radius * 0.8 + 18.0), 6.0, Color(1, 1, 1, 1))
		Fx.glow(ci, tip * (radius * 0.8 + 10.0), 18.0, Color(0.95, 0.9, 1.0, 0.9))
	Fx.ring(ci, Vector2.ZERO, radius, 2.0, Color(1.0, 0.8, 0.35, 0.35 * a))
	for c: Array in _coins:  # 금화 반짝임
		var tw := 0.4 + 0.6 * absf(sin(t * 12.0 + float(c[2])))
		Fx.glow(ci, _coin_pos(c), 6.0, Color(1.0, 0.8, 0.3, 0.55 * a * tw))
