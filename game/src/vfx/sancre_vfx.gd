class_name SancreVfx
extends Node2D
## 라 샹그레 데 산초 연출 (절차적 그림): 단테에서 적까지 붉은 랜스 궤적이 꿰뚫고,
## 적에게서 핏빛 방울들이 단테 쪽으로 되돌아와 스며든다(체력 회복). 게임 오리지널 연출.

var target := Vector2.ZERO  ## 지역 좌표의 적 위치
var _t := 0.0
var _drops: Array = []
const LIFE := 0.8


static func spawn(parent: Node, from: Vector2, to: Vector2) -> SancreVfx:
	var v := SancreVfx.new()
	v.global_position = from
	v.target = to - from
	v.z_index = 7
	for i in 8:
		v._drops.append([randf_range(-10, 10), randf_range(0.0, 0.25)])
	parent.add_child(v)
	return v


func _process(delta: float) -> void:
	_t += delta
	if _t >= LIFE:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var dir := target.normalized() if target.length() > 0.01 else Vector2.RIGHT
	var side := dir.orthogonal()
	# 꿰뚫는 랜스 궤적 (처음 0.25초)
	var k := clampf(_t / 0.12, 0.0, 1.0)
	var lf := 1.0 - clampf((_t - 0.12) / 0.2, 0.0, 1.0)
	if lf > 0.0:
		var tip := target * k + dir * 10.0
		draw_colored_polygon(PackedVector2Array([side * 4.0, tip, -side * 4.0]), Color(0.9, 0.12, 0.22, 0.85 * lf))
		draw_line(Vector2.ZERO, tip, Color(1.0, 0.85, 0.85, lf), 1.0)
	# 핏방울이 적 → 단테로 되돌아온다
	for dr: Array in _drops:
		var p := clampf((_t - 0.2 - float(dr[1])) / 0.4, 0.0, 1.0)
		if p <= 0.0 or p >= 1.0:
			continue
		var pos := target.lerp(Vector2.ZERO, p * p) + side * float(dr[0]) * sin(p * PI)
		draw_circle(pos, 2.0 * (1.0 - p * 0.5), Color(0.85, 0.08, 0.2, 0.9))
