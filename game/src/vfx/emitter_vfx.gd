class_name EmitterVfx
extends FxNode
## 표상 방출기 연출 (고퀄리티, 게임 오리지널): 금빛 핵이 크게 번쩍이고, 기울어진 궤도 고리 세 겹이 빛나며
## 퍼지고 고리 위를 빛 구슬이 돈다. 칠판 도식 같은 잉크 선·화살표가 사방으로 뻗고 끝이 빛난다. 굴절 충격파.

var radius := 115.0
var _rays: Array = []


static func spawn(parent: Node, pos: Vector2, r: float) -> EmitterVfx:
	var v := EmitterVfx.new()
	v.life = 1.0
	v.radius = r
	v.global_position = pos
	v.z_index = 6
	for i in 14:
		v._rays.append([randf() * TAU, randf_range(0.5, 1.0)])
	parent.add_child(v)
	Shockwave.spawn(parent, pos, r * 1.1, 0.016, 0.5)
	Sparks.burst(parent, pos, Color(1.0, 0.82, 0.4), 30, 100.0, 280.0, 0.65, Vector2.ZERO, PI, 1.5, Vector2.ZERO, 2.5)
	return v


func _k() -> float:
	return Fx.ease_out(t / 0.4, 3.0)


func _fade() -> float:
	return 1.0 - clampf((t - 0.45) / (life - 0.45), 0.0, 1.0)


func _draw_base() -> void:
	var k := _k()
	var ink := Color(0.12, 0.1, 0.09, 0.8 * _fade())
	for ray: Array in _rays:
		var dir := Vector2.from_angle(float(ray[0]))
		var tip := dir * radius * k * float(ray[1])
		draw_line(dir * 8.0, tip, ink, 1.1, true)
		draw_line(tip, tip - dir.rotated(0.5) * 5.0, ink, 1.1, true)
		draw_line(tip, tip - dir.rotated(-0.5) * 5.0, ink, 1.1, true)


func draw_glow(ci: CanvasItem) -> void:
	var k := _k()
	var fade := _fade()
	var gold := Color(1.0, 0.8, 0.38)
	Fx.glow(ci, Vector2.ZERO, 70.0 * (1.0 - k) + 14.0, Color(gold, fade))
	Fx.glow(ci, Vector2.ZERO, 12.0, Color(1, 1, 1, fade))
	for i in 3:
		var rr := radius * clampf(k * (1.0 + i * 0.15) - i * 0.12, 0.05, 1.0)
		var rot := -0.35 + i * 0.25
		Fx.ring(ci, Vector2.ZERO, rr, 3.5 if i == 0 else 2.2, Color(gold, (0.95 if i == 0 else 0.55) * fade), 0.45, rot)
		var a := t * (5.0 - i) + i * 2.0  # 고리를 도는 빛 구슬
		Fx.glow(ci, Vector2(cos(a) * rr, sin(a) * rr * 0.45).rotated(rot), 7.0, Color(1.0, 0.9, 0.6, fade))
	Fx.ring(ci, Vector2.ZERO, radius * k, 8.0 * (1.0 - k) + 2.0, Color(1.0, 0.85, 0.5, 0.55 * fade))
	for ray: Array in _rays:
		var tip := Vector2.from_angle(float(ray[0])) * radius * k * float(ray[1])
		Fx.glow(ci, tip, 5.0, Color(gold, 0.8 * fade))
