class_name ThornVfx
extends FxNode
## 가시 (동백 1페이즈 패시브) 연출, 게임 오리지널: 동백에서 때린 단테 쪽으로 검붉은 가시 덩굴이 휘며 뻗어 찌르고,
## 찔린 자리에서 붉은 가시 조각과 꽃잎 같은 붉은 방울이 튄다. 자주 나오므로 0.45초로 짧게.

const VINE := Color(0.22, 0.05, 0.08)
const RED := Color(1.0, 0.2, 0.3)
const PINK := Color(1.0, 0.55, 0.65)
var to := Vector2.ZERO  ## 시작점 기준 끝 (단테)
var _bend := 0.0
var _bits: Array = []  ## [각도, 속도, 크기]


static func spawn(parent: Node, from: Vector2, at: Vector2) -> ThornVfx:
	var v := ThornVfx.new()
	v.life = 0.45
	v.global_position = from
	v.to = at - from
	v.z_index = 21
	v._bend = randf_range(-14.0, 14.0)
	for i in 8:
		v._bits.append([randf() * TAU, randf_range(20.0, 50.0), randf_range(1.0, 2.2)])
	parent.add_child(v)
	return v


func _point(f: float) -> Vector2:
	var perp := Vector2(-to.y, to.x).normalized()
	return to * f + perp * sin(PI * f) * _bend


func _grow() -> float:
	return Fx.ease_out(minf(1.0, t / 0.12))


func _draw_base() -> void:
	# 검붉은 덩굴 + 가시 (일반 블렌드, 밝은 테두리)
	var g := _grow()
	var a := 1.0 - clampf((t - 0.25) / 0.2, 0.0, 1.0)
	var n := 12
	var prev := Vector2.ZERO
	for i in range(1, n + 1):
		var f := g * i / n
		var p := _point(f)
		draw_line(prev, p, Color(1.0, 0.6, 0.65, 0.6 * a), 3.4)
		draw_line(prev, p, Color(VINE, a), 2.2)
		if i % 2 == 0 and i < n:  # 가시
			var d := (p - prev).normalized()
			var side := Vector2(-d.y, d.x) * (1.0 if i % 4 == 0 else -1.0)
			draw_colored_polygon(PackedVector2Array([p - d * 1.5, p + d * 1.5, p + side * 4.0 - d * 2.0]), Color(VINE, a))
		prev = p


func draw_glow(ci: CanvasItem) -> void:
	var g := _grow()
	var a := 1.0 - clampf((t - 0.25) / 0.2, 0.0, 1.0)
	var tip := _point(g)
	Fx.glow(ci, tip, 8.0, Color(RED, 0.7 * a))
	if t >= 0.12:
		var q := (t - 0.12) / 0.33
		var b := 1.0 - q
		Fx.glow(ci, to, 12.0 * Fx.ease_out(minf(1.0, q * 3.0)), Color(RED, 0.6 * b))
		Fx.ring(ci, to, 4.0 + 12.0 * q, 1.5 * b, Color(PINK, b), 1.0)
		for s: Array in _bits:
			var d := Vector2.RIGHT.rotated(float(s[0]))
			var p := to + d * float(s[1]) * Fx.ease_out(q) + Vector2(0, 20.0 * q * q)
			ci.draw_circle(p, float(s[2]) * b, Color(RED.lerp(PINK, 0.5), b))
