class_name ChainVfx
extends Node2D
## 타인의 사슬 연출 (절차적 그림, 게임 오리지널): 단테에게서 녹슨 사슬이 여러 갈래로 뻗어 적을 묶고 사라진다.
## 참고 일러스트(뫼르소를 묶은 녹슨 사슬)의 분위기를 따른다.

const LIFE := 0.9
var ends: Array = []  ## 지역 좌표의 사슬 끝들
var _t := 0.0


static func spawn(parent: Node, from: Vector2, targets: Array) -> ChainVfx:
	var v := ChainVfx.new()
	v.global_position = from
	v.z_index = 7
	for p: Vector2 in targets:
		v.ends.append(p - from)
	parent.add_child(v)
	return v


func _process(delta: float) -> void:
	_t += delta
	if _t >= LIFE:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var reach := clampf(_t / 0.15, 0.0, 1.0)
	var a := 1.0 - clampf((_t - 0.5) / 0.4, 0.0, 1.0)
	for e: Vector2 in ends:
		var tip := e * reach
		var n := int(tip.length() / 4.0)
		var dir := e.normalized() if e.length() > 0.01 else Vector2.RIGHT
		for i in n + 1:
			var p := dir * (i * 4.0) + dir.orthogonal() * sin(i * 0.9 + _t * 6.0) * 0.8
			var col := Color(0.55, 0.34, 0.2, a) if i % 2 == 0 else Color(0.75, 0.5, 0.3, a)
			if i % 2 == 0:
				draw_arc(p, 2.0, 0, TAU, 8, col, 1.2)
			else:
				draw_line(p - dir * 2.0, p + dir * 2.0, col, 2.0)
		if reach >= 1.0:  # 적을 감은 고리
			draw_arc(e, 7.0, 0, TAU, 16, Color(0.7, 0.45, 0.28, a), 2.0)
			draw_arc(e + Vector2(0, 4), 6.0, 0, TAU, 16, Color(0.5, 0.3, 0.18, a), 1.5)
