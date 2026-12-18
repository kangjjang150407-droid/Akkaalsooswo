class_name ButterflyFx
extends Node2D
## 지옥나비의 꿈 (화상 기프트): 불타는 나비 떼가 단테에게서 날아올라 대상에게 내려앉는다.
## 검붉은 날개(어두운 몸통은 밑에, 밝은 불꽃 테는 위에) + 불티 꼬리, 도착하면 불꽃이 터진다. 모양은 게임 오리지널.

const LIFE := 0.7
const COUNT := 5
var from := Vector2.ZERO
var to := Vector2.ZERO
var _t := 0.0
var _seeds: Array = []
var _trail: Array = []
var _landed := false


static func spawn(parent: Node, a: Vector2, b: Vector2) -> ButterflyFx:
	var f := ButterflyFx.new()
	f.from = a
	f.to = b
	f.z_index = 30
	parent.add_child(f)
	return f


func _ready() -> void:
	for i in COUNT:
		_seeds.append([randf_range(-1.0, 1.0), randf_range(0.0, TAU), randf_range(0.8, 1.2), randf_range(-0.08, 0.08)])


func _pos(i: int, k: float) -> Vector2:
	var sd: Array = _seeds[i]
	var kk := clampf(k + float(sd[3]), 0.0, 1.0)
	var mid := (from + to) * 0.5 + Vector2(float(sd[0]) * 46.0, -40.0 - absf(float(sd[0])) * 22.0)
	var a := from.lerp(mid, kk)
	var b := mid.lerp(to, kk)
	return a.lerp(b, kk) + Vector2(sin(_t * 18.0 + float(sd[1])) * 3.0, cos(_t * 14.0 + float(sd[1])) * 2.0)


func _process(delta: float) -> void:
	_t += delta
	var k := minf(1.0, _t / LIFE)
	for i in COUNT:
		_trail.append([_pos(i, k), 0.35])
	for tr: Array in _trail:
		tr[1] = float(tr[1]) - delta
	_trail = _trail.filter(func(tr: Array) -> bool: return float(tr[1]) > 0.0)
	if k >= 1.0 and not _landed:
		_landed = true
		Gfx.flash(get_parent(), to, Color("#ff5a20"), 1.3, 1.3, 0.35)
		Gfx.burst(get_parent(), to, Color("#ff8a3a"), 16, 80.0, 0.5, 1.8)
		Gfx.burst(get_parent(), to, Color("#4a0c10"), 8, 40.0, 0.5, 2.2)
	if _t > LIFE + 0.4:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var k := minf(1.0, _t / LIFE)
	for tr: Array in _trail:  # 불티 꼬리
		var a := float(tr[1]) / 0.35
		draw_circle(tr[0], 1.2 + a, Color(1.0, 0.55 + 0.3 * a, 0.2, 0.55 * a))
	if k >= 1.0:
		var fade := 1.0 - clampf((_t - LIFE) / 0.4, 0.0, 1.0)
		draw_arc(to, 6.0 + (1.0 - fade) * 16.0, 0.0, TAU, 24, Color(1.0, 0.45, 0.2, fade * 0.8), 2.0)
		return
	for i in COUNT:
		var p := _pos(i, k)
		var flap := absf(sin(_t * 26.0 + float(_seeds[i][1])))
		var s := float(_seeds[i][2]) * 5.5
		for side: float in [-1.0, 1.0]:
			var up := PackedVector2Array([p, p + Vector2(side * s * 1.4 * (0.35 + flap), -s * 1.2), p + Vector2(side * s * 1.6 * (0.35 + flap), -s * 0.1)])
			var dn := PackedVector2Array([p, p + Vector2(side * s * 1.1 * (0.35 + flap), s * 0.9), p + Vector2(side * s * 0.4, s * 1.0)])
			draw_colored_polygon(up, Color("#3a0a0e"))  # 어두운 날개 바탕
			draw_colored_polygon(dn, Color("#3a0a0e"))
			draw_polyline(PackedVector2Array([up[0], up[1], up[2], up[0]]), Color("#ff6a2a"), 1.0)  # 밝은 불꽃 테
			draw_polyline(PackedVector2Array([dn[0], dn[1], dn[2]]), Color("#ffb040"), 1.0)
		draw_line(p + Vector2(0, -2), p + Vector2(0, 2), Color("#ffd890"), 1.0)
