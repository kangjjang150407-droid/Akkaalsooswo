class_name Shockwave
extends Node2D
## 충격파 (가산 발광, 게임 오리지널): 부드럽고 밝은 고리가 빠르게 퍼지며 옅어진다.
## (화면 굴절 셰이더는 모바일 호환 렌더러에서 화면이 어둡게 비쳐 쓰지 않는다.)
## 그래픽 높음에서만.

var radius := 60.0
var life := 0.45
var strength := 0.012
var _t := 0.0


static func spawn(parent: Node, pos: Vector2, r: float, strength_v: float = 0.012, life_v: float = 0.45) -> Shockwave:
	if not Gfx.high or parent == null:
		return null
	var v := Shockwave.new()
	v.radius = r
	v.life = life_v
	v.strength = strength_v
	v.position = pos
	v.z_index = 30
	Fx.setup(v)
	parent.add_child(v)
	return v


func _process(delta: float) -> void:
	_t += delta
	if _t >= life:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var p := _t / life
	var e := Fx.ease_out(p, 2.0)
	var a := (1.0 - p) * clampf(strength / 0.014, 0.5, 1.4)
	Fx.ring(self, Vector2.ZERO, radius * (0.25 + 0.75 * e), 10.0 * (1.0 - e) + 2.0, Color(1, 1, 1, 0.22 * a))
	Fx.ring(self, Vector2.ZERO, radius * (0.25 + 0.75 * e), 2.0, Color(1, 1, 1, 0.3 * a))
