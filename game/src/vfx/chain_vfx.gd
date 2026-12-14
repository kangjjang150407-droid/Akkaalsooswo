class_name ChainVfx
extends FxNode
## 타인의 사슬 연출 (고퀄리티, 게임 오리지널): 단테에게서 녹슨 사슬이 여러 갈래로 뻗어 적을 묶는다.
## 사슬 고리는 부드러운 금속 고리(어두운 테 + 밝은 반사), 사슬을 따라 붉은 녹빛 기운이 흐르고,
## 끝에서 감기는 고리가 조여지며 섬광이 터진다. 참고 일러스트(뫼르소를 묶은 녹슨 사슬)의 분위기를 따른다.

var ends: Array = []  ## 지역 좌표의 사슬 끝들


static func spawn(parent: Node, from: Vector2, targets: Array) -> ChainVfx:
	var v := ChainVfx.new()
	v.life = 1.0
	v.global_position = from
	v.z_index = 7
	for p: Vector2 in targets:
		v.ends.append(p - from)
		Sparks.burst(parent, p, Color(1.0, 0.55, 0.3), 8, 60.0, 160.0, 0.35, Vector2.ZERO, PI, 1.2, Vector2(0, 140), 4.0)
	parent.add_child(v)
	Shockwave.spawn(parent, from, 40.0, 0.01, 0.35)
	return v


func _reach() -> float:
	return Fx.ease_out(t / 0.15, 2.0)


func _alpha() -> float:
	return 1.0 - clampf((t - 0.55) / 0.45, 0.0, 1.0)


func _draw_base() -> void:
	var reach := _reach()
	var a := _alpha()
	for e: Vector2 in ends:
		var dir := e.normalized() if e.length() > 0.01 else Vector2.RIGHT
		var tip := e * reach
		var n := int(tip.length() / 5.0)
		for i in n + 1:
			var p := dir * (i * 5.0) + dir.orthogonal() * sin(i * 0.9 + t * 6.0) * 0.9
			draw_set_transform(p, dir.angle() + (PI * 0.5 if i % 2 == 1 else 0.0), Vector2(1.0, 0.55))
			draw_arc(Vector2.ZERO, 3.2, 0, TAU, 16, Color(0.32, 0.18, 0.1, a), 1.8, true)
			draw_arc(Vector2.ZERO, 3.2, PI * 1.1, PI * 1.6, 6, Color(0.85, 0.6, 0.42, a), 0.9, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if reach >= 1.0:  # 적을 감은 고리 두 줄
			var sq := 1.0 + 0.4 * (1.0 - clampf((t - 0.15) / 0.15, 0.0, 1.0))
			draw_set_transform(e, 0.0, Vector2(1.0, 0.45))
			draw_arc(Vector2.ZERO, 9.0 * sq, 0, TAU, 32, Color(0.4, 0.22, 0.12, a), 2.4, true)
			draw_arc(Vector2(0, 8), 8.0 * sq, 0, TAU, 32, Color(0.35, 0.2, 0.1, a), 2.0, true)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func draw_glow(ci: CanvasItem) -> void:
	var reach := _reach()
	var a := _alpha()
	for e: Vector2 in ends:
		var tip := e * reach
		Fx.streak(ci, Vector2.ZERO, tip, 8.0, Color(0.9, 0.35, 0.15, 0.35 * a))
		var flow := fmod(t * 2.5, 1.0)  # 사슬을 따라 흐르는 기운
		Fx.glow(ci, tip * flow, 6.0, Color(1.0, 0.5, 0.25, 0.7 * a))
		if reach >= 1.0:
			var hit := 1.0 - clampf((t - 0.15) / 0.3, 0.0, 1.0)
			Fx.glow(ci, e, 18.0 * hit + 6.0, Color(1.0, 0.5, 0.25, (0.4 + 0.6 * hit) * a))
			Fx.ring(ci, e, 8.0 + 18.0 * (1.0 - hit), 3.0 * hit + 1.0, Color(1.0, 0.6, 0.35, hit * a), 0.45)
	Fx.glow(ci, Vector2.ZERO, 14.0, Color(1.0, 0.45, 0.2, 0.6 * a))
