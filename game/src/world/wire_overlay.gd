class_name WireOverlay
extends Node2D
## 전봇대 사이에 늘어진 전선과 빨래 (캐릭터보다 위에 그린다). 임시 연출.

var _spans: Array = []  ## [a, b, sag, laundry]


func _ready() -> void:
	z_index = 30


## 전봇대 꼭대기 위치 목록을 받아 가까운 전봇대끼리 전선을 잇는다.
func set_poles(tops: Array[Vector2]) -> void:
	_spans.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = tops.size() * 7919
	for i in tops.size():
		var a: Vector2 = tops[i]
		# 가장 가까운 오른쪽 전봇대 하나와 잇는다 (최대 12칸)
		var best := -1
		var best_d := 1e9
		for j in tops.size():
			var b: Vector2 = tops[j]
			if b.x <= a.x + 8.0:
				continue
			var d := a.distance_to(b)
			if d < best_d and d < 12 * 16:
				best_d = d
				best = j
		if best < 0:
			continue
		var b2: Vector2 = tops[best]
		_spans.append([a + Vector2(-8, 0), b2 + Vector2(-8, 0), 10.0 + rng.randf() * 6.0, false])
		_spans.append([a + Vector2(9, 0), b2 + Vector2(9, 0), 14.0 + rng.randf() * 8.0, rng.randf() < 0.55])
	queue_redraw()


func _curve(a: Vector2, b: Vector2, sag: float, t: float) -> Vector2:
	return a.lerp(b, t) + Vector2(0, sag * 4.0 * t * (1.0 - t))


func _draw() -> void:
	var wire := Color(0.06, 0.06, 0.07, 0.85)
	var cloth := [Color("#8a8c88"), Color("#5a5e62"), Color("#6e6258"), Color("#b0b2ae")]
	for s: Array in _spans:
		var pts := PackedVector2Array()
		for k in 13:
			pts.append(_curve(s[0], s[1], s[2], k / 12.0))
		draw_polyline(pts, wire, 1.0)
		if s[3]:  # 빨래
			var n := int(s[0].distance_to(s[1]) / 14.0)
			for k in range(1, n):
				var t := float(k) / n
				var p := _curve(s[0], s[1], s[2], t)
				var c: Color = cloth[k % cloth.size()]
				draw_rect(Rect2(p.x - 2, p.y, 4 + (k % 2), 5 + (k % 3)), c.darkened(0.25))
				draw_rect(Rect2(p.x - 2, p.y, 4 + (k % 2), 1), c)
