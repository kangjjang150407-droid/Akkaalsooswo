class_name HitSpark
extends Node2D
## 피격 불꽃: 짧은 선 여러 개가 바깥으로 튄다.

var color := Color(1, 0.85, 0.5)
var life := 0.16
var _t := 0.0
var _dirs: Array[Vector2] = []


static func spawn(parent: Node, pos: Vector2, tint: Color = Color(1, 0.85, 0.5)) -> HitSpark:
	var s := HitSpark.new()
	s.position = pos
	s.color = tint
	s.z_index = 21
	for i in 7:
		s._dirs.append(Vector2.RIGHT.rotated(randf() * TAU) * randf_range(0.6, 1.0))
	parent.add_child(s)
	return s


func _process(delta: float) -> void:
	_t += delta
	if _t >= life:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var p := _t / life
	for d in _dirs:
		var from := d * (2.0 + 10.0 * p)
		var to := d * (6.0 + 14.0 * p)
		draw_line(from, to, Color(color, 1.0 - p), 1.0)
