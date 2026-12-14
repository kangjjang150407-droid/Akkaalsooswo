class_name SamraVfx
extends Node2D
## 삼라염상 연출 (절차적 그림, 게임 오리지널): 대상에게 불꽃 베기 두 줄기가 엇갈리고,
## 발밑에서 촛불 같은 불꽃 혀들이 솟았다 사그라든다. 참고 일러스트(촛불 제단)의 분위기를 따른다.

const LIFE := 0.9
var _t := 0.0
var _tongues: Array = []  ## [x, 높이, 지연]


static func spawn(parent: Node, at: Vector2) -> SamraVfx:
	var v := SamraVfx.new()
	v.global_position = at
	v.z_index = 7
	for i in 9:
		v._tongues.append([randf_range(-14, 14), randf_range(10, 22), randf_range(0.0, 0.25)])
	parent.add_child(v)
	return v


func _process(delta: float) -> void:
	_t += delta
	if _t >= LIFE:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	# 엇갈린 불꽃 베기 (처음 0.3초)
	var s := clampf(_t / 0.1, 0.0, 1.0)
	var fade := 1.0 - clampf((_t - 0.12) / 0.2, 0.0, 1.0)
	if fade > 0.0:
		for k: float in [-1.0, 1.0]:
			var a := Vector2(-16, -12 * k)
			var b := Vector2(16, 12 * k)
			var e := a.lerp(b, s)
			draw_line(a, e, Color(1.0, 0.45, 0.1, 0.9 * fade), 4.0)
			draw_line(a, e, Color(1.0, 0.92, 0.6, fade), 1.5)
	# 발밑에서 솟는 불꽃 혀
	for tg: Array in _tongues:
		var p := clampf((_t - float(tg[2])) / 0.55, 0.0, 1.0)
		if p <= 0.0 or p >= 1.0:
			continue
		var h := float(tg[1]) * sin(p * PI)
		var x := float(tg[0])
		var w := 3.5 * (1.0 - p * 0.5)
		var base := Vector2(x, 8)
		draw_colored_polygon(PackedVector2Array([base + Vector2(-w, 0), base + Vector2(sin(_t * 20.0 + x) * 1.5, -h), base + Vector2(w, 0)]), Color(1.0, 0.42, 0.12, 0.85 * (1.0 - p * 0.6)))
		draw_colored_polygon(PackedVector2Array([base + Vector2(-w * 0.45, 0), base + Vector2(0, -h * 0.55), base + Vector2(w * 0.45, 0)]), Color(1.0, 0.88, 0.4, 0.9 * (1.0 - p * 0.6)))
