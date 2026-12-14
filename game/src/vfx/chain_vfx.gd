class_name ChainVfx
extends FxNode
## 타인의 사슬 연출 (고퀄리티, 게임 오리지널, 사용자 제공 영상은 참고만):
##  0.00  단테에게서 금빛 가로 속도선이 적들 쪽으로 휩쓸며 사슬이 뻗는다 (녹슨 금속 고리)
##  0.15  사슬 끝이 적을 감으며 금빛 소용돌이 고리가 조여지고, 흰 칼날 같은 섬광이 부채꼴로 튄다
##  0.30  적 발밑에서 흙먼지가 피어오르고, 사슬은 팽팽하게 당겨졌다가 흐려진다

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
	_dust()


func _dust() -> void:
	var k := t - 0.28
	if k <= 0.0 or k >= 0.7:
		return
	var p := k / 0.7
	for e: Vector2 in ends:
		for i in 5:
			var off := Vector2((i - 2) * 5.0 * (0.6 + p), 6.0 - p * 8.0 - (i % 2) * 3.0)
			draw_circle(e + off, (4.0 + i % 3) * (0.6 + 0.8 * p), Color(0.4, 0.33, 0.24, 0.45 * (1.0 - p)))


func draw_glow(ci: CanvasItem) -> void:
	var reach := _reach()
	var a := _alpha()
	# 금빛 가로 속도선 (사슬을 따라 휩쓴다)
	var sf := 1.0 - clampf((t - 0.12) / 0.25, 0.0, 1.0)
	if sf > 0.0:
		for e: Vector2 in ends:
			var d := e.normalized() if e.length() > 0.01 else Vector2.RIGHT
			var sd := d.orthogonal()
			for i in 4:
				var off := sd * (float(i) - 1.5) * 4.0
				var q := clampf(reach - i * 0.08, 0.0, 1.0)
				Fx.streak(ci, e * q * 0.3 + off, e * q + off, 2.0, Color(1.0, 0.82, 0.4, 0.75 * sf))
	for e: Vector2 in ends:
		if reach >= 1.0:
			var k := t - 0.15
			# 금빛 소용돌이 고리 (조여짐)
			var rf := 1.0 - clampf(k / 0.45, 0.0, 1.0)
			if rf > 0.0:
				for j in 2:
					Fx.ring(ci, e, (14.0 - j * 4.0) * (0.6 + 0.6 * rf), 1.6, Color(1.0, 0.85, 0.4, rf), 0.35, PI * 0.5 + j * 0.3, 32)
			# 흰 칼날 섬광 (부채꼴)
			var gf := 1.0 - clampf((k - 0.04) / 0.25, 0.0, 1.0)
			if k > 0.04 and gf > 0.0:
				var d := e.normalized() if e.length() > 0.01 else Vector2.RIGHT
				for i in 6:
					var g := d.rotated((float(i) - 2.5) * 0.35)
					Fx.streak(ci, e + g * 8.0, e + g * (18.0 + 6.0 * (i % 2)), 2.0, Color(1, 1, 1, 0.9 * gf))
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
