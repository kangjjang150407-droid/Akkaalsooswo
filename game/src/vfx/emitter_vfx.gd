class_name EmitterVfx
extends Node2D
## 표상 방출기 연출 (절차적 그림): 가운데서 금빛 핵이 번쩍이고, 기울어진 궤도 고리들이 바깥으로
## 퍼지며, 칠판 도식 같은 가는 선·화살표가 사방으로 뻗는다. 게임 오리지널 연출.

var radius := 115.0
var _t := 0.0
var _rays: Array = []
const LIFE := 0.9


static func spawn(parent: Node, pos: Vector2, r: float) -> EmitterVfx:
	var v := EmitterVfx.new()
	v.radius = r
	v.global_position = pos
	v.z_index = 6
	for i in 10:
		v._rays.append([randf() * TAU, randf_range(0.5, 1.0)])
	parent.add_child(v)
	return v


func _process(delta: float) -> void:
	_t += delta
	if _t >= LIFE:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var k := clampf(_t / 0.4, 0.0, 1.0)
	var fade := 1.0 - clampf((_t - 0.45) / (LIFE - 0.45), 0.0, 1.0)
	var ink := Color(0.15, 0.13, 0.12, 0.8 * fade)
	var gold := Color(1.0, 0.82, 0.4, 0.9 * fade)
	# 금빛 핵
	draw_circle(Vector2.ZERO, 6.0 * (1.0 - k) + 2.0, Color(1.0, 0.9, 0.6, fade))
	# 바깥으로 퍼지는 궤도 고리 세 겹
	for i in 3:
		var rr := radius * clampf(k * (1.0 + i * 0.15) - i * 0.12, 0.05, 1.0)
		var pts := PackedVector2Array()
		for s in 49:
			var a := TAU * s / 48.0
			pts.append(Vector2(cos(a) * rr, sin(a) * rr * 0.45).rotated(-0.35 + i * 0.25))
		draw_polyline(pts, gold if i == 0 else ink, 1.5 if i == 0 else 1.0)
	draw_arc(Vector2.ZERO, radius * k, 0, TAU, 64, Color(1.0, 0.85, 0.5, 0.35 * fade), 2.0)
	# 도식 선과 화살표
	for ray: Array in _rays:
		var dir := Vector2.RIGHT.rotated(float(ray[0]))
		var tip := dir * radius * k * float(ray[1])
		draw_line(dir * 8.0, tip, ink, 1.0)
		draw_line(tip, tip - dir.rotated(0.5) * 5.0, ink, 1.0)
		draw_line(tip, tip - dir.rotated(-0.5) * 5.0, ink, 1.0)
