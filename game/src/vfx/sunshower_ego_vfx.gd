class_name SunshowerEgoVfx
extends FxNode
## 여우비 연출 (이상 E.G.O, 광역). 사용자 제공 일러스트·스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  단테 양옆으로 청록 빛기둥 둘이 솟고, 발밑에 초록 고리
##  0.18  앞쪽으로 청록 거품 꽃(네잎 모양 거품 덩어리)이 터져 퍼진다
##  0.30  반경 둘레에 찢어진 짙은 청록 우산들이 펼쳐지고, 반경 안 바닥이 청록빛으로 젖는다
##  0.35~ 청록 빗줄기가 반경 안에 쏟아지고 바닥에 물결이 번진다

const TEAL := Color(0.35, 0.9, 0.72)
const TEAL_HI := Color(0.75, 1.0, 0.9)
const DARK := Color(0.08, 0.22, 0.2)
var radius := 110.0
var _rain: Array = []      ## [x, y_end, 지연, 길이]
var _umbrellas: Array = [] ## [중심, 크기, 기울기]
var _bubbles: Array = []   ## [방향, 거리, 크기]
var _ripples: Array = []   ## [위치, 지연]


static func spawn(parent: Node, at: Vector2, r: float) -> SunshowerEgoVfx:
	var v := SunshowerEgoVfx.new()
	v.life = 1.7
	v.radius = r
	v.global_position = at
	v.z_index = 22
	for i in 46:
		var ang := randf() * TAU
		var d := sqrt(randf()) * r
		v._rain.append([cos(ang) * d, sin(ang) * d * 0.5, randf_range(0.3, 1.25), randf_range(10.0, 18.0)])
	for i in 5:
		var ang := PI + (i - 2) * 0.55 + randf_range(-0.1, 0.1)
		v._umbrellas.append([Vector2(cos(ang) * r * 0.85, sin(ang) * r * 0.38 - 10.0), randf_range(14.0, 20.0), randf_range(-0.35, 0.35)])
	for i in 14:
		v._bubbles.append([randf_range(-0.9, 0.9), randf_range(6.0, 40.0), randf_range(3.0, 6.5)])
	for i in 10:
		var ang := randf() * TAU
		var d := sqrt(randf()) * r * 0.9
		v._ripples.append([Vector2(cos(ang) * d, sin(ang) * d * 0.5), randf_range(0.4, 1.3)])
	parent.add_child(v)
	return v


func _wet() -> float:
	return clampf((t - 0.3) / 0.25, 0.0, 1.0) * (1.0 - clampf((t - 1.35) / 0.35, 0.0, 1.0))


func _draw_base() -> void:
	var w := _wet()
	# 젖은 바닥
	if w > 0.0:
		Fx.ring(self, Vector2.ZERO, radius * 0.5, radius, Color(TEAL, 0.12 * w), 0.5, 0.0, 48)
		Fx.ring(self, Vector2.ZERO, radius, 1.5, Color(TEAL, 0.35 * w), 0.5, 0.0, 48)
	# 펼쳐지는 찢어진 우산
	for u: Array in _umbrellas:
		var g := Fx.ease_out(clampf((t - 0.28) / 0.25, 0.0, 1.0))
		if g <= 0.0:
			continue
		var c: Vector2 = u[0]
		var s: float = u[1] * g
		var rot: float = u[2]
		var pts := PackedVector2Array()
		for i in 13:
			var f := float(i) / 12.0
			var ang := PI + f * PI
			var rr := s * (0.82 if i % 2 == 1 else 1.0)
			pts.append(c + Vector2(cos(ang) * rr, sin(ang) * rr * 0.55).rotated(rot))
		pts.append(c + Vector2(s, 0).rotated(rot))
		var ua := 0.85 * w
		if Geometry2D.triangulate_polygon(pts).size() > 0:
			draw_colored_polygon(pts, Color(DARK, ua))
		for k in 3:  # 찢어진 구멍
			draw_circle(c + Vector2((k - 1) * s * 0.4, -s * 0.28).rotated(rot), s * 0.07, Color(0.02, 0.05, 0.05, ua))
		for i in range(0, 13, 3):  # 살대
			draw_line(c, pts[i], Color(0.02, 0.04, 0.04, ua), 1.0)
		draw_line(c, c + Vector2(0, s * 1.1).rotated(rot), Color(0.05, 0.05, 0.05, ua), 1.2)
	# 앞쪽 거품 꽃
	var bq := clampf((t - 0.18) / 0.5, 0.0, 1.0)
	if bq > 0.0 and bq < 1.0:
		for b: Array in _bubbles:
			var p := Vector2(cos(b[0]), sin(b[0]) * 0.6) * float(b[1]) * Fx.ease_out(bq) + Vector2(0, -18)
			draw_arc(p, float(b[2]) * (0.6 + 0.6 * bq), 0.0, TAU, 12, Color(TEAL, 0.85 * (1.0 - bq)), 1.2)
	# 물결
	for rp: Array in _ripples:
		var rq := (t - float(rp[1])) / 0.45
		if rq > 0.0 and rq < 1.0:
			Fx.ring(self, rp[0], 2.0 + 7.0 * rq, 1.0, Color(TEAL_HI, 0.6 * (1.0 - rq)), 0.45, 0.0, 16)
	# 빗줄기
	for d: Array in _rain:
		var dq := (t - float(d[2])) / 0.28
		if dq > 0.0 and dq < 1.0:
			var end := Vector2(float(d[0]), float(d[1]))
			var top := end + Vector2(-3.0, -90.0)
			var head := top.lerp(end, dq)
			draw_line(head - Vector2(-0.4, float(d[3])) * 0.9, head, Color(TEAL_HI, 0.7), 1.0)


func draw_glow(ci: CanvasItem) -> void:
	# 빛기둥 둘
	var pq := t / 0.45
	if pq < 1.0:
		var pa := 1.0 - pq
		var h := 60.0 * Fx.ease_out(minf(1.0, pq * 3.0))
		for sx: float in [-14.0, 14.0]:
			Fx.streak(ci, Vector2(sx, -4), Vector2(sx * 1.3, -4 - h), 6.0 * pa, Color(TEAL, pa))
			Fx.streak(ci, Vector2(sx, -4), Vector2(sx * 1.3, -4 - h), 2.0 * pa, Color(1, 1, 1, pa))
		Fx.ring(ci, Vector2(0, 2), 10.0 + 22.0 * pq, 1.8, Color(0.4, 1.0, 0.5, pa), 0.4)
	var w := _wet()
	if w > 0.0:
		Fx.glow(ci, Vector2(0, -6), radius * 0.6, Color(TEAL, 0.12 * w))
	var bq := clampf((t - 0.18) / 0.5, 0.0, 1.0)
	if bq > 0.0 and bq < 1.0:
		Fx.glow(ci, Vector2(0, -18), 26.0 * bq, Color(TEAL, 0.5 * (1.0 - bq)))
