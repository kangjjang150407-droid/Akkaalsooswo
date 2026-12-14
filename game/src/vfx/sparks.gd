class_name Sparks
extends Node2D
## 불꽃 입자 (가산 발광): 속도 방향으로 늘어나는 빛줄기 + 흰 심. 중력·감속을 받는다. 다 사라지면 스스로 지운다.
## 그래픽 낮음이면 1/3 만 만든다.

var color := Color.WHITE
var gravity := Vector2.ZERO
var drag := 4.0
var size := 1.5
var stretch := 0.045
var _ps: Array = []  ## [위치, 속도, 나이, 수명]


static func burst(parent: Node, pos: Vector2, col: Color, count: int, speed_min: float, speed_max: float, life: float,
		dir: Vector2 = Vector2.ZERO, spread: float = PI, sz: float = 1.5, grav: Vector2 = Vector2(0, 120), drg: float = 4.0) -> Sparks:
	if parent == null or count <= 0:
		return null
	var n := count if Gfx.high else maxi(1, count / 3)
	var s := Sparks.new()
	Fx.setup(s)
	s.z_index = 22
	s.position = pos
	s.color = col
	s.gravity = grav
	s.drag = drg
	s.size = sz
	for i in n:
		var a := randf() * TAU if dir == Vector2.ZERO else dir.angle() + randf_range(-spread, spread)
		s._ps.append([Vector2.ZERO, Vector2.from_angle(a) * randf_range(speed_min, speed_max), 0.0, life * randf_range(0.55, 1.0)])
	parent.add_child(s)
	return s


func _process(delta: float) -> void:
	var alive := false
	var damp := maxf(0.0, 1.0 - drag * delta)
	for p: Array in _ps:
		p[2] = float(p[2]) + delta
		if float(p[2]) < float(p[3]):
			alive = true
			p[1] = (p[1] as Vector2) * damp + gravity * delta
			p[0] = (p[0] as Vector2) + (p[1] as Vector2) * delta
	if not alive:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	for p: Array in _ps:
		var k := float(p[2]) / float(p[3])
		if k >= 1.0:
			continue
		var a := 1.0 - k * k
		var pos: Vector2 = p[0]
		var vel: Vector2 = p[1]
		var tail := pos - vel * stretch
		if pos.distance_to(tail) > 1.0:
			Fx.streak(self, tail, pos + vel.normalized() * size, size * 2.4, Color(color, a))
			Fx.streak(self, tail.lerp(pos, 0.5), pos, size, Color(1, 1, 1, a * 0.9))
		Fx.glow(self, pos, size * 2.2, Color(color, a * 0.7))
