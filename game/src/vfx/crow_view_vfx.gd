class_name CrowViewVfx
extends FxNode
## 오감도 연출 (고퀄리티, 게임 오리지널): 어두운 돔이 부드럽게 퍼지고, 가장자리에 은빛 충격파 고리,
## 철조망 고리 세 겹이 감기며 가시 끝이 반짝이고, 검은 깃털이 사방으로 흩날린다. 화면 굴절 충격파 포함.

var radius := 120.0
var _feathers: Array = []  ## [각도, 거리 배율, 회전, 지연]


static func spawn(parent: Node, pos: Vector2, r: float) -> CrowViewVfx:
	var v := CrowViewVfx.new()
	v.life = 1.2
	v.radius = r
	v.global_position = pos
	v.z_index = 5
	for i in 22:
		v._feathers.append([randf() * TAU, randf_range(0.5, 1.05), randf_range(-5.0, 5.0), randf_range(0.0, 0.25)])
	parent.add_child(v)
	Shockwave.spawn(parent, pos, r * 1.15, 0.014, 0.55)
	Sparks.burst(parent, pos, Color(0.8, 0.82, 1.0), 18, 90.0, 240.0, 0.5, Vector2.ZERO, PI, 1.3, Vector2.ZERO, 3.0)
	return v


func _k() -> float:
	return Fx.ease_out(t / 0.35, 3.0)


func _fade() -> float:
	return 1.0 - clampf((t - 0.65) / (life - 0.65), 0.0, 1.0)


func _wire(i: int, r: float) -> PackedVector2Array:
	var rot := float(i) * 1.05 + t * 0.8
	var pts := PackedVector2Array()
	for s in 49:
		var a := TAU * s / 48.0
		pts.append(Vector2(cos(a) * r * 0.95, sin(a) * r * 0.42).rotated(rot))
	return pts


func _draw_base() -> void:
	var fade := _fade()
	var r := radius * (0.25 + 0.75 * _k())
	draw_texture_rect(Fx.glow_tex(), Rect2(-Vector2(r, r) * 1.2, Vector2(r, r) * 2.4), false, Color(0.02, 0.02, 0.05, 0.6 * fade))
	var wire := Color(0.05, 0.05, 0.07, 0.85 * fade)
	for i in 3:
		var pts := _wire(i, r)
		draw_polyline(pts, wire, 1.4, true)
		for s in range(0, 48, 4):
			var p := pts[s]
			draw_line(p + Vector2(-2.5, -2.5), p + Vector2(2.5, 2.5), wire, 1.1, true)
			draw_line(p + Vector2(-2.5, 2.5), p + Vector2(2.5, -2.5), wire, 1.1, true)
	for f: Array in _feathers:  # 검은 깃털: 마름모 두 삼각형, 날개 끝으로 갈수록 옅게
		var p := clampf((t - float(f[3])) / 0.95, 0.0, 1.0)
		if p <= 0.0 or p >= 1.0:
			continue
		var pos := Vector2.from_angle(float(f[0])) * radius * (0.15 + 0.95 * Fx.ease_out(p, 2.0) * float(f[1])) + Vector2(0, -12.0 * p)
		var ang := float(f[0]) + float(f[2]) * p
		var ax := Vector2.from_angle(ang) * 8.0
		var sd := ax.orthogonal().normalized() * 2.4
		var c := Color(0.04, 0.04, 0.07, 0.9 * (1.0 - p))
		var e := Color(0.15, 0.15, 0.22, 0.0)
		Fx.tri(self, pos - ax, pos + sd, pos + ax, c, c, e)
		Fx.tri(self, pos - ax, pos - sd, pos + ax, c, c, e)


func draw_glow(ci: CanvasItem) -> void:
	var k := _k()
	var fade := _fade()
	var r := radius * (0.25 + 0.75 * k)
	Fx.glow(ci, Vector2.ZERO, 60.0 * (1.0 - k) + 6.0, Color(0.65, 0.7, 1.0, 0.9 * (1.0 - k)))
	Fx.ring(ci, Vector2.ZERO, r, 12.0 * (1.0 - k) + 3.0, Color(0.75, 0.78, 0.95, 0.75 * fade))
	Fx.ring(ci, Vector2.ZERO, r * 0.93, 1.6, Color(1, 1, 1, 0.45 * fade))
	for i in 3:  # 철조망 가시 끝의 반짝임
		var pts := _wire(i, r)
		for s in range(2, 48, 8):
			var tw := 0.5 + 0.5 * sin(t * 18.0 + s + i * 2.0)
			Fx.glow(ci, pts[s], 4.0, Color(0.85, 0.9, 1.0, 0.6 * fade * tw))
