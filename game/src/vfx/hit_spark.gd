class_name HitSpark
extends FxNode
## 피격 섬광 (고퀄리티 발광): 둥근 섬광 + 십자 렌즈 플레어 + 사방으로 튀는 불꽃 입자.

var color := Color(1, 0.85, 0.5)


static func spawn(parent: Node, pos: Vector2, tint: Color = Color(1, 0.85, 0.5), dir: Vector2 = Vector2.ZERO, scale_v: float = 1.0) -> HitSpark:
	var s := HitSpark.new()
	s.life = 0.16 * (0.8 + 0.2 * scale_v)
	s.scale = Vector2.ONE * scale_v
	s.position = pos
	s.color = tint
	s.z_index = 21
	s.rotation = randf_range(-0.4, 0.4)
	parent.add_child(s)
	Sparks.burst(parent, pos, tint, int(7 * scale_v), 60.0, 170.0 * scale_v, 0.26, Vector2.ZERO, PI, 1.3, Vector2(0, 150), 5.0)
	if dir != Vector2.ZERO:  # 맞은 방향으로 튀는 불꽃 + 베인 빛줄기
		Sparks.burst(parent, pos, tint.lightened(0.3), int(6 * scale_v), 120.0, 240.0 * scale_v, 0.22, dir, 0.45, 1.2, Vector2(0, 100), 6.0)
	return s


func draw_glow(ci: CanvasItem) -> void:
	var p := clampf(t / life, 0.0, 1.0)
	var a := 1.0 - p
	Fx.glow(ci, Vector2.ZERO, 16.0 * (1.0 - p * 0.6), Color(color, a))
	Fx.glow(ci, Vector2.ZERO, 6.0, Color(1, 1, 1, a))
	var l := 22.0 * (1.0 - p * 0.4)
	Fx.streak(ci, Vector2(-l, 0), Vector2(l, 0), 3.0, Color(1, 1, 1, a * 0.9))
	Fx.streak(ci, Vector2(0, -l * 0.6), Vector2(0, l * 0.6), 2.2, Color(color, a * 0.8))
