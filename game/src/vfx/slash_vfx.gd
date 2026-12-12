class_name SlashVfx
extends Node2D
## 공격 궤적. 기본은 참격(바깥 굵은 호 + 안쪽 얇은 호가 휘두르며 사라짐),
## thrust 이면 관통(앞으로 곧게 뻗는 찌르기 선). 2단계 기본형, 6단계에서 캐릭터 전용 연출로 교체.

var direction := Vector2.RIGHT
var radius := 22.0
var arc_deg := 150.0
var color := Color(1, 0.92, 0.85)
var life := 0.18
var thrust := false
var impact := false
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


## 타격 충격파 (둔기·주먹). radius 까지 퍼지는 고리와 방사선.
static func spawn_impact(parent: Node, pos: Vector2, dir: Vector2, tint: Color, rad: float = 12.0) -> SlashVfx:
	var v := spawn(parent, pos, dir, tint, rad)
	v.impact = true
	v.life = 0.2
	return v


## 찌르기 궤적 (관통). length 만큼 앞으로 뻗었다가 사라진다.
static func spawn_thrust(parent: Node, pos: Vector2, dir: Vector2, tint: Color, length: float = 34.0) -> SlashVfx:
	var v := spawn(parent, pos, dir, tint, length)
	v.thrust = true
	return v


func _process(delta: float) -> void:
	_t += delta
	if _t >= life:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var p := clampf(_t / life, 0.0, 1.0)
	if thrust:
		_draw_thrust(p)
		return
	if impact:
		_draw_impact(p)
		return
	var base := direction.angle()
	var half := deg_to_rad(arc_deg) * 0.5
	# 휘두름: 시작각에서 끝각으로 쓸어간다
	var sweep_end := lerpf(-half, half, minf(p * 1.8, 1.0))
	var sweep_start := lerpf(-half, half, maxf(p * 1.8 - 0.8, 0.0))
	var a := 1.0 - p
	draw_arc(Vector2.ZERO, radius, base + sweep_start, base + sweep_end, 16, Color(color, a), 3.0)
	draw_arc(Vector2.ZERO, radius - 5, base + sweep_start, base + sweep_end, 12, Color(1, 1, 1, a * 0.7), 1.0)


func _draw_thrust(p: float) -> void:
	# 빠르게 앞으로 뻗고, 뒤쪽부터 사라진다
	var head := radius * minf(p * 2.5, 1.0)
	var tail := radius * maxf(p * 2.0 - 0.6, 0.0)
	var a := 1.0 - p * 0.8
	var side := Vector2(-direction.y, direction.x)
	draw_line(direction * tail, direction * head, Color(color, a), 3.0)
	draw_line(direction * tail, direction * head, Color(1, 1, 1, a * 0.8), 1.0)
	# 끝에 짧은 충격선
	var tip := direction * head
	draw_line(tip + side * 4.0 - direction * 3.0, tip, Color(color, a * 0.7), 1.0)
	draw_line(tip - side * 4.0 - direction * 3.0, tip, Color(color, a * 0.7), 1.0)


func _draw_impact(p: float) -> void:
	var r := radius * (0.35 + 0.65 * p)
	var a := 1.0 - p
	draw_arc(Vector2.ZERO, r, 0.0, TAU, 20, Color(color, a), 2.0)
	for k in 6:
		var d := Vector2.RIGHT.rotated(direction.angle() + (k - 2.5) * 0.5)
		draw_line(d * (r + 1.0), d * (r + 4.0 + 3.0 * (1.0 - p)), Color(1, 1, 1, a * 0.8), 1.0)
