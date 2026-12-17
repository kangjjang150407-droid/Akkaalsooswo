class_name OverheatSparksVfx
extends FxNode
## 과충전(W사 파우스트) 뒤 과열 (행동 불가) 동안 단테 몸에 붙는 연출 (게임 오리지널):
## 몸을 타고 지직거리는 파란 전류, 튀는 불똥, 피어오르는 김, 발밑의 희미한 푸른 빛. 끝나기 직전 잦아든다.

const BLUE := Color(0.3, 0.65, 1.0)
const CYAN := Color(0.55, 0.95, 1.0)
var _arc_t := 0.0
var _arcs: Array = []
var _puffs: Array = []  ## 김 [x, 시작 시간, 크기]


static func attach(host: Node2D, time: float) -> OverheatSparksVfx:
	for c in host.get_children():
		if c is OverheatSparksVfx:
			(c as OverheatSparksVfx).queue_free()
	var v := OverheatSparksVfx.new()
	v.life = time
	v.z_index = 2
	host.add_child(v)
	return v


func _update(delta: float) -> void:
	if get_parent() and "overheat_t" in get_parent() and float(get_parent().get("overheat_t")) <= 0.0 and t > 0.2:
		queue_free()
		return
	_arc_t -= delta
	if _arc_t <= 0.0:
		_arc_t = randf_range(0.08, 0.2)
		_arcs.clear()
		for i in 2:
			var pts := PackedVector2Array()
			var p := Vector2(randf_range(-8, 8), randf_range(-30, 0))
			pts.append(p)
			for k in 4:
				p += Vector2(randf_range(-5, 5), randf_range(-5, 5))
				pts.append(p)
			_arcs.append(pts)
	if randf() < delta * 4.0:
		_puffs.append([randf_range(-6, 6), t, randf_range(3.0, 5.0)])


func _fade() -> float:
	return clampf((life - t) / 0.6, 0.0, 1.0)


func _draw_base() -> void:
	var f := _fade()
	for p: Array in _puffs:
		var q := (t - float(p[1])) / 1.2
		if q <= 0.0 or q >= 1.0:
			continue
		var c := Vector2(float(p[0]) + sin(q * 6.0) * 2.0, -30.0 - q * 22.0)
		draw_circle(c, float(p[2]) * (0.6 + q), Color(0.75, 0.8, 0.88, 0.3 * (1.0 - q) * f))


func draw_glow(ci: CanvasItem) -> void:
	var f := _fade()
	Fx.ellipse(ci, Vector2(0, 4), 14.0, Color(BLUE, 0.2 * f), 0.3)
	Fx.glow(ci, Vector2(0, -14), 16.0, Color(BLUE, (0.15 + 0.1 * sin(t * 20.0)) * f))
	for pts: PackedVector2Array in _arcs:
		ci.draw_polyline(pts, Color(BLUE, 0.8 * f), 2.0, true)
		ci.draw_polyline(pts, Color(0.9, 0.97, 1.0, f), 1.0, true)
	for k in 3:
		var a := t * 7.0 + k * 2.1
		var p := Vector2(cos(a) * 10.0, -14.0 + sin(a * 1.3) * 12.0)
		ci.draw_rect(Rect2(p, Vector2(1.5, 1.5)), Color(CYAN, f))
