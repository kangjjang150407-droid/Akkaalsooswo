class_name SlashVfx
extends Node2D
## 참격 궤적. 바깥 굵은 호 + 안쪽 얇은 호가 짧게 휘두르며 사라진다. (2단계 기본형, 6단계에서 캐릭터 전용 연출로 교체)

var direction := Vector2.RIGHT
var radius := 22.0
var arc_deg := 150.0
var color := Color(1, 0.92, 0.85)
var life := 0.18
var _t := 0.0


static func spawn(parent: Node, pos: Vector2, dir: Vector2, tint: Color, rad: float = 22.0) -> SlashVfx:
	var v := SlashVfx.new()
	v.position = pos
	v.direction = dir.normalized()
	v.color = tint
	v.radius = rad
	v.z_index = 20
	parent.add_child(v)
	return v


func _process(delta: float) -> void:
	_t += delta
	if _t >= life:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var p := clampf(_t / life, 0.0, 1.0)
	var base := direction.angle()
	var half := deg_to_rad(arc_deg) * 0.5
	# 휘두름: 시작각에서 끝각으로 쓸어간다
	var sweep_end := lerpf(-half, half, minf(p * 1.8, 1.0))
	var sweep_start := lerpf(-half, half, maxf(p * 1.8 - 0.8, 0.0))
	var a := 1.0 - p
	draw_arc(Vector2.ZERO, radius, base + sweep_start, base + sweep_end, 16, Color(color, a), 3.0)
	draw_arc(Vector2.ZERO, radius - 5, base + sweep_start, base + sweep_end, 12, Color(1, 1, 1, a * 0.7), 1.0)
