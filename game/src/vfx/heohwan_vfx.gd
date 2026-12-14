class_name HeohwanVfx
extends Node2D
## 허환경 연출 (절차적 그림, 게임 오리지널): 검은 큰 칼날이 단테 둘레를 한 바퀴 크게 베고,
## 금화가 흩어져 떨어진다. 참고 일러스트(금화 더미 방, 검은 칼날)의 분위기를 따른다.

const LIFE := 1.0
var radius := 95.0
var _t := 0.0
var _coins: Array = []  ## [시작 위치, 속도]


static func spawn(parent: Node, at: Vector2, r: float) -> HeohwanVfx:
	var v := HeohwanVfx.new()
	v.global_position = at
	v.radius = r
	v.z_index = 7
	for i in 22:
		var ang := randf() * TAU
		v._coins.append([Vector2.from_angle(ang) * randf_range(10, r * 0.9), Vector2(randf_range(-20, 20), randf_range(-70, -30))])
	parent.add_child(v)
	return v


func _process(delta: float) -> void:
	_t += delta
	if _t >= LIFE:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var a := 1.0 - clampf((_t - 0.55) / 0.45, 0.0, 1.0)
	# 칼날이 한 바퀴 도는 궤적 (0.3초): 검은 띠 + 은빛 날 + 붉은 잔광
	var sweep := clampf(_t / 0.3, 0.0, 1.0) * TAU
	var start := -PI * 0.5
	if sweep > 0.05:
		draw_arc(Vector2.ZERO, radius * 0.82, start, start + sweep, 48, Color(0.08, 0.06, 0.08, 0.75 * a), 14.0)
		draw_arc(Vector2.ZERO, radius * 0.82 + 7.0, start, start + sweep, 48, Color(0.85, 0.85, 0.9, 0.9 * a), 1.5)
		draw_arc(Vector2.ZERO, radius * 0.82 - 7.0, start, start + sweep, 48, Color(0.6, 0.1, 0.12, 0.6 * a), 1.5)
	# 칼날 끝 (도는 동안)
	if _t < 0.3:
		var tip := Vector2.from_angle(start + sweep)
		var p := tip * radius * 0.82
		draw_line(p - tip * 16.0, p + tip * 14.0, Color(0.9, 0.9, 0.95), 3.0)
	# 반경 테두리
	draw_arc(Vector2.ZERO, radius, 0, TAU, 48, Color(0.9, 0.75, 0.3, 0.35 * a), 1.0)
	# 금화: 튀어 올랐다 떨어진다
	for c: Array in _coins:
		var t := _t
		var pos: Vector2 = c[0] + (c[1] as Vector2) * t + Vector2(0, 160.0) * t * t
		var flip := absf(sin(t * 14.0 + (c[0] as Vector2).x))
		draw_rect(Rect2(pos - Vector2(2.0 * flip + 0.5, 2.0), Vector2(4.0 * flip + 1.0, 4.0)), Color(0.98, 0.8, 0.3, a))
