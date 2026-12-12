class_name CrowViewVfx
extends Node2D
## 오감도 연출 (절차적 그림): 회색 원이 퍼지고, 철조망 고리가 감기며, 까마귀 날개 그림자가 지나간다.

var radius := 120.0
var _t := 0.0
const LIFE := 1.1


static func spawn(parent: Node, pos: Vector2, r: float) -> CrowViewVfx:
	var v := CrowViewVfx.new()
	v.radius = r
	v.global_position = pos
	v.z_index = 5
	parent.add_child(v)
	return v


func _process(delta: float) -> void:
	_t += delta
	if _t >= LIFE:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var k := clampf(_t / 0.35, 0.0, 1.0)
	var fade := 1.0 - clampf((_t - 0.6) / (LIFE - 0.6), 0.0, 1.0)
	var r := radius * (0.3 + 0.7 * k)
	draw_circle(Vector2.ZERO, r, Color(0.85, 0.85, 0.88, 0.16 * fade))
	draw_arc(Vector2.ZERO, r, 0, TAU, 64, Color(0.1, 0.1, 0.12, 0.8 * fade), 2.0)
	# 철조망: 기울어진 고리 세 개 + 가시
	for i in 3:
		var rot := float(i) * 1.05 + _t * 0.8
		var pts := PackedVector2Array()
		for s in 41:
			var a := TAU * s / 40.0
			pts.append(Vector2(cos(a) * r * 0.95, sin(a) * r * 0.42).rotated(rot))
		draw_polyline(pts, Color(0.08, 0.08, 0.1, 0.75 * fade), 1.2)
		for s in range(0, 40, 4):
			var p := pts[s]
			draw_line(p + Vector2(-2, -2), p + Vector2(2, 2), Color(0.08, 0.08, 0.1, 0.75 * fade), 1.0)
	# 까마귀 날개 그림자: 원 위를 가로지르는 깃털 쐐기들
	var wx := lerpf(-r, r * 0.4, clampf(_t / LIFE, 0.0, 1.0))
	var shade := Color(0.05, 0.05, 0.08, 0.35 * fade)
	for f in 6:
		var base := Vector2(wx + f * 9.0, -r * 0.35 + f * 4.0)
		draw_colored_polygon(PackedVector2Array([base, base + Vector2(26, -6 - f), base + Vector2(14, 10)]), shade)
